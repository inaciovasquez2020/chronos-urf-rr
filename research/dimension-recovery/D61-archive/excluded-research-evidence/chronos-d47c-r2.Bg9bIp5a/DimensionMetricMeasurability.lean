import DimensionDiamondOpenness
import DimensionMetricIntegrated
import Mathlib

set_option maxHeartbeats 3000000

namespace Chronos.DimensionMetricMeasurability

open Set MeasureTheory Filter
open WithLp PiLp
open scoped Topology

open Chronos.DimensionCausalEndpoint
open Chronos.DimensionMetricDensity
open Chronos.DimensionMetricCone
open Chronos.DimensionMetricDiamond
open Chronos.DimensionDiamondOpenness

noncomputable section

theorem matrix_action_continuous (d : ℕ) :
    Continuous
      (fun w : MetricMatrix d × Vec d =>
        matrixAction w.1 w.2) := by

  have hof :
      Continuous
        (fun v : Vec d => v.ofLp) :=
    continuous_ofLp 2 (fun _ : Fin d => ℝ)

  have hto :
      Continuous
        (fun v : Fin d → ℝ =>
          WithLp.toLp 2 v) :=
    continuous_toLp 2 (fun _ : Fin d => ℝ)

  have hv :
      Continuous
        (fun w : MetricMatrix d × Vec d =>
          w.2.ofLp) :=
    hof.comp continuous_snd

  have hm :
      Continuous
        (fun w : MetricMatrix d × Vec d =>
          Matrix.mulVec w.1 w.2.ofLp) :=
    continuous_fst.matrix_mulVec hv

  exact hto.comp hm

theorem velocity_continuous (n : ℕ) :
    Continuous
      (fun w : ℝ × Vec n =>
        velocity w.1 w.2) := by

  have hof :
      Continuous
        (fun v : Vec n => v.ofLp) :=
    continuous_ofLp 2 (fun _ : Fin n => ℝ)

  have hv :
      Continuous
        (fun w : ℝ × Vec n =>
          w.2.ofLp) :=
    hof.comp continuous_snd

  have hto :
      Continuous
        (fun v : Fin (n+1) → ℝ =>
          WithLp.toLp 2 v) :=
    continuous_toLp 2 (fun _ : Fin (n+1) => ℝ)

  have hcoords :
      Continuous
        (fun w : ℝ × Vec n =>
          fun i : Fin (n+1) =>
            Fin.cases w.1
              (fun j => w.2.ofLp j) i) := by
    apply continuous_pi
    intro i
    exact Fin.cases
      (motive := fun k : Fin (n+1) =>
        Continuous
          (fun w : ℝ × Vec n =>
            Fin.cases w.1
              (fun j => w.2.ofLp j) k))
      (by
        simpa only [Fin.cases_zero] using
          (continuous_fst :
            Continuous
              (fun w : ℝ × Vec n => w.1)))
      (fun j => by
        simpa only [Fin.cases_succ] using
          ((continuous_apply j).comp hv))
      i

  exact hto.comp hcoords

theorem quadratic_form_continuous (d : ℕ) :
    Continuous
      (fun w : MetricMatrix d × Vec d =>
        quadraticForm w.1 w.2) := by

  have hi :
      Continuous
        (fun w : Vec d × Vec d =>
          inner ℝ w.1 w.2) := by
    first
    | exact continuous_inner
    | exact continuous_inner ℝ

  exact hi.comp
    (continuous_snd.prodMk
      (matrix_action_continuous d))

theorem metric_density_continuous (d : ℕ) :
    Continuous
      (fun A : MetricMatrix d =>
        metricDensity A) := by

  have hd :
      Continuous
        (fun A : MetricMatrix d =>
          Matrix.det A) :=
    continuous_id.matrix_det

  exact Real.continuous_sqrt.comp hd.abs

theorem metric_admissibility_open
    {n : ℕ}
    (U : Set (ℝ × Vec n))
    (G : ℝ × Vec n → MetricMatrix (n+1))
    (hU : IsOpen U)
    (hG : ContinuousOn G U) :
    IsOpen
      (admissibilityRegion U (metricTimelike G)) := by

  refine isOpen_iff_mem_nhds.mpr ?_

  intro w hw

  change
    w.1 ∈ U ∧
      quadraticForm (G w.1)
        (velocity w.2.1 w.2.2) < 0 at hw

  have hGc :
      ContinuousAt G w.1 :=
    (hG w.1 hw.1).continuousAt
      (hU.mem_nhds hw.1)

  have hG' :
      ContinuousAt
        (fun y : EndpointPair (Vec n) =>
          G y.1) w :=
    hGc.comp continuous_fst.continuousAt

  have hV :
      Continuous
        (fun y : EndpointPair (Vec n) =>
          velocity y.2.1 y.2.2) :=
    (velocity_continuous n).comp
      continuous_snd

  have hpair :
      ContinuousAt
        (fun y : EndpointPair (Vec n) =>
          (G y.1, velocity y.2.1 y.2.2)) w :=
    hG'.prodMk hV.continuousAt

  have hQ :
      ContinuousAt
        (fun y : EndpointPair (Vec n) =>
          quadraticForm (G y.1)
            (velocity y.2.1 y.2.2)) w :=
    (quadratic_form_continuous (n+1)).
      continuousAt.comp hpair

  have hchart :
      {y : EndpointPair (Vec n) |
        y.1 ∈ U} ∈ 𝓝 w :=
    (hU.preimage continuous_fst).mem_nhds hw.1

  have hneg :
      Iio (0 : ℝ) ∈
        𝓝 (quadraticForm (G w.1)
          (velocity w.2.1 w.2.2)) :=
    isOpen_Iio.mem_nhds hw.2

  have htimelike :
      {y : EndpointPair (Vec n) |
        quadraticForm (G y.1)
          (velocity y.2.1 y.2.2) < 0} ∈ 𝓝 w :=
    hQ.preimage_mem_nhds hneg

  exact Filter.inter_mem hchart htimelike

theorem metric_diamond_isOpen
    {n : ℕ}
    (U : Set (ℝ × Vec n))
    (G : ℝ × Vec n → MetricMatrix (n+1))
    (hU : IsOpen U)
    (hG : ContinuousOn G U) :
    IsOpen (chartDiamond U (metricTimelike G)) :=
  chart_diamond_open
    U (metricTimelike G)
    (metric_admissibility_open U G hU hG)

theorem metric_diamond_measurable
    {n : ℕ}
    (U : Set (ℝ × Vec n))
    (G : ℝ × Vec n → MetricMatrix (n+1))
    (hU : IsOpen U)
    (hG : ContinuousOn G U) :
    MeasurableSet
      (chartDiamond U (metricTimelike G)) :=
  (metric_diamond_isOpen U G hU hG).measurableSet

end
end Chronos.DimensionMetricMeasurability

#print axioms Chronos.DimensionMetricMeasurability.matrix_action_continuous
#print axioms Chronos.DimensionMetricMeasurability.velocity_continuous
#print axioms Chronos.DimensionMetricMeasurability.quadratic_form_continuous
#print axioms Chronos.DimensionMetricMeasurability.metric_density_continuous
#print axioms Chronos.DimensionMetricMeasurability.metric_admissibility_open
#print axioms Chronos.DimensionMetricMeasurability.metric_diamond_isOpen
#print axioms Chronos.DimensionMetricMeasurability.metric_diamond_measurable
