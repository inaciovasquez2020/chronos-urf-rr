import DimensionProbabilityScale
import Mathlib.Tactic

open Set MeasureTheory
open scoped ENNReal

open Chronos.DimensionMetricDensity
open Chronos.DimensionMetricDiamond
open Chronos.DimensionCausalEndpoint
open Chronos.DimensionChronologicalScale
open Chronos.DimensionProbabilityScale
open Chronos.DimensionPhysicalMeasure
open Chronos.DimensionNormalizedPhysicalMeasure
open Chronos.DimensionOriginalMetricRecovery
open Chronos.DimensionPhysicalConfidence
open Chronos.DimensionLocalConfidence
open Chronos.DimensionCanonicalChart
open Chronos.DimensionPhysicalTail

set_option autoImplicit false
set_option maxHeartbeats 3000000

#check curvedBlockScore
#check originalChartRel
#check failureProbability4
#check canonical_shrinking_failure_bound
#check physical_probability_scale_four

namespace Chronos.DimensionDecoderScale

noncomputable section

abbrev coordinateBase4 : Measure (ℝ × Vec 3) :=
  Chronos.DimensionPhysicalShell.base
    (volume : Measure (Vec 3))

theorem curved_block_score_scale
    (U : Set (ℝ × Vec 3))
    (G : ℝ × Vec 3 → MetricMatrix 4)
    (c : ℝ)
    (hc : 0 < c) :
    curvedBlockScore U (fun z => c • G z) =
      curvedBlockScore U G := by

  funext x

  have hrel :
      originalChartRel U (fun z => c • G z) x =
        originalChartRel U G x := by
    funext i j
    unfold originalChartRel
    have hiff :=
      chart_before_scale U G c hc
        (x (Chronos.PhysicalFourEvent.slot i))
        (x (Chronos.PhysicalFourEvent.slot j))
    by_cases h :
        chartBefore U (metricTimelike G)
          (x (Chronos.PhysicalFourEvent.slot i))
          (x (Chronos.PhysicalFourEvent.slot j))
    · have hs :
          chartBefore U
            (metricTimelike (fun z => c • G z))
            (x (Chronos.PhysicalFourEvent.slot i))
            (x (Chronos.PhysicalFourEvent.slot j)) :=
        hiff.mpr h
      simp [h, hs]
    · have hs :
          ¬ chartBefore U
            (metricTimelike (fun z => c • G z))
            (x (Chronos.PhysicalFourEvent.slot i))
            (x (Chronos.PhysicalFourEvent.slot j)) :=
        fun hh => h (hiff.mp hh)
      simp [h, hs]

  unfold curvedBlockScore
  rw [hrel]

theorem failure_probability_scale_four
    (D : ℕ)
    (U : Set (ℝ × Vec 3))
    (G : ℝ × Vec 3 → MetricMatrix 4)
    (c : ℝ)
    (hc : 0 < c)
    (n : ℕ)
    (hmeas :
      Measurable
        ((chartDiamond U (metricTimelike G)).indicator
          (fun z => ENNReal.ofReal
            (metricDensity (G z)))))
    (hm0 :
      metricMeasure coordinateBase4 U G univ ≠ 0)
    (hmfin :
      metricMeasure coordinateBase4 U G univ ≠ ⊤) :
    failureProbability4 D U (fun z => c • G z) n =
      failureProbability4 D U G n := by

  have hprob :=
    physical_probability_scale_four
      coordinateBase4 U G c hc hmeas hm0 hmfin

  have hscore :=
    curved_block_score_scale U G c hc

  unfold failureProbability4
  rw [hprob, hscore]

theorem canonical_pullback_failure_bound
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
          Measurable
            ((chartDiamond canonicalChart4
              (metricTimelike (fun z => G (r • z)))).indicator
              (fun z => ENNReal.ofReal
                (metricDensity (G (r • z))))) →
          metricMeasure coordinateBase4 canonicalChart4
            (fun z => G (r • z)) univ ≠ 0 →
          metricMeasure coordinateBase4 canonicalChart4
            (fun z => G (r • z)) univ ≠ ⊤ →
          failureProbability4 D canonicalChart4
            (fun z => (r^2) • G (r • z)) n ≤
              2 * Real.exp
                (-2 * (n : ℝ) * (p 4 / 18)^2) := by

  obtain ⟨ε, hε, hbound⟩ :=
    canonical_shrinking_failure_bound
      D hD V G hV h0 hG hSymm hRef

  refine ⟨ε, hε, ?_⟩

  intro r hr hrε n hn hmeas hm0 hmfin

  rw [failure_probability_scale_four
    D canonicalChart4
    (fun z => G (r • z))
    (r^2) (pow_pos hr 2)
    n hmeas hm0 hmfin]

  exact hbound r hr hrε n hn

end

end Chronos.DimensionDecoderScale

#print axioms Chronos.DimensionDecoderScale.curved_block_score_scale
#print axioms Chronos.DimensionDecoderScale.failure_probability_scale_four
#print axioms Chronos.DimensionDecoderScale.canonical_pullback_failure_bound
