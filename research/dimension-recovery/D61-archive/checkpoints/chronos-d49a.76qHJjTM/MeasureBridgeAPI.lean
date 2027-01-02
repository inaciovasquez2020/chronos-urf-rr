import DimensionNormalizedVolume
import DimensionPhysicalNormalizationCore
import DimensionPhysicalMeasureCore

open Set MeasureTheory
open scoped ENNReal

#print Chronos.DimensionNormalizedVolume.rawVolume
#print Chronos.DimensionNormalizedVolume.volumeRatio
#print Chronos.DimensionNormalizedVolume.normalizeMeasure
#print Chronos.DimensionPhysicalNormalizationCore.normalizeMeasure

#check @Chronos.DimensionNormalizedVolume.normalized_density_sandwich
#check @Measure.ext
#check @MeasureTheory.ae_restrict_mem
#check @Measure.restrict_restrict
#check @MeasureTheory.withDensity_apply

example {X : Type*} [MeasurableSpace X]
    (μ : Measure X) (C : Set X)
    (J : X → ℝ≥0∞) :
    Chronos.DimensionNormalizedVolume.rawVolume μ C J =
      (μ.restrict C).withDensity J := by
  rfl

example {X : Type*} [MeasurableSpace X]
    (μ : Measure X) :
    Chronos.DimensionNormalizedVolume.normalizeMeasure μ =
      Chronos.DimensionPhysicalNormalizationCore.normalizeMeasure μ := by
  rfl

