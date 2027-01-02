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

theorem normalized_reference_transport
    (μ : Measure (ℝ × E))
    [IsAddHaarMeasure μ]
    (c : ℝ)
    (hc : 0 < c) :

    Measure.map
      (dilationLinear (E := E) c⁻¹)
      (referenceProbability μ c) =
      referenceProbability μ 1 := by

  let m : Measure (ℝ × E) :=
    μ.restrict (speedDiamond 1)

  let η : Measure (ℝ × E) :=
    referenceProbability μ 1

  let s : ℝ≥0∞ :=
    ENNReal.ofReal
      (c ^ Module.finrank ℝ E)

  let t : ℝ≥0∞ :=
    ((μ.restrict (speedDiamond c)) univ)⁻¹

  have hm0 : m univ ≠ 0 := by

    change
      (μ.restrict (speedDiamond 1)) univ ≠ 0

    rw [Measure.restrict_apply_univ]

    exact ne_of_gt
      (reference_volume_positive μ 1 zero_lt_one)

  have hmT : m univ ≠ ⊤ := by

    change
      (μ.restrict (speedDiamond 1)) univ ≠ ⊤

    rw [Measure.restrict_apply_univ]

    exact ne_of_lt
      (reference_volume_finite μ 1 zero_lt_one)

  have hr : m univ • η = m :=
    restore_normalization m hm0 hmT

  have hη : IsProbabilityMeasure η :=
    reference_probability μ 1 zero_lt_one

  have hφ :=
    dilation_measurable (E := E) c⁻¹

  have hP :=
    reference_probability μ c hc

  have hmass :
      Measure.map
        (dilationLinear (E := E) c⁻¹)
        (referenceProbability μ c) univ = 1 := by

    rw [
      Measure.map_apply hφ MeasurableSet.univ,
      Set.preimage_univ
    ]

    exact isProbabilityMeasure_iff.mp hP

  have hrepr :
      Measure.map
        (dilationLinear (E := E) c⁻¹)
        (referenceProbability μ c) =
        (t * (s * m univ)) • η := by

    calc

      Measure.map
          (dilationLinear (E := E) c⁻¹)
          (referenceProbability μ c) =
        t • Measure.map
          (dilationLinear (E := E) c⁻¹)
          (μ.restrict (speedDiamond c)) := by

            rw [
              referenceProbability,
              normalizeMeasure,
              Measure.map_smul
            ]

      _ = t • (s • m) := by
        rw [raw_reference_transport μ c hc]

      _ = t • (s • (m univ • η)) := by
        rw [hr]

      _ = (t * (s * m univ)) • η := by
        simp only [smul_smul, mul_assoc]

  have hK : t * (s * m univ) = 1 := by

    have h :=
      congrArg
        (fun ν : Measure (ℝ × E) => ν univ)
        hrepr

    change
      Measure.map
        (dilationLinear (E := E) c⁻¹)
        (referenceProbability μ c) univ =
        ((t * (s * m univ)) • η) univ at h

    rw [
      hmass,
      Measure.smul_apply,
      smul_eq_mul,
      isProbabilityMeasure_iff.mp hη,
      mul_one
    ] at h

    exact h.symm

  rw [hrepr, hK, one_smul]

end Chronos.DimensionReferenceProbabilityTransport

#print axioms Chronos.DimensionReferenceProbabilityTransport.dilation_measurable
#print axioms Chronos.DimensionReferenceProbabilityTransport.raw_reference_transport
#print axioms Chronos.DimensionReferenceProbabilityTransport.reference_probability
#print axioms Chronos.DimensionReferenceProbabilityTransport.normalized_reference_transport
