import DimensionMetricVolumeBudget
import DimensionMetricCone
import DimensionMetricDensity
import Mathlib

open Chronos.DimensionMetricDensity

example (n : ℕ) :
    Module.finrank ℝ (Vec n) = n := by
  simp [Vec]

#check ENNReal.ofReal_div_of_pos
#check Real.sqrt_pos.mpr
#check Chronos.DimensionMetricDensity.exact_density_ratio
#check Chronos.DimensionMetricDensity.metric_density_band
#check Chronos.DimensionVolumeRatio.comparison_constant
#check Chronos.DimensionVolumeRatio.dimension_density_ratio_budget
