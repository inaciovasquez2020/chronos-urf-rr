import DimensionPairContraction

noncomputable section

open Set MeasureTheory MeasureTheory.Measure
open scoped ENNReal

namespace Chronos.DimensionDiamondContraction

open Chronos.DimensionPairContraction

variable {E : Type*}
    [NormedAddCommGroup E]
    [NormedSpace ℝ E]
    [FiniteDimensional ℝ E]
    [MeasurableSpace E]
    [BorelSpace E]

def radius (t : ℝ) : ℝ :=
  min t (1 - t)

def region (c : ℝ) : Set ((ℝ × ℝ) × (E × E)) :=
  {z |
    ‖z.2.1‖ ≤ radius z.1.1 ∧
    ‖z.2.2‖ ≤ radius z.1.2 ∧
    ‖z.2.2 - z.2.1‖ ≤ c * |z.1.2 - z.1.1|}

theorem region_measurable (c : ℝ) :
    MeasurableSet (region (E := E) c) := by
  have h₁ :
      Continuous (fun z : (ℝ × ℝ) × (E × E) => ‖z.2.1‖) := by
    fun_prop
  have h₂ :
      Continuous (fun z : (ℝ × ℝ) × (E × E) => ‖z.2.2‖) := by
    fun_prop
  have h₃ :
      Continuous (fun z : (ℝ × ℝ) × (E × E) =>
        ‖z.2.2 - z.2.1‖) := by
    fun_prop
  have h₄ :
      Continuous (fun z : (ℝ × ℝ) × (E × E) =>
        radius z.1.1) := by
    unfold radius
    fun_prop
  have h₅ :
      Continuous (fun z : (ℝ × ℝ) × (E × E) =>
        radius z.1.2) := by
    unfold radius
    fun_prop
  have h₆ :
      Continuous (fun z : (ℝ × ℝ) × (E × E) =>
        c * |z.1.2 - z.1.1|) := by
    fun_prop
  exact (isClosed_le h₁ h₄).measurableSet.inter
    ((isClosed_le h₂ h₅).measurableSet.inter
      (isClosed_le h₃ h₆).measurableSet)

theorem time_section (c : ℝ) (t : ℝ × ℝ) :
    Prod.mk t ⁻¹' region (E := E) c =
      pairs (radius t.1) (radius t.2)
        (c * |t.2 - t.1|) := by
  rfl

theorem region_subset (ρ : ℝ) (hρ : ρ ≤ 1) :
    region (E := E) ρ ⊆ region 1 := by
  intro z hz
  change
    ‖z.2.1‖ ≤ radius z.1.1 ∧
    ‖z.2.2‖ ≤ radius z.1.2 ∧
    ‖z.2.2 - z.2.1‖ ≤ ρ * |z.1.2 - z.1.1| at hz
  change
    ‖z.2.1‖ ≤ radius z.1.1 ∧
    ‖z.2.2‖ ≤ radius z.1.2 ∧
    ‖z.2.2 - z.2.1‖ ≤ 1 * |z.1.2 - z.1.1|
  exact ⟨hz.1, hz.2.1,
    hz.2.2.trans
      (mul_le_mul_of_nonneg_right hρ (abs_nonneg _))⟩

variable (μ : Measure E) [μ.IsAddHaarMeasure] [SFinite μ]
variable (τ : Measure (ℝ × ℝ))

theorem diamond_contraction
    (ρ : ℝ) (hρ₀ : 0 ≤ ρ) (hρ₁ : ρ ≤ 1) :
    ENNReal.ofReal (ρ ^ Module.finrank ℝ E) *
        (τ.prod (μ.prod μ)) (region 1) ≤
      (τ.prod (μ.prod μ)) (region ρ) := by
  rw [Measure.prod_apply (region_measurable 1),
      Measure.prod_apply (region_measurable ρ)]
  rw [← lintegral_const_mul _
    (measurable_measure_prodMk_left
      (ν := μ.prod μ) (region_measurable 1))]
  apply lintegral_mono
  intro t
  change
    ENNReal.ofReal (ρ ^ Module.finrank ℝ E) *
      (μ.prod μ) (Prod.mk t ⁻¹' region 1) ≤
    (μ.prod μ) (Prod.mk t ⁻¹' region ρ)
  simp only [time_section, one_mul]
  exact pair_contraction μ
    (radius t.1) (radius t.2)
    |t.2 - t.1| ρ hρ₀ hρ₁

theorem diamond_shell_additive
    (ρ : ℝ) (hρ₀ : 0 ≤ ρ) (hρ₁ : ρ ≤ 1) :
    (τ.prod (μ.prod μ)) (region 1 \ region ρ) +
      ENNReal.ofReal (ρ ^ Module.finrank ℝ E) *
        (τ.prod (μ.prod μ)) (region 1) ≤
      (τ.prod (μ.prod μ)) (region 1) := by
  have hc := diamond_contraction μ τ ρ hρ₀ hρ₁
  have hs := region_subset (E := E) ρ hρ₁
  have hsplit :=
    measure_diff_add_inter
      (μ := τ.prod (μ.prod μ))
      (region (E := E) 1)
      (region_measurable ρ)
  rw [Set.inter_eq_right.mpr hs] at hsplit
  exact (add_le_add (le_refl _) hc).trans_eq hsplit

theorem diamond_shell_real
    (ρ : ℝ) (hρ₀ : 0 ≤ ρ) (hρ₁ : ρ ≤ 1)
    (hfin : (τ.prod (μ.prod μ)) (region 1) ≠ ⊤) :
    ((τ.prod (μ.prod μ)) (region 1 \ region ρ)).toReal ≤
      (1 - ρ ^ Module.finrank ℝ E) *
        ((τ.prod (μ.prod μ)) (region 1)).toReal := by
  have h :=
    diamond_shell_additive μ τ ρ hρ₀ hρ₁
  have hs :
      (τ.prod (μ.prod μ)) (region 1 \ region ρ) ≠ ⊤ := by
    exact ne_top_of_le_ne_top hfin
      (measure_mono Set.diff_subset)
  have hp :
      ENNReal.ofReal (ρ ^ Module.finrank ℝ E) *
        (τ.prod (μ.prod μ)) (region 1) ≠ ⊤ :=
    ENNReal.mul_ne_top ENNReal.ofReal_ne_top hfin
  have hh := ENNReal.toReal_mono hfin h
  rw [ENNReal.toReal_add hs hp,
      ENNReal.toReal_mul,
      ENNReal.toReal_ofReal (pow_nonneg hρ₀ _)] at hh
  linarith only [hh]

theorem normalized_shell
    (ρ Z : ℝ)
    (hρ₀ : 0 ≤ ρ) (hρ₁ : ρ ≤ 1)
    (hZ : 0 < Z)
    (hfin : (τ.prod (μ.prod μ)) (region 1) ≠ ⊤) :
    ((τ.prod (μ.prod μ)) (region 1 \ region ρ)).toReal / Z ≤
      (1 - ρ ^ Module.finrank ℝ E) *
        (((τ.prod (μ.prod μ)) (region 1)).toReal / Z) := by
  rw [← mul_div_assoc]
  exact div_le_div_of_nonneg_right
    (diamond_shell_real μ τ ρ hρ₀ hρ₁ hfin) hZ.le

end Chronos.DimensionDiamondContraction

#print axioms Chronos.DimensionDiamondContraction.region_measurable
#print axioms Chronos.DimensionDiamondContraction.time_section
#print axioms Chronos.DimensionDiamondContraction.region_subset
#print axioms Chronos.DimensionDiamondContraction.diamond_contraction
#print axioms Chronos.DimensionDiamondContraction.diamond_shell_additive
#print axioms Chronos.DimensionDiamondContraction.diamond_shell_real
#print axioms Chronos.DimensionDiamondContraction.normalized_shell
