import DimensionMetricIntegrated

open Chronos.DimensionMetricCone
open Chronos.DimensionMetricVolumeBudget

noncomputable section

set_option maxHeartbeats 3000000

namespace Chronos.DimensionSpeedRatioBridge

theorem metric_speed_ratio
    (a : ℝ)
    (ha : 0 ≤ a)
    (ha1 : a < 1) :
    innerSpeed a / outerSpeed a =
      distortion a := by

  unfold distortion
  exact?

end Chronos.DimensionSpeedRatioBridge

#print axioms Chronos.DimensionSpeedRatioBridge.metric_speed_ratio
