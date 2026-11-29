import JointIntervalLimit
import MinkowskiBatchDecoder

open Set MeasureTheory Filter
open scoped Topology Classical

noncomputable section
namespace Chronos.ContinuumCertificate

/-- Targets and disjoint five-anchor blocks are labeled by a single endpoint tuple. -/
def splitAnchorEndpoints {k L m : ℕ} (e : Fin k ⊕ (Fin L × Fin 5) ≃ Fin m)
    (x : Fin m → EventVector) : TrialExperiment k L :=
  (fun j => x (e (Sum.inl j)), fun i a => x (e (Sum.inr (i, a))))

/-- The Priority A observable omits diagonal directed volumes. Restore them as zero. -/
def readEndpointVolume {m : ℕ} (o : EndpointObservation m) (i j : Fin m) : ℝ :=
  if h : i ≠ j then o.2 ⟨(i,j), h⟩ else 0

def readEndpointOrder {m : ℕ} (o : EndpointObservation m) (i j : Fin m) : Bool :=
  o.1 (Sum.inl i, Sum.inl j)

/-- This projection uses only the observable data certified in Priority A. -/
def extractAnchorBatch {k L m : ℕ} (e : Fin k ⊕ (Fin L × Fin 5) ≃ Fin m)
    (o : EndpointObservation m) : AnchorBatch k L :=
  (fun b => if (∀ i j : Fin 5, i < j →
      readEndpointOrder o (e (Sum.inr (b,i))) (e (Sum.inr (b,j))) = true) ∧
      (∀ (i : Fin 5) (j : Fin k),
      readEndpointOrder o (e (Sum.inr (b,i))) (e (Sum.inl j)) = true)
    then true else false,
    fun b => (fun i j => readEndpointVolume o (e (Sum.inr (b,i))) (e (Sum.inr (b,j))),
      fun i j => readEndpointVolume o (e (Sum.inr (b,i))) (e (Sum.inl j))))

theorem readEndpointVolume_continuous {m : ℕ} (i j : Fin m) :
    Continuous (fun o : EndpointObservation m => readEndpointVolume o i j) := by
  classical
  by_cases h : i ≠ j
  · simpa only [readEndpointVolume, dif_pos h] using
      (continuous_apply (⟨(i,j), h⟩ : EndpointPair m)).comp
        (continuous_snd : Continuous (Prod.snd : EndpointObservation m → (EndpointPair m → ℝ)))
  · simp only [readEndpointVolume, dif_neg h]
    exact continuous_const

theorem extractAnchorBatch_continuous {k L m : ℕ}
    (e : Fin k ⊕ (Fin L × Fin 5) ≃ Fin m) :
    Continuous (extractAnchorBatch e) := by
  classical
  apply Continuous.prodMk
  · apply continuous_pi
    intro b
    let f : OrderPattern m 0 → Bool := fun p => (extractAnchorBatch e (p, fun _ => 0)).1 b
    have hf : Continuous f := continuous_of_discreteTopology
    exact hf.comp continuous_fst
  · apply continuous_pi
    intro b
    apply Continuous.prodMk
    · apply continuous_pi
      intro i
      apply continuous_pi
      intro j
      exact readEndpointVolume_continuous _ _
    · apply continuous_pi
      intro i
      apply continuous_pi
      intro j
      exact readEndpointVolume_continuous _ _

theorem readEndpointVolume_diamond {m : ℕ} (x : Fin m → EventVector) (i j : Fin m) :
    readEndpointVolume
      (continuumEndpointObservation diamondProbability (fun z => timelikeBefore z.1 z.2) x) i j =
      directedIntervalReading (x i) (x j) := by
  classical
  by_cases h : i = j
  · subst j
    have he : flatInterval (x i) (x i) = ∅ := by
      apply Set.eq_empty_iff_forall_notMem.2
      intro z hz
      have ht := timelikeBefore_trans hz.1 hz.2
      have ht0 := ht.1
      linarith
    simp [readEndpointVolume, directedIntervalReading, he]
  · simp only [readEndpointVolume, dif_pos h, continuumEndpointObservation]
    rw [intervalMass_eq_measure _ _ isOpen_timelikeBefore.measurableSet]
    rfl

theorem extractAnchorBatch_diamond {k L m : ℕ}
    (e : Fin k ⊕ (Fin L × Fin 5) ≃ Fin m) (x : Fin m → EventVector) :
    extractAnchorBatch e
      (continuumEndpointObservation diamondProbability (fun z => timelikeBefore z.1 z.2) x) =
      geometricAnchorBatch (splitAnchorEndpoints e x) := by
  classical
  apply Prod.ext
  · funext b
    simp [extractAnchorBatch, geometricAnchorBatch, chronologyOnly, splitAnchorEndpoints,
      readEndpointOrder, continuumEndpointObservation, endpointPattern, orderPattern, samplePoint]
  · funext b
    apply Prod.ext
    · funext i j
      exact readEndpointVolume_diamond x _ _
    · funext i j
      exact readEndpointVolume_diamond x _ _

end Chronos.ContinuumCertificate

#print axioms Chronos.ContinuumCertificate.readEndpointVolume_continuous
#print axioms Chronos.ContinuumCertificate.extractAnchorBatch_continuous
#print axioms Chronos.ContinuumCertificate.readEndpointVolume_diamond
#print axioms Chronos.ContinuumCertificate.extractAnchorBatch_diamond
