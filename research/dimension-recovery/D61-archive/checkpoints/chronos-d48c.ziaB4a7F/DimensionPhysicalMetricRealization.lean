import DimensionNormalizedPhysicalMeasure
import DimensionMetricIntegrated

open Set MeasureTheory
open scoped ENNReal

open Chronos.DimensionMetricDensity
open Chronos.DimensionMetricCone
open Chronos.DimensionMetricDiamond
open Chronos.DimensionCausalEndpoint
open Chronos.DimensionMetricVolumeBudget
open Chronos.DimensionMetricIntegrated
open Chronos.DimensionPhysicalMeasure
open Chronos.DimensionNormalizedPhysicalMeasure

noncomputable section

set_option maxHeartbeats 3000000

namespace Chronos.DimensionPhysicalMetricRealization

variable {n : ℕ}

theorem physical_probability_from_metric
    (μ : Measure (ℝ × Vec n))
    [μ.IsAddHaarMeasure]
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
    IsProbabilityMeasure
      (physicalProbability μ U G) ∧
    physicalProbability μ U G
      (chartDiamond U (metricTimelike G)) = 1 := by

  have hs :=
    metric_diamond_sandwich
      U G a ha ha1 hconvex
      hp hq hcontain hSymm hpert

  have hv :=
    metric_speeds_positive a ha ha1

  exact physical_probability_from_sandwich
    μ U G a
    (innerSpeed a) (outerSpeed a)
    ha ha1 hv.1 hv.2
    hU hG hSymm hpert
    hs.1 hs.2

theorem actual_physical_mass_distortion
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
    ∃ k : ℝ,
      1 ≤ k ∧
      k^2 = 1 / (distortion a)^(3*(n+1)-2) ∧
      ENNReal.ofReal (lowerDensity (n+1) a) *
          μ (speedDiamond (innerSpeed a)) ≤
        metricMeasure μ U G univ ∧
      metricMeasure μ U G univ /
        (ENNReal.ofReal (lowerDensity (n+1) a) *
          μ (speedDiamond (innerSpeed a))) ≤
        ENNReal.ofReal k := by

  have hs :=
    metric_diamond_sandwich
      U G a ha ha1 hconvex
      hp hq hcontain hSymm hpert

  have hb :=
    metric_physical_measure_bounds
      μ U G a ha ha1 hU hG hSymm hpert

  obtain ⟨k, hk, hk2, hratio⟩ :=
    integrated_envelope_distortion
      (μ := μ) (n := n)
      hn U G a ha ha1 hconvex
      hp hq hcontain hSymm hpert

  refine ⟨k, hk, hk2, ?_, ?_⟩

  · exact le_trans
      (mul_le_mul_left'
        (measure_mono hs.1)
        (ENNReal.ofReal
          (lowerDensity (n+1) a)))
      hb.1

  · calc
      metricMeasure μ U G univ /
          (ENNReal.ofReal (lowerDensity (n+1) a) *
            μ (speedDiamond (innerSpeed a))) ≤
        (ENNReal.ofReal (upperDensity (n+1) a) *
          μ (chartDiamond U (metricTimelike G))) /
          (ENNReal.ofReal (lowerDensity (n+1) a) *
            μ (speedDiamond (innerSpeed a))) := by
              simp only [div_eq_mul_inv]
              exact mul_le_mul_right' hb.2 _
      _ ≤ ENNReal.ofReal k := hratio

end Chronos.DimensionPhysicalMetricRealization

#print axioms Chronos.DimensionPhysicalMetricRealization.physical_probability_from_metric
#print axioms Chronos.DimensionPhysicalMetricRealization.actual_physical_mass_distortion
