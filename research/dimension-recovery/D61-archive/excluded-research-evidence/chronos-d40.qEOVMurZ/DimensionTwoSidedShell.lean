import DimensionPhysicalShell

noncomputable section

open MeasureTheory MeasureTheory.Measure Set
open scoped ENNReal

namespace Chronos.DimensionTwoSidedShell

open Chronos.DimensionPairContraction
open Chronos.DimensionDiamondContraction
open Chronos.DimensionStrictShell
open Chronos.DimensionPhysicalShell
open Chronos.GeneralDirectedMotifs
open Chronos.MinkowskiDiamond
open Chronos.DimensionMoments (R R_pos)

variable {E : Type*}
    [NormedAddCommGroup E]
    [InnerProductSpace ℝ E]
    [FiniteDimensional ℝ E]
    [ProperSpace E]
    [MeasurableSpace E]
    [BorelSpace E]
    [Nontrivial E]

variable (μ : Measure E) [μ.IsAddHaarMeasure]

theorem general_strict_contraction
    (τ : Measure (ℝ × ℝ)) (c ρ : ℝ)
    (h₀ : 0 ≤ ρ) (h₁ : ρ ≤ 1) :
    ENNReal.ofReal (ρ ^ Module.finrank ℝ E) *
      (τ.prod (μ.prod μ)) (strictRegion c) ≤
        (τ.prod (μ.prod μ)) (strictRegion (ρ*c)) := by
  rw [strict_region_volume μ τ c,
      strict_region_volume μ τ (ρ*c)]
  rw [Measure.prod_apply (region_measurable c),
      Measure.prod_apply (region_measurable (ρ*c))]
  rw [← lintegral_const_mul _
    (measurable_measure_prodMk_left
      (ν := μ.prod μ) (region_measurable c))]
  apply lintegral_mono
  intro t
  change
    ENNReal.ofReal (ρ ^ Module.finrank ℝ E) *
      (μ.prod μ) (Prod.mk t ⁻¹' region c) ≤
        (μ.prod μ) (Prod.mk t ⁻¹' region (ρ*c))
  simp only [time_section]
  simpa only [mul_assoc] using pair_contraction μ
    (radius t.1) (radius t.2)
    (c * |t.2-t.1|) ρ h₀ h₁

theorem general_physical_contraction
    (c ρ : ℝ) (h₀ : 0 ≤ ρ) (h₁ : ρ ≤ 1) :
    ENNReal.ofReal (ρ ^ Module.finrank ℝ E) *
      ((eventLaw μ).prod (eventLaw μ)) (pairTest c) ≤
        ((eventLaw μ).prod (eventLaw μ)) (pairTest (ρ*c)) := by
  rw [event_pair_formula μ c,event_pair_formula μ (ρ*c)]
  have h := general_strict_contraction μ
    ((volume : Measure ℝ).prod volume) c ρ h₀ h₁
  calc
    _ = (normalization μ * normalization μ) *
      (ENNReal.ofReal (ρ ^ Module.finrank ℝ E) *
        (((volume : Measure ℝ).prod volume).prod
          (μ.prod μ)) (strictRegion c)) := by
      ac_rfl
    _ ≤ _ := mul_le_mul_left' h _

def directed : Set ((ℝ × E) × (ℝ × E)) :=
  {z | precedes z.1 z.2}

theorem directed_measurable :
    MeasurableSet (directed (E := E)) := by
  unfold directed precedes
  exact measurableSet_lt (by fun_prop) (by fun_prop)

theorem directed_mass
    (n : ℕ) (hdim : Module.finrank ℝ E = n+1) :
    ((eventLaw μ).prod (eventLaw μ)) directed =
      ENNReal.ofReal (R ((n+2 : ℕ) : ℝ) / 2) := by
  classical
  have h := directed_edge_exact μ n hdim
  have he :
      edgeIndicator (E := E) =
        directed.indicator
          (fun _ : (ℝ × E) × (ℝ × E) => (1 : ℝ≥0∞)) := by
    funext z
    by_cases hz : precedes z.1 z.2 <;>
      simp [edgeIndicator,directed,hz,Set.indicator_apply]
  rw [he,lintegral_indicator directed_measurable,
      lintegral_const,one_mul,Measure.restrict_apply_univ] at h
  exact h

theorem comparable_split :
    pairTest (E := E) 1 =
      directed ∪ (Prod.swap ⁻¹' directed) := by
  ext z
  change
    (‖z.2.2-z.1.2‖ < 1 * |z.2.1-z.1.1|) ↔
      (‖z.2.2-z.1.2‖ < z.2.1-z.1.1 ∨
       ‖z.1.2-z.2.2‖ < z.1.1-z.2.1)
  rw [one_mul,norm_sub_rev z.1.2 z.2.2]
  by_cases ht : 0 ≤ z.2.1-z.1.1
  · rw [abs_of_nonneg ht]
    constructor
    · exact Or.inl
    · intro h
      rcases h with h | h
      · exact h
      · linarith [norm_nonneg (z.2.2-z.1.2)]
  · rw [abs_of_neg (lt_of_not_ge ht)]
    constructor
    · intro h
      exact Or.inr (by linarith)
    · intro h
      rcases h with h | h
      · linarith [norm_nonneg (z.2.2-z.1.2)]
      · linarith

theorem directed_disjoint :
    Disjoint (directed (E := E))
      (Prod.swap ⁻¹' directed) := by
  apply Set.disjoint_left.mpr
  intro z hz hw
  change ‖z.2.2-z.1.2‖ < z.2.1-z.1.1 at hz
  change ‖z.1.2-z.2.2‖ < z.1.1-z.2.1 at hw
  rw [norm_sub_rev z.1.2 z.2.2] at hw
  linarith [norm_nonneg (z.2.2-z.1.2)]

theorem comparability_mass
    (n : ℕ) (hdim : Module.finrank ℝ E = n+1) :
    ((eventLaw μ).prod (eventLaw μ)) (pairTest 1) =
      ENNReal.ofReal (R ((n+2 : ℕ) : ℝ)) := by
  letI : IsProbabilityMeasure (eventLaw μ) :=
    eventLaw_probability μ
  let ν := eventLaw μ
  have hp :
      MeasurePreserving
        (Prod.swap : (ℝ × E) × (ℝ × E) → (ℝ × E) × (ℝ × E))
        (ν.prod ν) (ν.prod ν) :=
    Measure.measurePreserving_swap
  have hm := hp.measure_preimage
    (directed_measurable (E := E)).nullMeasurableSet
  have hs : MeasurableSet
      ((Prod.swap : (ℝ × E) × (ℝ × E) → _) ⁻¹' directed) :=
    hp.measurable directed_measurable
  change (ν.prod ν) (pairTest 1) = _
  rw [comparable_split,measure_union directed_disjoint hs,hm]
  change
    ((eventLaw μ).prod (eventLaw μ)) directed +
      ((eventLaw μ).prod (eventLaw μ)) directed = _
  rw [directed_mass μ n hdim]
  have hn : 0 ≤ R ((n+2 : ℕ) : ℝ) / 2 :=
    div_nonneg (R_pos _ (by positivity)).le (by norm_num)
  rw [← ENNReal.ofReal_add hn hn]
  congr 1
  ring

theorem physical_shell_R
    (n : ℕ) (hdim : Module.finrank ℝ E = n+1)
    (ρ : ℝ) (h₀ : 0 ≤ ρ) (h₁ : ρ ≤ 1) :
    (((eventLaw μ).prod (eventLaw μ))
      (pairTest 1 \ pairTest ρ)).toReal ≤
        (1 - ρ ^ (n+1)) * R ((n+2 : ℕ) : ℝ) := by
  have h := physical_shell_real μ ρ h₀ h₁
  rw [comparability_mass μ n hdim,
      ENNReal.toReal_ofReal (R_pos _ (by positivity)).le,
      hdim] at h
  exact h

theorem pairTest_mono
    (c e : ℝ) (h : c ≤ e) :
    pairTest (E := E) c ⊆ pairTest e := by
  intro z hz
  change ‖z.2.2-z.1.2‖ < c * |z.2.1-z.1.1| at hz
  change ‖z.2.2-z.1.2‖ < e * |z.2.1-z.1.1|
  exact hz.trans_le
    (mul_le_mul_of_nonneg_right h (abs_nonneg _))

theorem expanded_shell
    (ρ : ℝ) (h₀ : 0 < ρ) (h₁ : ρ ≤ 1) :
    (((eventLaw μ).prod (eventLaw μ))
      (pairTest ρ⁻¹ \ pairTest 1)).toReal ≤
        ((1 - ρ ^ Module.finrank ℝ E) /
          ρ ^ Module.finrank ℝ E) *
        (((eventLaw μ).prod (eventLaw μ)) (pairTest 1)).toReal := by
  letI : IsProbabilityMeasure (eventLaw μ) :=
    eventLaw_probability μ
  let ν := (eventLaw μ).prod (eventLaw μ)
  let k := Module.finrank ℝ E
  have hp : 0 < ρ^k := pow_pos h₀ _
  have hc := general_physical_contraction μ ρ⁻¹ ρ h₀.le h₁
  rw [mul_inv_cancel₀ h₀.ne'] at hc
  have hr := ENNReal.toReal_mono (measure_ne_top _ _) hc
  rw [ENNReal.toReal_mul,
      ENNReal.toReal_ofReal (pow_nonneg h₀.le _)] at hr
  have hout :
      (ν (pairTest ρ⁻¹)).toReal ≤
        (ν (pairTest 1)).toReal / ρ^k := by
    apply (le_div_iff₀ hp).2
    simpa only [ν,k,mul_comm] using hr
  have hρinv : 1 ≤ ρ⁻¹ := by
    rw [← one_div]
    exact (le_div_iff₀ h₀).2 (by simpa using h₁)
  have hs := pairTest_mono (E := E) 1 ρ⁻¹ hρinv
  have hsplit :=
    measure_diff_add_inter
      (μ := ν)
      (pairTest (E := E) ρ⁻¹)
      (pairTest_measurable 1)
  rw [Set.inter_eq_right.mpr hs] at hsplit
  have he := congrArg ENNReal.toReal hsplit
  rw [ENNReal.toReal_add
    (measure_ne_top _ _) (measure_ne_top _ _)] at he
  change
    (ν (pairTest ρ⁻¹ \ pairTest 1)).toReal ≤
      ((1 - ρ^k) / ρ^k) * (ν (pairTest 1)).toReal
  calc
    _ ≤ (ν (pairTest 1)).toReal / ρ^k -
        (ν (pairTest 1)).toReal := by
      linarith only [he,hout]
    _ = _ := by
      field_simp [ne_of_gt hp]
      <;> ring

end Chronos.DimensionTwoSidedShell

#print axioms Chronos.DimensionTwoSidedShell.general_strict_contraction
#print axioms Chronos.DimensionTwoSidedShell.general_physical_contraction
#print axioms Chronos.DimensionTwoSidedShell.directed_measurable
#print axioms Chronos.DimensionTwoSidedShell.directed_mass
#print axioms Chronos.DimensionTwoSidedShell.comparable_split
#print axioms Chronos.DimensionTwoSidedShell.directed_disjoint
#print axioms Chronos.DimensionTwoSidedShell.comparability_mass
#print axioms Chronos.DimensionTwoSidedShell.physical_shell_R
#print axioms Chronos.DimensionTwoSidedShell.pairTest_mono
#print axioms Chronos.DimensionTwoSidedShell.expanded_shell
