import PhysicalMixedMoments
import Mathlib.Tactic

open MeasureTheory Set
open scoped ENNReal

namespace ChronosFinite

open Chronos.FourEvent

noncomputable section

set_option maxHeartbeats 8000000

inductive StarDirection
  | idle
  | outgoing
  | incoming

def starLeafEdges
    (m : StarDirection) (j : Nat) :
    List (Nat × Nat) :=
  match m with
  | .idle => []
  | .outgoing => [(0,j)]
  | .incoming => [(j,0)]

def centeredStarEdges
    (a b c : StarDirection) :
    List (Nat × Nat) :=
  starLeafEdges a 1 ++
  starLeafEdges b 2 ++
  starLeafEdges c 3

def starIndicator
    (m : StarDirection)
    (p : Event × Event) : ℝ≥0∞ := by
  classical
  exact match m with
  | .idle => 1
  | .outgoing =>
      if physicalChronologicalBefore p.1 p.2
      then 1 else 0
  | .incoming =>
      if physicalChronologicalBefore p.2 p.1
      then 1 else 0

def starMass
    (m : StarDirection)
    (x : Event) : ℝ≥0∞ :=
  match m with
  | .idle => 1
  | .outgoing => futureMass x x
  | .incoming => physicalPastMass x

theorem physical_star_indicator_measurable
    (m : StarDirection) :
    Measurable (starIndicator m) := by
  classical
  cases m with
  | idle =>
      exact measurable_const
  | outgoing =>
      unfold starIndicator
      apply Measurable.ite
      · unfold physicalChronologicalBefore
        exact measurableSet_lt
          (by fun_prop) (by fun_prop)
      · exact measurable_const
      · exact measurable_const
  | incoming =>
      unfold starIndicator
      apply Measurable.ite
      · unfold physicalChronologicalBefore
        exact measurableSet_lt
          (by fun_prop) (by fun_prop)
      · exact measurable_const
      · exact measurable_const

theorem physical_star_leaf_integral
    (m : StarDirection)
    (x : Event)
    (hx : x ∈ diamond) :
    (∫⁻ z : Event,
      starIndicator m (x,z) ∂uniform) =
      starMass m x := by
  classical
  cases m with
  | idle =>
      simp only [starIndicator, starMass,
        lintegral_const, one_mul,
        physical_uniform_mass_one]
  | outgoing =>
      change
        (∫⁻ z : Event,
          starIndicator .outgoing (x,z)
            ∂uniform) = futureMass x x
      have he :
          (fun z : Event =>
            starIndicator .outgoing (x,z)) =
          physicalCommonFutureIndicator x x := by
        funext z
        by_cases h : physicalChronologicalBefore x z
        · simp [starIndicator,
            physicalCommonFutureIndicator,
            physicalStrictCommonFuture, h]
        · simp [starIndicator,
            physicalCommonFutureIndicator,
            physicalStrictCommonFuture, h]
      rw [he,
        physical_common_future_indicator_integral]
  | incoming =>
      change
        (∫⁻ z : Event,
          starIndicator .incoming (x,z)
            ∂uniform) = physicalPastMass x
      have he :
          (fun z : Event =>
            starIndicator .incoming (x,z)) =
          (physicalStrictPast x).indicator
            (fun _ : Event => (1 : ℝ≥0∞)) := by
        funext z
        by_cases hz : z ∈ physicalStrictPast x
        · have h :
              physicalChronologicalBefore z x := hz
          rw [Set.indicator_of_mem hz]
          simp [starIndicator, h]
        · have h :
              ¬ physicalChronologicalBefore z x :=
            fun h => hz h
          rw [Set.indicator_of_notMem hz]
          simp [starIndicator, h]
      rw [he,
        lintegral_indicator
          (physical_strict_past_measurable x),
        lintegral_const,
        one_mul,
        Measure.restrict_apply_univ,
        physical_strict_past_polynomial x hx,
        physical_causal_past_polynomial x hx]

private theorem boolIndicator_mul
    (a b : Bool) :
    ENNReal.ofReal
      (if (a && b) = true
        then (1 : ℝ) else 0) =
      ENNReal.ofReal
        (if a = true then (1 : ℝ) else 0) *
      ENNReal.ofReal
        (if b = true then (1 : ℝ) else 0) := by
  cases a <;> cases b <;> norm_num

private theorem star_leaf_test
    (m : StarDirection)
    (j : Nat)
    (x : PhysicalSample) :
    ENNReal.ofReal
      (if (starLeafEdges m j).all
          (fun e =>
            physicalBoolRelation x e.1 e.2)
        then (1 : ℝ) else 0) =
      starIndicator m
        (x.1, physicalSampleLabel x j) := by
  classical
  have hzero : physicalSampleLabel x 0 = x.1 := rfl
  cases m with
  | idle =>
      simp [starLeafEdges, starIndicator]
  | outgoing =>
      by_cases h :
          physicalChronologicalBefore
            x.1 (physicalSampleLabel x j)
      · simp [starLeafEdges, starIndicator,
          physicalBoolRelation, hzero,
          h]
      · simp [starLeafEdges, starIndicator,
          physicalBoolRelation, hzero,
          h]
  | incoming =>
      by_cases h :
          physicalChronologicalBefore
            (physicalSampleLabel x j) x.1
      · simp [starLeafEdges, starIndicator,
          physicalBoolRelation, hzero,
          h]
      · simp [starLeafEdges, starIndicator,
          physicalBoolRelation, hzero,
          h]

theorem physical_centered_star_factor
    (a b c : StarDirection)
    (x : PhysicalSample) :
    ENNReal.ofReal
      (physicalLabeledMotif
        (centeredStarEdges a b c) x) =
      starIndicator a (x.1,x.2.1) *
        (starIndicator b (x.1,x.2.2.1) *
          starIndicator c (x.1,x.2.2.2)) := by
  classical
  simp only [physicalLabeledMotif,
    centeredStarEdges,
    List.all_append,
    boolIndicator_mul,
    star_leaf_test,
    physicalSampleLabel,
    mul_assoc]

private theorem star_product_integral
    (f g h : Event → ℝ≥0∞)
    (hf : Measurable f)
    (hg : Measurable g)
    (hh : Measurable h) :
    (∫⁻ z : Event × Event × Event,
      f z.1 * (g z.2.1 * h z.2.2)
      ∂(uniform.prod (uniform.prod uniform))) =
      (∫⁻ z, f z ∂uniform) *
        ((∫⁻ z, g z ∂uniform) *
          (∫⁻ z, h z ∂uniform)) := by
  letI : IsProbabilityMeasure uniform :=
    ⟨physical_uniform_mass_one⟩
  have hgh :
      Measurable
        (fun z : Event × Event =>
          g z.1 * h z.2) :=
    (hg.comp measurable_fst).mul
      (hh.comp measurable_snd)
  rw [lintegral_prod_mul
    hf.aemeasurable hgh.aemeasurable,
    lintegral_prod_mul
      hg.aemeasurable hh.aemeasurable]

theorem physical_centered_star_lintegral
    (a b c : StarDirection) :
    ENNReal.ofReal
      (physicalLabeledExpectation
        (centeredStarEdges a b c)) =
      ∫⁻ x : Event,
        starMass a x *
          (starMass b x * starMass c x)
        ∂uniform := by
  classical
  letI : IsProbabilityMeasure uniform :=
    ⟨physical_uniform_mass_one⟩
  unfold physicalLabeledExpectation
  have hn :
      0 ≤ᵐ[physicalFourEventMeasure]
        physicalLabeledMotif
          (centeredStarEdges a b c) := by
    filter_upwards [] with x
    unfold physicalLabeledMotif
    split <;> norm_num
  rw [ofReal_integral_eq_lintegral_ofReal
    (physical_labeled_motif_integrable _)
    hn]
  have he :
      (∫⁻ x : PhysicalSample,
        ENNReal.ofReal
          (physicalLabeledMotif
            (centeredStarEdges a b c) x)
        ∂physicalFourEventMeasure) =
      ∫⁻ x : PhysicalSample,
        starIndicator a (x.1,x.2.1) *
          (starIndicator b (x.1,x.2.2.1) *
            starIndicator c (x.1,x.2.2.2))
        ∂physicalFourEventMeasure := by
    apply lintegral_congr
    exact physical_centered_star_factor a b c
  rw [he]
  have hm₁ :
      Measurable (fun x : PhysicalSample =>
        starIndicator a (x.1,x.2.1)) :=
    (physical_star_indicator_measurable a).comp
      (by fun_prop)
  have hm₂ :
      Measurable (fun x : PhysicalSample =>
        starIndicator b (x.1,x.2.2.1)) :=
    (physical_star_indicator_measurable b).comp
      (by fun_prop)
  have hm₃ :
      Measurable (fun x : PhysicalSample =>
        starIndicator c (x.1,x.2.2.2)) :=
    (physical_star_indicator_measurable c).comp
      (by fun_prop)
  have hm :
      Measurable (fun x : PhysicalSample =>
        starIndicator a (x.1,x.2.1) *
          (starIndicator b (x.1,x.2.2.1) *
            starIndicator c (x.1,x.2.2.2))) :=
    hm₁.mul (hm₂.mul hm₃)
  unfold physicalFourEventMeasure
  rw [lintegral_prod _ hm.aemeasurable]
  apply lintegral_congr_ae
  filter_upwards
    [physical_uniform_ae_diamond] with x hx
  have hf :
      Measurable (fun z : Event =>
        starIndicator a (x,z)) :=
    (physical_star_indicator_measurable a).comp
      (measurable_const.prodMk measurable_id)
  have hg :
      Measurable (fun z : Event =>
        starIndicator b (x,z)) :=
    (physical_star_indicator_measurable b).comp
      (measurable_const.prodMk measurable_id)
  have hh :
      Measurable (fun z : Event =>
        starIndicator c (x,z)) :=
    (physical_star_indicator_measurable c).comp
      (measurable_const.prodMk measurable_id)
  rw [star_product_integral _ _ _ hf hg hh,
    physical_star_leaf_integral a x hx,
    physical_star_leaf_integral b x hx,
    physical_star_leaf_integral c x hx]


theorem physical_centered_edge_exact :
    ENNReal.ofReal
      (physicalLabeledExpectation
        (centeredStarEdges .outgoing .idle .idle)) =
      ENNReal.ofReal ((1 : ℝ)/20) := by
  rw [physical_centered_star_lintegral]
  simpa only [starMass, physicalPastFutureMoment,
    pow_zero, pow_one, pow_two, pow_succ,
    mul_one, one_mul, mul_assoc]
    using physical_future_first_exact


theorem physical_centered_outfork_exact :
    ENNReal.ofReal
      (physicalLabeledExpectation
        (centeredStarEdges .outgoing .outgoing .idle)) =
      ENNReal.ofReal ((1 : ℝ)/105) := by
  rw [physical_centered_star_lintegral]
  simpa only [starMass, physicalPastFutureMoment,
    pow_zero, pow_one, pow_two, pow_succ,
    mul_one, one_mul, mul_assoc]
    using physical_future_second_exact


theorem physical_centered_outstar_exact :
    ENNReal.ofReal
      (physicalLabeledExpectation
        (centeredStarEdges .outgoing .outgoing .outgoing)) =
      ENNReal.ofReal ((1 : ℝ)/336) := by
  rw [physical_centered_star_lintegral]
  simpa only [starMass, physicalPastFutureMoment,
    pow_zero, pow_one, pow_two, pow_succ,
    mul_one, one_mul, mul_assoc]
    using physical_future_third_exact


theorem physical_centered_reverse_edge_exact :
    ENNReal.ofReal
      (physicalLabeledExpectation
        (centeredStarEdges .incoming .idle .idle)) =
      ENNReal.ofReal ((1 : ℝ)/20) := by
  rw [physical_centered_star_lintegral]
  simpa only [starMass, physicalPastFutureMoment,
    pow_zero, pow_one, pow_two, pow_succ,
    mul_one, one_mul, mul_assoc]
    using physical_past_first_exact


theorem physical_centered_infork_exact :
    ENNReal.ofReal
      (physicalLabeledExpectation
        (centeredStarEdges .incoming .incoming .idle)) =
      ENNReal.ofReal ((1 : ℝ)/105) := by
  rw [physical_centered_star_lintegral]
  simpa only [starMass, physicalPastFutureMoment,
    pow_zero, pow_one, pow_two, pow_succ,
    mul_one, one_mul, mul_assoc]
    using physical_past_second_exact


theorem physical_centered_instar_exact :
    ENNReal.ofReal
      (physicalLabeledExpectation
        (centeredStarEdges .incoming .incoming .incoming)) =
      ENNReal.ofReal ((1 : ℝ)/336) := by
  rw [physical_centered_star_lintegral]
  simpa only [starMass, physicalPastFutureMoment,
    pow_zero, pow_one, pow_two, pow_succ,
    mul_one, one_mul, mul_assoc]
    using physical_past_third_exact


theorem physical_centered_chain_exact :
    ENNReal.ofReal
      (physicalLabeledExpectation
        (centeredStarEdges .incoming .outgoing .idle)) =
      ENNReal.ofReal ((1 : ℝ)/2100) := by
  rw [physical_centered_star_lintegral]
  simpa only [starMass, physicalPastFutureMoment,
    pow_zero, pow_one, pow_two, pow_succ,
    mul_one, one_mul, mul_assoc]
    using physical_mixed_11_exact

end
end ChronosFinite

#print axioms ChronosFinite.physical_star_indicator_measurable
#print axioms ChronosFinite.physical_star_leaf_integral
#print axioms ChronosFinite.physical_centered_star_factor
#print axioms ChronosFinite.physical_centered_star_lintegral
#print axioms ChronosFinite.physical_centered_edge_exact
#print axioms ChronosFinite.physical_centered_outfork_exact
#print axioms ChronosFinite.physical_centered_outstar_exact
#print axioms ChronosFinite.physical_centered_reverse_edge_exact
#print axioms ChronosFinite.physical_centered_infork_exact
#print axioms ChronosFinite.physical_centered_instar_exact
#print axioms ChronosFinite.physical_centered_chain_exact
