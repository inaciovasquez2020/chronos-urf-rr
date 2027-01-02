import DimensionQuantitativeChartScore
import DimensionMetricChartDominance
import DimensionMetricMeasurability
import DimensionSpeedRatioBridge
import Mathlib.Tactic

set_option autoImplicit false

noncomputable section

open Set MeasureTheory
open scoped ENNReal

namespace Chronos.DimensionMetricScoreInstantiation

open Chronos.DimensionBridge
open Chronos.DimensionFinite
open Chronos.DimensionEncoding
open Chronos.PhysicalFourEvent
open Chronos.GeneralDirectedMotifs
open Chronos.MinkowskiProbability
open Chronos.DimensionCausalEndpoint
open Chronos.DimensionReferenceDilation
open Chronos.DimensionMetricDensity
open Chronos.DimensionMetricCone
open Chronos.DimensionMetricDiamond
open Chronos.DimensionMetricIntegrated
open Chronos.DimensionMetricVolumeBudget
open Chronos.DimensionDiamondOpenness
open Chronos.DimensionMetricMeasurability
open Chronos.DimensionCausalShellTransfer
open Chronos.DimensionReferenceProbabilityTransport
open Chronos.DimensionReferenceShellBridge
open Chronos.DimensionMetricChartDominance
open Chronos.DimensionSpeedRatioBridge
open Chronos.DimensionNormalizedPhysicalMeasure
open Chronos.DimensionMeasureDominance
open Chronos.DimensionChartScoreTransfer
open Chronos.DimensionQuantitativeChartScore
open Chronos.DimensionMoments

theorem spatial_dilation_continuous
    {n : ℕ}
    (c : ℝ) :
    Continuous
      (spatialDilation (E := Vec n) c) := by
  change Continuous
    (fun z : ℝ × Vec n => (z.1,c • z.2))
  exact continuous_fst.prodMk
    (continuous_const.smul continuous_snd)

theorem metric_chart_pullback_measurable
    {n : ℕ}
    (U : Set (ℝ × Vec n))
    (G : ℝ × Vec n → MetricMatrix (n+1))
    (c : ℝ)
    (hU : IsOpen U)
    (hG : ContinuousOn G U) :
    MeasurableSet
      {z : (ℝ × Vec n) × (ℝ × Vec n) |
        chartPullback U G c z.1 z.2} := by
  classical

  let φ : (ℝ × Vec n) → (ℝ × Vec n) :=
    spatialDilation c

  let A : Set ((ℝ × Vec n) × (ℝ × Vec n)) :=
    {z | φ z.1 ∈ U ∧ φ z.2 ∈ U}

  let B : Set ((ℝ × Vec n) × (ℝ × Vec n)) :=
    {z | chartBefore U (metricTimelike G)
      (φ z.1) (φ z.2)}

  let F : Set ((ℝ × Vec n) × (ℝ × Vec n)) :=
    {z | Chronos.MinkowskiDiamond.precedes
      z.1 z.2}

  have hφ : Measurable φ :=
    (spatial_dilation_continuous (n := n) c).measurable

  have hφ₁ : Measurable
      (fun z : (ℝ × Vec n) × (ℝ × Vec n) =>
        φ z.1) :=
    hφ.comp measurable_fst

  have hφ₂ : Measurable
      (fun z : (ℝ × Vec n) × (ℝ × Vec n) =>
        φ z.2) :=
    hφ.comp measurable_snd

  have hA : MeasurableSet A :=
    (hφ₁ hU.measurableSet).inter
      (hφ₂ hU.measurableSet)

  have hgraph :=
    chart_before_open U (metricTimelike G)
      (metric_admissibility_open U G hU hG)

  have hB : MeasurableSet B :=
    (hφ₁.prodMk hφ₂) hgraph.measurableSet

  have hF : MeasurableSet F := by
    change MeasurableSet
      {z : (ℝ × Vec n) × (ℝ × Vec n) |
        ‖z.2.2-z.1.2‖ < z.2.1-z.1.1}
    exact measurableSet_lt
      (measurable_snd.snd.sub measurable_fst.snd).norm
      (measurable_snd.fst.sub measurable_fst.fst)

  have heq :
      {z : (ℝ × Vec n) × (ℝ × Vec n) |
        chartPullback U G c z.1 z.2} =
      (A ∩ B) ∪ (Aᶜ ∩ F) := by
    ext z
    simp only [
      Set.mem_setOf_eq,
      Set.mem_union,
      Set.mem_inter_iff,
      Set.mem_compl_iff,
      A, B, F, φ, chartPullback
    ]
    by_cases h :
      spatialDilation c z.1 ∈ U ∧
      spatialDilation c z.2 ∈ U <;>
      simp [h]

  rw [heq]
  exact (hA.inter hB).union
    (hA.compl.inter hF)

theorem actual_metric_score_budget
    {n : ℕ}
    [Nontrivial (Vec n)]
    (m : ℕ)
    (hdim : Module.finrank ℝ (Vec n) = m+1)
    (hn : 1 ≤ n)
    (μ : Measure (Vec n)) [μ.IsAddHaarMeasure]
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
    (hcontain : speedDiamond (innerSpeed a) ⊆ U)
    (hSymm : ∀ z ∈ U, (G z).IsHermitian)
    (hpert : ∀ z ∈ U, ∀ w : Vec (n+1),
      ‖matrixAction (G z) w -
        referenceReflection w‖ ≤ a*‖w‖) :
    let νplus :=
      Measure.map
        (dilationLinear (E := Vec n)
          (outerSpeed a)⁻¹)
        (physicalProbability (Chronos.DimensionPhysicalShell.base μ) U G)
    ∃ k : ℝ,
      1 ≤ k ∧
      k^2 = 1 / (distortion a)^(3*(n+1)-2) ∧
      IsProbabilityMeasure νplus ∧
      |(∫ x : Sample (Vec n),
          front (encode
            (chartRel U G (outerSpeed a) x))
            ∂FourLaw νplus) -
        expectation (physicalFiniteLaw μ) front| ≤
          1-1/k^4 +
          6*((1-(distortion a)^(m+1)) *
            R ((m+2 : ℕ) : ℝ)) := by

  letI : (Chronos.DimensionPhysicalShell.base μ).IsAddHaarMeasure :=
    base_is_haar μ

  let νplus :=
    Measure.map
      (dilationLinear (E := Vec n)
        (outerSpeed a)⁻¹)
      (physicalProbability (Chronos.DimensionPhysicalShell.base μ) U G)

  have hd :=
    metric_chart_probability_dominance
      (Chronos.DimensionPhysicalShell.base μ) hn U G a ha ha1
      hU hconvex hG hp hq hcontain hSymm hpert

  dsimp only at hd

  obtain ⟨k, hk, hk2, hη, hν,
    hνminus, hdom, hreverse⟩ := hd

  rw [reference_event_law μ] at hdom

  letI : IsProbabilityMeasure νplus := hν

  have hm :=
    metric_chart_pullback_measurable
      U G (outerSpeed a) hU hG

  have hρ0 :
      0 ≤ innerSpeed a / outerSpeed a := by
    rw [metric_speed_ratio a ha ha1]
    exact (distortion_positive a ha ha1).le

  have hρ1 :
      innerSpeed a / outerSpeed a ≤ 1 := by
    rw [metric_speed_ratio a ha ha1]
    exact distortion_le_one a ha

  have ht :=
    outer_chart_R_budget m hdim μ νplus
      U G a k ha ha1 hk hρ0 hρ1
      hconvex hSymm hpert hm hdom

  rw [metric_speed_ratio a ha ha1] at ht

  exact ⟨k, hk, hk2, hν, ht⟩

end Chronos.DimensionMetricScoreInstantiation

#print axioms Chronos.DimensionMetricScoreInstantiation.spatial_dilation_continuous
#print axioms Chronos.DimensionMetricScoreInstantiation.metric_chart_pullback_measurable
#print axioms Chronos.DimensionMetricScoreInstantiation.actual_metric_score_budget
