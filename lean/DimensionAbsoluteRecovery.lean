import DimensionStability
import Mathlib.Tactic

namespace Chronos.DimensionAbsoluteRecovery

open Chronos.DimensionPhysicalTail
open Chronos.DimensionPhysicalOne
open Chronos.DimensionIdentification
open Chronos.DimensionStability

noncomputable section

theorem physical_exponential_upper (n : ℕ) :
    p (n + 1) ≤ (4 / 5 : ℝ) ^ n := by
  induction n with
  | zero =>
      simpa using le_of_eq physical_one_exact
  | succ n ih =>
      have hc := physical_contraction_all (n + 1) (by omega)
      calc
        p (n + 1 + 1) ≤ (4 / 5 : ℝ) * p (n + 1) :=
          le_of_lt hc
        _ ≤ (4 / 5 : ℝ) * (4 / 5 : ℝ) ^ n :=
          mul_le_mul_of_nonneg_left ih (by norm_num)
        _ = (4 / 5 : ℝ) ^ (n + 1) := by
          rw [pow_succ]
          ring

theorem physical_positive_arbitrarily_small
    (η : ℝ) (hη : 0 < η) :
    ∃ d : ℕ, 1 ≤ d ∧ 0 < p d ∧ p d < η := by
  obtain ⟨n, hn⟩ :=
    exists_pow_lt_of_lt_one hη
      (show (4 / 5 : ℝ) < 1 by norm_num)
  refine ⟨n + 1, by omega, ?_, ?_⟩
  · exact physical_positive_all (n + 1) (by omega)
  · exact lt_of_le_of_lt (physical_exponential_upper n) hn

theorem physical_absolute_error_obstruction
    (η : ℝ) (hη : 0 < η) :
    ∃ d e : ℕ, ∃ y : ℝ,
      1 ≤ d ∧ 1 ≤ e ∧ d ≠ e ∧
      |y - p d| < η ∧ |y - p e| < η := by
  obtain ⟨d, hd, hp, hsmall⟩ :=
    physical_positive_arbitrarily_small
      (2 * η) (by linarith)
  have hc := physical_contraction_all d hd
  have hepos :=
    physical_positive_all (d + 1) (by omega)
  have hlt : p (d + 1) < p d := by linarith
  refine ⟨d, d + 1, (p d + p (d + 1)) / 2,
    hd, by omega, by omega, ?_, ?_⟩
  · apply abs_lt.mpr
    constructor <;> linarith
  · apply abs_lt.mpr
    constructor <;> linarith

theorem physical_bounded_monotonicity
    (d D : ℕ) (hd : 1 ≤ d) (hdD : d ≤ D) :
    p D ≤ p d := by
  by_cases h : d = D
  · subst D
    exact le_rfl
  · have hlt : d < D := by omega
    have hc := physical_ordered_contraction d D hd hlt
    have hp := physical_positive_all d hd
    linarith

theorem physical_finite_range_gap
    (d e D : ℕ)
    (hd : 1 ≤ d) (he : 1 ≤ e)
    (hdD : d ≤ D) (heD : e ≤ D)
    (hne : d ≠ e) :
    p D / 5 < |p d - p e| := by
  have horder : d < e ∨ e < d := by omega
  rcases horder with h | h
  · have hc := physical_ordered_contraction d e hd h
    have hp := physical_positive_all d hd
    have hb := physical_bounded_monotonicity d D hd hdD
    rw [abs_of_nonneg (show 0 ≤ p d - p e by linarith)]
    linarith
  · have hc := physical_ordered_contraction e d he h
    have hp := physical_positive_all e he
    have hb := physical_bounded_monotonicity e D he heD
    rw [abs_of_nonpos (show p d - p e ≤ 0 by linarith)]
    linarith

theorem physical_finite_range_identification
    (d e D : ℕ)
    (hd : 1 ≤ d) (he : 1 ≤ e)
    (hdD : d ≤ D) (heD : e ≤ D)
    (y : ℝ)
    (hyd : |y - p d| ≤ p D / 10)
    (hye : |y - p e| ≤ p D / 10) :
    d = e := by
  by_contra hne
  have hg :=
    physical_finite_range_gap d e D hd he hdD heD hne
  have hdb := abs_le.mp hyd
  have heb := abs_le.mp hye
  have hu : |p d - p e| ≤ p D / 5 := by
    apply abs_le.mpr
    constructor <;> linarith [hdb.1, hdb.2, heb.1, heb.2]
  exact (not_lt_of_ge hu) hg

end
end Chronos.DimensionAbsoluteRecovery
