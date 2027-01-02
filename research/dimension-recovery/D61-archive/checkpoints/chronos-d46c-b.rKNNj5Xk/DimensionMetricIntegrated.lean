import DimensionMetricVolumeBudget
import DimensionMetricCone
import DimensionMetricDensity
import DimensionMetricDiamond
import DimensionVolumeRatio
import Mathlib

set_option maxHeartbeats 2000000

namespace Chronos.DimensionMetricIntegrated

open Set MeasureTheory MeasureTheory.Measure
open scoped ENNReal

open Chronos.DimensionMetricDensity
open Chronos.DimensionMetricCone
open Chronos.DimensionMetricDiamond
open Chronos.DimensionCausalEndpoint
open Chronos.DimensionReferenceVolume
open Chronos.DimensionMetricVolumeBudget
open Chronos.DimensionVolumeRatio

noncomputable section

def lowerDensity (d : ℕ) (a : ℝ) : ℝ :=
  Real.sqrt ((1-a)^d)

def upperDensity (d : ℕ) (a : ℝ) : ℝ :=
  Real.sqrt ((1+a)^d)

theorem metric_speeds_positive
    (a : ℝ) (ha : 0 ≤ a) (ha1 : a < 1) :
    0 < innerSpeed a ∧ 0 < outerSpeed a := by
  constructor
  · unfold innerSpeed
    exact Real.sqrt_pos.mpr
      (div_pos (by linarith) (by linarith))
  · unfold outerSpeed
    exact Real.sqrt_pos.mpr
      (div_pos (by linarith) (by linarith))

theorem lower_density_positive
    (d : ℕ) (a : ℝ) (ha1 : a < 1) :
    0 < lowerDensity d a := by
  unfold lowerDensity
  exact Real.sqrt_pos.mpr
    (pow_pos (by linarith) d)

theorem density_envelope_ratio
    (d : ℕ) (a : ℝ)
    (ha : 0 ≤ a) (ha1 : a < 1) :
    ENNReal.ofReal (upperDensity d a) /
      ENNReal.ofReal (lowerDensity d a) =
    ENNReal.ofReal
      (upperDensity d a / lowerDensity d a) := by
  exact
    (ENNReal.ofReal_div_of_pos
      (lower_density_positive d a ha1)).symm

theorem metric_field_density_envelope
    {n : ℕ}
    (U : Set (ℝ × Vec n))
    (G : ℝ × Vec n → MetricMatrix (n+1))
    (a : ℝ) (ha : 0 ≤ a) (ha1 : a < 1)
    (hSymm : ∀ z ∈ U, Matrix.IsHermitian (G z))
    (hpert : ∀ z ∈ U, ∀ w : Vec (n+1),
      ‖matrixAction (G z) w -
        referenceReflection w‖ ≤ a * ‖w‖) :
    ∀ z ∈ U,
      lowerDensity (n+1) a ≤ metricDensity (G z) ∧
      metricDensity (G z) ≤ upperDensity (n+1) a := by
  intro z hz
  exact metric_density_band
    (hSymm z hz) a ha ha1 (hpert z hz)

section Geometry

variable {n : ℕ}

variable (μ : Measure (ℝ × Vec n))
  [IsAddHaarMeasure μ]

theorem metric_coordinate_ratio
    (U : Set (ℝ × Vec n))
    (G : ℝ × Vec n → MetricMatrix (n+1))
    (a : ℝ) (ha : 0 ≤ a) (ha1 : a < 1)
    (hU : Convex ℝ U)
    (hp : (0,0) ∈ U)
    (hq : (1,0) ∈ U)
    (hcontain : speedDiamond (innerSpeed a) ⊆ U)
    (hSymm : ∀ z ∈ U, Matrix.IsHermitian (G z))
    (hpert : ∀ z ∈ U, ∀ w : Vec (n+1),
      ‖matrixAction (G z) w -
        referenceReflection w‖ ≤ a * ‖w‖) :
    μ (chartDiamond U (metricTimelike G)) /
      μ (speedDiamond (innerSpeed a)) ≤
    ENNReal.ofReal (1 / (distortion a)^n) := by
  have hs := metric_speeds_positive a ha ha1

  have hD :=
    metric_diamond_sandwich
      U G a ha ha1 hU hp hq hcontain hSymm hpert

  have hr :
      innerSpeed a / outerSpeed a = distortion a :=
    cone_speed_ratio a ha ha1

  have hv :=
    metric_curved_volume_ratio
      μ (chartDiamond U (metricTimelike G))
      a (innerSpeed a) (outerSpeed a)
      ha ha1 hs.1 hs.2 hr hD.1 hD.2

  simpa [Vec] using hv

theorem integrated_envelope_distortion
    (hn : 1 ≤ n)
    (U : Set (ℝ × Vec n))
    (G : ℝ × Vec n → MetricMatrix (n+1))
    (a : ℝ) (ha : 0 ≤ a) (ha1 : a < 1)
    (hU : Convex ℝ U)
    (hp : (0,0) ∈ U)
    (hq : (1,0) ∈ U)
    (hcontain : speedDiamond (innerSpeed a) ⊆ U)
    (hSymm : ∀ z ∈ U, Matrix.IsHermitian (G z))
    (hpert : ∀ z ∈ U, ∀ w : Vec (n+1),
      ‖matrixAction (G z) w -
        referenceReflection w‖ ≤ a * ‖w‖) :
    ∃ k : ℝ,
      1 ≤ k ∧
      k^2 = 1 / (distortion a)^(3*(n+1)-2) ∧
      (ENNReal.ofReal (upperDensity (n+1) a) *
        μ (chartDiamond U (metricTimelike G))) /
      (ENNReal.ofReal (lowerDensity (n+1) a) *
        μ (speedDiamond (innerSpeed a))) ≤
      ENNReal.ofReal k := by

  have hρ := distortion_positive a ha ha1
  have hρ1 := distortion_le_one a ha

  obtain ⟨k, hk, hk2⟩ :=
    comparison_constant (n+1) (distortion a) hρ hρ1

  have hd : 2 ≤ n+1 := by omega

  have hs := metric_speeds_positive a ha ha1

  have hm := lower_density_positive (n+1) a ha1

  have hmplus : 0 ≤ upperDensity (n+1) a := by
    unfold upperDensity
    exact Real.sqrt_nonneg _

  have hden0 :
      ENNReal.ofReal (lowerDensity (n+1) a) ≠ 0 := by
    exact ne_of_gt (ENNReal.ofReal_pos.mpr hm)

  have hdenT :
      ENNReal.ofReal (lowerDensity (n+1) a) ≠ ⊤ :=
    ENNReal.ofReal_ne_top

  have hA :
      0 ≤ upperDensity (n+1) a /
        lowerDensity (n+1) a :=
    div_nonneg hmplus hm.le

  have hB : 0 ≤ 1 / (distortion a)^n :=
    div_nonneg zero_le_one (pow_nonneg hρ.le _)

  have hA2 :
      (upperDensity (n+1) a /
        lowerDensity (n+1) a)^2 ≤
        1 / (distortion a)^(n+1) := by
    exact le_of_eq
      (exact_density_ratio (n+1) a ha ha1)

  have hBn :
      1 / (distortion a)^n ≤
        1 / (distortion a)^(n+1-1) := by
    simp

  have hD :
      ENNReal.ofReal (upperDensity (n+1) a) /
        ENNReal.ofReal (lowerDensity (n+1) a) ≤
      ENNReal.ofReal
        (upperDensity (n+1) a /
          lowerDensity (n+1) a) :=
    le_of_eq (density_envelope_ratio (n+1) a ha ha1)

  have hV :=
    metric_coordinate_ratio
      μ U G a ha ha1 hU hp hq hcontain hSymm hpert

  refine ⟨k, hk, hk2, ?_⟩

  exact dimension_density_ratio_budget
    (n+1) hd (distortion a) k
    (upperDensity (n+1) a / lowerDensity (n+1) a)
    (1 / (distortion a)^n)
    hρ hk hA hB hk2 hA2 hBn
    (ENNReal.ofReal (lowerDensity (n+1) a))
    (ENNReal.ofReal (upperDensity (n+1) a))
    (μ (speedDiamond (innerSpeed a)))
    (μ (chartDiamond U (metricTimelike G)))
    hden0 hdenT hD hV

end Geometry
end
end Chronos.DimensionMetricIntegrated

#print axioms Chronos.DimensionMetricIntegrated.metric_speeds_positive
#print axioms Chronos.DimensionMetricIntegrated.lower_density_positive
#print axioms Chronos.DimensionMetricIntegrated.density_envelope_ratio
#print axioms Chronos.DimensionMetricIntegrated.metric_field_density_envelope
#print axioms Chronos.DimensionMetricIntegrated.metric_coordinate_ratio
#print axioms Chronos.DimensionMetricIntegrated.integrated_envelope_distortion
