import DimensionCausalEndpoint
import DimensionMetricDensity
import DimensionMetricCone

set_option maxHeartbeats 2000000

namespace Chronos.DimensionMetricDiamond

open Set
open Chronos.DimensionMetricDensity
open Chronos.DimensionMetricCone
open Chronos.DimensionCausalEndpoint

def velocity {n : ℕ}
    (t : ℝ) (v : Vec n) : Vec (n+1) :=
  WithLp.toLp 2 (Fin.cases t (fun i => v i))

theorem velocity_time
    {n : ℕ} (t : ℝ) (v : Vec n) :
    velocity t v 0 = t := by
  rfl

theorem velocity_radius
    {n : ℕ} (t : ℝ) (v : Vec n) :
    spatialRadius (velocity t v) = ‖v‖ := by
  unfold spatialRadius
  have he :
      (∑ i : Fin n, (velocity t v i.succ)^2) =
        ‖v‖^2 := by
    rw [EuclideanSpace.real_norm_sq_eq]
    rfl
  rw [he, Real.sqrt_sq (norm_nonneg _)]

def metricTimelike
    {n : ℕ}
    (G : (ℝ × Vec n) → MetricMatrix (n+1))
    (z : ℝ × Vec n) (t : ℝ) (v : Vec n) : Prop :=
  quadraticForm (G z) (velocity t v) < 0

theorem matrix_velocity_sandwich
    {n : ℕ}
    (A : MetricMatrix (n+1))
    (a : ℝ)
    (ha : 0 ≤ a) (ha1 : a < 1)
    (hA : A.IsHermitian)
    (hpert : ∀ w : Vec (n+1),
      ‖matrixAction A w - referenceReflection w‖ ≤
        a * ‖w‖)
    (t : ℝ) (v : Vec n)
    (ht : 0 < t) :
    (‖v‖ < innerSpeed a*t →
      quadraticForm A (velocity t v) < 0) ∧
    (quadraticForm A (velocity t v) < 0 →
      ‖v‖ < outerSpeed a*t) := by
  have ht' : 0 < velocity t v 0 := by
    simpa only [velocity_time] using ht
  have hc :
      (spatialRadius (velocity t v) <
          innerSpeed a * velocity t v 0 →
        quadraticForm A (velocity t v) < 0) ∧
      (quadraticForm A (velocity t v) < 0 →
        spatialRadius (velocity t v) <
          outerSpeed a * velocity t v 0) := by
    apply matrix_tangent_cone_sandwich <;> assumption
  simpa only [velocity_radius, velocity_time] using hc

theorem metric_endpoint_sandwich
    {n : ℕ}
    (U : Set (ℝ × Vec n))
    (G : (ℝ × Vec n) → MetricMatrix (n+1))
    (a : ℝ)
    (ha : 0 ≤ a) (ha1 : a < 1)
    (hU : Convex ℝ U)
    (hSymm : ∀ z ∈ U, (G z).IsHermitian)
    (hpert : ∀ z ∈ U, ∀ w : Vec (n+1),
      ‖matrixAction (G z) w - referenceReflection w‖ ≤
        a * ‖w‖)
    (p q : ℝ × Vec n)
    (hp : p ∈ U) (hq : q ∈ U) :
    (speedBefore (innerSpeed a) p q →
      chartBefore U (metricTimelike G) p q) ∧
    (chartBefore U (metricTimelike G) p q →
      speedBefore (outerSpeed a) p q) := by
  apply endpoint_sandwich U (metricTimelike G)
    (innerSpeed a) (outerSpeed a) hU
  · intro z hz t v ht hv
    exact
      (matrix_velocity_sandwich (G z) a ha ha1
        (hSymm z hz) (hpert z hz) t v ht).1 hv
  · intro z hz t v ht hv
    exact
      (matrix_velocity_sandwich (G z) a ha ha1
        (hSymm z hz) (hpert z hz) t v ht).2 hv
  · exact hp
  · exact hq

theorem metric_diamond_sandwich
    {n : ℕ}
    (U : Set (ℝ × Vec n))
    (G : (ℝ × Vec n) → MetricMatrix (n+1))
    (a : ℝ)
    (ha : 0 ≤ a) (ha1 : a < 1)
    (hU : Convex ℝ U)
    (hp : (0,0) ∈ U)
    (hq : (1,0) ∈ U)
    (hcontain : speedDiamond (innerSpeed a) ⊆ U)
    (hSymm : ∀ z ∈ U, (G z).IsHermitian)
    (hpert : ∀ z ∈ U, ∀ w : Vec (n+1),
      ‖matrixAction (G z) w - referenceReflection w‖ ≤
        a * ‖w‖) :
    speedDiamond (innerSpeed a) ⊆
      chartDiamond U (metricTimelike G) ∧
    chartDiamond U (metricTimelike G) ⊆
      speedDiamond (outerSpeed a) := by
  apply diamond_sandwich U (metricTimelike G)
    (innerSpeed a) (outerSpeed a)
    hU hp hq hcontain
  · intro z hz t v ht hv
    exact
      (matrix_velocity_sandwich (G z) a ha ha1
        (hSymm z hz) (hpert z hz) t v ht).1 hv
  · intro z hz t v ht hv
    exact
      (matrix_velocity_sandwich (G z) a ha ha1
        (hSymm z hz) (hpert z hz) t v ht).2 hv

#print axioms velocity_time
#print axioms velocity_radius
#print axioms matrix_velocity_sandwich
#print axioms metric_endpoint_sandwich
#print axioms metric_diamond_sandwich

end Chronos.DimensionMetricDiamond
