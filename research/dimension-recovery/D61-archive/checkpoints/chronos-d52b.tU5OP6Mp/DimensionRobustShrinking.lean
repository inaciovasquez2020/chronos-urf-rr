import DimensionShrinkingChart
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
open Chronos.DimensionPhysicalMetricRealization
open Chronos.DimensionEndpointStability
open Chronos.DimensionOriginalMetricRecovery
open scoped Topology
open Chronos.DimensionShrinkingChart
set_option autoImplicit false

namespace Chronos.DimensionRobustShrinking

noncomputable section

def samplingBudget4 : ℝ :=
  min (1/2 : ℝ) (5 * p 4 / 3924)

theorem sampling_budget_four_valid :
    0 < samplingBudget4 ∧
    samplingBudget4 < 1 ∧
    samplingBudget4 ≤ 5 * p 4 / 3924 := by
  have hp4 : 0 < p 4 :=
    Chronos.DimensionPhysicalTail.physical_positive_ge_three
      4 (by decide)
  unfold samplingBudget4
  refine ⟨lt_min (by norm_num) (by positivity), ?_, ?_⟩
  · exact (min_le_left _ _).trans_lt (by norm_num)
  · exact min_le_right _ _

theorem recover_original_metric_with_sampling_error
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
      ‖matrixAction (G z) w -
        referenceReflection w‖ ≤ a * ‖w‖)
    (hsmall : a ≤ 5 * p 4 / 3924)
    (y : ℝ)
    (hy : |y - originalMetricScore4 U G| ≤ p 4 / 18) :
    recoverDimension D y = some 4 := by

  have ht := metric_score_four_bound
    U G a ha ha1 hU hconvex hG hp hq
    hcontain hSymm hpert

  rw [original_metric_score_identity
    U G a ha ha1 hU hconvex hG hp hq
    hcontain hSymm hpert] at ht

  have hgeom :
      |originalMetricScore4 U G - p 4| ≤ p 4 / 18 := by
    linarith only [ht, hsmall]

  have htotal : |y - p 4| ≤ p 4 / 9 := by
    calc
      |y - p 4| ≤
          |y - originalMetricScore4 U G| +
          |originalMetricScore4 U G - p 4| :=
        abs_sub_le _ _ _
      _ ≤ p 4 / 9 := by
        linarith only [hy, hgeom]

  exact recoverDimension_correct
    D 4 y ⟨by decide, hD, htotal⟩


theorem recover_robust_shrinking_chart_dimension4
    (D : ℕ)
    (hD : 4 ≤ D)
    (U V : Set (ℝ × Vec 3))
    (G : ℝ × Vec 3 → MetricMatrix 4)
    (a M : ℝ)
    (ha : 0 < a)
    (ha1 : a < 1)
    (hsmall : a ≤ 5 * p 4 / 3924)
    (hU : IsOpen U)
    (hconvex : Convex ℝ U)
    (hp : (0,0) ∈ U)
    (hq : (1,0) ∈ U)
    (hcontain : speedDiamond (innerSpeed a) ⊆ U)
    (hbounded : ∀ z ∈ U, ‖z‖ ≤ M)
    (hV : IsOpen V)
    (h0 : (0 : ℝ × Vec 3) ∈ V)
    (hG : ContinuousOn G V)
    (hSymm : ∀ z ∈ V, (G z).IsHermitian)
    (hRef : ∀ w : Vec 4,
      matrixAction (G 0) w = referenceReflection w) :
    ∃ ε : ℝ, 0 < ε ∧
      ∀ r : ℝ, 0 < r → r < ε →
        ∀ y : ℝ,
          |y - originalMetricScore4 U
            (fun z => G (r • z))| ≤ p 4 / 18 →
          recoverDimension D y = some 4 := by

  obtain ⟨δ, hδ, hδV⟩ :=
    Metric.isOpen_iff.mp hV 0 h0

  have hAGon :
      ContinuousOn
        (fun z : ℝ × Vec 3 => metricOperator (G z)) V :=
    metric_operator_continuous.continuousOn.comp
      hG (Set.mapsTo_univ _ _)

  have hAG :
      ContinuousAt
        (fun z : ℝ × Vec 3 => metricOperator (G z)) 0 :=
    hAGon.continuousAt (hV.mem_nhds h0)

  obtain ⟨η, hη, hηbound⟩ :=
    Metric.continuousAt_iff.mp hAG a ha

  have hM : 0 ≤ M :=
    (norm_nonneg (0 : ℝ × Vec 3)).trans
      (hbounded 0 hp)

  have hM1 : 0 < M + 1 := by
    linarith

  let ε := min δ η / (M + 1)

  have hε : 0 < ε :=
    div_pos (lt_min hδ hη) hM1

  refine ⟨ε, hε, ?_⟩

  intro r hr hrε

  have hrbound :
      r * (M + 1) < min δ η :=
    (lt_div_iff₀ hM1).mp hrε

  have hnorm :
      ∀ z ∈ U, ‖r • z‖ < min δ η := by
    intro z hz
    calc
      ‖r • z‖ = r * ‖z‖ := by
        rw [norm_smul, Real.norm_eq_abs, abs_of_pos hr]
      _ ≤ r * M :=
        mul_le_mul_of_nonneg_left
          (hbounded z hz) hr.le
      _ < min δ η := by
        linarith only [hrbound, hr]

  have hmaps :
      Set.MapsTo (fun z : ℝ × Vec 3 => r • z) U V := by
    intro z hz
    apply hδV
    change dist (r • z) 0 < δ
    rw [dist_zero_right]
    exact (hnorm z hz).trans_le (min_le_left δ η)

  have hscale :
      Continuous (fun z : ℝ × Vec 3 => r • z) :=
    continuous_const.smul continuous_id

  have hscaledG :
      ContinuousOn
        (fun z : ℝ × Vec 3 => G (r • z)) U :=
    hG.comp hscale.continuousOn hmaps

  have hscaledSymm :
      ∀ z ∈ U, (G (r • z)).IsHermitian :=
    fun z hz => hSymm _ (hmaps hz)

  have hscaledPert :
      ∀ z ∈ U, ∀ w : Vec 4,
      ‖matrixAction (G (r • z)) w -
        referenceReflection w‖ ≤ a * ‖w‖ := by
    intro z hz w
    have hd : dist (r • z) 0 < η := by
      rw [dist_zero_right]
      exact (hnorm z hz).trans_le (min_le_right δ η)
    have hop := hηbound hd
    rw [dist_eq_norm] at hop
    calc
      ‖matrixAction (G (r • z)) w -
          referenceReflection w‖ =
          ‖(metricOperator (G (r • z)) -
              metricOperator (G 0)) w‖ := by
        simp only [
          ContinuousLinearMap.sub_apply,
          metric_operator_apply,
          hRef
        ]
      _ ≤
          ‖metricOperator (G (r • z)) -
              metricOperator (G 0)‖ * ‖w‖ :=
        ContinuousLinearMap.le_opNorm _ _
      _ ≤ a * ‖w‖ :=
        mul_le_mul_of_nonneg_right hop.le (norm_nonneg w)

  intro y hy
  exact recover_original_metric_with_sampling_error
    D hD U (fun z => G (r • z))
    a ha.le ha1 hU hconvex hscaledG
    hp hq hcontain hscaledSymm hscaledPert hsmall y hy


end

end Chronos.DimensionRobustShrinking

#print axioms Chronos.DimensionRobustShrinking.sampling_budget_four_valid

#print axioms Chronos.DimensionRobustShrinking.recover_original_metric_with_sampling_error

#print axioms Chronos.DimensionRobustShrinking.recover_robust_shrinking_chart_dimension4

#print speedDiamond

#print innerSpeed

#print front

#print FourLaw

