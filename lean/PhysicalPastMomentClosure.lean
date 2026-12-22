import PhysicalVolumeClosure

open MeasureTheory Set
open scoped ENNReal

namespace ChronosFinite

open Chronos.FourEvent

noncomputable section

def physicalPastNullCone (y : Event) : Set Event :=
  {x | ‖y.2-x.2‖ = y.1-x.1}

theorem physical_past_null_measurable
    (y : Event) :
    MeasurableSet (physicalPastNullCone y) := by
  unfold physicalPastNullCone

  have hn :
      Measurable (fun x : Event => ‖y.2-x.2‖) := by
    fun_prop

  have ht :
      Measurable (fun x : Event => y.1-x.1) := by
    fun_prop

  exact measurableSet_eq_fun hn ht

theorem physical_past_null_volume_zero
    (y : Event) :
    (volume : Measure Event) (physicalPastNullCone y) = 0 := by
  change
    ((volume : Measure ℝ).prod
      (volume : Measure Space))
      (physicalPastNullCone y) = 0

  rw [Measure.prod_apply_symm
    (physical_past_null_measurable y)]

  calc
    _ = ∫⁻ s : Space, (0 : ℝ≥0∞) ∂volume := by
      apply lintegral_congr
      intro s

      have he :
          (fun t : ℝ => (t,s)) ⁻¹'
            physicalPastNullCone y =
            {y.1 - ‖y.2-s‖} := by
        ext t

        change
          (‖y.2-s‖ = y.1-t) ↔
            t = y.1-‖y.2-s‖

        constructor <;> intro h <;> linarith

      rw [he, measure_singleton]

    _ = 0 := by simp

theorem physical_past_null_uniform_zero
    (y : Event) :
    uniform (physicalPastNullCone y) = 0 := by
  unfold uniform

  rw [Measure.smul_apply, smul_eq_mul,
    Measure.restrict_apply
      (physical_past_null_measurable y)]

  have hz :
      (volume : Measure Event)
        (physicalPastNullCone y ∩ diamond) = 0 :=
    measure_mono_null
      inter_subset_left
      (physical_past_null_volume_zero y)

  rw [hz, mul_zero]

theorem physical_causal_past_eq_strict
    (y : Event) :
    physicalPastMass y =
      uniform (physicalStrictPast y) := by
  have hn :
      ∀ᵐ x : Event ∂uniform,
        x ∉ physicalPastNullCone y := by
    rw [ae_iff]
    simpa using physical_past_null_uniform_zero y

  unfold physicalPastMass

  apply measure_congr

  filter_upwards [hn] with x hx

  have he :
      ‖y.2-x.2‖ ≠ y.1-x.1 := hx

  change
    (‖y.2-x.2‖ ≤ y.1-x.1) =
      (‖y.2-x.2‖ < y.1-x.1)

  exact propext
    ⟨fun h => lt_of_le_of_ne h he,
      fun h => h.le⟩

theorem physical_causal_past_polynomial
    (y : Event)
    (hy : y ∈ diamond) :
    physicalPastMass y =
      ENNReal.ofReal ((y.1^2-‖y.2‖^2)^2) := by
  rw [physical_causal_past_eq_strict,
    physical_strict_past_polynomial y hy]

theorem physical_uniform_ae_diamond :
    ∀ᵐ x : Event ∂uniform, x ∈ diamond := by
  rw [ae_iff]

  change uniform diamondᶜ = 0

  unfold uniform

  rw [Measure.smul_apply, smul_eq_mul,
    Measure.restrict_apply
      diamond_isOpen.measurableSet.compl]

  simp

theorem physical_comparable_polynomial_moment :
    physicalComparableMoment =
      ∫⁻ y : Event,
        ENNReal.ofReal ((y.1^2-‖y.2‖^2)^2) *
          (ENNReal.ofReal
            (((1-y.1)^2-‖y.2‖^2)^2))^2
        ∂uniform := by
  rw [physical_comparable_past_future_moment]

  apply lintegral_congr_ae

  filter_upwards
    [physical_uniform_ae_diamond] with y hy

  rw [physical_causal_past_polynomial y hy,
      physical_single_future_polynomial y hy]

end

end ChronosFinite

#print axioms ChronosFinite.physical_past_null_measurable
#print axioms ChronosFinite.physical_past_null_volume_zero
#print axioms ChronosFinite.physical_past_null_uniform_zero
#print axioms ChronosFinite.physical_causal_past_eq_strict
#print axioms ChronosFinite.physical_causal_past_polynomial
#print axioms ChronosFinite.physical_uniform_ae_diamond
#print axioms ChronosFinite.physical_comparable_polynomial_moment

