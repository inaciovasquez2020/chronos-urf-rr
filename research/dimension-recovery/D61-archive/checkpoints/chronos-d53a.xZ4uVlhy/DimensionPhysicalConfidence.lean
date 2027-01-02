import DimensionCanonicalChart
import Mathlib.Probability.Moments.SubGaussian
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
open Chronos.DimensionDiamondOpenness
open Chronos.DimensionCanonicalChart
open scoped BigOperators NNReal ENNReal
set_option autoImplicit false
set_option maxHeartbeats 3000000

#check ProbabilityTheory.hasSubgaussianMGF_of_mem_Icc
#check ProbabilityTheory.iIndepFun_pi
#check ProbabilityTheory.HasSubgaussianMGF.of_map
#check ProbabilityTheory.HasSubgaussianMGF.sum_of_iIndepFun
#check ProbabilityTheory.HasSubgaussianMGF.measure_ge_le
#check MeasureTheory.measurePreserving_eval
#check measureReal_union_le
#check front_range
#check chart_before_open

namespace Chronos.DimensionPhysicalConfidence

noncomputable section

def blockMean
    {X : Type*}
    (n : ℕ)
    (f : X → ℝ)
    (x : Fin n → X) : ℝ :=
  (∑ i : Fin n, f (x i)) / (n : ℝ)

theorem bounded_iid_block_mean_tail
    {X : Type*}
    [MeasurableSpace X]
    (μ : Measure X)
    [IsProbabilityMeasure μ]
    (f : X → ℝ)
    (hf : Measurable f)
    (hrange : ∀ x, f x ∈ Set.Icc (0 : ℝ) 1)
    (n : ℕ)
    (hn : 0 < n)
    (t : ℝ)
    (ht : 0 < t) :
    (Measure.pi (fun _ : Fin n => μ)).real
      {x | t < |blockMean n f x -
        (∫ z, f z ∂μ)|} ≤
      2 * Real.exp (-2 * (n : ℝ) * t^2) := by

  let Q := Measure.pi (fun _ : Fin n => μ)

  letI : IsProbabilityMeasure Q := by
    dsimp [Q]
    infer_instance

  let m : ℝ := ∫ z, f z ∂μ
  let Z : X → ℝ := fun z => f z - m
  let b : ℝ := (n : ℝ) * t

  have hnR : (0 : ℝ) < n := by
    exact_mod_cast hn

  have hb : 0 ≤ b :=
    mul_nonneg hnR.le ht.le

  have hZ : Measurable Z :=
    hf.sub_const m

  have hSingle :
      HasSubgaussianMGF Z (1/4 : ℝ≥0) μ := by

    have h :=
      hasSubgaussianMGF_of_mem_Icc
        hf.aemeasurable
        (ae_of_all μ hrange)

    have hc :
        (‖(1 : ℝ) - 0‖₊ / 2)^2 =
          (1/4 : ℝ≥0) := by
      norm_num

    rw [hc] at h
    exact h

  have hindep :
      iIndepFun
        (fun i : Fin n =>
          fun x : Fin n → X => Z (x i)) Q :=
    iIndepFun_pi
      (fun _ : Fin n => hZ.aemeasurable)

  have hsub (i : Fin n) :
      HasSubgaussianMGF
        (fun x : Fin n → X => Z (x i))
        (1/4 : ℝ≥0) Q := by

    have hm :=
      measurePreserving_eval
        (fun _ : Fin n => μ) i

    have hmap :
        HasSubgaussianMGF Z (1/4 : ℝ≥0)
          (Q.map (Function.eval i)) := by
      change HasSubgaussianMGF Z (1/4 : ℝ≥0)
        ((Measure.pi (fun _ : Fin n => μ)).map
          (Function.eval i))
      rw [hm.map_eq]
      exact hSingle

    exact HasSubgaussianMGF.of_map
      hm.measurable.aemeasurable hmap

  have hsum :=
    HasSubgaussianMGF.sum_of_iIndepFun
      hindep
      (c := fun _ : Fin n => (1/4 : ℝ≥0))
      (s := Finset.univ)
      (fun i _ => hsub i)

  have hc_sum :
      (∑ i : Fin n, (1/4 : ℝ≥0)) =
        (n : ℝ≥0) / 4 := by
    simp [nsmul_eq_mul, div_eq_mul_inv]

  rw [hc_sum] at hsum

  have he :
      -(b^2) /
        (2 * (((n : ℝ≥0) / 4 : ℝ≥0) : ℝ)) =
        -2 * (n : ℝ) * t^2 := by
    dsimp [b]
    push_cast
    field_simp [ne_of_gt hnR] <;> ring

  let A : Set (Fin n → X) :=
    {x | b ≤ ∑ i : Fin n, Z (x i)}

  let B : Set (Fin n → X) :=
    {x | b ≤ -(∑ i : Fin n, Z (x i))}

  have hplus :
      Q.real A ≤
        Real.exp (-2 * (n : ℝ) * t^2) := by
    have h := hsum.measure_ge_le hb
    rw [he] at h
    exact h

  have hminus :
      Q.real B ≤
        Real.exp (-2 * (n : ℝ) * t^2) := by
    have h := hsum.neg.measure_ge_le hb
    rw [he] at h
    exact h

  have hcenter (x : Fin n → X) :
      (∑ i : Fin n, Z (x i)) =
        (n : ℝ) * (blockMean n f x - m) := by

    have hs :
        (∑ i : Fin n, Z (x i)) =
          (∑ i : Fin n, f (x i)) -
            (n : ℝ) * m := by
      simp [Z, Finset.sum_sub_distrib, nsmul_eq_mul]

    rw [hs]
    unfold blockMean
    field_simp [ne_of_gt hnR] <;> ring

  have hcover :
      {x : Fin n → X |
        t < |blockMean n f x - m|} ⊆ A ∪ B := by

    intro x hx

    change t < |blockMean n f x - m| at hx

    by_cases hsign : 0 ≤ blockMean n f x - m

    · left
      rw [abs_of_nonneg hsign] at hx
      change b ≤ ∑ i : Fin n, Z (x i)
      rw [hcenter]
      exact mul_le_mul_of_nonneg_left hx.le hnR.le

    · right
      rw [abs_of_neg (lt_of_not_ge hsign)] at hx
      change b ≤ -(∑ i : Fin n, Z (x i))
      rw [hcenter]
      have hm :=
        mul_le_mul_of_nonneg_left hx.le hnR.le
      dsimp [b]
      linarith only [hm]

  change Q.real
    {x | t < |blockMean n f x - m|} ≤ _

  calc
    _ ≤ Q.real (A ∪ B) :=
      measureReal_mono hcover
    _ ≤ Q.real A + Q.real B :=
      measureReal_union_le A B
    _ ≤ _ := by
      linarith only [hplus, hminus]

def curvedBlockScore
    (U : Set (ℝ × Vec 3))
    (G : ℝ × Vec 3 → MetricMatrix 4)
    (x : Sample (Vec 3)) : ℝ :=
  front (encode (originalChartRel U G x))

theorem curved_block_score_measurable
    (U : Set (ℝ × Vec 3))
    (G : ℝ × Vec 3 → MetricMatrix 4)
    (hU : IsOpen U)
    (hG : ContinuousOn G U) :
    Measurable (curvedBlockScore U G) := by

  have hpair :
      MeasurableSet
        {z : (ℝ × Vec 3) × (ℝ × Vec 3) |
          chartBefore U (metricTimelike G)
            z.1 z.2} :=
    (chart_before_open U (metricTimelike G)
      (metric_admissibility_open U G hU hG)).measurableSet

  have hcode :
      Measurable (fun x : Sample (Vec 3) =>
        encode (originalChartRel U G x)) := by

    apply Chronos.FinitePushforward.encode_measurable

    intro i j

    have hi : Measurable
        (fun x : Sample (Vec 3) => x (slot i)) :=
      measurable_pi_apply _

    have hj : Measurable
        (fun x : Sample (Vec 3) => x (slot j)) :=
      measurable_pi_apply _

    have h := (hi.prodMk hj) hpair

    simpa [originalChartRel] using h

  exact (measurable_of_finite front).comp hcode

theorem curved_dimension4_failure_bound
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
    (n : ℕ)
    (hn : 0 < n) :
    (Measure.pi (fun _ : Fin n =>
      FourLaw (physicalProbability
        (Chronos.DimensionPhysicalShell.base
          (volume : Measure (Vec 3))) U G))).real
      {x | recoverDimension D
        (blockMean n (curvedBlockScore U G) x) ≠ some 4}
      ≤
        2 * Real.exp
          (-2 * (n : ℝ) * (p 4 / 18)^2) := by

  let μ := Chronos.DimensionPhysicalShell.base
    (volume : Measure (Vec 3))

  letI : μ.IsAddHaarMeasure :=
    base_is_haar (volume : Measure (Vec 3))

  let P := physicalProbability μ U G

  letI : IsProbabilityMeasure P :=
    (physical_probability_from_metric
      μ U G a ha ha1 hU hconvex hG
      hp hq hcontain hSymm hpert).1

  letI : IsProbabilityMeasure (FourLaw P) := by
    unfold FourLaw
    infer_instance

  have hpos : 0 < p 4 / 18 :=
    div_pos
      (Chronos.DimensionPhysicalTail.physical_positive_ge_three
        4 (by decide))
      (by norm_num)

  have htail :=
    bounded_iid_block_mean_tail
      (FourLaw P)
      (curvedBlockScore U G)
      (curved_block_score_measurable U G hU hG)
      (fun x => front_range
        (encode (originalChartRel U G x)))
      n hn (p 4 / 18) hpos

  apply (measureReal_mono ?_).trans htail

  intro x hx

  change recoverDimension D
    (blockMean n (curvedBlockScore U G) x) ≠ some 4 at hx

  change p 4 / 18 <
    |blockMean n (curvedBlockScore U G) x -
      originalMetricScore4 U G|

  by_contra! h

  exact hx
    (recover_original_metric_with_sampling_error
      D hD U G a ha ha1 hU hconvex hG hp hq
      hcontain hSymm hpert hsmall
      (blockMean n (curvedBlockScore U G) x) h)

end

end Chronos.DimensionPhysicalConfidence

#print axioms Chronos.DimensionPhysicalConfidence.bounded_iid_block_mean_tail

#print axioms Chronos.DimensionPhysicalConfidence.curved_block_score_measurable

#print axioms Chronos.DimensionPhysicalConfidence.curved_dimension4_failure_bound
