import DimensionPhysicalMeasureCore
import DimensionMetricIntegrated
import DimensionEndpointStability
import DimensionMetricMeasurability

open Set MeasureTheory
open scoped ENNReal

open Chronos.DimensionMetricDensity
open Chronos.DimensionMetricDiamond
open Chronos.DimensionCausalEndpoint
open Chronos.DimensionMetricIntegrated
open Chronos.DimensionEndpointStability
open Chronos.DimensionMetricMeasurability
open Chronos.DimensionPhysicalMeasureCore

noncomputable section

set_option maxHeartbeats 3000000

namespace Chronos.DimensionPhysicalMeasure

variable {n : ℕ}

def metricMeasure
    (μ : Measure (ℝ × Vec n))
    (U : Set (ℝ × Vec n))
    (G : ℝ × Vec n → MetricMatrix (n+1)) :
    Measure (ℝ × Vec n) :=
  weightedMeasure μ
    (chartDiamond U (metricTimelike G))
    (fun z => ENNReal.ofReal (metricDensity (G z)))

theorem chart_density_measurable
    (U : Set (ℝ × Vec n))
    (G : ℝ × Vec n → MetricMatrix (n+1))
    (hG : ContinuousOn G U) :
    Measurable
      (fun z : U =>
        ENNReal.ofReal (metricDensity (G z))) := by

  have hg : Continuous (U.restrict G) :=
    continuousOn_iff_continuous_restrict.mp hG

  have hd :
      Continuous
        (fun z : U => metricDensity (G z)) :=
    (metric_density_continuous (n+1)).comp hg

  exact ENNReal.measurable_ofReal.comp hd.measurable

theorem metric_measure_apply
    (μ : Measure (ℝ × Vec n))
    (U A : Set (ℝ × Vec n))
    (G : ℝ × Vec n → MetricMatrix (n+1))
    (hU : IsOpen U)
    (hG : ContinuousOn G U)
    (hA : MeasurableSet A) :
    metricMeasure μ U G A =
      ∫⁻ z in chartDiamond U (metricTimelike G) ∩ A,
        ENNReal.ofReal (metricDensity (G z)) ∂μ := by

  exact weightedMeasure_apply μ
    (chartDiamond U (metricTimelike G))
    A
    (fun z => ENNReal.ofReal (metricDensity (G z)))
    (metric_diamond_measurable U G hU hG)
    hA

theorem metric_physical_measure_bounds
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
          referenceReflection w‖ ≤ a * ‖w‖) :
    ENNReal.ofReal (lowerDensity (n+1) a) *
        μ (chartDiamond U (metricTimelike G)) ≤
      metricMeasure μ U G univ ∧
    metricMeasure μ U G univ ≤
      ENNReal.ofReal (upperDensity (n+1) a) *
        μ (chartDiamond U (metricTimelike G)) := by

  let C := chartDiamond U (metricTimelike G)

  have hC : MeasurableSet C :=
    metric_diamond_measurable U G hU hG

  have hsub : C ⊆ U :=
    chart_diamond_subset_chart U (metricTimelike G)

  have hband :=
    metric_field_density_envelope
      U G a ha ha1 hSymm hpert

  have hlo :
      ∀ z ∈ C,
        ENNReal.ofReal (lowerDensity (n+1) a) ≤
          ENNReal.ofReal (metricDensity (G z)) := by
    intro z hz
    exact ENNReal.ofReal_le_ofReal
      (hband z (hsub hz)).1

  have hhi :
      ∀ z ∈ C,
        ENNReal.ofReal (metricDensity (G z)) ≤
          ENNReal.ofReal (upperDensity (n+1) a) := by
    intro z hz
    exact ENNReal.ofReal_le_ofReal
      (hband z (hsub hz)).2

  exact weightedMeasure_bounds μ C
    (fun z => ENNReal.ofReal (metricDensity (G z)))
    (ENNReal.ofReal (lowerDensity (n+1) a))
    (ENNReal.ofReal (upperDensity (n+1) a))
    hC hlo hhi

end Chronos.DimensionPhysicalMeasure

#print axioms Chronos.DimensionPhysicalMeasure.chart_density_measurable
#print axioms Chronos.DimensionPhysicalMeasure.metric_measure_apply
#print axioms Chronos.DimensionPhysicalMeasure.metric_physical_measure_bounds
