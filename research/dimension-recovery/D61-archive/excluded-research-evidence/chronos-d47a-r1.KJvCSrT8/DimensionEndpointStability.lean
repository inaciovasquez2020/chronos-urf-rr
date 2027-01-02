import DimensionMetricIntegrated
import DimensionCausalEndpoint
import Mathlib

set_option maxHeartbeats 2000000

namespace Chronos.DimensionEndpointStability

open Set
open Chronos.DimensionCausalEndpoint

noncomputable section

variable {E : Type*}
  [NormedAddCommGroup E]
  [NormedSpace ℝ E]

def endpointShift
    (p q p' q' : ℝ × E)
    (f : ℝ → E) (t : ℝ) : E :=
  f t + (p'.2-p.2) +
    t • ((q'.2-q.2)-(p'.2-p.2))

def velocityShift
    (p q p' q' : ℝ × E)
    (v : ℝ → E) (t : ℝ) : E :=
  v t + ((q'.2-q.2)-(p'.2-p.2))

theorem admissible_path_continuous
    (f v : ℝ → E)
    (hd : ∀ t ∈ Icc (0 : ℝ) 1,
      HasDerivWithinAt f (v t) (Icc 0 1) t) :
    ContinuousOn f (Icc (0 : ℝ) 1) := by
  intro t ht
  exact (hd t ht).continuousWithinAt

theorem endpoint_shift_values
    (p q p' q' : ℝ × E)
    (f : ℝ → E)
    (hf0 : f 0 = p.2)
    (hf1 : f 1 = q.2) :
    endpointShift p q p' q' f 0 = p'.2 ∧
    endpointShift p q p' q' f 1 = q'.2 := by
  constructor
  · simp only [endpointShift, hf0,
      zero_smul, add_zero] <;> abel
  · simp only [endpointShift, hf1,
      one_smul] <;> abel

theorem endpoint_shift_derivative
    (p q p' q' : ℝ × E)
    (f v : ℝ → E)
    (hd : ∀ t ∈ Icc (0 : ℝ) 1,
      HasDerivWithinAt f (v t) (Icc 0 1) t) :
    ∀ t ∈ Icc (0 : ℝ) 1,
      HasDerivWithinAt
        (endpointShift p q p' q' f)
        (velocityShift p q p' q' v t)
        (Icc 0 1) t := by
  intro t ht
  have hlinear :
      HasDerivWithinAt
        (fun y : ℝ =>
          y • ((q'.2-q.2)-(p'.2-p.2)))
        ((q'.2-q.2)-(p'.2-p.2))
        (Icc (0 : ℝ) 1) t := by
    simpa only [id_eq, one_smul] using
      (((hasDerivAt_id t).smul_const
        ((q'.2-q.2)-(p'.2-p.2))).hasDerivWithinAt
          (s := Icc (0 : ℝ) 1))
  simpa only [endpointShift, velocityShift] using
    (((hd t ht).add_const (p'.2-p.2)).add hlinear)

theorem velocity_shift_continuous
    (p q p' q' : ℝ × E)
    (v : ℝ → E)
    (hv : ContinuousOn v (Icc (0 : ℝ) 1)) :
    ContinuousOn
      (velocityShift p q p' q' v)
      (Icc (0 : ℝ) 1) := by
  simpa only [velocityShift] using
    hv.add
      (continuous_const.continuousOn :
        ContinuousOn
          (fun _ : ℝ =>
            (q'.2-q.2)-(p'.2-p.2))
          (Icc (0 : ℝ) 1))

theorem shifted_chart_before
    (U : Set (ℝ × E))
    (T : (ℝ × E) → ℝ → E → Prop)
    (p q p' q' : ℝ × E)
    (f v : ℝ → E)
    (hf0 : f 0 = p.2)
    (hf1 : f 1 = q.2)
    (hv : ContinuousOn v (Icc (0 : ℝ) 1))
    (hd : ∀ t ∈ Icc (0 : ℝ) 1,
      HasDerivWithinAt f (v t) (Icc 0 1) t)
    (htime : p'.1 < q'.1)
    (hsafe : ∀ t ∈ Icc (0 : ℝ) 1,
      graphPoint p' q'
        (endpointShift p q p' q' f) t ∈ U ∧
      T
        (graphPoint p' q'
          (endpointShift p q p' q' f) t)
        (q'.1-p'.1)
        (velocityShift p q p' q' v t)) :
    chartBefore U T p' q' := by
  have he :=
    endpoint_shift_values p q p' q' f hf0 hf1
  exact ⟨
    htime,
    endpointShift p q p' q' f,
    velocityShift p q p' q' v,
    he.1,
    he.2,
    velocity_shift_continuous p q p' q' v hv,
    endpoint_shift_derivative p q p' q' f v hd,
    hsafe⟩

theorem chart_diamond_subset_chart
    (U : Set (ℝ × E))
    (T : (ℝ × E) → ℝ → E → Prop) :
    chartDiamond U T ⊆ U := by
  intro z hz
  change
    chartBefore U T (0,0) z ∧
      chartBefore U T z (1,0) at hz
  exact
    (chartBefore_endpoints U T (0,0) z hz.1).2

end
end Chronos.DimensionEndpointStability

#print axioms Chronos.DimensionEndpointStability.admissible_path_continuous
#print axioms Chronos.DimensionEndpointStability.endpoint_shift_values
#print axioms Chronos.DimensionEndpointStability.endpoint_shift_derivative
#print axioms Chronos.DimensionEndpointStability.velocity_shift_continuous
#print axioms Chronos.DimensionEndpointStability.shifted_chart_before
#print axioms Chronos.DimensionEndpointStability.chart_diamond_subset_chart
