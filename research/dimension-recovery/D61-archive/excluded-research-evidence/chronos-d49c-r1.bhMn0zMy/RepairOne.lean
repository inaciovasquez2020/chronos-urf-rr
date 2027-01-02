import DimensionReferenceVolume
import DimensionNormalizedVolume

open Set MeasureTheory
open MeasureTheory.Measure
open scoped ENNReal

open Chronos.DimensionCausalEndpoint
open Chronos.DimensionReferenceDilation
open Chronos.DimensionReferenceVolume
open Chronos.DimensionNormalizedVolume

noncomputable section

set_option maxHeartbeats 3000000

namespace Chronos.DimensionReferenceProbabilityTransport

variable {E : Type*}
variable [NormedAddCommGroup E]
variable [NormedSpace ℝ E]
variable [FiniteDimensional ℝ E]
variable [MeasurableSpace E]
variable [BorelSpace E]

def referenceProbability
    (μ : Measure (ℝ × E))
    (c : ℝ) : Measure (ℝ × E) :=
  normalizeMeasure (μ.restrict (speedDiamond c))

theorem dilation_measurable
    (c : ℝ) :
    Measurable
      (dilationLinear (E := E) c :
        (ℝ × E) → (ℝ × E)) := by

  exact
    (dilationLinear (E := E) c).continuous_of_finiteDimensional.measurable

theorem raw_reference_transport
    (μ : Measure (ℝ × E))
    [IsAddHaarMeasure μ]
    (c : ℝ)
    (hc : 0 < c) :

    Measure.map
      (dilationLinear (E := E) c⁻¹)
      (μ.restrict (speedDiamond c)) =

    ENNReal.ofReal
      (c ^ Module.finrank ℝ E) •
        μ.restrict (speedDiamond 1) := by

  have hφ :=
    dilation_measurable (E := E) c⁻¹

  apply Measure.ext

  intro A hA

  rw [
    Measure.map_apply hφ hA,
    Measure.restrict_apply (hφ hA),
    ← inverse_preimage (E := E) c hc,
    ← Set.preimage_inter,
    addHaar_preimage_linearMap μ
      (inverse_det_ne_zero (E := E) c hc),
    inverse_det_factor (E := E) c hc,
    Measure.smul_apply,
    Measure.restrict_apply hA,
    smul_eq_mul
  ]

theorem reference_probability
    (μ : Measure (ℝ × E))
    [IsAddHaarMeasure μ]
    (c : ℝ)
    (hc : 0 < c) :
    IsProbabilityMeasure
      (referenceProbability μ c) := by

  apply normalize_probability

  · rw [Measure.restrict_apply_univ]
    exact ne_of_gt
      (reference_volume_positive μ c hc)

  · rw [Measure.restrict_apply_univ]
    exact ne_of_lt
      (reference_volume_finite μ c hc)


end Chronos.DimensionReferenceProbabilityTransport

#print axioms Chronos.DimensionReferenceProbabilityTransport.dilation_measurable
#print axioms Chronos.DimensionReferenceProbabilityTransport.raw_reference_transport
#print axioms Chronos.DimensionReferenceProbabilityTransport.reference_probability
