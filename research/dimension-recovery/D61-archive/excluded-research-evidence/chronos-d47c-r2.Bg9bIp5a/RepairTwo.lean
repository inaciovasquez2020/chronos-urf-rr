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

end
end Chronos.DimensionMetricMeasurability

#print axioms Chronos.DimensionMetricMeasurability.matrix_action_continuous
#print axioms Chronos.DimensionMetricMeasurability.velocity_continuous
