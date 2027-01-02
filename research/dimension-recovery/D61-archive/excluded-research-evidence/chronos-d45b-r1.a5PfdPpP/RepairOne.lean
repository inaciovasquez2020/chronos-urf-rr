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

end

end Chronos.DimensionReferenceDilation

#print axioms Chronos.DimensionReferenceDilation.dilation_membership
