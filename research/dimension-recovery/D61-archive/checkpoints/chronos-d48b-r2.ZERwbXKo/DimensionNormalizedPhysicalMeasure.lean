import DimensionPhysicalNormalizationCore
import DimensionPhysicalMeasure
import DimensionGeometricVolume

open Set MeasureTheory
open scoped ENNReal

open Chronos.DimensionMetricDensity
open Chronos.DimensionMetricDiamond
open Chronos.DimensionCausalEndpoint
open Chronos.DimensionMetricIntegrated
open Chronos.DimensionMetricMeasurability
open Chronos.DimensionPhysicalMeasure
open Chronos.DimensionGeometricVolume
open Chronos.DimensionPhysicalNormalizationCore

noncomputable section

set_option maxHeartbeats 3000000

namespace Chronos.DimensionNormalizedPhysicalMeasure

variable {n : ℕ}

def physicalProbability
    (μ : Measure (ℝ × Vec n))
    (U : Set (ℝ × Vec n))
    (G : ℝ × Vec n → MetricMatrix (n+1)) :
    Measure (ℝ × Vec n) :=
  normalizeMeasure (metricMeasure μ U G)

theorem metric_mass_positive_finite
    (μ : Measure (ℝ × Vec n))
    (U : Set (ℝ × Vec n))
    (G : ℝ × Vec n → MetricMatrix (n+1))
    (a : ℝ)
    (ha : 0 ≤ a)
    (ha1 : a < 1)
    (hU : IsOpen U)
    (hG : ContinuousOn G U)
    (hSymm : ∀ z ∈ U, Matrix.IsHermitian (G z))
    (hpert :
      ∀ z ∈ U, ∀ w : Vec (n+1),
        ‖matrixAction (G z) w -
          referenceReflection w‖ ≤ a * ‖w‖)
    (hμ0 :
      0 < μ (chartDiamond U (metricTimelike G)))
    (hμT :
      μ (chartDiamond U (metricTimelike G)) < ⊤) :
    0 < metricMeasure μ U G univ ∧
      metricMeasure μ U G univ < ⊤ := by

  have hlo :
      0 < ENNReal.ofReal (lowerDensity (n+1) a) :=
    ENNReal.ofReal_pos.mpr
      (lower_density_positive (n+1) a ha1)

  have hhi :
      ENNReal.ofReal (upperDensity (n+1) a) < ⊤ := by
    simp

  have hb :=
    metric_physical_measure_bounds
      μ U G a ha ha1 hU hG hSymm hpert

  exact mass_positive_finite_of_bounds
    (metricMeasure μ U G)
    (μ (chartDiamond U (metricTimelike G)))
    (ENNReal.ofReal (lowerDensity (n+1) a))
    (ENNReal.ofReal (upperDensity (n+1) a))
    hμ0 hμT hlo hhi hb

theorem metric_mass_supported
    (μ : Measure (ℝ × Vec n))
    (U : Set (ℝ × Vec n))
    (G : ℝ × Vec n → MetricMatrix (n+1))
    (hU : IsOpen U)
    (hG : ContinuousOn G U) :
    metricMeasure μ U G
      (chartDiamond U (metricTimelike G)) =
    metricMeasure μ U G univ := by

  have hC :=
    metric_diamond_measurable U G hU hG

  rw [
    metric_measure_apply μ U
      (chartDiamond U (metricTimelike G))
      G hU hG hC,
    metric_measure_apply μ U univ
      G hU hG MeasurableSet.univ
  ]

  simp

theorem metric_probability
    (μ : Measure (ℝ × Vec n))
    (U : Set (ℝ × Vec n))
    (G : ℝ × Vec n → MetricMatrix (n+1))
    (a : ℝ)
    (ha : 0 ≤ a)
    (ha1 : a < 1)
    (hU : IsOpen U)
    (hG : ContinuousOn G U)
    (hSymm : ∀ z ∈ U, Matrix.IsHermitian (G z))
    (hpert :
      ∀ z ∈ U, ∀ w : Vec (n+1),
        ‖matrixAction (G z) w -
          referenceReflection w‖ ≤ a * ‖w‖)
    (hμ0 :
      0 < μ (chartDiamond U (metricTimelike G)))
    (hμT :
      μ (chartDiamond U (metricTimelike G)) < ⊤) :
    IsProbabilityMeasure (physicalProbability μ U G) ∧
      physicalProbability μ U G
        (chartDiamond U (metricTimelike G)) = 1 := by

  have hmass :=
    metric_mass_positive_finite
      μ U G a ha ha1 hU hG hSymm hpert hμ0 hμT

  have hp :
      IsProbabilityMeasure (physicalProbability μ U G) :=
    normalizeMeasure_probability
      (metricMeasure μ U G) hmass.1 hmass.2

  have hs :=
    metric_mass_supported μ U G hU hG

  refine ⟨hp, ?_⟩

  calc
    physicalProbability μ U G
        (chartDiamond U (metricTimelike G)) =
      physicalProbability μ U G univ := by
        simp only [
          physicalProbability,
          normalizeMeasure_apply,
          hs
        ]
    _ = 1 := isProbabilityMeasure_iff.mp hp

theorem physical_probability_from_sandwich
    (μ : Measure (ℝ × Vec n))
    [μ.IsAddHaarMeasure]
    (U : Set (ℝ × Vec n))
    (G : ℝ × Vec n → MetricMatrix (n+1))
    (a l h : ℝ)
    (ha : 0 ≤ a)
    (ha1 : a < 1)
    (hl : 0 < l)
    (hh : 0 < h)
    (hU : IsOpen U)
    (hG : ContinuousOn G U)
    (hSymm : ∀ z ∈ U, Matrix.IsHermitian (G z))
    (hpert :
      ∀ z ∈ U, ∀ w : Vec (n+1),
        ‖matrixAction (G z) w -
          referenceReflection w‖ ≤ a * ‖w‖)
    (hinner :
      speedDiamond l ⊆
        chartDiamond U (metricTimelike G))
    (houter :
      chartDiamond U (metricTimelike G) ⊆
        speedDiamond h) :
    IsProbabilityMeasure (physicalProbability μ U G) ∧
      physicalProbability μ U G
        (chartDiamond U (metricTimelike G)) = 1 := by

  have hμ0 :=
    curved_volume_positive μ
      (chartDiamond U (metricTimelike G))
      l hl hinner

  have hμT :=
    curved_volume_finite μ
      (chartDiamond U (metricTimelike G))
      h hh houter

  exact metric_probability
    μ U G a ha ha1 hU hG hSymm hpert hμ0 hμT

end Chronos.DimensionNormalizedPhysicalMeasure

#print axioms Chronos.DimensionNormalizedPhysicalMeasure.metric_mass_positive_finite
#print axioms Chronos.DimensionNormalizedPhysicalMeasure.metric_mass_supported
#print axioms Chronos.DimensionNormalizedPhysicalMeasure.metric_probability
#print axioms Chronos.DimensionNormalizedPhysicalMeasure.physical_probability_from_sandwich
