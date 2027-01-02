import DimensionSpeedRatioBridge
import DimensionMetricProbabilityDominance
import DimensionVolumeRatio
import DimensionMetricIntegrated

open Set MeasureTheory
open scoped ENNReal

open Chronos.DimensionMetricDensity
open Chronos.DimensionMetricCone
open Chronos.DimensionMetricDiamond
open Chronos.DimensionCausalEndpoint
open Chronos.DimensionMetricVolumeBudget
open Chronos.DimensionMetricIntegrated
open Chronos.DimensionVolumeRatio
open Chronos.DimensionNormalizedVolume
open Chronos.DimensionNormalizedPhysicalMeasure
open Chronos.DimensionMetricProbabilityDominance
open Chronos.DimensionSpeedRatioBridge

noncomputable section

set_option maxHeartbeats 3000000

namespace Chronos.DimensionMetricDominanceBudget

variable {n : ℕ}

theorem outer_reference_envelope_cap
    (μ : Measure (ℝ × Vec n))
    [μ.IsAddHaarMeasure]
    (hn : 1 ≤ n)
    (U : Set (ℝ × Vec n))
    (G : ℝ × Vec n → MetricMatrix (n+1))
    (a : ℝ)
    (ha : 0 ≤ a)
    (ha1 : a < 1)
    (hconvex : Convex ℝ U)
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

      volumeRatio μ
        (speedDiamond (innerSpeed a))
        (speedDiamond (outerSpeed a))
        (ENNReal.ofReal (lowerDensity (n+1) a))
        (ENNReal.ofReal (upperDensity (n+1) a))
          ≤ ENNReal.ofReal k := by

  let A : Set (ℝ × Vec n) :=
    speedDiamond (innerSpeed a)

  let B : Set (ℝ × Vec n) :=
    speedDiamond (outerSpeed a)

  let lo :=
    ENNReal.ofReal (lowerDensity (n+1) a)

  let hi :=
    ENNReal.ofReal (upperDensity (n+1) a)

  have hs :=
    metric_diamond_sandwich
      U G a ha ha1 hconvex
      hp hq hcontain hSymm hpert

  have hAB : A ⊆ B :=
    hs.1.trans hs.2

  have hv :=
    metric_speeds_positive a ha ha1

  have hρ :=
    distortion_positive a ha ha1

  have hspeed :=
    metric_speed_ratio a ha ha1

  obtain ⟨k, hk, hk2, _⟩ :=
    integrated_envelope_distortion
      (μ := μ) (n := n)
      hn U G a ha ha1 hconvex
      hp hq hcontain hSymm hpert

  have hV :
      μ B / μ A ≤
        ENNReal.ofReal
          (1 / (distortion a)^n) := by

    have h :=
      metric_curved_volume_ratio
        μ B a
        (innerSpeed a) (outerSpeed a)
        ha ha1 hv.1 hv.2 hspeed
        hAB (fun _ hx => hx)

    simpa [Vec] using h

  have hD :
      hi / lo ≤
        ENNReal.ofReal
          (upperDensity (n+1) a /
            lowerDensity (n+1) a) :=
    le_of_eq
      (density_envelope_ratio (n+1) a ha ha1)

  have hD0 :
      0 ≤ upperDensity (n+1) a /
        lowerDensity (n+1) a :=
    div_nonneg
      (Real.sqrt_nonneg _)
      (le_of_lt
        (lower_density_positive (n+1) a ha1))

  have hV0 :
      0 ≤ (1 : ℝ) / (distortion a)^n :=
    div_nonneg zero_le_one
      (pow_nonneg hρ.le _)

  have hD2 :
      (upperDensity (n+1) a /
        lowerDensity (n+1) a)^2 ≤
        1 / (distortion a)^(n+1) :=
    le_of_eq
      (exact_density_ratio (n+1) a ha ha1)

  have hVbound :
      (1 : ℝ) / (distortion a)^n ≤
        1 / (distortion a)^((n+1)-1) := by
    simp

  have hlo0 : lo ≠ 0 :=
    ne_of_gt
      (ENNReal.ofReal_pos.mpr
        (lower_density_positive (n+1) a ha1))

  have hloT : lo ≠ ⊤ := by
    simp [lo]

  have hd : 2 ≤ n+1 := by omega

  have hcap :=
    dimension_density_ratio_budget
      (n+1) hd
      (distortion a) k
      (upperDensity (n+1) a /
        lowerDensity (n+1) a)
      (1 / (distortion a)^n)
      hρ hk hD0 hV0 hk2 hD2 hVbound
      lo hi (μ A) (μ B)
      hlo0 hloT hD hV

  refine ⟨k, hk, hk2, ?_⟩

  change
    volumeRatio μ A B lo hi ≤
      ENNReal.ofReal k

  simpa only [
    volumeRatio,
    Measure.restrict_apply_univ
  ] using hcap

theorem metric_probability_dominance_budget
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

      physicalProbability μ U G ≤
        ENNReal.ofReal k •
          normalizeMeasure
            (μ.restrict
              (speedDiamond (outerSpeed a))) ∧

      normalizeMeasure
        (μ.restrict
          (speedDiamond (innerSpeed a))) ≤
        ENNReal.ofReal k •
          physicalProbability μ U G := by

  obtain ⟨k, hk, hk2, hK⟩ :=
    outer_reference_envelope_cap
      μ hn U G a ha ha1 hconvex
      hp hq hcontain hSymm hpert

  have hs :=
    normalized_metric_sandwich
      μ U G a ha ha1 hU hconvex hG
      hp hq hcontain hSymm hpert

  dsimp only at hs

  refine ⟨k, hk, hk2, ?_, ?_⟩

  · exact le_trans hs.1
      (smul_measure_mono_local
        _ _ _ _ hK le_rfl)

  · exact le_trans hs.2
      (smul_measure_mono_local
        _ _ _ _ hK le_rfl)

end Chronos.DimensionMetricDominanceBudget

#print axioms Chronos.DimensionMetricDominanceBudget.outer_reference_envelope_cap
#print axioms Chronos.DimensionMetricDominanceBudget.metric_probability_dominance_budget
