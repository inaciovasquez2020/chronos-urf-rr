import PhysicalExchangeability

open MeasureTheory Set Filter
open scoped ENNReal
open Chronos.FourEvent

namespace ChronosFinite

noncomputable section

local instance :
    IsProbabilityMeasure uniform :=
  ⟨physical_uniform_mass_one⟩

def physicalNullCone (x : Event) : Set Event :=
  {y | ‖y.2 - x.2‖ = y.1 - x.1}

theorem physical_null_cone_measurable
    (x : Event) :
    MeasurableSet (physicalNullCone x) := by

  have h1 :
      Continuous
        (fun y : Event => ‖y.2 - x.2‖) := by
    fun_prop

  have h2 :
      Continuous
        (fun y : Event => y.1 - x.1) := by
    fun_prop

  exact (isClosed_eq h1 h2).measurableSet

theorem physical_null_cone_volume_zero
    (x : Event) :
    (volume : Measure Event) (physicalNullCone x) = 0 := by

  have hsection :
      ∀ v : Space,
        (volume : Measure ℝ)
          ((fun t : ℝ => (t,v)) ⁻¹' physicalNullCone x)
            = 0 := by

    intro v

    have he :
        (fun t : ℝ => (t,v)) ⁻¹' physicalNullCone x =
          {x.1 + ‖v - x.2‖} := by

      ext t

      change
        ‖v - x.2‖ = t - x.1 ↔
          t = x.1 + ‖v - x.2‖

      constructor <;> intro h <;> linarith

    rw [he, measure_singleton]

  rw [Measure.volume_eq_prod,
    Measure.prod_apply_symm
      (physical_null_cone_measurable x)]

  simp_rw [hsection]
  simp

theorem physical_null_cone_uniform_zero
    (x : Event) :
    uniform (physicalNullCone x) = 0 := by

  unfold uniform

  rw [Measure.smul_apply,
    Measure.restrict_apply
      (physical_null_cone_measurable x)]

  have hz :
      (volume : Measure Event)
        (physicalNullCone x ∩ diamond) = 0 :=
    measure_mono_null inter_subset_left
      (physical_null_cone_volume_zero x)

  rw [hz, smul_eq_mul, mul_zero]

theorem strict_chronology_precedes_ae_fixed
    (x : Event) :
    ∀ᵐ y ∂uniform,
      physicalChronologicalBefore x y ↔ Precedes x y := by

  have h :=
    measure_eq_zero_iff_ae_notMem.mp
      (physical_null_cone_uniform_zero x)

  filter_upwards [h] with y hy

  change ‖y.2 - x.2‖ ≠ y.1 - x.1 at hy

  change
    ‖y.2 - x.2‖ < y.1 - x.1 ↔
      ‖y.2 - x.2‖ ≤ y.1 - x.1

  exact
    ⟨le_of_lt,
      fun hle => lt_of_le_of_ne hle hy⟩

def physicalPairNullBoundary : Set (Event × Event) :=
  {z | ‖z.2.2 - z.1.2‖ = z.2.1 - z.1.1}

theorem physical_pair_null_measurable :
    MeasurableSet physicalPairNullBoundary := by

  have h1 :
      Continuous
        (fun z : Event × Event =>
          ‖z.2.2 - z.1.2‖) := by
    fun_prop

  have h2 :
      Continuous
        (fun z : Event × Event =>
          z.2.1 - z.1.1) := by
    fun_prop

  exact (isClosed_eq h1 h2).measurableSet

theorem physical_pair_null_zero :
    (uniform.prod uniform) physicalPairNullBoundary = 0 := by

  rw [Measure.prod_apply physical_pair_null_measurable]

  have hz :
      ∀ x : Event,
        uniform
          (Prod.mk x ⁻¹' physicalPairNullBoundary) = 0 :=
    physical_null_cone_uniform_zero

  simp_rw [hz]
  simp

theorem strict_chronology_precedes_ae_pair :
    ∀ᵐ z ∂(uniform.prod uniform),
      physicalChronologicalBefore z.1 z.2 ↔
        Precedes z.1 z.2 := by

  have h :=
    measure_eq_zero_iff_ae_notMem.mp
      physical_pair_null_zero

  filter_upwards [h] with z hz

  change
    ‖z.2.2 - z.1.2‖ ≠ z.2.1 - z.1.1 at hz

  change
    ‖z.2.2 - z.1.2‖ < z.2.1 - z.1.1 ↔
      ‖z.2.2 - z.1.2‖ ≤ z.2.1 - z.1.1

  exact
    ⟨le_of_lt,
      fun hle => lt_of_le_of_ne hle hz⟩

def physicalStrictCommonFuture
    (x y : Event) : Set Event :=
  {z | physicalChronologicalBefore x z ∧
    physicalChronologicalBefore y z}

theorem physical_strict_common_future_measurable
    (x y : Event) :
    MeasurableSet (physicalStrictCommonFuture x y) := by

  change MeasurableSet
    {z : Event |
      ‖z.2 - x.2‖ < z.1 - x.1 ∧
      ‖z.2 - y.2‖ < z.1 - y.1}

  exact
    (isOpen_lt
      (f := fun z : Event => ‖z.2 - x.2‖)
      (g := fun z : Event => z.1 - x.1)
      (by fun_prop)
      (by fun_prop)).measurableSet.inter
    (isOpen_lt
      (f := fun z : Event => ‖z.2 - y.2‖)
      (g := fun z : Event => z.1 - y.1)
      (by fun_prop)
      (by fun_prop)).measurableSet

theorem physical_strict_common_future_mass
    (x y : Event) :
    uniform (physicalStrictCommonFuture x y) =
      futureMass x y := by

  unfold futureMass

  apply measure_congr

  filter_upwards
    [strict_chronology_precedes_ae_fixed x,
     strict_chronology_precedes_ae_fixed y]
    with z hx hy

  change
    (physicalChronologicalBefore x z ∧
      physicalChronologicalBefore y z) =
      (Precedes x z ∧ Precedes y z)

  exact propext (and_congr hx hy)

theorem physical_causal_transitivity
    (x y z : Event)
    (hxy : Precedes x y)
    (hyz : Precedes y z) :
    Precedes x z := by

  unfold Precedes at *

  have he :
      z.2 - x.2 =
        (z.2 - y.2) + (y.2 - x.2) := by
    abel

  calc
    ‖z.2 - x.2‖ =
        ‖(z.2 - y.2) + (y.2 - x.2)‖ := by
      rw [he]
    _ ≤ ‖z.2 - y.2‖ + ‖y.2 - x.2‖ :=
      norm_add_le _ _
    _ ≤ (z.1 - y.1) + (y.1 - x.1) :=
      add_le_add hyz hxy
    _ = z.1 - x.1 := by ring

theorem physical_common_future_of_precedes
    (x y : Event)
    (h : Precedes x y) :
    commonFuture x y = {z | Precedes y z} := by

  ext z

  change
    (Precedes x z ∧ Precedes y z) ↔
      Precedes y z

  exact
    ⟨fun hz => hz.2,
      fun hz =>
        ⟨physical_causal_transitivity x y z h hz, hz⟩⟩

theorem physical_future_mass_of_precedes
    (x y : Event)
    (h : Precedes x y) :
    futureMass x y =
      uniform {z | Precedes y z} := by

  unfold futureMass

  rw [physical_common_future_of_precedes x y h]

theorem physical_future_mass_swap
    (x y : Event) :
    futureMass x y = futureMass y x := by

  unfold futureMass

  congr 1

  ext z

  change
    (Precedes x z ∧ Precedes y z) ↔
      (Precedes y z ∧ Precedes x z)

  exact and_comm

end

end ChronosFinite

#print axioms ChronosFinite.physical_null_cone_measurable
#print axioms ChronosFinite.physical_null_cone_volume_zero
#print axioms ChronosFinite.physical_null_cone_uniform_zero
#print axioms ChronosFinite.strict_chronology_precedes_ae_fixed
#print axioms ChronosFinite.physical_pair_null_measurable
#print axioms ChronosFinite.physical_pair_null_zero
#print axioms ChronosFinite.strict_chronology_precedes_ae_pair
#print axioms ChronosFinite.physical_strict_common_future_measurable
#print axioms ChronosFinite.physical_strict_common_future_mass
#print axioms ChronosFinite.physical_causal_transitivity
#print axioms ChronosFinite.physical_common_future_of_precedes
#print axioms ChronosFinite.physical_future_mass_of_precedes
#print axioms ChronosFinite.physical_future_mass_swap

