import DimensionChartBudget
import Mathlib.MeasureTheory.Measure.WithDensity
import Mathlib.Tactic

open MeasureTheory
open scoped ENNReal

namespace Chronos.DimensionNormalizedVolume

noncomputable section

variable {X Y : Type*}
variable [MeasurableSpace X] [MeasurableSpace Y]

def normalizeMeasure (m : Measure X) : Measure X :=
  (m Set.univ)⁻¹ • m


theorem upper_mass_rewrite
    (m b : Measure X)
    [IsProbabilityMeasure b]
    (U : ℝ≥0∞)
    (hhi : m ≤ U • b) :
    m Set.univ ≤ U := by
    have h := hhi Set.univ
    change m Set.univ ≤ U * b Set.univ at h
    have hb1 : b Set.univ = 1 := measure_univ
    rwa [hb1, mul_one] at h

end
end Chronos.DimensionNormalizedVolume

#print axioms Chronos.DimensionNormalizedVolume.upper_mass_rewrite
