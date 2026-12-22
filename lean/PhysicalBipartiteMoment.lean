import PhysicalNullBoundary

open MeasureTheory Set Filter
open scoped ENNReal
open Chronos.FourEvent

namespace ChronosFinite

noncomputable section

local instance :
    IsProbabilityMeasure uniform :=
  ⟨physical_uniform_mass_one⟩

local instance :
    IsProbabilityMeasure physicalFourEventMeasure :=
  physical_sample_probability_measure

def physicalBipartiteEdges : List (Nat × Nat) :=
  [(0,2),(0,3),(1,2),(1,3)]

def physicalCommonFutureIndicator
    (x y z : Event) : ℝ≥0∞ := by
  classical
  exact if z ∈ physicalStrictCommonFuture x y then 1 else 0

theorem physical_common_future_indicator_measurable
    (x y : Event) :
    Measurable (physicalCommonFutureIndicator x y) := by

  unfold physicalCommonFutureIndicator

  exact Measurable.ite
    (physical_strict_common_future_measurable x y)
    measurable_const measurable_const

theorem physical_common_future_indicator_integral
    (x y : Event) :
    (∫⁻ z,
      physicalCommonFutureIndicator x y z
      ∂uniform) =
      futureMass x y := by

  have he :
      physicalCommonFutureIndicator x y =
        (physicalStrictCommonFuture x y).indicator
          (fun _ => (1 : ℝ≥0∞)) := by

    funext z

    by_cases hz : z ∈ physicalStrictCommonFuture x y
    · simp [physicalCommonFutureIndicator, hz]
    · simp [physicalCommonFutureIndicator, hz]

  rw [he,
    lintegral_indicator
      (physical_strict_common_future_measurable x y)]

  simp only [lintegral_const, one_mul,
    Measure.restrict_apply_univ]

  rw [physical_strict_common_future_mass]

theorem physical_bipartite_indicator_factor
    (x y z w : Event) :
    ENNReal.ofReal
      (physicalLabeledMotif physicalBipartiteEdges
        (x,y,z,w)) =
      physicalCommonFutureIndicator x y z *
        physicalCommonFutureIndicator x y w := by

  classical

  by_cases hxz : physicalChronologicalBefore x z <;>
    by_cases hxw : physicalChronologicalBefore x w <;>
    by_cases hyz : physicalChronologicalBefore y z <;>
    by_cases hyw : physicalChronologicalBefore y w <;>

    simp [physicalLabeledMotif,
      physicalBipartiteEdges,
      physicalBoolRelation,
      physicalSampleLabel,
      physicalCommonFutureIndicator,
      physicalStrictCommonFuture,
      hxz, hxw, hyz, hyw]

theorem physical_labeled_motif_nonnegative
    (edges : List (Nat × Nat))
    (x : PhysicalSample) :
    0 ≤ physicalLabeledMotif edges x := by

  unfold physicalLabeledMotif
  split <;> norm_num

theorem physical_labeled_motif_integrable
    (edges : List (Nat × Nat)) :
    Integrable (physicalLabeledMotif edges)
      physicalFourEventMeasure := by

  apply Integrable.of_bound
    (physical_labeled_motif_measurable edges).aestronglyMeasurable
    1

  filter_upwards [] with x

  unfold physicalLabeledMotif

  split <;> simp

theorem physical_bipartite_lintegral :
    ENNReal.ofReal
      (physicalLabeledExpectation physicalBipartiteEdges) =
      ∫⁻ x, ∫⁻ y, (futureMass x y)^2
        ∂uniform ∂uniform := by

  let G : PhysicalSample → ℝ≥0∞ :=
    fun t =>
      ENNReal.ofReal
        (physicalLabeledMotif physicalBipartiteEdges t)

  have hG : Measurable G :=
    Measurable.ennreal_ofReal
      (physical_labeled_motif_measurable
        physicalBipartiteEdges)

  have hi :=
    physical_labeled_motif_integrable
      physicalBipartiteEdges

  have hn :
      0 ≤ᵐ[physicalFourEventMeasure]
        physicalLabeledMotif physicalBipartiteEdges :=
    Filter.Eventually.of_forall
      (physical_labeled_motif_nonnegative
        physicalBipartiteEdges)

  unfold physicalLabeledExpectation

  rw [ofReal_integral_eq_lintegral_ofReal hi hn]

  change
    (∫⁻ t, G t ∂physicalFourEventMeasure) =
      ∫⁻ x, ∫⁻ y, (futureMass x y)^2
        ∂uniform ∂uniform

  unfold physicalFourEventMeasure

  rw [lintegral_prod _ hG.aemeasurable]

  apply lintegral_congr
  intro x

  have hx :
      Measurable
        (fun u : Event × Event × Event => G (x,u)) := by

    have hp :
        Measurable
          (fun u : Event × Event × Event => (x,u)) := by
      fun_prop

    exact hG.comp hp


  rw [lintegral_prod _ hx.aemeasurable]

  apply lintegral_congr
  intro y

  have hy :
      Measurable
        (fun u : Event × Event => G (x,y,u)) := by

    have hp :
        Measurable
          (fun u : Event × Event => (x,y,u)) := by
      fun_prop

    exact hG.comp hp


  rw [lintegral_prod _ hy.aemeasurable]

  calc
    _ =
        ∫⁻ z, ∫⁻ w,
          physicalCommonFutureIndicator x y z *
            physicalCommonFutureIndicator x y w
          ∂uniform ∂uniform := by

      apply lintegral_congr
      intro z

      apply lintegral_congr
      intro w

      exact physical_bipartite_indicator_factor
        x y z w

    _ =
        ∫⁻ z,
          physicalCommonFutureIndicator x y z *
            futureMass x y
          ∂uniform := by

      apply lintegral_congr
      intro z

      rw [lintegral_const_mul _
        (physical_common_future_indicator_measurable x y)]

      rw [physical_common_future_indicator_integral]

    _ =
        ∫⁻ z,
          futureMass x y *
            physicalCommonFutureIndicator x y z
          ∂uniform := by

      apply lintegral_congr
      intro z
      rw [mul_comm]

    _ = _ := by

      rw [lintegral_const_mul _
        (physical_common_future_indicator_measurable x y),
        physical_common_future_indicator_integral,
        pow_two]

theorem physical_bipartite_expectation :
    physicalLabeledExpectation physicalBipartiteEdges =
      (∫⁻ x, ∫⁻ y, (futureMass x y)^2
        ∂uniform ∂uniform).toReal := by

  rw [← physical_bipartite_lintegral]

  have hn :
      0 ≤ physicalLabeledExpectation
        physicalBipartiteEdges := by

    unfold physicalLabeledExpectation

    exact integral_nonneg
      (physical_labeled_motif_nonnegative
        physicalBipartiteEdges)

  rw [ENNReal.toReal_ofReal hn]

theorem physical_futureMass_joint_measurable :
    Measurable
      (fun p : Event × Event =>
        futureMass p.1 p.2) := by

  let H : (Event × Event) × Event → ℝ≥0∞ :=
    fun p =>
      physicalCommonFutureIndicator
        p.1.1 p.1.2 p.2

  have h1 :
      MeasurableSet
        {p : (Event × Event) × Event |
          ‖p.2.2 - p.1.1.2‖ <
            p.2.1 - p.1.1.1} := by

    have hn :
        Measurable
          (fun p : (Event × Event) × Event =>
            ‖p.2.2 - p.1.1.2‖) := by
      fun_prop

    have ht :
        Measurable
          (fun p : (Event × Event) × Event =>
            p.2.1 - p.1.1.1) := by
      fun_prop

    exact measurableSet_lt hn ht

  have h2 :
      MeasurableSet
        {p : (Event × Event) × Event |
          ‖p.2.2 - p.1.2.2‖ <
            p.2.1 - p.1.2.1} := by

    have hn :
        Measurable
          (fun p : (Event × Event) × Event =>
            ‖p.2.2 - p.1.2.2‖) := by
      fun_prop

    have ht :
        Measurable
          (fun p : (Event × Event) × Event =>
            p.2.1 - p.1.2.1) := by
      fun_prop

    exact measurableSet_lt hn ht

  have hH : Measurable H := by

    unfold H
    unfold physicalCommonFutureIndicator
      physicalStrictCommonFuture
      physicalChronologicalBefore

    exact Measurable.ite
      (h1.inter h2)
      measurable_const measurable_const

  have hm :
      Measurable
        (fun p : Event × Event =>
          ∫⁻ z, H (p,z) ∂uniform) :=
    hH.lintegral_prod_right'

  have he :
      (fun p : Event × Event =>
        ∫⁻ z, H (p,z) ∂uniform) =
      (fun p : Event × Event =>
        futureMass p.1 p.2) := by

    funext p

    exact physical_common_future_indicator_integral
      p.1 p.2

  rw [← he]
  exact hm

end

end ChronosFinite

#print axioms ChronosFinite.physical_common_future_indicator_measurable
#print axioms ChronosFinite.physical_common_future_indicator_integral
#print axioms ChronosFinite.physical_bipartite_indicator_factor
#print axioms ChronosFinite.physical_labeled_motif_nonnegative
#print axioms ChronosFinite.physical_labeled_motif_integrable
#print axioms ChronosFinite.physical_bipartite_lintegral
#print axioms ChronosFinite.physical_bipartite_expectation
#print axioms ChronosFinite.physical_futureMass_joint_measurable

