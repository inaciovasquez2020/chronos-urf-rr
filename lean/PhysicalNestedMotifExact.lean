import PhysicalAnchoredMotifs
import Mathlib.Tactic

open MeasureTheory Set
open scoped ENNReal

namespace ChronosFinite

open Chronos.FourEvent

noncomputable section

set_option maxHeartbeats 8000000

local notation "subD" =>
  Chronos.MinkowskiDiamond.diamond

local notation "tipE" =>
  (Chronos.MinkowskiDiamond.tip : Event)

private theorem future_support
    (x : Event) (hx : x ∈ diamond) :
    subD x tipE ⊆ diamond := by
  rw [physical_generic_diamond_match] at hx ⊢
  intro y hy
  exact
    ⟨physical_chronology_transitive
      0 x y hx.1 hy.1, hy.2⟩

private theorem past_support
    (x : Event) (hx : x ∈ diamond) :
    subD 0 x ⊆ diamond := by
  rw [physical_generic_diamond_match] at hx ⊢
  intro y hy
  exact
    ⟨hy.1,
      physical_chronology_transitive
        y x tipE hy.2 hx.2⟩

private theorem future_local_mass
    (x : Event) (hx : x ∈ diamond) :
    uniform (subD x tipE) =
      futureMass x x := by
  have h :=
    physical_anchor_forward_restrict x
      (fun _ => (1 : ℝ≥0∞))
  simp only [mul_one, lintegral_const,
    one_mul, Measure.restrict_apply_univ] at h
  rw [physical_star_leaf_integral
    .outgoing x hx] at h
  exact h.symm

private theorem past_local_mass
    (x : Event) (hx : x ∈ diamond) :
    uniform (subD 0 x) =
      physicalPastMass x := by
  have h :=
    physical_anchor_backward_restrict x
      (fun _ => (1 : ℝ≥0∞))
  simp only [mul_one, lintegral_const,
    one_mul, Measure.restrict_apply_univ] at h
  rw [physical_star_leaf_integral
    .incoming x hx] at h
  exact h.symm

private theorem future_first_local
    (x : Event) (hx : x ∈ diamond) :
    (∫⁻ y in subD x tipE,
      futureMass y y ∂uniform) =
      futureMass x x ^ 2 *
        ENNReal.ofReal ((1 : ℝ)/20) := by
  have hx' : x ∈ subD 0 tipE := by
    rw [← physical_generic_diamond_match]
    exact hx
  have hs := future_support x hx
  calc
    _ = ∫⁻ y in subD x tipE,
          uniform (subD y tipE) ∂uniform := by
      apply lintegral_congr_ae
      filter_upwards
        [ae_restrict_mem
          (Chronos.MinkowskiDiamond.diamond_open
            x tipE).measurableSet]
        with y hy
      exact (future_local_mass y (hs hy)).symm
    _ = _ := by
      simpa only [pow_one, future_local_mass x hx]
        using physical_subdiamond_future_first_exact
          x tipE hx'.2 hs

private theorem future_second_local
    (x : Event) (hx : x ∈ diamond) :
    (∫⁻ y in subD x tipE,
      futureMass y y ^ 2 ∂uniform) =
      futureMass x x ^ 3 *
        ENNReal.ofReal ((1 : ℝ)/105) := by
  have hx' : x ∈ subD 0 tipE := by
    rw [← physical_generic_diamond_match]
    exact hx
  have hs := future_support x hx
  calc
    _ = ∫⁻ y in subD x tipE,
          uniform (subD y tipE) ^ 2 ∂uniform := by
      apply lintegral_congr_ae
      filter_upwards
        [ae_restrict_mem
          (Chronos.MinkowskiDiamond.diamond_open
            x tipE).measurableSet]
        with y hy
      rw [future_local_mass y (hs hy)]
    _ = _ := by
      rw [physical_subdiamond_future_second_exact
        x tipE hx'.2 hs,
        future_local_mass x hx]

private theorem past_first_local
    (x : Event) (hx : x ∈ diamond) :
    (∫⁻ y in subD 0 x,
      physicalPastMass y ∂uniform) =
      physicalPastMass x ^ 2 *
        ENNReal.ofReal ((1 : ℝ)/20) := by
  have hx' : x ∈ subD 0 tipE := by
    rw [← physical_generic_diamond_match]
    exact hx
  have hs := past_support x hx
  calc
    _ = ∫⁻ y in subD 0 x,
          uniform (subD 0 y) ∂uniform := by
      apply lintegral_congr_ae
      filter_upwards
        [ae_restrict_mem
          (Chronos.MinkowskiDiamond.diamond_open
            0 x).measurableSet]
        with y hy
      exact (past_local_mass y (hs hy)).symm
    _ = _ := by
      simpa only [pow_one, past_local_mass x hx]
        using physical_subdiamond_past_first_exact
          0 x hx'.1 hs

private theorem past_second_local
    (x : Event) (hx : x ∈ diamond) :
    (∫⁻ y in subD 0 x,
      physicalPastMass y ^ 2 ∂uniform) =
      physicalPastMass x ^ 3 *
        ENNReal.ofReal ((1 : ℝ)/105) := by
  have hx' : x ∈ subD 0 tipE := by
    rw [← physical_generic_diamond_match]
    exact hx
  have hs := past_support x hx
  calc
    _ = ∫⁻ y in subD 0 x,
          uniform (subD 0 y) ^ 2 ∂uniform := by
      apply lintegral_congr_ae
      filter_upwards
        [ae_restrict_mem
          (Chronos.MinkowskiDiamond.diamond_open
            0 x).measurableSet]
        with y hy
      rw [past_local_mass y (hs hy)]
    _ = _ := by
      rw [physical_subdiamond_past_second_exact
        0 x hx'.1 hs,
        past_local_mass x hx]

private theorem between_second_local
    (x : Event) (hx : x ∈ diamond) :
    (∫⁻ y in subD x tipE,
      uniform (subD x y) ^ 2 ∂uniform) =
      futureMass x x ^ 3 *
        ENNReal.ofReal ((1 : ℝ)/105) := by
  have hx' : x ∈ subD 0 tipE := by
    rw [← physical_generic_diamond_match]
    exact hx
  rw [physical_subdiamond_past_second_exact
    x tipE hx'.2 (future_support x hx),
    future_local_mass x hx]

private def evaluatedAnchor
    (k : AnchorLeafKind) (x y : Event) : ℝ≥0∞ :=
  match k with
  | .futureLeft => futureMass x x
  | .futureRight => futureMass y y
  | .pastLeft => physicalPastMass x
  | .pastRight => physicalPastMass y
  | .between => uniform (subD x y)

private theorem anchored_evaluated
    (d : StarDirection) (k l : AnchorLeafKind) :
    ENNReal.ofReal
      (physicalLabeledExpectation
        (anchoredEdges d k l)) =
      ∫⁻ x : Event, ∫⁻ y : Event,
        starIndicator d (x,y) *
          (evaluatedAnchor k x y *
            evaluatedAnchor l x y)
        ∂uniform ∂uniform := by
  rw [physical_anchored_motif_lintegral]
  apply lintegral_congr_ae
  filter_upwards [physical_uniform_ae_diamond]
    with x hx
  apply lintegral_congr_ae
  filter_upwards [physical_uniform_ae_diamond]
    with y hy
  simp only [
    physical_anchor_leaf_mass_values k x y hx hy,
    physical_anchor_leaf_mass_values l x y hx hy,
    evaluatedAnchor] <;> rfl

private theorem scaled_integral
    (f : Event → ℝ≥0∞)
    (a b : ℝ)
    (hb : 0 ≤ b)
    (h : (∫⁻ x, f x ∂uniform) =
      ENNReal.ofReal a) :
    (∫⁻ x, f x * ENNReal.ofReal b ∂uniform) =
      ENNReal.ofReal (a*b) := by
  calc
    _ = ∫⁻ x, ENNReal.ofReal b * f x ∂uniform := by
      apply lintegral_congr
      intro x
      exact mul_comm _ _
    _ = _ := by
      rw [lintegral_const_mul' _ _
        ENNReal.ofReal_ne_top,
        h, ← ENNReal.ofReal_mul hb]
      congr 1
      ring

private theorem past_cube_exact :
    (∫⁻ x : Event,
      physicalPastMass x ^ 3 ∂uniform) =
      ENNReal.ofReal ((1 : ℝ)/336) := by
  simpa only [physicalPastFutureMoment,
    pow_zero, mul_one]
    using physical_past_third_exact

private theorem mixed_one_two_exact :
    (∫⁻ x : Event,
      physicalPastMass x * futureMass x x ^ 2
        ∂uniform) =
      ENNReal.ofReal ((1 : ℝ)/35280) := by
  simpa only [physicalPastFutureMoment, pow_one]
    using physical_mixed_12_exact

theorem physical_nested_outbranch_exact :
    ENNReal.ofReal
      (physicalLabeledExpectation
        (anchoredEdges .outgoing
          .futureLeft .futureRight)) =
      ENNReal.ofReal ((1 : ℝ)/6720) := by
  letI : IsProbabilityMeasure uniform :=
    ⟨physical_uniform_mass_one⟩
  rw [anchored_evaluated]
  calc
    _ = ∫⁻ x : Event,
          futureMass x x ^ 3 *
            ENNReal.ofReal ((1 : ℝ)/20)
          ∂uniform := by
      apply lintegral_congr_ae
      filter_upwards [physical_uniform_ae_diamond]
        with x hx
      change
        (∫⁻ y : Event,
          starIndicator .outgoing (x,y) *
            (futureMass x x * futureMass y y)
          ∂uniform) = _
      rw [physical_anchor_forward_restrict]
      have hf : futureMass x x ≠ ⊤ :=
        measure_ne_top uniform _
      rw [lintegral_const_mul' _ _ hf,
        future_first_local x hx]
      ring
    _ = ENNReal.ofReal
          (((1 : ℝ)/336) * (1/20)) :=
      scaled_integral _ _ _ (by norm_num)
        physical_future_third_exact
    _ = _ := by norm_num

theorem physical_nested_inbranch_exact :
    ENNReal.ofReal
      (physicalLabeledExpectation
        (anchoredEdges .incoming
          .pastLeft .pastRight)) =
      ENNReal.ofReal ((1 : ℝ)/6720) := by
  letI : IsProbabilityMeasure uniform :=
    ⟨physical_uniform_mass_one⟩
  rw [anchored_evaluated]
  calc
    _ = ∫⁻ x : Event,
          physicalPastMass x ^ 3 *
            ENNReal.ofReal ((1 : ℝ)/20)
          ∂uniform := by
      apply lintegral_congr_ae
      filter_upwards [physical_uniform_ae_diamond]
        with x hx
      change
        (∫⁻ y : Event,
          starIndicator .incoming (x,y) *
            (physicalPastMass x *
              physicalPastMass y)
          ∂uniform) = _
      rw [physical_anchor_backward_restrict]
      have hf : physicalPastMass x ≠ ⊤ :=
        measure_ne_top uniform _
      rw [lintegral_const_mul' _ _ hf,
        past_first_local x hx]
      ring
    _ = ENNReal.ofReal
          (((1 : ℝ)/336) * (1/20)) :=
      scaled_integral _ _ _ (by norm_num)
        past_cube_exact
    _ = _ := by norm_num

theorem physical_nested_outfork_exact :
    ENNReal.ofReal
      (physicalLabeledExpectation
        (anchoredEdges .outgoing
          .futureRight .futureRight)) =
      ENNReal.ofReal ((1 : ℝ)/35280) := by
  rw [anchored_evaluated]
  calc
    _ = ∫⁻ x : Event,
          futureMass x x ^ 3 *
            ENNReal.ofReal ((1 : ℝ)/105)
          ∂uniform := by
      apply lintegral_congr_ae
      filter_upwards [physical_uniform_ae_diamond]
        with x hx
      change
        (∫⁻ y : Event,
          starIndicator .outgoing (x,y) *
            (futureMass y y * futureMass y y)
          ∂uniform) = _
      simp_rw [← pow_two]
      rw [physical_anchor_forward_restrict,
        future_second_local x hx]
    _ = ENNReal.ofReal
          (((1 : ℝ)/336) * (1/105)) :=
      scaled_integral _ _ _ (by norm_num)
        physical_future_third_exact
    _ = _ := by norm_num

theorem physical_nested_infork_exact :
    ENNReal.ofReal
      (physicalLabeledExpectation
        (anchoredEdges .incoming
          .pastRight .pastRight)) =
      ENNReal.ofReal ((1 : ℝ)/35280) := by
  rw [anchored_evaluated]
  calc
    _ = ∫⁻ x : Event,
          physicalPastMass x ^ 3 *
            ENNReal.ofReal ((1 : ℝ)/105)
          ∂uniform := by
      apply lintegral_congr_ae
      filter_upwards [physical_uniform_ae_diamond]
        with x hx
      change
        (∫⁻ y : Event,
          starIndicator .incoming (x,y) *
            (physicalPastMass y *
              physicalPastMass y)
          ∂uniform) = _
      simp_rw [← pow_two]
      rw [physical_anchor_backward_restrict,
        past_second_local x hx]
    _ = ENNReal.ofReal
          (((1 : ℝ)/336) * (1/105)) :=
      scaled_integral _ _ _ (by norm_num)
        past_cube_exact
    _ = _ := by norm_num

theorem physical_nested_diamond_exact :
    ENNReal.ofReal
      (physicalLabeledExpectation
        (anchoredEdges .outgoing
          .between .between)) =
      ENNReal.ofReal ((1 : ℝ)/35280) := by
  rw [anchored_evaluated]
  calc
    _ = ∫⁻ x : Event,
          futureMass x x ^ 3 *
            ENNReal.ofReal ((1 : ℝ)/105)
          ∂uniform := by
      apply lintegral_congr_ae
      filter_upwards [physical_uniform_ae_diamond]
        with x hx
      change
        (∫⁻ y : Event,
          starIndicator .outgoing (x,y) *
            (uniform (subD x y) *
              uniform (subD x y))
          ∂uniform) = _
      simp_rw [← pow_two]
      rw [physical_anchor_forward_restrict,
        between_second_local x hx]
    _ = ENNReal.ofReal
          (((1 : ℝ)/336) * (1/105)) :=
      scaled_integral _ _ _ (by norm_num)
        physical_future_third_exact
    _ = _ := by norm_num

theorem physical_nested_chain4_exact :
    ENNReal.ofReal
      (physicalLabeledExpectation
        (anchoredEdges .outgoing
          .pastLeft .futureRight)) =
      ENNReal.ofReal ((1 : ℝ)/705600) := by
  letI : IsProbabilityMeasure uniform :=
    ⟨physical_uniform_mass_one⟩
  rw [anchored_evaluated]
  calc
    _ = ∫⁻ x : Event,
          (physicalPastMass x * futureMass x x ^ 2) *
            ENNReal.ofReal ((1 : ℝ)/20)
          ∂uniform := by
      apply lintegral_congr_ae
      filter_upwards [physical_uniform_ae_diamond]
        with x hx
      change
        (∫⁻ y : Event,
          starIndicator .outgoing (x,y) *
            (physicalPastMass x * futureMass y y)
          ∂uniform) = _
      rw [physical_anchor_forward_restrict]
      have hf : physicalPastMass x ≠ ⊤ :=
        measure_ne_top uniform _
      rw [lintegral_const_mul' _ _ hf,
        future_first_local x hx]
      ring
    _ = ENNReal.ofReal
          (((1 : ℝ)/35280) * (1/20)) :=
      scaled_integral _ _ _ (by norm_num)
        mixed_one_two_exact
    _ = _ := by norm_num

end
end ChronosFinite

#print axioms ChronosFinite.physical_nested_outbranch_exact
#print axioms ChronosFinite.physical_nested_inbranch_exact
#print axioms ChronosFinite.physical_nested_outfork_exact
#print axioms ChronosFinite.physical_nested_infork_exact
#print axioms ChronosFinite.physical_nested_diamond_exact
#print axioms ChronosFinite.physical_nested_chain4_exact
