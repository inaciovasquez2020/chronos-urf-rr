import DimensionIdentification

namespace Chronos.DimensionStability

open Chronos.DimensionPhysicalTail
open Chronos.DimensionIdentification

noncomputable section

theorem physical_ordered_contraction
    (d e : ℕ) (hd : 1 ≤ d) (hde : d < e) :
    p e < (4 / 5 : ℝ) * p d := by
  have hc := physical_contraction_all d hd
  by_cases h : e = d + 1
  · subst e
    exact hc
  · have hidx : d < e - 1 := by omega
    have hs := physical_strictAnti_shifted hidx
    have heq : e - 1 + 1 = e := by omega
    change p (e - 1 + 1) < p (d + 1) at hs
    rw [heq] at hs
    exact lt_trans hs hc

theorem physical_relative_separation
    (d e : ℕ) (hd : 1 ≤ d) (hde : d < e) :
    (10 / 9 : ℝ) * p e <
      (8 / 9 : ℝ) * p d := by
  have hc := physical_ordered_contraction d e hd hde
  linarith

theorem physical_interval_identification
    (d e : ℕ) (hd : 1 ≤ d) (he : 1 ≤ e)
    (y : ℝ)
    (hdl : (8 / 9 : ℝ) * p d ≤ y)
    (hdu : y ≤ (10 / 9 : ℝ) * p d)
    (hel : (8 / 9 : ℝ) * p e ≤ y)
    (heu : y ≤ (10 / 9 : ℝ) * p e) :
    d = e := by
  by_contra hne
  have horder : d < e ∨ e < d := by omega
  rcases horder with h | h
  · have hs := physical_relative_separation d e hd h
    linarith
  · have hs := physical_relative_separation e d he h
    linarith

theorem physical_relative_error_identification
    (d e : ℕ) (hd : 1 ≤ d) (he : 1 ≤ e)
    (y : ℝ)
    (hy_d : |y - p d| ≤ p d / 9)
    (hy_e : |y - p e| ≤ p e / 9) :
    d = e := by
  have hd_bounds := abs_le.mp hy_d
  have he_bounds := abs_le.mp hy_e
  apply physical_interval_identification d e hd he y
  · linarith [hd_bounds.1]
  · linarith [hd_bounds.2]
  · linarith [he_bounds.1]
  · linarith [he_bounds.2]

end
end Chronos.DimensionStability
