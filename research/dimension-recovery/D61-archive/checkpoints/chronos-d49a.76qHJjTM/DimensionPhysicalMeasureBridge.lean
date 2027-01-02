import DimensionNormalizedVolume
import DimensionPhysicalMeasureCore
import DimensionPhysicalNormalizationCore

open Set MeasureTheory
open scoped ENNReal

open Chronos.DimensionPhysicalMeasureCore

noncomputable section

namespace Chronos.DimensionPhysicalMeasureBridge

variable {X : Type*} [MeasurableSpace X]

theorem weightedMeasure_eq_rawVolume
    (μ : Measure X)
    (C : Set X)
    (J : X → ℝ≥0∞)
    (hC : MeasurableSet C) :
    weightedMeasure μ C J =
      Chronos.DimensionNormalizedVolume.rawVolume μ C J := by

  apply Measure.ext

  intro A hA

  rw [weightedMeasure_apply μ C A J hC hA]

  change
    (∫⁻ x in C ∩ A, J x ∂μ) =
      ((μ.restrict C).withDensity J) A

  rw [
    MeasureTheory.withDensity_apply _ hA,
    Measure.restrict_restrict hA,
    Set.inter_comm A C
  ]

theorem normalized_weightedMeasure_eq
    (μ : Measure X)
    (C : Set X)
    (J : X → ℝ≥0∞)
    (hC : MeasurableSet C) :
    Chronos.DimensionPhysicalNormalizationCore.normalizeMeasure
        (weightedMeasure μ C J) =
      Chronos.DimensionNormalizedVolume.normalizeMeasure
        (Chronos.DimensionNormalizedVolume.rawVolume μ C J) := by

  exact congrArg
    Chronos.DimensionNormalizedVolume.normalizeMeasure
    (weightedMeasure_eq_rawVolume μ C J hC)

end Chronos.DimensionPhysicalMeasureBridge

#print axioms Chronos.DimensionPhysicalMeasureBridge.weightedMeasure_eq_rawVolume
#print axioms Chronos.DimensionPhysicalMeasureBridge.normalized_weightedMeasure_eq
