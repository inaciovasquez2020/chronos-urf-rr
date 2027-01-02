import DimensionPhysicalConfidence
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
open ProbabilityTheory
open Chronos.DimensionScoreBounds
open Chronos.DimensionCanonicalChart
open scoped BigOperators NNReal ENNReal
open Chronos.DimensionPhysicalConfidence
set_option autoImplicit false
set_option maxHeartbeats 3000000

#check recoverDimension_correct
#check recoverDimension_sound
#check Finset.measurable_sum
#check curved_dimension4_failure_bound

namespace Chronos.DimensionLocalConfidence

noncomputable section

def failureProbability4
    (D : ℕ)
    (U : Set (ℝ × Vec 3))
    (G : ℝ × Vec 3 → MetricMatrix 4)
    (n : ℕ) : ℝ :=
  (Measure.pi (fun _ : Fin n =>
    FourLaw (physicalProbability
      (Chronos.DimensionPhysicalShell.base
        (volume : Measure (Vec 3))) U G))).real
    {x | recoverDimension D
      (blockMean n (curvedBlockScore U G) x) ≠ some 4}

theorem decoder4_failure_measurable
    {X : Type*}
    [MeasurableSpace X]
    (D n : ℕ)
    (hD : 4 ≤ D)
    (f : X → ℝ)
    (hf : Measurable f) :
    MeasurableSet
      {x : Fin n → X |
        recoverDimension D
          (blockMean n f x) ≠ some 4} := by

  have hm :
      Measurable (blockMean n f : (Fin n → X) → ℝ) := by

    unfold blockMean

    exact
      (Finset.measurable_sum Finset.univ
        (fun i _ => hf.comp
          (measurable_pi_apply i))).div_const _

  have hiff (x : Fin n → X) :
      recoverDimension D (blockMean n f x) = some 4 ↔
        |blockMean n f x - p 4| ≤ p 4 / 9 := by

    constructor

    · intro h
      exact
        (recoverDimension_sound
          D 4 (blockMean n f x) h).2.2

    · intro h
      exact recoverDimension_correct
        D 4 (blockMean n f x)
        ⟨by decide, hD, h⟩

  have he :
      {x : Fin n → X |
        recoverDimension D (blockMean n f x) ≠ some 4} =
      {x : Fin n → X |
        p 4 / 9 < |blockMean n f x - p 4|} := by

    ext x

    change
      (recoverDimension D (blockMean n f x) ≠ some 4) ↔
        p 4 / 9 < |blockMean n f x - p 4|

    rw [← not_le]

    exact not_congr (hiff x)

  rw [he]

  exact measurableSet_lt
    measurable_const
    ((hm.sub_const (p 4)).abs)


theorem shrinking_chart_failure_bound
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
        ∀ n : ℕ, 0 < n →
          failureProbability4 D U
            (fun z => G (r • z)) n ≤
            2 * Real.exp
              (-2 * (n : ℝ) * (p 4 / 18)^2) := by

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

  intro n hn
  exact curved_dimension4_failure_bound
    D hD U (fun z => G (r • z))
    a ha.le ha1 hU hconvex hscaledG
    hp hq hcontain hscaledSymm hscaledPert hsmall n hn


theorem canonical_shrinking_failure_bound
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
        ∀ n : ℕ, 0 < n →
          failureProbability4 D canonicalChart4
            (fun z => G (r • z)) n ≤
            2 * Real.exp
              (-2 * (n : ℝ) * (p 4 / 18)^2) := by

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

  exact shrinking_chart_failure_bound
    D hD canonicalChart4 V G
    samplingBudget4 (2 + c)
    ha ha1 hsmall
    hU hconvex hp hq hcontain hbounded
    hV h0 hG hSymm hRef


theorem canonical_shrinking_confidence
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
        ∀ n : ℕ, 0 < n →
          ∀ δ : ℝ, 0 < δ →
            162 * Real.log (2 / δ) ≤
              (n : ℝ) * (p 4)^2 →
            failureProbability4 D canonicalChart4
              (fun z => G (r • z)) n ≤ δ := by

  obtain ⟨ε, hε, hbound⟩ :=
    canonical_shrinking_failure_bound
      D hD V G hV h0 hG hSymm hRef

  refine ⟨ε, hε, ?_⟩

  intro r hr hrε n hn δ hδ hN

  have hdiv : 0 < (2 : ℝ) / δ :=
    div_pos (by norm_num) hδ

  have he :
      -2 * (n : ℝ) * (p 4 / 18)^2 ≤
        -Real.log (2 / δ) := by
    nlinarith only [hN]

  calc
    _ ≤ 2 * Real.exp
          (-2 * (n : ℝ) * (p 4 / 18)^2) :=
      hbound r hr hrε n hn

    _ ≤ 2 * Real.exp (-Real.log (2 / δ)) :=
      mul_le_mul_of_nonneg_left
        (Real.exp_le_exp_of_le he)
        (by norm_num)

    _ = δ := by
      rw [Real.exp_neg, Real.exp_log hdiv]
      field_simp [ne_of_gt hδ] <;> ring

end

end Chronos.DimensionLocalConfidence

#print axioms Chronos.DimensionLocalConfidence.decoder4_failure_measurable

#print axioms Chronos.DimensionLocalConfidence.shrinking_chart_failure_bound

#print axioms Chronos.DimensionLocalConfidence.canonical_shrinking_failure_bound

#print axioms Chronos.DimensionLocalConfidence.canonical_shrinking_confidence
