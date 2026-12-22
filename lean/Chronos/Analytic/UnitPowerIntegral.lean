import Chronos.Analytic.DiagonalSeries
import Mathlib.MeasureTheory.Integral.Prod
import Mathlib.Analysis.SpecialFunctions.Integrals.Basic

open MeasureTheory Set Filter
open scoped BigOperators Topology

namespace ChronosAnalytic

noncomputable def unitIntervalMeasure : Measure ℝ :=
  volume.restrict (Ioc (0 : ℝ) 1)

theorem unit_power_integral (n : ℕ) :
    (∫ x : ℝ, x ^ n ∂unitIntervalMeasure) =
      1 / ((n : ℝ) + 1) := by
  unfold unitIntervalMeasure
  rw [← intervalIntegral.integral_of_le
    (by norm_num : (0 : ℝ) ≤ 1)]
  rw [integral_pow]
  simp

end ChronosAnalytic

#print axioms ChronosAnalytic.unit_power_integral
