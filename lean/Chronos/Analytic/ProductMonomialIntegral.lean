import Chronos.Analytic.UnitPowerIntegral

open MeasureTheory Set Filter
open scoped BigOperators Topology

namespace ChronosAnalytic

noncomputable def unitSquareMeasure :
    Measure (ℝ × ℝ) :=
  unitIntervalMeasure.prod unitIntervalMeasure

theorem product_power_integral (m n : ℕ) :
    (∫ z : ℝ × ℝ,
      z.1 ^ m * z.2 ^ n ∂unitSquareMeasure) =
      (1 / ((m : ℝ) + 1)) *
      (1 / ((n : ℝ) + 1)) := by
  letI : SFinite unitIntervalMeasure := by
    unfold unitIntervalMeasure
    infer_instance
  unfold unitSquareMeasure
  rw [integral_prod_mul
    (fun x : ℝ => x ^ m)
    (fun y : ℝ => y ^ n)]
  rw [unit_power_integral, unit_power_integral]

theorem product_monomialTerm_integral
    (m n j : ℕ) :
    (∫ z : ℝ × ℝ,
      z.1 ^ (m + j) * z.2 ^ (n + j)
      ∂unitSquareMeasure) =
      monomialTerm m n j := by
  rw [product_power_integral]
  unfold monomialTerm
  push_cast
  have hm : (m : ℝ) + (j : ℝ) + 1 ≠ 0 := by positivity
  have hn : (n : ℝ) + (j : ℝ) + 1 ≠ 0 := by positivity
  field_simp [hm, hn] <;> ring

end ChronosAnalytic

#print axioms ChronosAnalytic.product_power_integral
#print axioms ChronosAnalytic.product_monomialTerm_integral
