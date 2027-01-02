import DimensionMetricScaleInvariant
import Mathlib.Tactic

open Set
open Chronos.DimensionMetricDensity
open Chronos.DimensionMetricCone
open Chronos.DimensionMetricDiamond
open Chronos.DimensionCausalEndpoint

set_option autoImplicit false
set_option maxHeartbeats 3000000

namespace Chronos.DimensionChronologicalScale

noncomputable section

theorem quadratic_form_scale
    {d : ℕ}
    (A : MetricMatrix d)
    (w : Vec d)
    (c : ℝ) :
    quadraticForm (c • A) w =
      c * quadraticForm A w := by
  unfold quadraticForm matrixAction
  simp [Matrix.smul_mulVec, real_inner_smul_left,
    real_inner_smul_right]

theorem metric_timelike_scale
    {n : ℕ}
    (G : (ℝ × Vec n) → MetricMatrix (n+1))
    (c : ℝ)
    (hc : 0 < c)
    (z : ℝ × Vec n)
    (t : ℝ)
    (v : Vec n) :
    metricTimelike (fun x => c • G x) z t v ↔
      metricTimelike G z t v := by
  unfold metricTimelike
  rw [quadratic_form_scale]
  constructor
  · intro h
    by_contra hn
    exact (not_lt_of_ge
      (mul_nonneg hc.le (le_of_not_gt hn))) h
  · intro h
    exact mul_neg_of_pos_of_neg hc h

theorem chart_before_scale
    {n : ℕ}
    (U : Set (ℝ × Vec n))
    (G : (ℝ × Vec n) → MetricMatrix (n+1))
    (c : ℝ)
    (hc : 0 < c)
    (p q : ℝ × Vec n) :
    chartBefore U
      (metricTimelike (fun z => c • G z)) p q ↔
    chartBefore U (metricTimelike G) p q := by
  have hT :
      metricTimelike (fun z => c • G z) =
        metricTimelike G := by
    funext z t v
    exact propext
      (metric_timelike_scale G c hc z t v)
  rw [hT]

theorem chart_diamond_scale
    {n : ℕ}
    (U : Set (ℝ × Vec n))
    (G : (ℝ × Vec n) → MetricMatrix (n+1))
    (c : ℝ)
    (hc : 0 < c) :
    chartDiamond U
      (metricTimelike (fun z => c • G z)) =
    chartDiamond U (metricTimelike G) := by
  have hT :
      metricTimelike (fun z => c • G z) =
        metricTimelike G := by
    funext z t v
    exact propext
      (metric_timelike_scale G c hc z t v)
  rw [hT]

end

end Chronos.DimensionChronologicalScale

#print axioms Chronos.DimensionChronologicalScale.quadratic_form_scale
#print axioms Chronos.DimensionChronologicalScale.metric_timelike_scale
#print axioms Chronos.DimensionChronologicalScale.chart_before_scale
#print axioms Chronos.DimensionChronologicalScale.chart_diamond_scale
