import PhysicalComparableSplit

open MeasureTheory Set
open scoped ENNReal

namespace ChronosFinite

open Chronos.FourEvent

noncomputable section

#print Chronos.FourEvent.spacelikeMoment

def physicalComparableMoment : ℝ≥0∞ :=
  ∫⁻ p : Event × Event,
    physicalForwardComparableKernel p
      ∂(uniform.prod uniform)

def physicalPastMass (y : Event) : ℝ≥0∞ :=
  uniform {x | Precedes x y}

theorem physical_comparable_swap_measurable :
    Measurable
      (fun p : Event × Event =>
        physicalForwardComparableKernel p.swap) :=
  physical_forward_comparable_measurable.comp
    measurable_swap

theorem physical_comparable_exchange_integral :
    (∫⁻ p : Event × Event,
      physicalForwardComparableKernel p.swap
        ∂(uniform.prod uniform)) =
      physicalComparableMoment := by
  unfold physicalComparableMoment
  calc
    _ = ∫⁻ x, ∫⁻ y,
          physicalForwardComparableKernel (y,x)
            ∂uniform ∂uniform := by
      exact lintegral_prod _
        physical_comparable_swap_measurable.aemeasurable
    _ = _ :=
      (lintegral_prod_symm _
        physical_forward_comparable_measurable.aemeasurable).symm

theorem physical_spacelike_pair_integral :
    (∫⁻ p : Event × Event,
      physicalSpacelikePairKernel p
        ∂(uniform.prod uniform)) =
      spacelikeMoment := by
  rw [lintegral_prod _
    physical_spacelike_pair_measurable.aemeasurable]
  unfold spacelikeMoment
  first
  | rfl
  | apply lintegral_congr
    intro x
    apply lintegral_congr
    intro y
    unfold physicalSpacelikePairKernel
    rfl

theorem physical_integrated_pair_partition :
    (∫⁻ p : Event × Event,
      futureMass p.1 p.2 ^ 2
        ∂(uniform.prod uniform)) =
      spacelikeMoment +
        (physicalComparableMoment +
          physicalComparableMoment) := by
  calc
    _ =
      ∫⁻ p : Event × Event,
        (physicalSpacelikePairKernel p +
          (physicalForwardComparableKernel p +
            physicalForwardComparableKernel p.swap))
          ∂(uniform.prod uniform) := by
      exact lintegral_congr_ae
        physical_pair_kernel_partition_ae
    _ =
      (∫⁻ p : Event × Event,
        physicalSpacelikePairKernel p
          ∂(uniform.prod uniform)) +
      ((∫⁻ p : Event × Event,
          physicalForwardComparableKernel p
            ∂(uniform.prod uniform)) +
       (∫⁻ p : Event × Event,
          physicalForwardComparableKernel p.swap
            ∂(uniform.prod uniform))) := by
      rw [lintegral_add_left
        physical_spacelike_pair_measurable,
        lintegral_add_left
          physical_forward_comparable_measurable]
    _ = _ := by
      rw [physical_spacelike_pair_integral,
        physical_comparable_exchange_integral]
      rfl

theorem physical_bipartite_spacelike_comparable :
    ENNReal.ofReal
      (physicalLabeledExpectation physicalBipartiteEdges) =
      spacelikeMoment +
        2 * physicalComparableMoment := by
  rw [physical_bipartite_lintegral]
  rw [← lintegral_prod
    (fun p : Event × Event =>
      futureMass p.1 p.2 ^ 2)
    physical_future_square_measurable.aemeasurable]
  rw [physical_integrated_pair_partition, two_mul]

theorem physical_past_set_measurable
    (y : Event) :
    MeasurableSet {x : Event | Precedes x y} := by
  change MeasurableSet
    {x : Event | ‖y.2-x.2‖ ≤ y.1-x.1}
  have hnorm :
      Measurable (fun x : Event => ‖y.2-x.2‖) := by
    fun_prop
  have htime :
      Measurable (fun x : Event => y.1-x.1) := by
    fun_prop
  exact measurableSet_le hnorm htime

theorem physical_comparable_future_diagonal
    (x y : Event)
    (h : Precedes x y) :
    futureMass x y = futureMass y y := by
  have hy : Precedes y y := by
    simp [Precedes]
  unfold futureMass
  rw [physical_common_future_of_precedes x y h,
      physical_common_future_of_precedes y y hy]

theorem physical_comparable_inner_integral
    (y : Event) :
    (∫⁻ x, physicalForwardComparableKernel (x,y)
      ∂uniform) =
      physicalPastMass y * futureMass y y ^ 2 := by
  classical
  have he :
      (fun x : Event =>
        physicalForwardComparableKernel (x,y)) =
      ({x : Event | Precedes x y} : Set Event).indicator
        (fun _ : Event => futureMass y y ^ 2) := by
    funext x
    by_cases hx : Precedes x y
    · have hm :=
        physical_comparable_future_diagonal x y hx
      simp [physicalForwardComparableKernel, hx, hm]
    · simp [physicalForwardComparableKernel, hx]
  rw [he, lintegral_indicator
    (physical_past_set_measurable y)]
  simp only [lintegral_const,
    Measure.restrict_apply_univ]
  unfold physicalPastMass
  exact mul_comm _ _

theorem physical_comparable_past_future_moment :
    physicalComparableMoment =
      ∫⁻ y,
        physicalPastMass y * futureMass y y ^ 2
          ∂uniform := by
  unfold physicalComparableMoment
  rw [lintegral_prod_symm _
    physical_forward_comparable_measurable.aemeasurable]
  apply lintegral_congr
  intro y
  exact physical_comparable_inner_integral y

end

end ChronosFinite

#print axioms ChronosFinite.physical_comparable_swap_measurable
#print axioms ChronosFinite.physical_comparable_exchange_integral
#print axioms ChronosFinite.physical_spacelike_pair_integral
#print axioms ChronosFinite.physical_integrated_pair_partition
#print axioms ChronosFinite.physical_bipartite_spacelike_comparable
#print axioms ChronosFinite.physical_past_set_measurable
#print axioms ChronosFinite.physical_comparable_future_diagonal
#print axioms ChronosFinite.physical_comparable_inner_integral
#print axioms ChronosFinite.physical_comparable_past_future_moment

