import DimensionCausalEndpoint
import Mathlib

set_option maxHeartbeats 2000000

namespace Chronos.DimensionReferenceDilation

open Set MeasureTheory
open Chronos.DimensionCausalEndpoint

noncomputable section

variable {E : Type*}
  [NormedAddCommGroup E]
  [NormedSpace ℝ E]

def spatialDilation (c : ℝ) (z : ℝ × E) : ℝ × E :=
  (z.1, c • z.2)

theorem dilation_membership
    (c : ℝ) (hc : 0 < c) (z : ℝ × E) :
    spatialDilation c z ∈ speedDiamond c ↔
      z ∈ speedDiamond 1 := by
  rw [speedDiamond_membership, speedDiamond_membership]
  simp only [spatialDilation, norm_smul,
    Real.norm_eq_abs, abs_of_pos hc, one_mul]
  constructor
  · rintro ⟨h0, h1, h2, h3⟩
    refine ⟨h0, h1, ?_, ?_⟩
    · by_contra! hn
      have hh := mul_le_mul_of_nonneg_left hn hc.le
      linarith
    · by_contra! hn
      have hh := mul_le_mul_of_nonneg_left hn hc.le
      linarith
  · rintro ⟨h0, h1, h2, h3⟩
    exact ⟨h0, h1,
      mul_lt_mul_of_pos_left h2 hc,
      mul_lt_mul_of_pos_left h3 hc⟩

theorem dilation_inverse
    (c : ℝ) (hc : c ≠ 0) (z : ℝ × E) :
    spatialDilation c (spatialDilation c⁻¹ z) = z := by
  apply Prod.ext
  · rfl
  · change c • (c⁻¹ • z.2) = z.2
    rw [smul_smul, mul_inv_cancel₀ hc, one_smul]

theorem dilation_image
    (c : ℝ) (hc : 0 < c) :
    spatialDilation c '' (speedDiamond 1 : Set (ℝ × E)) =
      speedDiamond c := by
  ext z
  constructor
  · rintro ⟨w, hw, rfl⟩
    exact (dilation_membership c hc w).2 hw
  · intro hz
    let w := spatialDilation c⁻¹ z
    have he : spatialDilation c w = z :=
      dilation_inverse c (ne_of_gt hc) z
    refine ⟨w, ?_, he⟩
    apply (dilation_membership c hc w).1
    rw [he]
    exact hz

theorem reference_open (c : ℝ) :
    IsOpen (speedDiamond c : Set (ℝ × E)) := by
  have h :
      (speedDiamond c : Set (ℝ × E)) =
        ({z : ℝ × E | 0 < z.1} ∩
         {z : ℝ × E | z.1 < 1}) ∩
        ({z : ℝ × E | ‖z.2‖ < c * z.1} ∩
         {z : ℝ × E | ‖z.2‖ < c * (1-z.1)}) := by
    ext z
    rw [speedDiamond_membership]
    simp only [mem_inter_iff, mem_setOf_eq]
    tauto
  rw [h]
  exact
    (isOpen_lt continuous_const continuous_fst).inter
      (isOpen_lt continuous_fst continuous_const) |>.inter
      ((isOpen_lt continuous_snd.norm
        (continuous_const.mul continuous_fst)).inter
        (isOpen_lt continuous_snd.norm
          (continuous_const.mul
            (continuous_const.sub continuous_fst))))

theorem reference_nonempty
    (c : ℝ) (hc : 0 < c) :
    (speedDiamond c : Set (ℝ × E)).Nonempty := by
  refine ⟨((1/2 : ℝ), (0 : E)), ?_⟩
  rw [speedDiamond_membership]
  norm_num
  constructor <;> positivity

def dilationLinear (c : ℝ) :
    (ℝ × E) →ₗ[ℝ] (ℝ × E) :=
  (LinearMap.id : ℝ →ₗ[ℝ] ℝ).prodMap
    (c • (LinearMap.id : E →ₗ[ℝ] E))

theorem dilationLinear_apply
    (c : ℝ) (z : ℝ × E) :
    dilationLinear c z = spatialDilation c z := by
  rfl

theorem dilation_det
    [FiniteDimensional ℝ E] (c : ℝ) :
    LinearMap.det (dilationLinear (E := E) c) =
      c ^ Module.finrank ℝ E := by
  unfold dilationLinear
  rw [LinearMap.det_prodMap, LinearMap.det_smul]
  simp

end

end Chronos.DimensionReferenceDilation

#print axioms Chronos.DimensionReferenceDilation.dilation_membership
#print axioms Chronos.DimensionReferenceDilation.dilation_inverse
#print axioms Chronos.DimensionReferenceDilation.dilation_image
#print axioms Chronos.DimensionReferenceDilation.reference_open
#print axioms Chronos.DimensionReferenceDilation.reference_nonempty
#print axioms Chronos.DimensionReferenceDilation.dilationLinear_apply
#print axioms Chronos.DimensionReferenceDilation.dilation_det
