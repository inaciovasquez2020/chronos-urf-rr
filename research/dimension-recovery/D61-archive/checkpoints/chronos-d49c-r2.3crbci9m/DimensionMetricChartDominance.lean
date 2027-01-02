import DimensionReferenceProbabilityTransport
import DimensionMetricDominanceBudget
import DimensionPhysicalMetricRealization

open Set MeasureTheory
open MeasureTheory.Measure
open scoped ENNReal

open Chronos.DimensionMetricDensity
open Chronos.DimensionMetricCone
open Chronos.DimensionMetricDiamond
open Chronos.DimensionCausalEndpoint
open Chronos.DimensionMetricVolumeBudget
open Chronos.DimensionMetricIntegrated
open Chronos.DimensionReferenceDilation
open Chronos.DimensionReferenceProbabilityTransport
open Chronos.DimensionMetricDominanceBudget
open Chronos.DimensionNormalizedPhysicalMeasure
open Chronos.DimensionPhysicalMetricRealization

noncomputable section

set_option maxHeartbeats 3000000

namespace Chronos.DimensionMetricChartDominance

variable {n : ℕ}

theorem metric_chart_probability_dominance
    (μ : Measure (ℝ × Vec n))
    [μ.IsAddHaarMeasure]
    (hn : 1 ≤ n)
    (U : Set (ℝ × Vec n))
    (G : ℝ × Vec n → MetricMatrix (n+1))
    (a : ℝ)
    (ha : 0 ≤ a)
    (ha1 : a < 1)
    (hU : IsOpen U)
    (hconvex : Convex ℝ U)
    (hG : ContinuousOn G U)
    (hp : (0,0) ∈ U)
    (hq : (1,0) ∈ U)
    (hcontain :
      speedDiamond (innerSpeed a) ⊆ U)
    (hSymm :
      ∀ z ∈ U, (G z).IsHermitian)
    (hpert :
      ∀ z ∈ U, ∀ w : Vec (n+1),
        ‖matrixAction (G z) w -
          referenceReflection w‖ ≤ a * ‖w‖) :

    let η := referenceProbability μ 1

    let νplus :=
      Measure.map
        (dilationLinear (E := Vec n)
          (outerSpeed a)⁻¹)
        (physicalProbability μ U G)

    let νminus :=
      Measure.map
        (dilationLinear (E := Vec n)
          (innerSpeed a)⁻¹)
        (physicalProbability μ U G)

    ∃ k : ℝ,
      1 ≤ k ∧
      k^2 = 1 / (distortion a)^(3*(n+1)-2) ∧

      IsProbabilityMeasure η ∧
      IsProbabilityMeasure νplus ∧
      IsProbabilityMeasure νminus ∧

      νplus ≤ ENNReal.ofReal k • η ∧
      η ≤ ENNReal.ofReal k • νminus := by

  let η := referenceProbability μ 1

  let P := physicalProbability μ U G

  let φplus :=
    dilationLinear (E := Vec n)
      (outerSpeed a)⁻¹

  let φminus :=
    dilationLinear (E := Vec n)
      (innerSpeed a)⁻¹

  let νplus := Measure.map φplus P
  let νminus := Measure.map φminus P

  change
    ∃ k : ℝ,
      1 ≤ k ∧
      k^2 = 1 / (distortion a)^(3*(n+1)-2) ∧
      IsProbabilityMeasure η ∧
      IsProbabilityMeasure νplus ∧
      IsProbabilityMeasure νminus ∧
      νplus ≤ ENNReal.ofReal k • η ∧
      η ≤ ENNReal.ofReal k • νminus

  have hv :=
    metric_speeds_positive a ha ha1

  have hP : IsProbabilityMeasure P :=
    (physical_probability_from_metric
      μ U G a ha ha1 hU hconvex hG
      hp hq hcontain hSymm hpert).1

  have hη : IsProbabilityMeasure η :=
    reference_probability μ 1 zero_lt_one

  have hφplus : Measurable φplus :=
    dilation_measurable (E := Vec n)
      (outerSpeed a)⁻¹

  have hφminus : Measurable φminus :=
    dilation_measurable (E := Vec n)
      (innerSpeed a)⁻¹

  have hpplus : IsProbabilityMeasure νplus := by

    rw [isProbabilityMeasure_iff]

    change Measure.map φplus P univ = 1

    rw [
      Measure.map_apply hφplus MeasurableSet.univ,
      Set.preimage_univ
    ]

    exact isProbabilityMeasure_iff.mp hP

  have hpminus : IsProbabilityMeasure νminus := by

    rw [isProbabilityMeasure_iff]

    change Measure.map φminus P univ = 1

    rw [
      Measure.map_apply hφminus MeasurableSet.univ,
      Set.preimage_univ
    ]

    exact isProbabilityMeasure_iff.mp hP

  obtain ⟨k, hk, hk2, hplus, hminus⟩ :=
    metric_probability_dominance_budget
      μ hn U G a ha ha1 hU hconvex hG
      hp hq hcontain hSymm hpert

  have hplus' :
      P ≤ ENNReal.ofReal k •
        referenceProbability μ (outerSpeed a) :=
    hplus

  have hminus' :
      referenceProbability μ (innerSpeed a) ≤
        ENNReal.ofReal k • P :=
    hminus

  have hmapplus :
      Measure.map φplus P ≤
        Measure.map φplus
          (ENNReal.ofReal k •
            referenceProbability μ (outerSpeed a)) :=
    Measure.map_mono hplus' hφplus

  have hmapminus :
      Measure.map φminus
          (referenceProbability μ (innerSpeed a)) ≤
        Measure.map φminus
          (ENNReal.ofReal k • P) :=
    Measure.map_mono hminus' hφminus

  have htplus :
      Measure.map φplus
        (referenceProbability μ (outerSpeed a)) =
        η :=
    normalized_reference_transport
      μ (outerSpeed a) hv.2

  have htminus :
      Measure.map φminus
        (referenceProbability μ (innerSpeed a)) =
        η :=
    normalized_reference_transport
      μ (innerSpeed a) hv.1

  rw [Measure.map_smul, htplus] at hmapplus

  rw [Measure.map_smul, htminus] at hmapminus

  exact ⟨
    k, hk, hk2,
    hη, hpplus, hpminus,
    hmapplus, hmapminus
  ⟩

end Chronos.DimensionMetricChartDominance

#print axioms Chronos.DimensionMetricChartDominance.metric_chart_probability_dominance
