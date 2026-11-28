import Mathlib.Analysis.SpecialFunctions.Integrals.Basic
import Mathlib.Tactic

open MeasureTheory Set
open scoped Interval

namespace Chronos.CosmologyBridge.Continuum

/-- Elementary ramp integral, the next isolated continuum verification gate. -/
theorem integral_positivePart (u v : ℝ) (huv : u ≤ v) :
    (∫ t in u..v, max t 0) = ((max v 0)^2 - (max u 0)^2) / 2 := by
  have nonpos (x y : ℝ) (hxy : x ≤ y) (hy : y ≤ 0) :
      (∫ t in x..y, max t 0) = 0 := by
    calc
      (∫ t in x..y, max t 0) = ∫ _t in x..y, (0 : ℝ) := by
        apply intervalIntegral.integral_congr
        intro t ht
        rw [uIcc_of_le hxy] at ht
        exact max_eq_right (ht.2.trans hy)
      _ = 0 := by simp
  have nonneg (x y : ℝ) (hxy : x ≤ y) (hx : 0 ≤ x) :
      (∫ t in x..y, max t 0) = (y^2 - x^2)/2 := by
    calc
      (∫ t in x..y, max t 0) = ∫ t in x..y, t := by
        apply intervalIntegral.integral_congr
        intro t ht
        rw [uIcc_of_le hxy] at ht
        exact max_eq_left (hx.trans ht.1)
      _ = _ := integral_id
  by_cases hv : v ≤ 0
  · rw [nonpos u v huv hv, max_eq_right hv, max_eq_right (huv.trans hv)]
    ring
  · by_cases hu : 0 ≤ u
    · rw [nonneg u v huv hu, max_eq_left (hu.trans huv), max_eq_left hu]
    · have hu0 : u ≤ 0 := le_of_not_ge hu
      have hv0 : 0 ≤ v := le_of_not_ge hv
      have hc : Continuous (fun t : ℝ => max t 0) := continuous_id.max continuous_const
      rw [← intervalIntegral.integral_add_adjacent_intervals
        (hc.intervalIntegrable u 0) (hc.intervalIntegrable 0 v),
        nonpos u 0 hu0 le_rfl, nonneg 0 v hv0 le_rfl,
        max_eq_left hv0, max_eq_right hu0]
      ring

#print axioms integral_positivePart

end Chronos.CosmologyBridge.Continuum
