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
    continuous_toLp 2
      (fun _ : Fin (n+1) => ℝ)

  have hcoords :
      Continuous
        (fun w : ℝ × Vec n =>
          (velocity w.1 w.2).ofLp) := by
    apply continuous_pi
    intro i
    cases i using Fin.cases with
    | zero =>
      change Continuous
        (fun w : ℝ × Vec n => w.1)
      exact continuous_fst
    | succ j =>
      change Continuous
        (fun w : ℝ × Vec n =>
          w.2.ofLp j)
      exact (continuous_apply j).comp hv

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

theorem open_joint_constraint
    {X Y M V : Type*}
    [TopologicalSpace X]
    [TopologicalSpace Y]
    [TopologicalSpace M]
    [TopologicalSpace V]
    (U : Set X)
    (G : X → M)
    (v : Y → V)
    (Q : M × V → ℝ)
    (hU : IsOpen U)
    (hG : ContinuousOn G U)
    (hv : Continuous v)
    (hQ : Continuous Q) :
    IsOpen
      {w : X × Y |
        w.1 ∈ U ∧ Q (G w.1, v w.2) < 0} := by

  refine isOpen_iff_mem_nhds.mpr ?_
  intro w hw

  change w.1 ∈ U ∧ Q (G w.1, v w.2) < 0 at hw

  have hG0 : ContinuousAt G w.1 :=
    (hG w.1 hw.1).continuousAt
      (hU.mem_nhds hw.1)

  have hx :
      ContinuousAt (Prod.fst : X × Y → X) w :=
    continuous_fst.continuousAt

  have hy :
      Continuous (Prod.snd : X × Y → Y) :=
    continuous_snd

  have hG' :
      ContinuousAt
        (fun z : X × Y => G z.1) w :=
    hG0.comp hx

  have hv' :
      Continuous
        (fun z : X × Y => v z.2) :=
    hv.comp hy

  have hpair :
      ContinuousAt
        (fun z : X × Y =>
          (G z.1, v z.2)) w :=
    hG'.prodMk hv'.continuousAt

  have hQ' :
      ContinuousAt
        (fun z : X × Y =>
          Q (G z.1, v z.2)) w :=
    ContinuousAt.comp'
      (f := fun z : X × Y => (G z.1, v z.2))
      (g := Q)
      (x := w)
      hQ.continuousAt hpair

  have hchart :
      {z : X × Y | z.1 ∈ U} ∈ 𝓝 w :=
    (hU.preimage continuous_fst).mem_nhds hw.1

  have hneg :
      Iio (0 : ℝ) ∈
        𝓝 (Q (G w.1, v w.2)) :=
    isOpen_Iio.mem_nhds hw.2

  have hconstraint :
      {z : X × Y |
        Q (G z.1, v z.2) < 0} ∈ 𝓝 w :=
    hQ'.preimage_mem_nhds hneg

  change
    ({z : X × Y | z.1 ∈ U} ∩
      {z : X × Y |
        Q (G z.1, v z.2) < 0}) ∈ 𝓝 w

  exact Filter.inter_mem hchart hconstraint


theorem metric_admissibility_open
    {n : ℕ}
    (U : Set (ℝ × Vec n))
    (G : ℝ × Vec n → MetricMatrix (n+1))
    (hU : IsOpen U)
    (hG : ContinuousOn G U) :
    IsOpen
      (admissibilityRegion U (metricTimelike G)) := by

  have h :=
    open_joint_constraint
      (X := ℝ × Vec n)
      (Y := ℝ × Vec n)
      (M := MetricMatrix (n+1))
      (V := Vec (n+1))
      U G
      (fun y : ℝ × Vec n =>
        velocity y.1 y.2)
      (fun a : MetricMatrix (n+1) × Vec (n+1) =>
        quadraticForm a.1 a.2)
      hU hG
      (velocity_continuous n)
      (quadratic_form_continuous (n+1))

  simpa only [admissibilityRegion, metricTimelike]
    using h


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

#print axioms Chronos.DimensionMetricMeasurability.open_joint_constraint
