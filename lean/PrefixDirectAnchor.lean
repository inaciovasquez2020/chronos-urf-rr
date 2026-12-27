import PrefixMeasureExhaustion

namespace ChronosFinite.Perturbation

noncomputable section

theorem averaged_past_anchor_one
    (x y z w : PrefixEvent)
    (hy : physicalChronologicalBefore x y)
    (hz : physicalChronologicalBefore x z)
    (hw : physicalChronologicalBefore x w) :
    averagedPrefixObservable (x, y, z, w) = 1 := by
  have h0 :
      physicalPrefixObservable (x, y, z, w) = 1 := by
    apply physical_anchor_minimum_observable _ (0 : Fin 4)
    intro j hj
    fin_cases j <;>
      simp_all [physicalSampleLabel]

  have h1 :
      physicalPrefixObservable
        (prefixMoveTwo (x, y, z, w)) = 1 := by
    apply physical_anchor_minimum_observable _ (1 : Fin 4)
    intro j hj
    fin_cases j <;>
      simp_all [physicalSampleLabel, prefixMoveTwo,
        physicalSwap01]

  have h2 :
      physicalPrefixObservable
        (prefixMoveThree (x, y, z, w)) = 1 := by
    apply physical_anchor_minimum_observable _ (2 : Fin 4)
    intro j hj
    fin_cases j <;>
      simp_all [physicalSampleLabel, prefixMoveThree,
        physicalSwap01, physicalSwap12]

  have h3 :
      physicalPrefixObservable
        (prefixMoveFour (x, y, z, w)) = 1 := by
    apply physical_anchor_minimum_observable _ (3 : Fin 4)
    intro j hj
    fin_cases j <;>
      simp_all [physicalSampleLabel, prefixMoveFour,
        physicalSwap01, physicalSwap12, physicalSwap23]

  unfold averagedPrefixObservable
  rw [h0, h1, h2, h3]
  norm_num

theorem averaged_future_anchor_deficit
    (s : PhysicalSample)
    (h : physicalPrefixObservable s = 0) :
    averagedPrefixObservable s ≤ 3 / 4 := by
  have h1 :=
    (physical_prefix_bounds (prefixMoveTwo s)).2
  have h2 :=
    (physical_prefix_bounds (prefixMoveThree s)).2
  have h3 :=
    (physical_prefix_bounds (prefixMoveFour s)).2
  unfold averagedPrefixObservable
  rw [h]
  linarith

end

end ChronosFinite.Perturbation
