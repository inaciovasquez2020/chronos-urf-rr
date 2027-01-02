import DimensionOriginalTransport
import Mathlib.Tactic

open Set MeasureTheory
open scoped ENNReal
open Chronos.DimensionBridge
open Chronos.DimensionFinite
open Chronos.DimensionEncoding
open Chronos.DimensionPhysicalTail
open Chronos.DimensionDecoder
open Chronos.DimensionPerturbedDecoder
open Chronos.DimensionGeometricBudget
open Chronos.DimensionMetricScoreInstantiation
open Chronos.DimensionMetricDensity
open Chronos.DimensionMetricCone
open Chronos.DimensionMetricVolumeBudget
open Chronos.DimensionMetricDiamond
open Chronos.DimensionCausalEndpoint
open Chronos.DimensionReferenceDilation
open Chronos.DimensionNormalizedPhysicalMeasure
open Chronos.DimensionMeasureDominance
open Chronos.DimensionChartScoreTransfer
open Chronos.DimensionMoments
open Chronos.PhysicalFourEvent
open Chronos.GeneralDirectedMotifs
open Chronos.MinkowskiProbability
open Chronos.DimensionMetricIntegrated
open Chronos.DimensionDiamondOpenness
open Chronos.DimensionMetricMeasurability
open Chronos.DimensionCausalShellTransfer
open Chronos.DimensionReferenceProbabilityTransport
open Chronos.DimensionReferenceShellBridge
open Chronos.DimensionMetricChartDominance
open Chronos.DimensionSpeedRatioBridge
open Chronos.DimensionQuantitativeChartScore
open Chronos.FinitePushforward
open Chronos.DimensionPhysicalShell
open Chronos.DimensionSharpTransfer

open Set MeasureTheory Filter
open Chronos.DimensionOriginalTransport
open Chronos.DimensionMetricRecovery
open Chronos.DimensionMetricScoreInstantiation
open Chronos.DimensionChartScoreTransfer
open Chronos.DimensionCausalShellTransfer
open Chronos.DimensionReferenceShellBridge
open Chronos.DimensionPhysicalMetricRealization
open Chronos.DimensionNormalizedPhysicalMeasure
open Chronos.DimensionMetricMeasurability
open Chronos.DimensionEndpointStability

set_option autoImplicit false

#check physical_probability_from_metric
#check dilation_measurable
#check pullback_on_chart
#check chart_diamond_subset_chart
#check metric_diamond_measurable
#check recover_actual_metric_dimension4

namespace Chronos.DimensionOriginalMetricRecovery

noncomputable section

def originalChartRel
    {n : ℕ}
    (U : Set (ℝ × Vec n))
    (G : ℝ × Vec n → MetricMatrix (n+1))
    (x : Sample (Vec n)) : Rel := by
  classical
  exact fun i j =>
    decide (chartBefore U (metricTimelike G)
      (x (slot i)) (x (slot j)))

theorem spatial_transport_inverse
    {n : ℕ}
    (c : ℝ)
    (hc : c ≠ 0)
    (z : ℝ × Vec n) :
    spatialDilation c
      (dilationLinear (E := Vec n) c⁻¹ z) = z := by
  change (z.1, c • (c⁻¹ • z.2)) = z
  simp [smul_smul, mul_inv_cancel₀ hc]

theorem original_chart_relation_transport
    {n : ℕ}
    (U : Set (ℝ × Vec n))
    (G : ℝ × Vec n → MetricMatrix (n+1))
    (c : ℝ)
    (hc : c ≠ 0)
    (x : Sample (Vec n))
    (hx : ∀ i : Fin 4, x i ∈ U) :
    chartRel U G c
      (fun i => dilationLinear (E := Vec n) c⁻¹ (x i)) =
    originalChartRel U G x := by
  classical
  funext i j
  have hi := spatial_transport_inverse c hc (x (slot i))
  have hj := spatial_transport_inverse c hc (x (slot j))
  have hpi :
      spatialDilation c
        (dilationLinear (E := Vec n) c⁻¹ (x (slot i))) ∈ U := by
    rw [hi]
    exact hx _
  have hpj :
      spatialDilation c
        (dilationLinear (E := Vec n) c⁻¹ (x (slot j))) ∈ U := by
    rw [hj]
    exact hx _
  have he := pullback_on_chart U G c
    (dilationLinear (E := Vec n) c⁻¹ (x (slot i)))
    (dilationLinear (E := Vec n) c⁻¹ (x (slot j)))
    hpi hpj
  rw [hi, hj] at he
  by_cases h : chartBefore U (metricTimelike G)
      (x (slot i)) (x (slot j))
  · have ht := he.mpr h
    simp [chartRel, originalChartRel, ht, h]
  · have ht : ¬ chartPullback U G c
        (dilationLinear (E := Vec n) c⁻¹ (x (slot i)))
        (dilationLinear (E := Vec n) c⁻¹ (x (slot j))) :=
      fun hh => h (he.mp hh)
    simp [chartRel, originalChartRel, ht, h]

def originalMetricScore4
    (U : Set (ℝ × Vec 3))
    (G : ℝ × Vec 3 → MetricMatrix 4) : ℝ :=
  ∫ x : Sample (Vec 3),
    front (encode (originalChartRel U G x))
    ∂FourLaw
      (physicalProbability
        (Chronos.DimensionPhysicalShell.base
          (volume : Measure (Vec 3))) U G)

theorem original_metric_score_identity
    (U : Set (ℝ × Vec 3))
    (G : ℝ × Vec 3 → MetricMatrix 4)
    (a : ℝ)
    (ha : 0 ≤ a)
    (ha1 : a < 1)
    (hU : IsOpen U)
    (hconvex : Convex ℝ U)
    (hG : ContinuousOn G U)
    (hp : (0,0) ∈ U)
    (hq : (1,0) ∈ U)
    (hcontain : speedDiamond (innerSpeed a) ⊆ U)
    (hSymm : ∀ z ∈ U, (G z).IsHermitian)
    (hpert : ∀ z ∈ U, ∀ w : Vec 4,
      ‖matrixAction (G z) w - referenceReflection w‖
        ≤ a * ‖w‖) :
    metricScore4 U G a = originalMetricScore4 U G := by
  let μ := Chronos.DimensionPhysicalShell.base
    (volume : Measure (Vec 3))
  letI : μ.IsAddHaarMeasure :=
    base_is_haar (volume : Measure (Vec 3))

  let P := physicalProbability μ U G

  have hphysical :=
    physical_probability_from_metric
      μ U G a ha ha1 hU hconvex hG
      hp hq hcontain hSymm hpert

  letI : IsProbabilityMeasure P := hphysical.1

  have hmass :
      P (chartDiamond U (metricTimelike G)) = 1 := by
    exact hphysical.2

  have hdiamond :
      ∀ᵐ z ∂P, z ∈ chartDiamond U (metricTimelike G) :=
    (mem_ae_iff_prob_eq_one
      (metric_diamond_measurable U G hU hG)).2 hmass

  have hsupport : ∀ᵐ z ∂P, z ∈ U :=
    hdiamond.mono
      (fun _ hz =>
        chart_diamond_subset_chart U (metricTimelike G) hz)

  let c := outerSpeed a

  have hc : c ≠ 0 :=
    ne_of_gt (metric_speeds_positive a ha ha1).2

  let φ := dilationLinear (E := Vec 3) c⁻¹

  have hφ : Measurable φ :=
    dilation_measurable (E := Vec 3) c⁻¹

  letI : IsProbabilityMeasure (Measure.map φ P) :=
    Measure.isProbabilityMeasure_map hφ.aemeasurable

  have hg :
      Measurable (fun x : Sample (Vec 3) =>
        front (encode (chartRel U G c x))) :=
    (measurable_of_finite front).comp
      (chart_code_measurable U G c
        (metric_chart_pullback_measurable U G c hU hG))

  exact original_observable_transport
    P φ hφ U hsupport
    (fun x => front (encode (originalChartRel U G x)))
    (fun x => front (encode (chartRel U G c x)))
    hg
    (by
      intro x hx
      change
        front (encode
          (chartRel U G c
            (fun i => dilationLinear (E := Vec 3) c⁻¹ (x i)))) =
        front (encode (originalChartRel U G x))
      rw [original_chart_relation_transport U G c hc x hx])

theorem recover_original_metric_dimension4
    (D : ℕ)
    (hD : 4 ≤ D)
    (U : Set (ℝ × Vec 3))
    (G : ℝ × Vec 3 → MetricMatrix 4)
    (a : ℝ)
    (ha : 0 ≤ a)
    (ha1 : a < 1)
    (hU : IsOpen U)
    (hconvex : Convex ℝ U)
    (hG : ContinuousOn G U)
    (hp : (0,0) ∈ U)
    (hq : (1,0) ∈ U)
    (hcontain : speedDiamond (innerSpeed a) ⊆ U)
    (hSymm : ∀ z ∈ U, (G z).IsHermitian)
    (hpert : ∀ z ∈ U, ∀ w : Vec 4,
      ‖matrixAction (G z) w - referenceReflection w‖
        ≤ a * ‖w‖)
    (hsmall : a ≤ 5 * p 4 / 1962) :
    recoverDimension D (originalMetricScore4 U G) = some 4 := by
  rw [← original_metric_score_identity
    U G a ha ha1 hU hconvex hG hp hq
    hcontain hSymm hpert]
  exact recover_actual_metric_dimension4
    D hD U G a ha ha1 hU hconvex hG
    hp hq hcontain hSymm hpert hsmall

end

end Chronos.DimensionOriginalMetricRecovery

#print axioms Chronos.DimensionOriginalMetricRecovery.spatial_transport_inverse

#print axioms Chronos.DimensionOriginalMetricRecovery.original_chart_relation_transport

#print axioms Chronos.DimensionOriginalMetricRecovery.original_metric_score_identity

#print axioms Chronos.DimensionOriginalMetricRecovery.recover_original_metric_dimension4
