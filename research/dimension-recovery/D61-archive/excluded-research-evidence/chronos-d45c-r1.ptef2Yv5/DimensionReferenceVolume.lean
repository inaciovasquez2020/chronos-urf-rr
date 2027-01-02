import DimensionReferenceDilation
import Mathlib.MeasureTheory.Measure.Lebesgue.EqHaar
import Mathlib

set_option maxHeartbeats 2000000

namespace Chronos.DimensionReferenceVolume

open Set MeasureTheory MeasureTheory.Measure
open scoped ENNReal

open Chronos.DimensionCausalEndpoint
open Chronos.DimensionReferenceDilation

noncomputable section

variable {E : Type*}
  [NormedAddCommGroup E]
  [NormedSpace ℝ E]

theorem inverse_preimage
    (c : ℝ) (hc : 0 < c) :
    (dilationLinear (E := E) c⁻¹) ⁻¹'
      (speedDiamond 1 : Set (ℝ × E)) =
      speedDiamond c := by
  ext z
  change dilationLinear c⁻¹ z ∈ speedDiamond 1 ↔
    z ∈ speedDiamond c
  rw [dilationLinear_apply]
  have h :=
    dilation_membership c hc
      (spatialDilation c⁻¹ z)
  rw [dilation_inverse c (ne_of_gt hc) z] at h
  exact h.symm

theorem inverse_det_ne_zero
    [FiniteDimensional ℝ E]
    (c : ℝ) (hc : 0 < c) :
    LinearMap.det (dilationLinear (E := E) c⁻¹) ≠ 0 := by
  rw [dilation_det]
  exact pow_ne_zero _ (inv_ne_zero (ne_of_gt hc))

theorem inverse_det_factor
    [FiniteDimensional ℝ E]
    (c : ℝ) (hc : 0 < c) :
    |(LinearMap.det
      (dilationLinear (E := E) c⁻¹))⁻¹| =
      c ^ Module.finrank ℝ E := by
  rw [dilation_det, inv_pow, inv_inv,
    abs_of_pos (pow_pos hc _)]

section Measure

variable [FiniteDimensional ℝ E]
variable [MeasurableSpace E] [BorelSpace E]

theorem reference_measurable (c : ℝ) :
    MeasurableSet (speedDiamond c : Set (ℝ × E)) :=
  (reference_open c).measurableSet

theorem exact_reference_volume
    (μ : Measure (ℝ × E)) [IsAddHaarMeasure μ]
    (c : ℝ) (hc : 0 < c) :
    μ (speedDiamond c) =
      ENNReal.ofReal (c ^ Module.finrank ℝ E) *
        μ (speedDiamond 1) := by
  calc
    μ (speedDiamond c) =
        μ ((dilationLinear (E := E) c⁻¹) ⁻¹'
          (speedDiamond 1 : Set (ℝ × E))) := by
      rw [inverse_preimage c hc]
    _ = ENNReal.ofReal
          |(LinearMap.det
            (dilationLinear (E := E) c⁻¹))⁻¹| *
          μ (speedDiamond 1) :=
      addHaar_preimage_linearMap μ
        (inverse_det_ne_zero (E := E) c hc) _
    _ = _ := by
      rw [inverse_det_factor c hc]

theorem reference_volume_positive
    (μ : Measure (ℝ × E)) [IsAddHaarMeasure μ]
    (c : ℝ) (hc : 0 < c) :
    0 < μ (speedDiamond c) := by
  apply measure_pos_of_nonempty_interior
  rw [(reference_open c).interior_eq]
  exact reference_nonempty c hc

theorem reference_volume_finite
    (μ : Measure (ℝ × E)) [IsAddHaarMeasure μ]
    (c : ℝ) (hc : 0 < c) :
    μ (speedDiamond c) < ⊤ := by
  have hsub :
      (speedDiamond c : Set (ℝ × E)) ⊆
        Metric.ball (0 : ℝ × E) (1+c) := by
    intro z hz
    rcases (speedDiamond_membership c z).mp hz with
      ⟨h0, h1, h2, h3⟩
    have ht : ‖z.1‖ < 1 := by
      rw [Real.norm_eq_abs, abs_of_pos h0]
      exact h1
    have hx : ‖z.2‖ < c := by
      have hm := mul_lt_mul_of_pos_left h1 hc
      linarith
    have hnorm : ‖z‖ < 1+c := by
      rw [Prod.norm_def]
      exact max_lt
        (by linarith)
        (by linarith)
    simpa [Metric.mem_ball, dist_zero_right] using hnorm
  exact lt_of_le_of_lt
    (measure_mono hsub)
    (measure_ball_lt_top)

end Measure
end
end Chronos.DimensionReferenceVolume

#print axioms Chronos.DimensionReferenceVolume.inverse_preimage
#print axioms Chronos.DimensionReferenceVolume.inverse_det_ne_zero
#print axioms Chronos.DimensionReferenceVolume.inverse_det_factor
#print axioms Chronos.DimensionReferenceVolume.reference_measurable
#print axioms Chronos.DimensionReferenceVolume.exact_reference_volume
#print axioms Chronos.DimensionReferenceVolume.reference_volume_positive
#print axioms Chronos.DimensionReferenceVolume.reference_volume_finite
