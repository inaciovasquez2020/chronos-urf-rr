import DimensionLocalConfidence
import Mathlib.Tactic

open Chronos.DimensionMetricDensity

set_option autoImplicit false
set_option maxHeartbeats 3000000

namespace Chronos.DimensionMetricScaleInvariant

noncomputable section

theorem metric_density_scale_four
    (A : MetricMatrix 4)
    (c : ℝ)
    (hc : 0 < c) :
    metricDensity (c • A) =
      c ^ 2 * metricDensity A := by
  unfold metricDensity
  rw [Matrix.det_smul]
  simp only [Fintype.card_fin]
  rw [abs_mul, abs_of_nonneg (pow_nonneg hc.le _)]
  rw [Real.sqrt_mul (pow_nonneg hc.le _)]
  have hs : Real.sqrt (c ^ 4) = c ^ 2 := by
    calc
      Real.sqrt (c ^ 4) =
          Real.sqrt ((c ^ 2) ^ 2) := by
            congr 1
            ring
      _ = c ^ 2 :=
        Real.sqrt_sq (sq_nonneg c)
  rw [hs]

end

end Chronos.DimensionMetricScaleInvariant

#print axioms Chronos.DimensionMetricScaleInvariant.metric_density_scale_four
