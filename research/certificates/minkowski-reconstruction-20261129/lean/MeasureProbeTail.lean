import Mathlib.MeasureTheory.Integral.Lebesgue.Markov
import Mathlib.Data.Real.Basic
import Mathlib.Algebra.Order.Ring.Abs
import Mathlib.Tactic.Linarith
import Mathlib.Tactic.Ring

open MeasureTheory
open scoped ENNReal BigOperators
noncomputable section
namespace Chronos.ContinuumCertificate

/-- A squared-moment Markov bound on an arbitrary measurable space. -/
theorem squared_probe_markov {Ω : Type*} [MeasurableSpace Ω]
    (μ : Measure Ω) (e : Ω → ℝ) (t V : ℝ) (ht : 0 < t)
    (hm : AEMeasurable (fun x => ENNReal.ofReal ((e x)^2)) μ)
    (hV : (∫⁻ x, ENNReal.ofReal ((e x)^2) ∂μ) ≤ ENNReal.ofReal V) :
    μ {x | t < |e x|} ≤ ENNReal.ofReal (V/t^2) := by
  have ht2 : 0 < t^2 := pow_pos ht _
  have h0 : ENNReal.ofReal (t^2) ≠ 0 := by
    rw [ne_eq, ENNReal.ofReal_eq_zero]
    exact not_le.mpr ht2
  calc
    _ ≤ μ {x | ENNReal.ofReal (t^2) ≤ ENNReal.ofReal ((e x)^2)} := by
      apply measure_mono
      intro x hx
      have hx' : t < |e x| := hx
      have hh := mul_le_mul hx'.le hx'.le ht.le (abs_nonneg (e x))
      apply ENNReal.ofReal_le_ofReal
      simpa only [← pow_two, sq_abs] using hh
    _ ≤ (∫⁻ x, ENNReal.ofReal ((e x)^2) ∂μ) / ENNReal.ofReal (t^2) :=
      meas_ge_le_lintegral_div hm h0 ENNReal.ofReal_ne_top
    _ ≤ ENNReal.ofReal V / ENNReal.ofReal (t^2) :=
      ENNReal.div_le_div_right hV _
    _ = _ := (ENNReal.ofReal_div_of_pos ht2).symm

/-- The joint bad-event estimate on an actual measure space. The coupling
    measure, mismatch-mass and centered moment hypotheses must be supplied
    by the finite-pattern lifting and conditional sampling constructions. -/
theorem joint_measure_probe_tail {Ω ι : Type*} [MeasurableSpace Ω] [Fintype ι]
    (μ : Measure Ω) (D : Set Ω) (v u e f : Ω → ι → ℝ)
    (bias t r : ℝ) (δ : ℝ≥0∞) (ht : 0 < t) (hr : 0 < r)
    (hD : μ D ≤ δ)
    (hbridge : ∀ x i, x ∉ D → |v x i-u x i| ≤ bias+|e x i|+|f x i|)
    (hmE : ∀ i, AEMeasurable (fun x => ENNReal.ofReal ((e x i)^2)) μ)
    (hmF : ∀ i, AEMeasurable (fun x => ENNReal.ofReal ((f x i)^2)) μ)
    (hvarE : ∀ i, (∫⁻ x, ENNReal.ofReal ((e x i)^2) ∂μ) ≤ ENNReal.ofReal (1/(4*r)))
    (hvarF : ∀ i, (∫⁻ x, ENNReal.ofReal ((f x i)^2) ∂μ) ≤ ENNReal.ofReal (1/(4*r))) :
    μ {x | x ∈ D ∨ ∃ i, 2*t+bias < |v x i-u x i|} ≤
      δ + (Fintype.card ι : ℝ≥0∞) * ENNReal.ofReal (1/(2*r*t^2)) := by
  classical
  let A : ι → Set Ω := fun i => {x | t < |e x i|}
  let B : ι → Set Ω := fun i => {x | t < |f x i|}
  have hsub : {x | x ∈ D ∨ ∃ i, 2*t+bias < |v x i-u x i|} ⊆
      D ∪ (⋃ i, A i ∪ B i) := by
    intro x hx
    by_cases hmem : x ∈ D
    · exact Or.inl hmem
    · right
      rcases hx with h | ⟨i, hi⟩
      · exact (hmem h).elim
      · apply Set.mem_iUnion.2
        refine ⟨i, ?_⟩
        have hb := hbridge x i hmem
        by_cases he : t < |e x i|
        · exact Or.inl he
        · exact Or.inr (show t < |f x i| by linarith [le_of_not_gt he])
  have hc : 0 ≤ (1/(4*r))/t^2 :=
    div_nonneg (div_nonneg (by norm_num) (mul_nonneg (by norm_num) hr.le)) (sq_nonneg t)
  have hpair : ∀ i, μ (A i ∪ B i) ≤ ENNReal.ofReal (1/(2*r*t^2)) := by
    intro i
    calc
      _ ≤ μ (A i) + μ (B i) := measure_union_le _ _
      _ ≤ ENNReal.ofReal ((1/(4*r))/t^2) + ENNReal.ofReal ((1/(4*r))/t^2) :=
        add_le_add (squared_probe_markov μ (fun x => e x i) t _ ht (hmE i) (hvarE i))
          (squared_probe_markov μ (fun x => f x i) t _ ht (hmF i) (hvarF i))
      _ = _ := by
        rw [← ENNReal.ofReal_add hc hc]
        congr 1
        ring
  calc
    _ ≤ μ (D ∪ (⋃ i, A i ∪ B i)) := measure_mono hsub
    _ ≤ μ D + μ (⋃ i, A i ∪ B i) := measure_union_le _ _
    _ ≤ δ + ∑ i, μ (A i ∪ B i) :=
      add_le_add hD (measure_iUnion_fintype_le μ (fun i => A i ∪ B i))
    _ ≤ δ + ∑ _i : ι, ENNReal.ofReal (1/(2*r*t^2)) :=
      add_le_add (le_refl δ) (Finset.sum_le_sum fun i _ => hpair i)
    _ = _ := by simp [nsmul_eq_mul]

end Chronos.ContinuumCertificate

#print axioms Chronos.ContinuumCertificate.squared_probe_markov
#print axioms Chronos.ContinuumCertificate.joint_measure_probe_tail
