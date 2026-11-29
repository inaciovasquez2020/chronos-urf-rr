import MinkowskiObservationBridge
import Mathlib.Data.Fintype.BigOperators

open MeasureTheory Set Filter
open scoped Topology Classical ENNReal BigOperators

noncomputable section

namespace Chronos.ContinuumCertificate

def joinAnchorEndpoints {k L m : ℕ}
    (e : Fin k ⊕ (Fin L × Fin 5) ≃ Fin m)
    (p : TrialExperiment k L) : Fin m → EventVector :=
  fun i =>
    Sum.elim p.1 (fun q => p.2 q.1 q.2) (e.symm i)

theorem split_join_anchor_endpoints {k L m : ℕ}
    (e : Fin k ⊕ (Fin L × Fin 5) ≃ Fin m)
    (p : TrialExperiment k L) :
    splitAnchorEndpoints e (joinAnchorEndpoints e p) = p := by
  apply Prod.ext
  · funext j
    simp [splitAnchorEndpoints, joinAnchorEndpoints]
  · funext i a
    simp [splitAnchorEndpoints, joinAnchorEndpoints]

theorem joinAnchorEndpoints_measurable {k L m : ℕ}
    (e : Fin k ⊕ (Fin L × Fin 5) ≃ Fin m) :
    Measurable (joinAnchorEndpoints e) := by
  apply measurable_pi_lambda
  intro j
  unfold joinAnchorEndpoints
  cases h : e.symm j with
  | inl i =>
      simpa only [h, Sum.elim_inl] using
        (measurable_pi_apply i).comp
          (measurable_fst :
            Measurable
              (Prod.fst :
                TrialExperiment k L → (Fin k → EventVector)))
  | inr q =>
      simpa only [h, Sum.elim_inr] using
        (measurable_pi_apply q.2).comp
          ((measurable_pi_apply q.1).comp
            (measurable_snd :
              Measurable
                (Prod.snd :
                  TrialExperiment k L → (Fin L → AnchorFrame))))

theorem splitAnchorEndpoints_measurable {k L m : ℕ}
    (e : Fin k ⊕ (Fin L × Fin 5) ≃ Fin m) :
    Measurable (splitAnchorEndpoints e) := by
  unfold splitAnchorEndpoints
  fun_prop

theorem joinAnchorEndpoints_measurePreserving {k L m : ℕ}
    (e : Fin k ⊕ (Fin L × Fin 5) ≃ Fin m) :
    MeasurePreserving (joinAnchorEndpoints e)
      (diamondExperiment k L)
      (Measure.pi (fun _ : Fin m => diamondProbability)) := by
  refine ⟨joinAnchorEndpoints_measurable e, ?_⟩
  symm
  apply Measure.pi_eq
  intro s hs

  let A : Set (Fin k → EventVector) :=
    Set.univ.pi (fun j => s (e (Sum.inl j)))

  let B : Set (Fin L → AnchorFrame) :=
    Set.univ.pi (fun i =>
      Set.univ.pi (fun a => s (e (Sum.inr (i,a)))))

  have hpre :
      joinAnchorEndpoints e ⁻¹' (Set.univ.pi s) =
        A ×ˢ B := by
    ext p
    constructor
    · intro hp
      change joinAnchorEndpoints e p ∈ Set.univ.pi s at hp
      change p.1 ∈ A ∧ p.2 ∈ B
      constructor
      · apply Set.mem_pi.mpr
        intro j _
        have h := Set.mem_pi.mp hp
          (e (Sum.inl j)) (Set.mem_univ _)
        simpa [joinAnchorEndpoints] using h
      · apply Set.mem_pi.mpr
        intro i _
        apply Set.mem_pi.mpr
        intro a _
        have h := Set.mem_pi.mp hp
          (e (Sum.inr (i,a))) (Set.mem_univ _)
        simpa [joinAnchorEndpoints] using h
    · intro hp
      change p.1 ∈ A ∧ p.2 ∈ B at hp
      change joinAnchorEndpoints e p ∈ Set.univ.pi s
      apply Set.mem_pi.mpr
      intro j _
      obtain ⟨q, rfl⟩ := e.surjective j
      cases q with
      | inl i =>
          have h := Set.mem_pi.mp hp.1 i (Set.mem_univ i)
          simpa [joinAnchorEndpoints] using h
      | inr q =>
          have h := Set.mem_pi.mp hp.2 q.1
            (Set.mem_univ q.1)
          have h' := Set.mem_pi.mp h q.2
            (Set.mem_univ q.2)
          simpa [joinAnchorEndpoints] using h'

  rw [Measure.map_apply
    (joinAnchorEndpoints_measurable e)
    (MeasurableSet.univ_pi hs), hpre]

  calc
    diamondExperiment k L (A ×ˢ B) =
        (diamondTargetLaw k) A * (diamondTrials L) B := by
          letI : IsProbabilityMeasure (diamondTrials L) := by
            unfold diamondTrials
            infer_instance
          unfold diamondExperiment
          rw [Measure.prod_prod]
    _ = (∏ j : Fin k, diamondProbability
            (s (e (Sum.inl j)))) *
        (∏ i : Fin L, ∏ a : Fin 5,
          diamondProbability (s (e (Sum.inr (i,a))))) := by
          simp only [A, B, diamondTargetLaw, diamondTrials,
            diamondFrameLaw, Measure.pi_pi]
    _ = ∏ j : Fin m, diamondProbability (s j) := by
          rw [← Fintype.prod_prod_type']
          exact
            (Fintype.prod_sum_type
              (fun q : Fin k ⊕ (Fin L × Fin 5) =>
                diamondProbability (s (e q)))).symm.trans
              (e.bijective.prod_comp
                (fun j => diamondProbability (s j)))

theorem splitAnchorEndpoints_measurePreserving {k L m : ℕ}
    (e : Fin k ⊕ (Fin L × Fin 5) ≃ Fin m) :
    MeasurePreserving (splitAnchorEndpoints e)
      (Measure.pi (fun _ : Fin m => diamondProbability))
      (diamondExperiment k L) := by
  refine ⟨splitAnchorEndpoints_measurable e, ?_⟩
  rw [← (joinAnchorEndpoints_measurePreserving e).map_eq,
    Measure.map_map
      (splitAnchorEndpoints_measurable e)
      (joinAnchorEndpoints_measurable e)]
  have h :
      splitAnchorEndpoints e ∘ joinAnchorEndpoints e =
        id := by
    funext p
    exact split_join_anchor_endpoints e p
  rw [h, Measure.map_id]

end Chronos.ContinuumCertificate

#print axioms Chronos.ContinuumCertificate.split_join_anchor_endpoints
#print axioms Chronos.ContinuumCertificate.joinAnchorEndpoints_measurable
#print axioms Chronos.ContinuumCertificate.splitAnchorEndpoints_measurable
#print axioms Chronos.ContinuumCertificate.joinAnchorEndpoints_measurePreserving
#print axioms Chronos.ContinuumCertificate.splitAnchorEndpoints_measurePreserving
