import Mathlib.Probability.Moments.Variance
import Mathlib.Probability.Independence.Basic
import Mathlib.MeasureTheory.Measure.Prod
import Mathlib.Tactic.Positivity
import Mathlib.Tactic.Ring
import Mathlib.Tactic.Linarith
import Mathlib.Tactic.FieldSimp

open MeasureTheory ProbabilityTheory
open scoped ENNReal BigOperators ProbabilityTheory
noncomputable section
namespace Chronos.ContinuumCertificate

/-- Independent probes on a genuine finite product probability space.
The variance bound holds for every measurable [0,1]-valued observable. -/
theorem iid_probe_centered_moment {β : Type*} [MeasurableSpace β]
    (ν : Measure β) [IsProbabilityMeasure ν] (r : ℕ) (hr : 0 < r)
    (g : β → ℝ) (hm : Measurable g) (hb : ∀ y, g y ∈ Set.Icc (0 : ℝ) 1) :
    (∫⁻ z : Fin r → β, ENNReal.ofReal
      (((∑ i, g (z i)) / (r : ℝ) - ∫ y, g y ∂ν)^2)
      ∂Measure.pi (fun _ : Fin r => ν)) ≤ ENNReal.ofReal (1/(4*(r : ℝ))) := by
  classical
  let ρ : Measure (Fin r → β) := Measure.pi (fun _ : Fin r => ν)
  let X : Fin r → (Fin r → β) → ℝ := fun i z => g (z i)
  let Y : (Fin r → β) → ℝ := fun z => (∑ i, X i z) / (r : ℝ)
  have hrR : (0 : ℝ) < r := by exact_mod_cast hr
  have hXm : ∀ i, Measurable (X i) := fun i => hm.comp (measurable_pi_apply i)
  have hXL : ∀ i, MemLp (X i) 2 ρ := by
    intro i
    apply MemLp.of_bound (hXm i).aestronglyMeasurable 1
    exact ae_of_all _ (fun z => by rw [Real.norm_eq_abs, abs_of_nonneg (hb (z i)).1]; exact (hb (z i)).2)
  have hInd : iIndepFun X ρ := by
    exact iIndepFun_pi (μ := fun _ : Fin r => ν) (X := fun _ : Fin r => g) (fun _ => hm.aemeasurable)
  have hmean : ∀ i, (∫ z, X i z ∂ρ) = ∫ y, g y ∂ν := by
    intro i
    have hmap := (measurePreserving_eval (μ := fun _ : Fin r => ν) i).map_eq
    have h := integral_map (μ := ρ) (φ := Function.eval i) (f := g) (measurable_pi_apply i).aemeasurable hm.aestronglyMeasurable
    rw [show Measure.map (Function.eval i) ρ = ν from hmap] at h
    exact h.symm
  have hvar : ∀ i, variance (X i) ρ ≤ 1/4 := by
    intro i
    have h := variance_le_sq_of_bounded (μ := ρ) (X := X i) (a := 0) (b := 1)
      (ae_of_all _ (fun z => hb (z i))) (hXm i).aemeasurable
    norm_num at h
    exact h
  have hsum : variance (fun z => ∑ i, X i z) ρ = ∑ i, variance (X i) ρ := by
    have heq : (∑ i : Fin r, X i) = (fun z => ∑ i, X i z) := by
      funext z
      simp only [Finset.sum_apply]
    rw [← heq]
    exact IndepFun.variance_sum (μ := ρ) (X := X) (s := Finset.univ)
      (fun i _ => hXL i) (fun i _ j _ hij => hInd.indepFun hij)
  have hYmean : (∫ z, Y z ∂ρ) = ∫ y, g y ∂ν := by
    change (∫ z, (∑ i, X i z) / (r : ℝ) ∂ρ) = _
    simp_rw [div_eq_mul_inv]
    rw [integral_mul_const, integral_finset_sum Finset.univ (fun i _ => (hXL i).integrable (by norm_num))]
    simp_rw [hmean]
    simp only [Finset.sum_const, Finset.card_univ, Fintype.card_fin, nsmul_eq_mul]
    field_simp [ne_of_gt hrR]
  have hYm : Measurable Y := by
    dsimp [Y]
    fun_prop
  have hYb : ∀ z, Y z ∈ Set.Icc (0 : ℝ) 1 := by
    intro z
    constructor
    · exact div_nonneg (Finset.sum_nonneg (fun i _ => (hb (z i)).1)) hrR.le
    · apply (div_le_iff₀ hrR).2
      calc
        (∑ i, X i z) ≤ ∑ _i : Fin r, (1 : ℝ) := Finset.sum_le_sum (fun i _ => (hb (z i)).2)
        _ = 1 * (r : ℝ) := by simp
  have hYL : MemLp Y 2 ρ := by
    apply MemLp.of_bound hYm.aestronglyMeasurable 1
    exact ae_of_all _ (fun z => by rw [Real.norm_eq_abs, abs_of_nonneg (hYb z).1]; exact (hYb z).2)
  have hYvar : variance Y ρ ≤ 1/(4*(r : ℝ)) := by
    have hS : (∑ i, variance (X i) ρ) ≤ (r : ℝ)/4 := by
      calc
        _ ≤ ∑ _i : Fin r, (1/4 : ℝ) := Finset.sum_le_sum (fun i _ => hvar i)
        _ = _ := by simp [div_eq_mul_inv]
    have he : variance Y ρ = ((r : ℝ)⁻¹)^2 * variance (fun z => ∑ i, X i z) ρ := by
      have heq : Y = fun z => (r : ℝ)⁻¹ * ∑ i, X i z := by
        funext z
        simp [Y, div_eq_mul_inv, mul_comm]
      rw [heq, variance_const_mul]
    rw [he, hsum]
    calc
      _ ≤ ((r : ℝ)⁻¹)^2 * ((r : ℝ)/4) := mul_le_mul_of_nonneg_left hS (sq_nonneg _)
      _ = _ := by field_simp [ne_of_gt hrR]
  change (∫⁻ z, ENNReal.ofReal ((Y z - ∫ y, g y ∂ν)^2) ∂ρ) ≤ _
  rw [← hYmean, ← evariance_eq_lintegral_ofReal, ← hYL.ofReal_variance_eq]
  exact ENNReal.ofReal_le_ofReal hYvar

/-- Integrate a uniform conditional bound over random endpoints. The probes
are sampled independently of the endpoints, with law Measure.pi. -/
theorem conditional_iid_probe_moment {α β : Type*} [MeasurableSpace α] [MeasurableSpace β]
    (μ : Measure α) (ν : Measure β) [IsProbabilityMeasure μ] [IsProbabilityMeasure ν]
    (r : ℕ) (hr : 0 < r) (g : α × β → ℝ) (hm : Measurable g)
    (hb : ∀ z, g z ∈ Set.Icc (0 : ℝ) 1)
    (hjoint : Measurable (fun z : α × (Fin r → β) => ENNReal.ofReal
      (((∑ i, g (z.1,z.2 i)) / (r : ℝ) - ∫ y, g (z.1,y) ∂ν)^2))) :
    (∫⁻ z : α × (Fin r → β), ENNReal.ofReal
      (((∑ i, g (z.1,z.2 i)) / (r : ℝ) - ∫ y, g (z.1,y) ∂ν)^2)
      ∂μ.prod (Measure.pi (fun _ : Fin r => ν))) ≤ ENNReal.ofReal (1/(4*(r : ℝ))) := by
  rw [lintegral_prod _ hjoint.aemeasurable]
  calc
    _ ≤ ∫⁻ _x : α, ENNReal.ofReal (1/(4*(r : ℝ))) ∂μ := by
      apply lintegral_mono
      intro x
      exact iid_probe_centered_moment ν r hr (fun y => g (x,y))
        (hm.comp measurable_prodMk_left) (fun y => hb (x,y))
    _ = _ := by simp

end Chronos.ContinuumCertificate
#print axioms Chronos.ContinuumCertificate.iid_probe_centered_moment
#print axioms Chronos.ContinuumCertificate.conditional_iid_probe_moment
