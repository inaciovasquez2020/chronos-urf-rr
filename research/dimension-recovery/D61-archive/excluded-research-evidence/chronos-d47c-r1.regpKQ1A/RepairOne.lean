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

end
end Chronos.DimensionMetricMeasurability

#print axioms Chronos.DimensionMetricMeasurability.matrix_action_continuous
