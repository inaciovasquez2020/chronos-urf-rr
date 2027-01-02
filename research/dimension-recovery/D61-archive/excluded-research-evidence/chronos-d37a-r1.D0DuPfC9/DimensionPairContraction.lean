import Mathlib.MeasureTheory.Measure.Lebesgue.EqHaar
import Mathlib.MeasureTheory.Measure.Prod
import Mathlib.Tactic

noncomputable section

open Set MeasureTheory MeasureTheory.Measure
open scoped ENNReal

namespace Chronos.DimensionPairContraction

variable {E : Type*}
    [NormedAddCommGroup E]
    [NormedSpace ℝ E]
    [FiniteDimensional ℝ E]
    [MeasurableSpace E]
    [BorelSpace E]

def fiber (x : E) (s u : ℝ) : Set E :=
  {y | ‖y‖ ≤ s ∧ ‖y - x‖ ≤ u}

def pairs (r s u : ℝ) : Set (E × E) :=
  {z | ‖z.1‖ ≤ r ∧
       ‖z.2‖ ≤ s ∧
       ‖z.2 - z.1‖ ≤ u}

theorem pairs_measurable (r s u : ℝ) :
    MeasurableSet (pairs (E := E) r s u) := by
  have h₁ : Continuous (fun z : E × E => ‖z.1‖) := by
    fun_prop
  have h₂ : Continuous (fun z : E × E => ‖z.2‖) := by
    fun_prop
  have h₃ : Continuous (fun z : E × E => ‖z.2 - z.1‖) := by
    fun_prop
  exact (isClosed_le h₁ continuous_const).measurableSet.inter
    ((isClosed_le h₂ continuous_const).measurableSet.inter
      (isClosed_le h₃ continuous_const).measurableSet)

theorem homothety_coordinates
    (x y : E) (ρ : ℝ) :
    AffineMap.homothety x ρ y =
      ρ • y + (1 - ρ) • x := by
  change ρ • (y - x) + x = _
  rw [smul_sub, sub_smul, one_smul]
  abel

theorem homothety_difference
    (x y : E) (ρ : ℝ) :
    AffineMap.homothety x ρ y - x =
      ρ • (y - x) := by
  change ρ • (y - x) + x - x = _
  abel

theorem fiber_image_subset
    (x : E) (s u ρ : ℝ)
    (hρ₀ : 0 ≤ ρ) (hρ₁ : ρ ≤ 1)
    (hx : ‖x‖ ≤ s) :
    AffineMap.homothety x ρ '' fiber x s u ⊆
      fiber x s (ρ * u) := by
  rintro z ⟨y, hy, rfl⟩
  change ‖y‖ ≤ s ∧ ‖y - x‖ ≤ u at hy
  change
    ‖AffineMap.homothety x ρ y‖ ≤ s ∧
    ‖AffineMap.homothety x ρ y - x‖ ≤ ρ * u
  have hγ : 0 ≤ 1 - ρ := sub_nonneg.mpr hρ₁
  constructor
  · rw [homothety_coordinates]
    calc
      ‖ρ • y + (1 - ρ) • x‖
          ≤ ‖ρ • y‖ + ‖(1 - ρ) • x‖ :=
              norm_add_le _ _
      _ = ρ * ‖y‖ + (1 - ρ) * ‖x‖ := by
        simp [norm_smul, Real.norm_eq_abs,
          abs_of_nonneg hρ₀, abs_of_nonneg hγ]
      _ ≤ ρ * s + (1 - ρ) * s := by
        exact add_le_add
          (mul_le_mul_of_nonneg_left hy.1 hρ₀)
          (mul_le_mul_of_nonneg_left hx hγ)
      _ = s := by ring
  · rw [homothety_difference, norm_smul,
      Real.norm_eq_abs, abs_of_nonneg hρ₀]
    exact mul_le_mul_of_nonneg_left hy.2 hρ₀

variable (μ : Measure E) [μ.IsAddHaarMeasure] [SFinite μ]

theorem fiber_contraction
    (x : E) (s u ρ : ℝ)
    (hρ₀ : 0 ≤ ρ) (hρ₁ : ρ ≤ 1)
    (hx : ‖x‖ ≤ s) :
    ENNReal.ofReal (ρ ^ Module.finrank ℝ E) *
        μ (fiber x s u) ≤
      μ (fiber x s (ρ * u)) := by
  calc
    _ = μ (AffineMap.homothety x ρ '' fiber x s u) := by
      symm
      simpa [abs_of_nonneg (pow_nonneg hρ₀ _)] using
        μ.addHaar_image_homothety x ρ (fiber x s u)
    _ ≤ _ := measure_mono
      (fiber_image_subset x s u ρ hρ₀ hρ₁ hx)

theorem pair_contraction_ordered
    (r s u ρ : ℝ)
    (hrs : r ≤ s)
    (hρ₀ : 0 ≤ ρ) (hρ₁ : ρ ≤ 1) :
    ENNReal.ofReal (ρ ^ Module.finrank ℝ E) *
        (μ.prod μ) (pairs r s u) ≤
      (μ.prod μ) (pairs r s (ρ * u)) := by
  rw [Measure.prod_apply (pairs_measurable r s u),
      Measure.prod_apply (pairs_measurable r s (ρ * u))]
  rw [← lintegral_const_mul _
    (measurable_measure_prodMk_left
      (ν := μ) (pairs_measurable r s u))]
  apply lintegral_mono
  intro x
  change ENNReal.ofReal (ρ ^ Module.finrank ℝ E) *
    μ (Prod.mk x ⁻¹' pairs r s u) ≤
    μ (Prod.mk x ⁻¹' pairs r s (ρ * u))
  by_cases hx : ‖x‖ ≤ r
  · have hsection (v : ℝ) :
        Prod.mk x ⁻¹' pairs r s v = fiber x s v := by
      ext y
      simp [pairs, fiber, hx]
    rw [hsection u, hsection (ρ * u)]
    exact fiber_contraction μ x s u ρ hρ₀ hρ₁ (hx.trans hrs)
  · have hsection (v : ℝ) :
        Prod.mk x ⁻¹' pairs r s v = (∅ : Set E) := by
      ext y
      simp [pairs, hx]
    rw [hsection u, hsection (ρ * u)]
    simp

theorem pair_swap
    (r s u : ℝ) :
    (Prod.swap : E × E → E × E) ⁻¹' pairs s r u =
      pairs r s u := by
  ext z
  change
    (‖z.2‖ ≤ s ∧ ‖z.1‖ ≤ r ∧ ‖z.1 - z.2‖ ≤ u) ↔
    (‖z.1‖ ≤ r ∧ ‖z.2‖ ≤ s ∧ ‖z.2 - z.1‖ ≤ u)
  rw [norm_sub_rev z.1 z.2]
  tauto

theorem pair_swap_volume (r s u : ℝ) :
    (μ.prod μ) (pairs r s u) =
      (μ.prod μ) (pairs s r u) := by
  have hswap :
      MeasurePreserving (Prod.swap : E × E → E × E)
        (μ.prod μ) (μ.prod μ) := by
    exact Measure.measurePreserving_swap
  calc
    _ = (μ.prod μ)
        (Prod.swap ⁻¹' pairs s r u) := by
      rw [pair_swap]
    _ = _ := hswap.measure_preimage
      (pairs_measurable s r u).nullMeasurableSet

theorem pair_contraction
    (r s u ρ : ℝ)
    (hρ₀ : 0 ≤ ρ) (hρ₁ : ρ ≤ 1) :
    ENNReal.ofReal (ρ ^ Module.finrank ℝ E) *
        (μ.prod μ) (pairs r s u) ≤
      (μ.prod μ) (pairs r s (ρ * u)) := by
  rcases le_total r s with hrs | hsr
  · exact pair_contraction_ordered μ r s u ρ hrs hρ₀ hρ₁
  · rw [pair_swap_volume μ r s u,
        pair_swap_volume μ r s (ρ * u)]
    exact pair_contraction_ordered μ s r u ρ hsr hρ₀ hρ₁

end Chronos.DimensionPairContraction

#print axioms Chronos.DimensionPairContraction.pairs_measurable
#print axioms Chronos.DimensionPairContraction.homothety_coordinates
#print axioms Chronos.DimensionPairContraction.homothety_difference
#print axioms Chronos.DimensionPairContraction.fiber_image_subset
#print axioms Chronos.DimensionPairContraction.fiber_contraction
#print axioms Chronos.DimensionPairContraction.pair_contraction_ordered
#print axioms Chronos.DimensionPairContraction.pair_swap
#print axioms Chronos.DimensionPairContraction.pair_swap_volume
#print axioms Chronos.DimensionPairContraction.pair_contraction
