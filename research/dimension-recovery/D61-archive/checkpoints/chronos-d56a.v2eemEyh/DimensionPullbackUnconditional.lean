import DimensionDecoderScale
import Mathlib.Tactic

open Set MeasureTheory
open scoped ENNReal

open Chronos.DimensionMetricDensity
open Chronos.DimensionMetricDiamond
open Chronos.DimensionCausalEndpoint
open Chronos.DimensionMetricScaleInvariant
open Chronos.DimensionChronologicalScale
open Chronos.DimensionProbabilityScale
open Chronos.DimensionDecoderScale
open Chronos.DimensionPhysicalMeasureCore
open Chronos.DimensionPhysicalMeasure
open Chronos.DimensionPhysicalNormalizationCore
open Chronos.DimensionNormalizedPhysicalMeasure
open Chronos.DimensionPhysicalConfidence
open Chronos.DimensionLocalConfidence
open Chronos.DimensionCanonicalChart
open Chronos.DimensionPhysicalTail

set_option autoImplicit false
set_option maxHeartbeats 3000000

namespace Chronos.DimensionPullbackUnconditional

noncomputable section

theorem normalize_measure_scale_all
    {X : Type*}
    [MeasurableSpace X]
    (ν : Measure X)
    (k : ℝ≥0∞)
    (hk0 : k ≠ 0)
    (hkfin : k ≠ ⊤) :
    normalizeMeasure (k • ν) =
      normalizeMeasure ν := by

  by_cases hm0 : ν univ = 0

  · have hν : ν = 0 := by
      apply Measure.ext
      intro s hs
      have hle : ν s ≤ ν univ :=
        measure_mono (Set.subset_univ s)
      rw [hm0] at hle
      have hv : ν s = 0 :=
        le_antisymm hle (zero_le _)
      simp [hv]
    simp [hν, normalizeMeasure]

  · by_cases hmfin : ν univ = ⊤

    · have hk : k * ⊤ = ⊤ := by
        exact ENNReal.mul_top hk0
      unfold normalizeMeasure
      rw [Measure.smul_apply, smul_eq_mul, hmfin, hk]
      simp

    · exact normalize_measure_scale
        ν k hk0 hkfin hm0 hmfin

theorem metric_measure_scale_four_all
    (μ : Measure (ℝ × Vec 3))
    (U : Set (ℝ × Vec 3))
    (G : ℝ × Vec 3 → MetricMatrix 4)
    (c : ℝ)
    (hc : 0 < c) :
    metricMeasure μ U (fun z => c • G z) =
      ENNReal.ofReal (c^2) • metricMeasure μ U G := by

  unfold metricMeasure weightedMeasure
  rw [chart_diamond_scale U G c hc]

  let B := chartDiamond U (metricTimelike G)

  have hdensity :
      B.indicator
        (fun z => ENNReal.ofReal
          (metricDensity (c • G z))) =
      fun z => ENNReal.ofReal (c^2) *
        B.indicator
          (fun z => ENNReal.ofReal
            (metricDensity (G z))) z := by
    funext z
    by_cases hz : z ∈ B
    · simp only [Set.indicator_of_mem hz]
      rw [metric_density_scale_four (G z) c hc]
      rw [ENNReal.ofReal_mul (sq_nonneg c)]
    · simp [Set.indicator_of_notMem hz]

  change
    μ.withDensity
      (B.indicator
        (fun z => ENNReal.ofReal
          (metricDensity (c • G z)))) =
    ENNReal.ofReal (c^2) •
      μ.withDensity
        (B.indicator
          (fun z => ENNReal.ofReal
            (metricDensity (G z))))

  rw [hdensity]

  apply Measure.ext
  intro s hs

  rw [withDensity_apply _ hs,
      Measure.smul_apply,
      withDensity_apply _ hs]

  simp only [smul_eq_mul]

  have hkfin : ENNReal.ofReal (c^2) ≠ ⊤ :=
    ENNReal.ofReal_ne_top

  first
  | exact lintegral_const_mul'' _ _ hkfin
  | exact?

theorem physical_probability_scale_four_all
    (μ : Measure (ℝ × Vec 3))
    (U : Set (ℝ × Vec 3))
    (G : ℝ × Vec 3 → MetricMatrix 4)
    (c : ℝ)
    (hc : 0 < c) :
    physicalProbability μ U (fun z => c • G z) =
      physicalProbability μ U G := by

  unfold physicalProbability

  rw [metric_measure_scale_four_all μ U G c hc]

  apply normalize_measure_scale_all

  · exact ne_of_gt
      (ENNReal.ofReal_pos.mpr (pow_pos hc 2))

  · exact ENNReal.ofReal_ne_top

theorem failure_probability_scale_four_all
    (D : ℕ)
    (U : Set (ℝ × Vec 3))
    (G : ℝ × Vec 3 → MetricMatrix 4)
    (c : ℝ)
    (hc : 0 < c)
    (n : ℕ) :
    failureProbability4 D U (fun z => c • G z) n =
      failureProbability4 D U G n := by

  have hprob :=
    physical_probability_scale_four_all
      coordinateBase4 U G c hc

  have hscore :=
    curved_block_score_scale U G c hc

  unfold failureProbability4
  rw [hprob, hscore]

theorem canonical_pullback_failure_bound_all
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
            (fun z => (r^2) • G (r • z)) n ≤
              2 * Real.exp
                (-2 * (n : ℝ) * (p 4 / 18)^2) := by

  obtain ⟨ε, hε, hbound⟩ :=
    canonical_shrinking_failure_bound
      D hD V G hV h0 hG hSymm hRef

  refine ⟨ε, hε, ?_⟩

  intro r hr hrε n hn

  rw [failure_probability_scale_four_all
    D canonicalChart4
    (fun z => G (r • z))
    (r^2) (pow_pos hr 2) n]

  exact hbound r hr hrε n hn

end

end Chronos.DimensionPullbackUnconditional

#print axioms Chronos.DimensionPullbackUnconditional.normalize_measure_scale_all
#print axioms Chronos.DimensionPullbackUnconditional.metric_measure_scale_four_all
#print axioms Chronos.DimensionPullbackUnconditional.physical_probability_scale_four_all
#print axioms Chronos.DimensionPullbackUnconditional.failure_probability_scale_four_all
#print axioms Chronos.DimensionPullbackUnconditional.canonical_pullback_failure_bound_all
