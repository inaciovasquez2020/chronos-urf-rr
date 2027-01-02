import DimensionGeometricVolume
import DimensionMetricDiamond
import DimensionVolumeRatio
import Mathlib

set_option maxHeartbeats 2000000

namespace Chronos.DimensionMetricVolumeBudget

open Set MeasureTheory MeasureTheory.Measure
open scoped ENNReal

open Chronos.DimensionCausalEndpoint
open Chronos.DimensionReferenceVolume
open Chronos.DimensionGeometricVolume

noncomputable section

def distortion (a : ℝ) : ℝ :=
  (1 - a) / (1 + a)

theorem distortion_positive
    (a : ℝ) (ha : 0 ≤ a) (ha1 : a < 1) :
    0 < distortion a := by
  unfold distortion
  apply div_pos
  · linarith
  · linarith

theorem distortion_le_one
    (a : ℝ) (ha : 0 ≤ a) :
    distortion a ≤ 1 := by
  unfold distortion
  apply (div_le_iff₀ (show 0 < 1+a by linarith)).2
  linarith

theorem speed_power_identity
    (l h ρ : ℝ)
    (hh : 0 < h)
    (hρ : 0 < ρ)
    (hratio : l / h = ρ)
    (n : ℕ) :
    h ^ n = (1 / ρ ^ n) * l ^ n := by
  have hl : l = ρ * h :=
    (div_eq_iff (ne_of_gt hh)).mp hratio
  rw [hl, mul_pow]
  field_simp [ne_of_gt hρ]

theorem metric_power_budget
    (a l h : ℝ)
    (ha : 0 ≤ a) (ha1 : a < 1)
    (hh : 0 < h)
    (hratio : l / h = distortion a)
    (n : ℕ) :
    h ^ n ≤
      (1 / (distortion a) ^ n) * l ^ n := by
  exact le_of_eq
    (speed_power_identity l h (distortion a)
      hh (distortion_positive a ha ha1) hratio n)

section Geometry

variable {E : Type*}
  [NormedAddCommGroup E]
  [NormedSpace ℝ E]
  [FiniteDimensional ℝ E]
  [MeasurableSpace E]
  [BorelSpace E]

variable (μ : Measure (ℝ × E))
  [IsAddHaarMeasure μ]

theorem metric_curved_volume_budget
    (C : Set (ℝ × E))
    (a l h : ℝ)
    (ha : 0 ≤ a) (ha1 : a < 1)
    (hl : 0 < l) (hh : 0 < h)
    (hratio : l / h = distortion a)
    (hinner : speedDiamond l ⊆ C)
    (houter : C ⊆ speedDiamond h) :
    0 < μ C ∧
      μ C < ⊤ ∧
      μ (speedDiamond l) ≤ μ C ∧
      μ C ≤
        ENNReal.ofReal
          (1 / (distortion a) ^ Module.finrank ℝ E) *
        μ (speedDiamond l) := by
  have hρ := distortion_positive a ha ha1
  have hr :
      0 ≤ 1 / (distortion a) ^ Module.finrank ℝ E :=
    div_nonneg zero_le_one (pow_nonneg hρ.le _)
  exact curved_volume_comparison
    μ C l h
    (1 / (distortion a) ^ Module.finrank ℝ E)
    hl hh hr hinner houter
    (metric_power_budget a l h ha ha1 hh hratio _)

theorem metric_curved_volume_ratio
    (C : Set (ℝ × E))
    (a l h : ℝ)
    (ha : 0 ≤ a) (ha1 : a < 1)
    (hl : 0 < l) (hh : 0 < h)
    (hratio : l / h = distortion a)
    (hinner : speedDiamond l ⊆ C)
    (houter : C ⊆ speedDiamond h) :
    μ C / μ (speedDiamond l) ≤
      ENNReal.ofReal
        (1 / (distortion a) ^ Module.finrank ℝ E) := by
  have hpos : μ (speedDiamond l) ≠ 0 :=
    ne_of_gt (reference_volume_positive μ l hl)
  have hfinite : μ (speedDiamond l) ≠ ⊤ :=
    ne_of_lt (reference_volume_finite μ l hl)
  apply (ENNReal.div_le_iff hpos hfinite).2
  exact
    (metric_curved_volume_budget
      μ C a l h ha ha1 hl hh hratio
      hinner houter).2.2.2

end Geometry
end
end Chronos.DimensionMetricVolumeBudget

#print axioms Chronos.DimensionMetricVolumeBudget.distortion_positive
#print axioms Chronos.DimensionMetricVolumeBudget.distortion_le_one
#print axioms Chronos.DimensionMetricVolumeBudget.speed_power_identity
#print axioms Chronos.DimensionMetricVolumeBudget.metric_power_budget
#print axioms Chronos.DimensionMetricVolumeBudget.metric_curved_volume_budget
#print axioms Chronos.DimensionMetricVolumeBudget.metric_curved_volume_ratio
