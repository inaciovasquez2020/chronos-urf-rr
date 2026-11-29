import MinkowskiObservableDecoder
import MinkowskiAnchorRegularity
import MinkowskiAnchorTrials
import Mathlib.Topology.Constructions.SumProd

open Set MeasureTheory Filter
open scoped Topology Classical

noncomputable section

namespace Chronos.ContinuumCertificate

abbrev AnchorBatch (k n : ℕ) := (Fin n → Bool) × (Fin n → AnchorVolumeData k)
abbrev SignedTargetMatrix (k : ℕ) := Fin k → Fin k → ℝ

def batchPassing {k n : ℕ} (b : AnchorBatch k n) : Finset (Fin n) :=
  Finset.univ.filter (fun i => b.1 i = true ∧ (volumeGram (b.2 i)).det ≠ 0)

/-- The input contains ordinal eligibility flags and volume data only. The
left summand is an isolated failure state. -/
def decodeAnchorBatch {k n : ℕ} (b : AnchorBatch k n) : Unit ⊕ SignedTargetMatrix k :=
  if h : (batchPassing b).Nonempty then
    Sum.inr (observedSignedMatrix (b.2 ((batchPassing b).min' h))) else Sum.inl ()

theorem decodeAnchorBatch_continuousAt {k n : ℕ} (b : AnchorBatch k n)
    (hb : ∀ i, b.1 i = true → (volumeGram (b.2 i)).det ≠ 0) :
    ContinuousAt decodeAnchorBatch b := by
  have hflag : ∀ᶠ z : AnchorBatch k n in 𝓝 b, z.1 = b.1 := by
    have ho : IsOpen ({b.1} : Set (Fin n → Bool)) := isOpen_discrete _
    exact (ho.preimage continuous_fst).mem_nhds (by simp)
  have hdet (i : Fin n) (hi : b.1 i = true) :
      ∀ᶠ z : AnchorBatch k n in 𝓝 b, (volumeGram (z.2 i)).det ≠ 0 := by
    have hc : Continuous (fun z : AnchorBatch k n => (volumeGram (z.2 i)).det) :=
      ((volumeGram_continuous k).comp ((continuous_apply i).comp continuous_snd)).matrix_det
    exact (isClosed_eq hc continuous_const).isOpen_compl.mem_nhds (hb i hi)
  have hnear : ∀ᶠ z : AnchorBatch k n in 𝓝 b, batchPassing z = batchPassing b := by
    have hdet' : ∀ᶠ z : AnchorBatch k n in 𝓝 b, ∀ i, b.1 i = true → (volumeGram (z.2 i)).det ≠ 0 := by
      apply Filter.eventually_all.mpr
      intro i
      by_cases hi : b.1 i = true
      · exact (hdet i hi).mono (fun _ h _ => h)
      · exact Filter.Eventually.of_forall (fun _ hx => (hi hx).elim)
    filter_upwards [hflag, hdet'] with z hz hd
    ext i
    have hzi : z.1 i = b.1 i := congrFun hz i
    simp only [batchPassing, Finset.mem_filter, Finset.mem_univ, true_and, hzi]
    exact ⟨fun h => ⟨h.1, hb i h.1⟩, fun h => ⟨h.1, hd i h.1⟩⟩
  have heq (f : AnchorBatch k n → Unit ⊕ SignedTargetMatrix k)
      (hf : ∀ᶠ z in 𝓝 b, f z = decodeAnchorBatch z) (hc : ContinuousAt f b) :
      ContinuousAt decodeAnchorBatch b := hc.congr_of_eventuallyEq (Filter.EventuallyEq.symm hf)
  by_cases hn : (batchPassing b).Nonempty
  · let i := (batchPassing b).min' hn
    have hi : (volumeGram (b.2 i)).det ≠ 0 := by
      exact (Finset.mem_filter.mp (Finset.min'_mem _ hn)).2.2
    apply heq (fun z => Sum.inr (observedSignedMatrix (z.2 i)))
    · filter_upwards [hnear] with z hz
      unfold decodeAnchorBatch
      simp only [hz, dif_pos hn, i]
    · have hproj : ContinuousAt (fun z : AnchorBatch k n => z.2 i) b :=
        ((continuous_apply i).comp continuous_snd).continuousAt
      have hdec : ContinuousAt (fun z : AnchorBatch k n => observedSignedMatrix (z.2 i)) b :=
        ContinuousAt.comp' (f := fun z : AnchorBatch k n => z.2 i)
          (x := b) (observedSignedMatrix_continuousAt (b.2 i) hi) hproj
      exact ContinuousAt.comp' (f := fun z : AnchorBatch k n => observedSignedMatrix (z.2 i))
        (x := b) continuous_inr.continuousAt hdec
  · apply heq (fun _ => Sum.inl ())
    · filter_upwards [hnear] with z hz
      simp [decodeAnchorBatch, hz, hn]
    · exact continuous_const.continuousAt

def chronologyOnly {k : ℕ} (x : Fin k → EventVector) (a : AnchorFrame) : Prop :=
  (∀ i j : Fin 5, i < j → timelikeBefore (a i) (a j)) ∧
    (∀ i j, timelikeBefore (a i) (x j))

def geometricAnchorBatch {k n : ℕ} (p : TrialExperiment k n) : AnchorBatch k n :=
  (fun i => if chronologyOnly p.1 (p.2 i) then true else false,
    fun i => geometricAnchorVolumes (p.2 i) p.1)

theorem diamondFrameLaw_ae_interior : ∀ᵐ a ∂diamondFrameLaw, ∀ i, a i ∈ flatDiamond :=
  diamondTargetLaw_ae_interior 5

theorem diamondExperiment_ae_regular {k n : ℕ} :
    ∀ᵐ p ∂diamondExperiment k n,
      (∀ j, p.1 j ∈ flatDiamond) ∧
        (∀ i j, p.2 i j ∈ flatDiamond) ∧
        (∀ i, (frameMatrix (p.2 i)).det ≠ 0) := by
  let P := diamondTrials n
  letI : IsProbabilityMeasure P := by unfold P diamondTrials; infer_instance
  have hBlock : ∀ᵐ a ∂P, ∀ i, (∀ j, a i j ∈ flatDiamond) ∧
      (frameMatrix (a i)).det ≠ 0 := by
    apply ae_all_iff.2
    intro i
    have he : MeasurePreserving (fun a : Fin n → AnchorFrame => a i) P diamondFrameLaw :=
      measurePreserving_eval (fun _ : Fin n => diamondFrameLaw) i
    exact he.quasiMeasurePreserving.ae
      (diamondFrameLaw_ae_interior.and diamondFrameLaw_ae_frameMatrix_det_ne_zero)
  have hT : MeasurePreserving Prod.fst (diamondExperiment k n) (diamondTargetLaw k) :=
    measurePreserving_fst
  have hA : MeasurePreserving Prod.snd (diamondExperiment k n) P :=
    measurePreserving_snd
  filter_upwards [hT.quasiMeasurePreserving.ae (diamondTargetLaw_ae_interior k),
    hA.quasiMeasurePreserving.ae hBlock] with p hx ha
  exact ⟨hx, fun i => (ha i).1, fun i => (ha i).2⟩

/-- At almost every geometrically sampled batch, the finite observable
decoder is continuous, also at batches realizing the failure state. -/
theorem diamondExperiment_ae_continuous_batchDecoder {k n : ℕ} :
    ∀ᵐ p ∂diamondExperiment k n, ContinuousAt decodeAnchorBatch (geometricAnchorBatch p) := by
  filter_upwards [diamondExperiment_ae_regular (k := k) (n := n)] with p hp
  apply decodeAnchorBatch_continuousAt
  intro i hi
  have hchrono : chronologyOnly p.1 (p.2 i) := by
    by_contra h
    simp [geometricAnchorBatch, h] at hi
  have huse : p.2 i ∈ usableFrame p.1 := ⟨hp.2.1 i, hchrono.1, hchrono.2, hp.2.2 i⟩
  change (volumeGram (geometricAnchorVolumes (p.2 i) p.1)).det ≠ 0
  rw [volumeGram_geometric p.1 (p.2 i) huse, frameGram_det_ne_zero_iff]
  exact hp.2.2 i

/-- Geometrically this finite observable decoder returns the true signed
matrix whenever any trial passes, and the isolated failure symbol otherwise. -/
theorem diamondExperiment_ae_decode_batch {k n : ℕ} :
    ∀ᵐ p ∂diamondExperiment k n,
      decodeAnchorBatch (geometricAnchorBatch p) =
        if p ∈ noUsableTrialJoint k n then Sum.inl ()
        else Sum.inr (fun i j => signedInterval (p.1 i) (p.1 j)) := by
  filter_upwards [diamondExperiment_ae_regular (k := k) (n := n)] with p hp
  let b := geometricAnchorBatch p
  have hm (i : Fin n) : i ∈ batchPassing b ↔ p ∈ trialPasses i := by
    constructor
    · intro hi
      have hflag := (Finset.mem_filter.mp hi).2.1
      have hchrono : chronologyOnly p.1 (p.2 i) := by
        by_contra h
        simp [b, geometricAnchorBatch, h] at hflag
      exact ⟨hp.2.1 i, hchrono.1, hchrono.2, hp.2.2 i⟩
    · intro hi
      have huse : p.2 i ∈ usableFrame p.1 := hi
      have hc : chronologyOnly p.1 (p.2 i) := ⟨huse.2.1, huse.2.2.1⟩
      refine Finset.mem_filter.mpr ⟨Finset.mem_univ _, by simp [b, geometricAnchorBatch, hc], ?_⟩
      change (volumeGram (geometricAnchorVolumes (p.2 i) p.1)).det ≠ 0
      rw [volumeGram_geometric p.1 (p.2 i) huse, frameGram_det_ne_zero_iff]
      exact huse.2.2.2
  change decodeAnchorBatch b = _
  unfold decodeAnchorBatch
  split_ifs with hn hnone hnone
  · let i := (batchPassing b).min' hn
    exact (hnone i ((hm i).1 (Finset.min'_mem _ hn))).elim
  · let i := (batchPassing b).min' hn
    have huse : p.2 i ∈ usableFrame p.1 := (hm i).1 (Finset.min'_mem _ hn)
    congr 1
    funext j l
    exact observedSignedMatrix_correct p.1 (p.2 i) huse hp.1 j l
  · rfl
  · exfalso
    apply hnone
    intro i hi
    exact hn ⟨i, (hm i).2 hi⟩

end Chronos.ContinuumCertificate

#print axioms Chronos.ContinuumCertificate.decodeAnchorBatch_continuousAt
#print axioms Chronos.ContinuumCertificate.diamondFrameLaw_ae_interior
#print axioms Chronos.ContinuumCertificate.diamondExperiment_ae_regular
#print axioms Chronos.ContinuumCertificate.diamondExperiment_ae_continuous_batchDecoder
#print axioms Chronos.ContinuumCertificate.diamondExperiment_ae_decode_batch
