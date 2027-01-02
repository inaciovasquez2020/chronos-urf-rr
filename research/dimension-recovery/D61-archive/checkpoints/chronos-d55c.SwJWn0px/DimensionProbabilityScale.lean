import DimensionChronologicalScale
import Mathlib.Tactic

open Set MeasureTheory
open scoped ENNReal

open Chronos.DimensionMetricDensity
open Chronos.DimensionMetricDiamond
open Chronos.DimensionCausalEndpoint
open Chronos.DimensionMetricScaleInvariant
open Chronos.DimensionChronologicalScale
open Chronos.DimensionPhysicalMeasureCore
open Chronos.DimensionPhysicalMeasure
open Chronos.DimensionPhysicalNormalizationCore
open Chronos.DimensionNormalizedPhysicalMeasure

set_option autoImplicit false
set_option maxHeartbeats 3000000

#print metricMeasure
#print weightedMeasure
#print normalizeMeasure
#print physicalProbability

namespace Chronos.DimensionProbabilityScale

noncomputable section

theorem normalize_measure_scale
    {X : Type*}
    [MeasurableSpace X]
    (ν : Measure X)
    (k : ℝ≥0∞)
    (hk0 : k ≠ 0)
    (hkfin : k ≠ ⊤)
    (hm0 : ν univ ≠ 0)
    (hmfin : ν univ ≠ ⊤) :
    normalizeMeasure (k • ν) =
      normalizeMeasure ν := by
  let m : ℝ≥0∞ := ν univ

  have hkm0 : k * m ≠ 0 :=
    mul_ne_zero hk0 hm0

  have hkmfin : k * m ≠ ⊤ := by
    exact ENNReal.mul_ne_top hkfin hmfin

  have hm :
      m * m⁻¹ = 1 :=
    ENNReal.mul_inv_cancel hm0 hmfin

  have hkm :
      (k * m)⁻¹ * (k * m) = 1 := by
    rw [mul_comm]
    exact ENNReal.mul_inv_cancel hkm0 hkmfin

  have hcoeff :
      (k * m)⁻¹ * k = m⁻¹ := by
    calc
      (k * m)⁻¹ * k =
          ((k * m)⁻¹ * k) * (m * m⁻¹) := by
            rw [hm, mul_one]
      _ = ((k * m)⁻¹ * (k * m)) * m⁻¹ := by
            ac_rfl
      _ = m⁻¹ := by
            rw [hkm, one_mul]

  unfold normalizeMeasure
  rw [Measure.smul_apply, smul_eq_mul, smul_smul]
  change ((k * m)⁻¹ * k) • ν = m⁻¹ • ν
  rw [hcoeff]

theorem metric_measure_scale_four
    (μ : Measure (ℝ × Vec 3))
    (U : Set (ℝ × Vec 3))
    (G : ℝ × Vec 3 → MetricMatrix 4)
    (c : ℝ)
    (hc : 0 < c)
    (hmeas :
      Measurable
        ((chartDiamond U (metricTimelike G)).indicator
          (fun z => ENNReal.ofReal
            (metricDensity (G z))))) :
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

  exact lintegral_const_mul _ hmeas

theorem physical_probability_scale_four
    (μ : Measure (ℝ × Vec 3))
    (U : Set (ℝ × Vec 3))
    (G : ℝ × Vec 3 → MetricMatrix 4)
    (c : ℝ)
    (hc : 0 < c)
    (hmeas :
      Measurable
        ((chartDiamond U (metricTimelike G)).indicator
          (fun z => ENNReal.ofReal
            (metricDensity (G z)))))
    (hm0 : metricMeasure μ U G univ ≠ 0)
    (hmfin : metricMeasure μ U G univ ≠ ⊤) :
    physicalProbability μ U (fun z => c • G z) =
      physicalProbability μ U G := by

  unfold physicalProbability

  rw [metric_measure_scale_four μ U G c hc hmeas]

  apply normalize_measure_scale

  · exact ne_of_gt
      (ENNReal.ofReal_pos.mpr (pow_pos hc 2))

  · exact ENNReal.ofReal_ne_top

  · exact hm0

  · exact hmfin

end

end Chronos.DimensionProbabilityScale

#print axioms Chronos.DimensionProbabilityScale.normalize_measure_scale
#print axioms Chronos.DimensionProbabilityScale.metric_measure_scale_four
#print axioms Chronos.DimensionProbabilityScale.physical_probability_scale_four
