import DimensionRobustShrinking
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
open Chronos.DimensionRobustShrinking
set_option autoImplicit false

#print speedBefore
#print speedDiamond
#check convex_ball
#check Prod.norm_def
#check recover_robust_shrinking_chart_dimension4

namespace Chronos.DimensionCanonicalChart

noncomputable section

def canonicalChart4 : Set (ℝ × Vec 3) :=
  Metric.ball 0
    (2 + innerSpeed samplingBudget4)

theorem speed_diamond_in_explicit_ball
    (c : ℝ)
    (hc : 0 < c) :
    (speedDiamond c : Set (ℝ × Vec 3)) ⊆
      Metric.ball 0 (2 + c) := by

  intro z hz

  change
    speedBefore c (0,0) z ∧
    speedBefore c z (1,0) at hz

  have hL : ‖z.2‖ < c * z.1 := by
    have h := hz.1
    simp [speedBefore] at h
    aesop

  have hR : ‖z.2‖ < c * (1 - z.1) := by
    have h := hz.2
    simp [speedBefore] at h
    aesop

  have ht0 : 0 < z.1 := by
    by_contra! h
    have hm :=
      mul_nonpos_of_nonneg_of_nonpos hc.le h
    linarith only [hL, hm, norm_nonneg z.2]

  have ht1 : z.1 < 1 := by
    by_contra! h
    have hm :=
      mul_nonpos_of_nonneg_of_nonpos
        hc.le (sub_nonpos.mpr h)
    linarith only [hR, hm, norm_nonneg z.2]

  have hs : ‖z.2‖ < c :=
    hL.trans
      (by simpa using mul_lt_mul_of_pos_left ht1 hc)

  change dist z 0 < 2 + c

  rw [
    dist_zero_right,
    Prod.norm_def,
    Real.norm_eq_abs,
    abs_of_pos ht0
  ]

  apply max_lt
  · linarith only [ht1, hc]
  · linarith only [hs]

theorem recover_canonical_shrinking_chart4
    (D : ℕ)
    (hD : 4 ≤ D)
    (V : Set (ℝ × Vec 3))
    (G : ℝ × Vec 3 → MetricMatrix 4)
    (hV : IsOpen V)
    (h0 : (0 : ℝ × Vec 3) ∈ V)
    (hG : ContinuousOn G V)
    (hSymm : ∀ z ∈ V, (G z).IsHermitian)
    (hRef : ∀ w : Vec 4,
      matrixAction (G 0) w = referenceReflection w) :
    ∃ ε : ℝ, 0 < ε ∧
      ∀ r : ℝ, 0 < r → r < ε →
        ∀ y : ℝ,
          |y - originalMetricScore4
            canonicalChart4
            (fun z => G (r • z))| ≤ p 4 / 18 →
          recoverDimension D y = some 4 := by

  obtain ⟨ha, ha1, hsmall⟩ :=
    sampling_budget_four_valid

  let c := innerSpeed samplingBudget4

  have hc : 0 < c :=
    (metric_speeds_positive
      samplingBudget4 ha.le ha1).1

  have hU : IsOpen canonicalChart4 :=
    Metric.isOpen_ball

  have hconvex : Convex ℝ canonicalChart4 := by
    unfold canonicalChart4
    exact convex_ball _ _

  have hp : ((0,0) : ℝ × Vec 3) ∈ canonicalChart4 := by
    change dist (0 : ℝ × Vec 3) 0 < 2 + c
    rw [dist_self]
    linarith only [hc]

  have hq : ((1,0) : ℝ × Vec 3) ∈ canonicalChart4 := by
    change dist ((1 : ℝ), (0 : Vec 3)) 0 < 2 + c
    rw [dist_zero_right]
    have hn :
        ‖((1 : ℝ), (0 : Vec 3))‖ = 1 := by
      norm_num [Prod.norm_def]
    rw [hn]
    linarith only [hc]

  have hcontain :
      speedDiamond
        (innerSpeed samplingBudget4) ⊆ canonicalChart4 :=
    speed_diamond_in_explicit_ball c hc

  have hbounded :
      ∀ z ∈ canonicalChart4, ‖z‖ ≤ 2 + c := by
    intro z hz
    change dist z 0 < 2 + c at hz
    rw [dist_zero_right] at hz
    exact hz.le

  exact recover_robust_shrinking_chart_dimension4
    D hD canonicalChart4 V G
    samplingBudget4 (2 + c)
    ha ha1 hsmall
    hU hconvex hp hq hcontain hbounded
    hV h0 hG hSymm hRef

end

end Chronos.DimensionCanonicalChart

#print axioms Chronos.DimensionCanonicalChart.speed_diamond_in_explicit_ball

#print axioms Chronos.DimensionCanonicalChart.recover_canonical_shrinking_chart4
