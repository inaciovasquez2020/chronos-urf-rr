import PrefixInfluenceSquare
import Mathlib.MeasureTheory.Integral.Prod

open MeasureTheory

namespace ChronosFinite.Perturbation

noncomputable section

abbrev PrefixTriple :=
  PrefixEvent × (PrefixEvent × PrefixEvent)

def prefixTripleMeasure : Measure PrefixTriple :=
  Chronos.FourEvent.uniform.prod
    (Chronos.FourEvent.uniform.prod
      Chronos.FourEvent.uniform)

instance : IsProbabilityMeasure prefixTripleMeasure := by
  unfold prefixTripleMeasure
  infer_instance

def prefixMoveTwo (x : PhysicalSample) : PhysicalSample :=
  physicalSwap01 x

def prefixMoveThree (x : PhysicalSample) : PhysicalSample :=
  physicalSwap12 (physicalSwap01 x)

def prefixMoveFour (x : PhysicalSample) : PhysicalSample :=
  physicalSwap23 (physicalSwap12 (physicalSwap01 x))

theorem prefix_move_two_preserving :
    MeasurePreserving prefixMoveTwo
      physicalFourEventMeasure physicalFourEventMeasure :=
  physical_swap01_preserving

theorem prefix_move_three_preserving :
    MeasurePreserving prefixMoveThree
      physicalFourEventMeasure physicalFourEventMeasure :=
  physical_swap12_preserving.comp physical_swap01_preserving

theorem prefix_move_four_preserving :
    MeasurePreserving prefixMoveFour
      physicalFourEventMeasure physicalFourEventMeasure :=
  physical_swap23_preserving.comp prefix_move_three_preserving

def averagedPrefixObservable (x : PhysicalSample) : ℝ :=
  (physicalPrefixObservable x +
    physicalPrefixObservable (prefixMoveTwo x) +
    physicalPrefixObservable (prefixMoveThree x) +
    physicalPrefixObservable (prefixMoveFour x)) / 4

theorem averaged_prefix_measurable :
    Measurable averagedPrefixObservable := by
  unfold averagedPrefixObservable
  exact (((physical_prefix_measurable.add
    (physical_prefix_measurable.comp
      prefix_move_two_preserving.measurable)).add
    (physical_prefix_measurable.comp
      prefix_move_three_preserving.measurable)).add
    (physical_prefix_measurable.comp
      prefix_move_four_preserving.measurable)).div_const 4

theorem averaged_prefix_bounds (x : PhysicalSample) :
    0 ≤ averagedPrefixObservable x ∧
      averagedPrefixObservable x ≤ 1 := by
  obtain ⟨h0, h1⟩ := physical_prefix_bounds x
  obtain ⟨h2, h3⟩ :=
    physical_prefix_bounds (prefixMoveTwo x)
  obtain ⟨h4, h5⟩ :=
    physical_prefix_bounds (prefixMoveThree x)
  obtain ⟨h6, h7⟩ :=
    physical_prefix_bounds (prefixMoveFour x)
  unfold averagedPrefixObservable
  constructor <;> linarith

def physicalAveragedInfluence (x : PrefixEvent) : ℝ :=
  ∫ y : PrefixTriple,
    averagedPrefixObservable (x, y) ∂prefixTripleMeasure

theorem physical_averaged_influence_measurable :
    Measurable physicalAveragedInfluence := by
  unfold physicalAveragedInfluence
  have hs : StronglyMeasurable averagedPrefixObservable :=
    averaged_prefix_measurable.stronglyMeasurable
  have hm : StronglyMeasurable
      (fun x : PrefixEvent =>
        ∫ y : PrefixTriple,
          averagedPrefixObservable (x, y) ∂prefixTripleMeasure) :=
    StronglyMeasurable.integral_prod_right'
      (ν := prefixTripleMeasure) hs
  exact hm.measurable

theorem averaged_prefix_section_integrable
    (x : PrefixEvent) :
    Integrable
      (fun y : PrefixTriple =>
        averagedPrefixObservable (x, y))
      prefixTripleMeasure := by
  apply bounded_observable_integrable
    prefixTripleMeasure _ 1
  · exact
      (averaged_prefix_measurable.comp
        measurable_prodMk_left).aestronglyMeasurable
  · apply Filter.Eventually.of_forall
    intro y
    rw [Real.norm_eq_abs,
      abs_of_nonneg (averaged_prefix_bounds (x, y)).1]
    exact (averaged_prefix_bounds (x, y)).2

theorem physical_averaged_influence_bounds
    (x : PrefixEvent) :
    0 ≤ physicalAveragedInfluence x ∧
      physicalAveragedInfluence x ≤ 1 := by
  unfold physicalAveragedInfluence
  constructor
  · exact integral_nonneg
      (fun y => (averaged_prefix_bounds (x, y)).1)
  · calc
      _ ≤ ∫ y : PrefixTriple, (1 : ℝ)
          ∂prefixTripleMeasure :=
        integral_mono
          (averaged_prefix_section_integrable x)
          (integrable_const 1)
          (fun y => (averaged_prefix_bounds (x, y)).2)
      _ = 1 := by simp

theorem physical_marginal_weighted_fubini
    (f : PrefixEvent → ℝ)
    (hf : Measurable f)
    (M : ℝ)
    (hM : ∀ x, |f x| ≤ M) :
    (∫ z, averagedPrefixObservable z * f z.1
      ∂physicalFourEventMeasure) =
    ∫ x, physicalAveragedInfluence x * f x
      ∂Chronos.FourEvent.uniform := by
  let g : PhysicalSample → ℝ :=
    fun z => averagedPrefixObservable z * f z.1
  have hi : Integrable g physicalFourEventMeasure := by
    letI : IsProbabilityMeasure physicalFourEventMeasure :=
      physical_sampling_probability
    apply bounded_observable_integrable
      physicalFourEventMeasure g M
    · exact
        (averaged_prefix_measurable.mul
          (hf.comp measurable_fst)).aestronglyMeasurable
    · apply Filter.Eventually.of_forall
      intro z
      change ‖averagedPrefixObservable z * f z.1‖ ≤ M
      rw [Real.norm_eq_abs, abs_mul,
        abs_of_nonneg (averaged_prefix_bounds z).1]
      calc
        _ ≤ 1 * |f z.1| :=
          mul_le_mul_of_nonneg_right
            (averaged_prefix_bounds z).2 (abs_nonneg _)
        _ ≤ M := by simpa using hM z.1
  change
    (∫ z, g z ∂(Chronos.FourEvent.uniform.prod
      prefixTripleMeasure)) =
    ∫ x, physicalAveragedInfluence x * f x
      ∂Chronos.FourEvent.uniform
  have hi' : Integrable g
      (Chronos.FourEvent.uniform.prod
        prefixTripleMeasure) := hi
  rw [integral_prod g hi']
  apply integral_congr_ae
  apply Filter.Eventually.of_forall
  intro x
  change
    (∫ y, averagedPrefixObservable (x, y) * f x
      ∂prefixTripleMeasure) =
    physicalAveragedInfluence x * f x
  rw [integral_mul_const]
  rfl

end

end ChronosFinite.Perturbation
