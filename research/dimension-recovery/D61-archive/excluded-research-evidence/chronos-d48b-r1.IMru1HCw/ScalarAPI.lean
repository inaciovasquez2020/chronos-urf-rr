import DimensionPhysicalMeasureCore

open scoped ENNReal

#check @smul_eq_mul

example (a b : ℝ≥0∞) :
    a • b = a * b := by
  exact smul_eq_mul a b

