import Chronos.Analytic.OpenSquareAE

open MeasureTheory Set Filter
open scoped BigOperators Topology

namespace ChronosAnalytic

theorem square_power_integrable (m n : ℕ) :
    Integrable
      (fun z : ℝ × ℝ => z.1 ^ m * z.2 ^ n)
      unitSquareMeasure := by
  letI : IsFiniteMeasure unitIntervalMeasure := by
    unfold unitIntervalMeasure
    infer_instance
  letI : IsFiniteMeasure unitSquareMeasure := by
    unfold unitSquareMeasure
    infer_instance
  have hc :
      Integrable (fun _ : ℝ × ℝ => (1 : ℝ))
        unitSquareMeasure :=
    integrable_const 1
  have hm :
      Measurable
        (fun z : ℝ × ℝ => z.1 ^ m * z.2 ^ n) := by
    fun_prop
  apply hc.mono' hm.aestronglyMeasurable
  filter_upwards [unitSquare_ae_open] with z hz
  have hx0 : 0 ≤ z.1 := le_of_lt hz.1.1
  have hy0 : 0 ≤ z.2 := le_of_lt hz.2.1
  have hx1 : z.1 ≤ 1 := le_of_lt hz.1.2
  have hy1 : z.2 ≤ 1 := le_of_lt hz.2.2
  have hxm : z.1 ^ m ≤ 1 :=
    pow_le_one₀ hx0 hx1
  have hyn : z.2 ^ n ≤ 1 :=
    pow_le_one₀ hy0 hy1
  rw [Real.norm_eq_abs, abs_of_nonneg
    (mul_nonneg (pow_nonneg hx0 m)
      (pow_nonneg hy0 n))]
  exact mul_le_one₀ hxm
    (pow_nonneg hy0 n) hyn

end ChronosAnalytic

#print axioms ChronosAnalytic.square_power_integrable
