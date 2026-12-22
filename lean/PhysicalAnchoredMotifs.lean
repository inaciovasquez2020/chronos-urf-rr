import PhysicalNestedMoments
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

inductive AnchorLeafKind
  | futureLeft
  | futureRight
  | pastLeft
  | pastRight
  | between

def anchorLeafEdges
    (k : AnchorLeafKind)
    (j : Nat) : List (Nat × Nat) :=
  match k with
  | .futureLeft => [(0,j)]
  | .futureRight => [(1,j)]
  | .pastLeft => [(j,0)]
  | .pastRight => [(j,1)]
  | .between => [(0,j),(j,1)]

def anchorLeafFactor
    (k : AnchorLeafKind)
    (p : Event × Event × Event) : ℝ≥0∞ :=
  match k with
  | .futureLeft =>
      starIndicator .outgoing (p.1,p.2.2)
  | .futureRight =>
      starIndicator .outgoing (p.2.1,p.2.2)
  | .pastLeft =>
      starIndicator .incoming (p.1,p.2.2)
  | .pastRight =>
      starIndicator .incoming (p.2.1,p.2.2)
  | .between =>
      starIndicator .outgoing (p.1,p.2.2) *
        starIndicator .incoming (p.2.1,p.2.2)

def anchorLeafMass
    (k : AnchorLeafKind)
    (x y : Event) : ℝ≥0∞ :=
  ∫⁻ z : Event, anchorLeafFactor k (x,y,z)
    ∂uniform

def anchoredEdges
    (d : StarDirection)
    (k l : AnchorLeafKind) :
    List (Nat × Nat) :=
  starLeafEdges d 1 ++
    anchorLeafEdges k 2 ++
      anchorLeafEdges l 3

theorem physical_anchor_leaf_measurable
    (k : AnchorLeafKind) :
    Measurable (anchorLeafFactor k) := by
  cases k with
  | futureLeft =>
      exact
        (physical_star_indicator_measurable
          .outgoing).comp (by fun_prop)
  | futureRight =>
      exact
        (physical_star_indicator_measurable
          .outgoing).comp (by fun_prop)
  | pastLeft =>
      exact
        (physical_star_indicator_measurable
          .incoming).comp (by fun_prop)
  | pastRight =>
      exact
        (physical_star_indicator_measurable
          .incoming).comp (by fun_prop)
  | between =>
      exact
        ((physical_star_indicator_measurable
          .outgoing).comp (by fun_prop)).mul
        ((physical_star_indicator_measurable
          .incoming).comp (by fun_prop))

theorem physical_anchor_leaf_mass_values
    (k : AnchorLeafKind)
    (x y : Event)
    (hx : x ∈ diamond)
    (hy : y ∈ diamond) :
    anchorLeafMass k x y =
      match k with
      | .futureLeft => futureMass x x
      | .futureRight => futureMass y y
      | .pastLeft => physicalPastMass x
      | .pastRight => physicalPastMass y
      | .between => uniform (subD x y) := by
  classical
  cases k with
  | futureLeft =>
      exact physical_star_leaf_integral
        .outgoing x hx
  | futureRight =>
      exact physical_star_leaf_integral
        .outgoing y hy
  | pastLeft =>
      exact physical_star_leaf_integral
        .incoming x hx
  | pastRight =>
      exact physical_star_leaf_integral
        .incoming y hy
  | between =>
      change
        (∫⁻ z : Event,
          anchorLeafFactor .between (x,y,z)
            ∂uniform) = uniform (subD x y)

      have he :
          (fun z : Event =>
            anchorLeafFactor .between (x,y,z)) =
          (subD x y).indicator
            (fun _ : Event => (1 : ℝ≥0∞)) := by
        funext z
        by_cases h₁ : physicalChronologicalBefore x z
        · by_cases h₂ : physicalChronologicalBefore z y
          · have hm : z ∈ subD x y := ⟨h₁,h₂⟩
            rw [Set.indicator_of_mem hm]
            simp [anchorLeafFactor, starIndicator, h₁, h₂]
          · have hm : z ∉ subD x y := fun hz => h₂ hz.2
            rw [Set.indicator_of_notMem hm]
            simp [anchorLeafFactor, starIndicator, h₁, h₂]
        · have hm : z ∉ subD x y := fun hz => h₁ hz.1
          rw [Set.indicator_of_notMem hm]
          simp [anchorLeafFactor, starIndicator, h₁]
      rw [he,
        lintegral_indicator
          (Chronos.MinkowskiDiamond.diamond_open
            x y).measurableSet,
        lintegral_const,
        one_mul,
        Measure.restrict_apply_univ]

private theorem anchor_boolIndicator_mul
    (a b : Bool) :
    ENNReal.ofReal
      (if (a && b) = true then (1 : ℝ) else 0) =
      ENNReal.ofReal
        (if a = true then (1 : ℝ) else 0) *
      ENNReal.ofReal
        (if b = true then (1 : ℝ) else 0) := by
  cases a <;> cases b <;> norm_num

private theorem anchor_pair_test
    (d : StarDirection)
    (x : PhysicalSample) :
    ENNReal.ofReal
      (if (starLeafEdges d 1).all
          (fun e => physicalBoolRelation x e.1 e.2)
        then (1 : ℝ) else 0) =
      starIndicator d (x.1,x.2.1) := by
  classical
  cases d with
  | idle =>
      simp [starLeafEdges,starIndicator]
  | outgoing =>
      by_cases h :
          physicalChronologicalBefore x.1 x.2.1
      <;> simp [starLeafEdges,starIndicator,
        physicalBoolRelation,physicalSampleLabel,h]
  | incoming =>
      by_cases h :
          physicalChronologicalBefore x.2.1 x.1
      <;> simp [starLeafEdges,starIndicator,
        physicalBoolRelation,physicalSampleLabel,h]

private theorem anchor_leaf_test
    (k : AnchorLeafKind)
    (j : Nat)
    (x : PhysicalSample) :
    ENNReal.ofReal
      (if (anchorLeafEdges k j).all
          (fun e => physicalBoolRelation x e.1 e.2)
        then (1 : ℝ) else 0) =
      anchorLeafFactor k
        (x.1,x.2.1,physicalSampleLabel x j) := by
  classical
  have hzero : physicalSampleLabel x 0 = x.1 := rfl
  have hone : physicalSampleLabel x 1 = x.2.1 := rfl
  cases k with
  | futureLeft =>
      by_cases h : physicalChronologicalBefore
          x.1 (physicalSampleLabel x j)
      <;> simp [anchorLeafEdges,anchorLeafFactor,
        starIndicator,physicalBoolRelation,hzero,h]
  | futureRight =>
      by_cases h : physicalChronologicalBefore
          x.2.1 (physicalSampleLabel x j)
      <;> simp [anchorLeafEdges,anchorLeafFactor,
        starIndicator,physicalBoolRelation,hone,h]
  | pastLeft =>
      by_cases h : physicalChronologicalBefore
          (physicalSampleLabel x j) x.1
      <;> simp [anchorLeafEdges,anchorLeafFactor,
        starIndicator,physicalBoolRelation,hzero,h]
  | pastRight =>
      by_cases h : physicalChronologicalBefore
          (physicalSampleLabel x j) x.2.1
      <;> simp [anchorLeafEdges,anchorLeafFactor,
        starIndicator,physicalBoolRelation,hone,h]
  | between =>
      by_cases h₁ : physicalChronologicalBefore
          x.1 (physicalSampleLabel x j)
      <;> by_cases h₂ : physicalChronologicalBefore
          (physicalSampleLabel x j) x.2.1
      <;> simp [anchorLeafEdges,anchorLeafFactor,
        starIndicator,physicalBoolRelation,
        hzero,hone,h₁,h₂]

theorem physical_anchored_motif_factor
    (d : StarDirection)
    (k l : AnchorLeafKind)
    (x : PhysicalSample) :
    ENNReal.ofReal
      (physicalLabeledMotif (anchoredEdges d k l) x) =
      starIndicator d (x.1,x.2.1) *
        (anchorLeafFactor k (x.1,x.2.1,x.2.2.1) *
          anchorLeafFactor l (x.1,x.2.1,x.2.2.2)) := by
  classical
  simp only [physicalLabeledMotif,
    anchoredEdges,
    List.all_append,
    anchor_boolIndicator_mul,
    anchor_pair_test,
    anchor_leaf_test,
    physicalSampleLabel,
    mul_assoc]

theorem physical_anchored_motif_lintegral
    (d : StarDirection)
    (k l : AnchorLeafKind) :
    ENNReal.ofReal
      (physicalLabeledExpectation
        (anchoredEdges d k l)) =
      ∫⁻ x : Event, ∫⁻ y : Event,
        starIndicator d (x,y) *
          (anchorLeafMass k x y *
            anchorLeafMass l x y)
        ∂uniform ∂uniform := by
  classical

  letI : IsProbabilityMeasure uniform :=
    ⟨physical_uniform_mass_one⟩

  let F : PhysicalSample → ℝ≥0∞ :=
    fun x =>
      starIndicator d (x.1,x.2.1) *
        (anchorLeafFactor k (x.1,x.2.1,x.2.2.1) *
          anchorLeafFactor l (x.1,x.2.1,x.2.2.2))

  have hF₁ :
      Measurable (fun x : PhysicalSample =>
        starIndicator d (x.1,x.2.1)) :=
    (physical_star_indicator_measurable d).comp
      (by fun_prop)

  have hF₂ :
      Measurable (fun x : PhysicalSample =>
        anchorLeafFactor k (x.1,x.2.1,x.2.2.1)) :=
    (physical_anchor_leaf_measurable k).comp
      (by fun_prop)

  have hF₃ :
      Measurable (fun x : PhysicalSample =>
        anchorLeafFactor l (x.1,x.2.1,x.2.2.2)) :=
    (physical_anchor_leaf_measurable l).comp
      (by fun_prop)

  have hF : Measurable F :=
    hF₁.mul (hF₂.mul hF₃)

  unfold physicalLabeledExpectation

  have hn :
      0 ≤ᵐ[physicalFourEventMeasure]
        physicalLabeledMotif
          (anchoredEdges d k l) := by
    filter_upwards [] with x
    unfold physicalLabeledMotif
    split <;> norm_num

  rw [ofReal_integral_eq_lintegral_ofReal
    (physical_labeled_motif_integrable _) hn]

  have he :
      (∫⁻ x : PhysicalSample,
        ENNReal.ofReal
          (physicalLabeledMotif
            (anchoredEdges d k l) x)
        ∂physicalFourEventMeasure) =
        ∫⁻ x : PhysicalSample, F x
          ∂physicalFourEventMeasure := by
    apply lintegral_congr
    exact physical_anchored_motif_factor d k l

  rw [he]

  unfold physicalFourEventMeasure

  rw [lintegral_prod _ hF.aemeasurable]

  apply lintegral_congr
  intro x

  have hX :
      Measurable
        (fun p : Event × Event × Event => F (x,p)) :=
    hF.comp
      (measurable_const.prodMk measurable_id)

  rw [lintegral_prod _ hX.aemeasurable]

  apply lintegral_congr
  intro y

  have hk :
      Measurable (fun z : Event =>
        anchorLeafFactor k (x,y,z)) :=
    (physical_anchor_leaf_measurable k).comp
      (by fun_prop)

  have hl :
      Measurable (fun z : Event =>
        anchorLeafFactor l (x,y,z)) :=
    (physical_anchor_leaf_measurable l).comp
      (by fun_prop)

  change
    (∫⁻ p : Event × Event,
      starIndicator d (x,y) *
        (anchorLeafFactor k (x,y,p.1) *
          anchorLeafFactor l (x,y,p.2))
      ∂(uniform.prod uniform)) =
      starIndicator d (x,y) *
        ((∫⁻ z, anchorLeafFactor k (x,y,z) ∂uniform) *
          (∫⁻ z, anchorLeafFactor l (x,y,z) ∂uniform))

  have hkl :
      Measurable
        (fun p : Event × Event =>
          anchorLeafFactor k (x,y,p.1) *
            anchorLeafFactor l (x,y,p.2)) :=
    (hk.comp measurable_fst).mul
      (hl.comp measurable_snd)

  rw [lintegral_const_mul _ hkl,
    lintegral_prod_mul
      hk.aemeasurable hl.aemeasurable]

theorem physical_labeled_expectation_relabel
    (edges : List (Nat × Nat))
    (p : Perm4)
    (hp : p ∈ permutations4) :
    physicalLabeledExpectation
      (edges.map (fun e =>
        (probabilityLabel p e.1,
          probabilityLabel p e.2))) =
      physicalLabeledExpectation edges := by
  rw [← physical_permutation_integral edges p hp]

  unfold physicalLabeledExpectation

  apply integral_congr_ae

  filter_upwards [] with x

  unfold physicalLabeledMotif

  rw [physical_permuted_motif_test]

  simp only [List.all_map] <;> rfl

theorem physical_anchor_forward_restrict
    (x : Event)
    (F : Event → ℝ≥0∞) :
    (∫⁻ y : Event,
      starIndicator .outgoing (x,y) * F y
        ∂uniform) =
      ∫⁻ y in subD x tipE, F y ∂uniform := by
  classical
  rw [← lintegral_indicator
    (Chronos.MinkowskiDiamond.diamond_open
      x tipE).measurableSet]

  apply lintegral_congr_ae

  filter_upwards
    [physical_uniform_ae_diamond] with y hy

  have hy' : y ∈ subD 0 tipE := by
    rw [← physical_generic_diamond_match]
    exact hy

  by_cases h : physicalChronologicalBefore x y
  · have hm : y ∈ subD x tipE :=
      ⟨h,hy'.2⟩
    rw [Set.indicator_of_mem hm]
    simp [starIndicator,h]
  · have hm : y ∉ subD x tipE :=
      fun hz => h hz.1
    rw [Set.indicator_of_notMem hm]
    simp [starIndicator,h]

theorem physical_anchor_backward_restrict
    (x : Event)
    (F : Event → ℝ≥0∞) :
    (∫⁻ y : Event,
      starIndicator .incoming (x,y) * F y
        ∂uniform) =
      ∫⁻ y in subD 0 x, F y ∂uniform := by
  classical
  rw [← lintegral_indicator
    (Chronos.MinkowskiDiamond.diamond_open
      0 x).measurableSet]

  apply lintegral_congr_ae

  filter_upwards
    [physical_uniform_ae_diamond] with y hy

  have hy' : y ∈ subD 0 tipE := by
    rw [← physical_generic_diamond_match]
    exact hy

  by_cases h : physicalChronologicalBefore y x
  · have hm : y ∈ subD 0 x :=
      ⟨hy'.1,h⟩
    rw [Set.indicator_of_mem hm]
    simp [starIndicator,h]
  · have hm : y ∉ subD 0 x :=
      fun hz => h hz.2
    rw [Set.indicator_of_notMem hm]
    simp [starIndicator,h]

end
end ChronosFinite

#print axioms ChronosFinite.physical_anchor_leaf_measurable
#print axioms ChronosFinite.physical_anchor_leaf_mass_values
#print axioms ChronosFinite.physical_anchored_motif_factor
#print axioms ChronosFinite.physical_anchored_motif_lintegral
#print axioms ChronosFinite.physical_labeled_expectation_relabel
#print axioms ChronosFinite.physical_anchor_forward_restrict
#print axioms ChronosFinite.physical_anchor_backward_restrict
