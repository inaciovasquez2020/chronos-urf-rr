import MinkowskiAnchorSampling
import Mathlib.Data.Finset.Max

open Set MeasureTheory Filter
open scoped ENNReal Topology Classical

noncomputable section

namespace Chronos.ContinuumCertificate

abbrev TargetFrame (k : ℕ) := (Fin k → EventVector) × AnchorFrame

def jointUsableFrame (k : ℕ) : Set (TargetFrame k) := {p | p.2 ∈ usableFrame p.1}

theorem isOpen_jointUsableFrame (k : ℕ) : IsOpen (jointUsableFrame k) := by
  have hcore := (isOpen_usableFrame (Fin.elim0 : Fin 0 → EventVector)).preimage
    (continuous_snd : Continuous (Prod.snd : TargetFrame k → AnchorFrame))
  have hbefore : IsOpen (⋂ i : Fin 5, ⋂ j : Fin k,
      {p : TargetFrame k | timelikeBefore (p.2 i) (p.1 j)}) := by
    apply isOpen_iInter_of_finite
    intro i
    apply isOpen_iInter_of_finite
    intro j
    have ha : Continuous (fun p : TargetFrame k => p.2 i) :=
      (continuous_apply i).comp continuous_snd
    have ht : Continuous (fun p : TargetFrame k => p.1 j) :=
      (continuous_apply j).comp continuous_fst
    exact isOpen_timelikeBefore.preimage (ha.prodMk ht)
  convert hcore.inter hbefore using 1
  ext p
  simp [jointUsableFrame, usableFrame, and_assoc, and_comm, and_left_comm]

abbrev TrialExperiment (k n : ℕ) := (Fin k → EventVector) × (Fin n → AnchorFrame)

def trialPasses {k n : ℕ} (i : Fin n) : Set (TrialExperiment k n) :=
  {p | p.2 i ∈ usableFrame p.1}

theorem isOpen_trialPasses {k n : ℕ} (i : Fin n) : IsOpen (trialPasses (k := k) i) := by
  have ha : Continuous (fun p : TrialExperiment k n => p.2 i) :=
    (continuous_apply i).comp continuous_snd
  exact (isOpen_jointUsableFrame k).preimage (continuous_fst.prodMk ha)

def noUsableTrialJoint (k n : ℕ) : Set (TrialExperiment k n) :=
  {p | ∀ i, p ∉ trialPasses i}

theorem measurableSet_noUsableTrialJoint (k n : ℕ) :
    MeasurableSet (noUsableTrialJoint k n) := by
  have h : noUsableTrialJoint k n = ⋂ i : Fin n, (trialPasses i)ᶜ := by
    ext p
    simp [noUsableTrialJoint]
  rw [h]
  exact MeasurableSet.iInter fun i => (isOpen_trialPasses i).measurableSet.compl

def diamondTargetLaw (k : ℕ) : Measure (Fin k → EventVector) :=
  Measure.pi (fun _ : Fin k => diamondProbability)

instance diamondTargetLaw_isProbabilityMeasure (k : ℕ) :
    IsProbabilityMeasure (diamondTargetLaw k) := by
  unfold diamondTargetLaw
  infer_instance

def diamondExperiment (k n : ℕ) : Measure (TrialExperiment k n) :=
  (diamondTargetLaw k).prod (diamondTrials n)

theorem diamondTargetLaw_ae_interior (k : ℕ) :
    ∀ᵐ x ∂diamondTargetLaw k, ∀ i, x i ∈ flatDiamond := by
  let E := Set.univ.pi (fun _ : Fin k => flatDiamond)
  have hE : MeasurableSet E :=
    MeasurableSet.univ_pi fun _ => isOpen_flatDiamond.measurableSet
  have hm : E ∈ ae (diamondTargetLaw k) := by
    apply (mem_ae_iff_prob_eq_one hE).2
    rw [diamondTargetLaw, show E = univ.pi (fun _ : Fin k => flatDiamond) from rfl,
      Measure.pi_pi]
    simp only [diamondProbability_diamond, Finset.prod_const_one]
  exact Filter.Eventually.mono hm (fun x hx i => (Set.mem_pi.mp hx) i (Set.mem_univ i))

theorem noUsableTrialJoint_mass (k n : ℕ) :
    diamondExperiment k n (noUsableTrialJoint k n) =
      ∫⁻ x, diamondFrameLaw (usableFrame x)ᶜ ^ n ∂diamondTargetLaw k := by
  letI : IsProbabilityMeasure (diamondTrials n) := by
    unfold diamondTrials
    infer_instance
  rw [diamondExperiment, Measure.prod_apply (measurableSet_noUsableTrialJoint k n)]
  apply lintegral_congr
  intro x
  have hsection : Prod.mk x ⁻¹' noUsableTrialJoint k n = noUsableTrial x n := by
    ext a
    simp [noUsableTrialJoint, noUsableTrial, trialPasses, Set.mem_pi]
  rw [hsection, noUsableTrial_mass]

/-- With random IID interior targets and independent IID anchor blocks,
the probability of finding no qualifying frame tends to zero. -/
theorem noUsableTrialJoint_tendsto_zero (k : ℕ) :
    Tendsto (fun n => diamondExperiment k n (noUsableTrialJoint k n)) atTop (𝓝 0) := by
  simp only [noUsableTrialJoint_mass]
  have hmeas : Measurable (fun x : Fin k → EventVector =>
      diamondFrameLaw (usableFrame x)ᶜ) :=
    measurable_measure_prodMk_left (ν := diamondFrameLaw)
      (isOpen_jointUsableFrame k).measurableSet.compl
  have hlimit : ∀ᵐ x ∂diamondTargetLaw k,
      Tendsto (fun n => diamondFrameLaw (usableFrame x)ᶜ ^ n) atTop (𝓝 0) :=
    (diamondTargetLaw_ae_interior k).mono fun x hx => by
      simpa only [noUsableTrial_mass] using noUsableTrial_tendsto_zero x hx
  simpa only [lintegral_zero] using
    (tendsto_lintegral_of_dominated_convergence (μ := diamondTargetLaw k)
      (f := fun _ => 0) (fun _ => 1) (fun n => hmeas.pow_const n)
      (fun n => ae_of_all _ fun _ => by
        simpa only [one_pow] using
          pow_le_pow_left' (prob_le_one : diamondFrameLaw _ ≤ 1) n)
      (by simp) hlimit)

def trialFlags {k n : ℕ} (p : TrialExperiment k n) : Fin n → Bool :=
  fun i => if p ∈ trialPasses i then true else false

def passingIndices {n : ℕ} (flags : Fin n → Bool) : Finset (Fin n) :=
  Finset.univ.filter (fun i => flags i = true)

/-- The cemetery index is the last element of Fin (n+1). -/
def firstTrialOfFlags {n : ℕ} (flags : Fin n → Bool) : Fin (n+1) :=
  if h : (passingIndices flags).Nonempty
  then ((passingIndices flags).min' h).castSucc else Fin.last n

def firstPassingTrial {k n : ℕ} (p : TrialExperiment k n) : Fin (n+1) :=
  firstTrialOfFlags (trialFlags p)

theorem firstPassingTrial_measurable (k n : ℕ) :
    Measurable (firstPassingTrial : TrialExperiment k n → Fin (n+1)) := by
  have hflags : Measurable (trialFlags : TrialExperiment k n → Fin n → Bool) := by
    apply measurable_pi_lambda
    intro i
    exact Measurable.ite (isOpen_trialPasses i).measurableSet measurable_const measurable_const
  exact (measurable_of_finite firstTrialOfFlags).comp hflags

theorem firstPassingTrial_spec {k n : ℕ} (p : TrialExperiment k n) :
    (firstPassingTrial p = Fin.last n ∧ p ∈ noUsableTrialJoint k n) ∨
      ∃ i : Fin n, firstPassingTrial p = i.castSucc ∧ p ∈ trialPasses i ∧
        ∀ j : Fin n, p ∈ trialPasses j → i ≤ j := by
  have hm (i : Fin n) : i ∈ passingIndices (trialFlags p) ↔ p ∈ trialPasses i := by
    simp [passingIndices, trialFlags]
  unfold firstPassingTrial firstTrialOfFlags
  split_ifs with h
  · let i := (passingIndices (trialFlags p)).min' h
    exact Or.inr ⟨i, rfl, (hm i).1 (Finset.min'_mem _ h),
      fun j hj => Finset.min'_le _ j ((hm j).2 hj)⟩
  · refine Or.inl ⟨rfl, ?_⟩
    intro i hi
    exact h ⟨i, (hm i).2 hi⟩

end Chronos.ContinuumCertificate

#print axioms Chronos.ContinuumCertificate.isOpen_jointUsableFrame
#print axioms Chronos.ContinuumCertificate.isOpen_trialPasses
#print axioms Chronos.ContinuumCertificate.measurableSet_noUsableTrialJoint
#print axioms Chronos.ContinuumCertificate.diamondTargetLaw_isProbabilityMeasure
#print axioms Chronos.ContinuumCertificate.diamondTargetLaw_ae_interior
#print axioms Chronos.ContinuumCertificate.noUsableTrialJoint_mass
#print axioms Chronos.ContinuumCertificate.noUsableTrialJoint_tendsto_zero
#print axioms Chronos.ContinuumCertificate.firstPassingTrial_measurable
#print axioms Chronos.ContinuumCertificate.firstPassingTrial_spec
