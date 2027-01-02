import DimensionPhysicalMeasureBridge
import DimensionPhysicalMetricRealization
import DimensionNormalizedVolume
import DimensionEndpointStability

open Set MeasureTheory
open scoped ENNReal

open Chronos.DimensionMetricDensity
open Chronos.DimensionMetricCone
open Chronos.DimensionMetricDiamond
open Chronos.DimensionCausalEndpoint
open Chronos.DimensionMetricIntegrated
open Chronos.DimensionGeometricVolume
open Chronos.DimensionMetricMeasurability
open Chronos.DimensionEndpointStability
open Chronos.DimensionPhysicalMeasure
open Chronos.DimensionNormalizedPhysicalMeasure
open Chronos.DimensionNormalizedVolume
open Chronos.DimensionPhysicalMeasureBridge

noncomputable section

set_option maxHeartbeats 3000000

namespace Chronos.DimensionMetricProbabilityDominance

variable {n : ℕ}

theorem normalized_metric_sandwich
    (μ : Measure (ℝ × Vec n))
    [μ.IsAddHaarMeasure]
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

    let A := speedDiamond (innerSpeed a)
    let B := speedDiamond (outerSpeed a)
    let lo := ENNReal.ofReal (lowerDensity (n+1) a)
    let hi := ENNReal.ofReal (upperDensity (n+1) a)
    let K := volumeRatio μ A B lo hi

    physicalProbability μ U G ≤
      K • normalizeMeasure (μ.restrict B) ∧
    normalizeMeasure (μ.restrict A) ≤
      K • physicalProbability μ U G := by

  let A : Set (ℝ × Vec n) :=
    speedDiamond (innerSpeed a)

  let B : Set (ℝ × Vec n) :=
    speedDiamond (outerSpeed a)

  let C :=
    chartDiamond U (metricTimelike G)

  let J : ℝ × Vec n → ℝ≥0∞ :=
    fun z => ENNReal.ofReal (metricDensity (G z))

  let lo :=
    ENNReal.ofReal (lowerDensity (n+1) a)

  let hi :=
    ENNReal.ofReal (upperDensity (n+1) a)

  change
    physicalProbability μ U G ≤
      volumeRatio μ A B lo hi •
        normalizeMeasure (μ.restrict B) ∧
    normalizeMeasure (μ.restrict A) ≤
      volumeRatio μ A B lo hi •
        physicalProbability μ U G

  have hs :=
    metric_diamond_sandwich
      U G a ha ha1 hconvex
      hp hq hcontain hSymm hpert

  have hs₁ : A ⊆ C := hs.1
  have hs₂ : C ⊆ B := hs.2

  have hv :=
    metric_speeds_positive a ha ha1

  have hC : MeasurableSet C :=
    metric_diamond_measurable U G hU hG

  have hsub : C ⊆ U :=
    chart_diamond_subset_chart U (metricTimelike G)

  have hlo0 : lo ≠ 0 :=
    ne_of_gt
      (ENNReal.ofReal_pos.mpr
        (lower_density_positive (n+1) a ha1))

  have hhiT : hi ≠ ⊤ := by
    simp [hi]

  have hA0 :
      (μ.restrict A) univ ≠ 0 := by

    rw [Measure.restrict_apply_univ]

    exact ne_of_gt
      (curved_volume_positive
        μ A (innerSpeed a) hv.1
        (fun _ hx => hx))

  have hBT :
      (μ.restrict B) univ ≠ ⊤ := by

    rw [Measure.restrict_apply_univ]

    exact ne_of_lt
      (curved_volume_finite
        μ B (outerSpeed a) hv.2
        (fun _ hx => hx))

  have hband :=
    metric_field_density_envelope
      U G a ha ha1 hSymm hpert

  have hmem :
      ∀ᵐ z ∂μ.restrict C, z ∈ C :=
    ae_restrict_mem hC

  have hJlo :
      (fun _ : ℝ × Vec n => lo)
        ≤ᵐ[μ.restrict C] J := by

    filter_upwards [hmem] with z hz

    exact ENNReal.ofReal_le_ofReal
      (hband z (hsub hz)).1

  have hJhi :
      J ≤ᵐ[μ.restrict C]
        (fun _ : ℝ × Vec n => hi) := by

    filter_upwards [hmem] with z hz

    exact ENNReal.ofReal_le_ofReal
      (hband z (hsub hz)).2

  have h :=
    normalized_density_sandwich
      μ A C B hs₁ hs₂ J lo hi
      hlo0 hhiT hA0 hBT hJlo hJhi

  have heq :
      physicalProbability μ U G =
        normalizeMeasure (rawVolume μ C J) :=
    normalized_weightedMeasure_eq μ C J hC

  rw [heq]

  exact ⟨h.2.2.1, h.2.2.2⟩

end Chronos.DimensionMetricProbabilityDominance

#print axioms Chronos.DimensionMetricProbabilityDominance.normalized_metric_sandwich
