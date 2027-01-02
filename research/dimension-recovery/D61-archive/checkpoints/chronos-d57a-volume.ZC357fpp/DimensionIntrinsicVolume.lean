import DimensionIntrinsicDiamond
import Mathlib.Tactic

open Set MeasureTheory
open scoped ENNReal

open Chronos.DimensionMetricDensity
open Chronos.DimensionMetricDiamond
open Chronos.DimensionCausalEndpoint
open Chronos.DimensionPhysicalMeasure
open Chronos.DimensionPhysicalNormalizationCore
open Chronos.DimensionNormalizedPhysicalMeasure
open Chronos.DimensionDecoderScale
open Chronos.DimensionPullbackUnconditional
open Chronos.DimensionIntrinsicTransport
open Chronos.DimensionIntrinsicDiamond
open Chronos.DimensionLocalConfidence

set_option autoImplicit false
set_option maxHeartbeats 3000000

namespace Chronos.DimensionIntrinsicVolume

noncomputable section

theorem normalize_measure_map
    {X Y : Type*}
    [MeasurableSpace X]
    [MeasurableSpace Y]
    (μ : Measure X)
    (F : X → Y)
    (hF : Measurable F) :
    Measure.map F (normalizeMeasure μ) =
      normalizeMeasure (Measure.map F μ) := by

  have htotal :
      (Measure.map F μ) univ = μ univ := by
    rw [Measure.map_apply hF MeasurableSet.univ,
        Set.preimage_univ]

  unfold normalizeMeasure
  rw [htotal]

  apply Measure.ext
  intro s hs

  simp only [
    Measure.map_apply hF hs,
    Measure.smul_apply
  ]

theorem intrinsic_volume_preserving
    {M : Type*}
    [MeasurableSpace M]
    (U : Set (ℝ × Vec 3))
    (G : ℝ × Vec 3 → MetricMatrix 4)
    (ν : Measure M)
    (F : ℝ × Vec 3 → M)
    (hF : Measurable F)
    (k : ℝ≥0∞)
    (hk0 : k ≠ 0)
    (hkfin : k ≠ ⊤)
    (hraw :
      Measure.map F
        (metricMeasure coordinateBase4 U G) =
        k • ν) :
    MeasurePreserving F
      (physicalProbability coordinateBase4 U G)
      (normalizeMeasure ν) := by

  refine ⟨hF, ?_⟩

  unfold physicalProbability

  rw [normalize_measure_map _ F hF,
      hraw,
      normalize_measure_scale_all ν k hk0 hkfin]

theorem intrinsic_failure_from_volume
    {M : Type*}
    [MeasurableSpace M]
    (D n : ℕ)
    (hD : 4 ≤ D)
    (U : Set (ℝ × Vec 3))
    (G : ℝ × Vec 3 → MetricMatrix 4)
    (ν : Measure M)
    (F : ℝ × Vec 3 → M)
    (R : M → M → Prop)
    (hF : Measurable F)
    (k : ℝ≥0∞)
    (hk0 : k ≠ 0)
    (hkfin : k ≠ ⊤)
    (hraw :
      Measure.map F
        (metricMeasure coordinateBase4 U G) =
        k • ν)
    (hP : IsProbabilityMeasure
      (physicalProbability coordinateBase4 U G))
    (hscore : Measurable (intrinsicBlockScore R))
    (hB : MeasurableSet
      (chartDiamond U (metricTimelike G)))
    (hfull :
      physicalProbability coordinateBase4 U G
        (chartDiamond U (metricTimelike G)) = 1)
    (hrel :
      ∀ x ∈ chartDiamond U (metricTimelike G),
      ∀ y ∈ chartDiamond U (metricTimelike G),
        R (F x) (F y) ↔
          chartBefore U (metricTimelike G) x y) :
    intrinsicFailure4 D n (normalizeMeasure ν) R =
      failureProbability4 D U G n := by

  let P := physicalProbability coordinateBase4 U G

  letI : IsProbabilityMeasure P := hP

  have hpres :
      MeasurePreserving F P (normalizeMeasure ν) :=
    intrinsic_volume_preserving
      U G ν F hF k hk0 hkfin hraw

  letI : IsProbabilityMeasure (normalizeMeasure ν) := by
    constructor
    rw [← hpres.map_eq,
        Measure.map_apply hF MeasurableSet.univ,
        Set.preimage_univ,
        measure_univ]

  exact intrinsic_failure_on_diamond
    D n hD U G
    (normalizeMeasure ν)
    F R hP hpres hscore hB hfull hrel

end

end Chronos.DimensionIntrinsicVolume

#print axioms Chronos.DimensionIntrinsicVolume.normalize_measure_map
#print axioms Chronos.DimensionIntrinsicVolume.intrinsic_volume_preserving
#print axioms Chronos.DimensionIntrinsicVolume.intrinsic_failure_from_volume
