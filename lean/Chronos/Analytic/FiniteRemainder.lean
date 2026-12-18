import Chronos.Analytic.LogDefiniteIntegral
import Mathlib.Algebra.Ring.GeomSum

open MeasureTheory Set Filter
open scoped BigOperators Topology

namespace ChronosAnalytic

theorem negative_log_bound
    (q : ℝ) (hq : 0 < q) :
    -Real.log q ≤ (1 - q) / q := by
  have hi : 0 < q⁻¹ := inv_pos.mpr hq
  have h := Real.log_le_sub_one_of_pos hi
  rw [Real.log_inv] at h
  calc
    -Real.log q ≤ q⁻¹ - 1 := h
    _ = (1 - q) / q := by
      field_simp [ne_of_gt hq]

theorem finite_remainder_bound
    (N : ℕ) (q : ℝ)
    (hq : 0 < q) (hq1 : q < 1) :
    0 ≤ -(q ^ (2 * N + 1) * Real.log q) /
        (1 - q^2) ∧
    -(q ^ (2 * N + 1) * Real.log q) /
        (1 - q^2) ≤ q ^ (2 * N) := by
  have hden : 0 < 1 - q^2 := by
    nlinarith
  have hlog : Real.log q ≤ 0 :=
    Real.log_nonpos hq.le hq1.le
  have hp : 0 ≤ q ^ (2 * N) := by positivity
  have hb := negative_log_bound q hq
  have hmul : q * (-Real.log q) ≤ 1 - q := by
    have h := (le_div_iff₀ hq).mp hb
    simpa [mul_comm] using h
  constructor
  · apply div_nonneg
    · exact neg_nonneg.mpr
        (mul_nonpos_of_nonneg_of_nonpos
          (pow_nonneg hq.le _) hlog)
    · exact hden.le
  · apply (div_le_iff₀ hden).mpr
    rw [pow_succ]
    calc
      -(q ^ (2 * N) * q * Real.log q) =
          q ^ (2 * N) * (q * (-Real.log q)) := by ring
      _ ≤ q ^ (2 * N) * (1 - q) :=
        mul_le_mul_of_nonneg_left hmul hp
      _ ≤ q ^ (2 * N) * (1 - q^2) := by
        apply mul_le_mul_of_nonneg_left _ hp
        nlinarith

theorem finite_geometric_remainder
    (N : ℕ) (q : ℝ)
    (hq : 0 < q) (hq1 : q < 1) :
    -(q * Real.log q) / (1 - q^2) =
      (∑ j ∈ Finset.range N,
        -(q ^ (2 * j + 1) * Real.log q)) +
      -(q ^ (2 * N + 1) * Real.log q) /
        (1 - q^2) := by
  have hden : 1 - q^2 ≠ 0 := by
    have : 0 < 1 - q^2 := by nlinarith
    exact ne_of_gt this
  induction N with
  | zero =>
      simp
  | succ N ih =>
      rw [Finset.sum_range_succ]
      rw [ih]
      have he :
          2 * (N + 1) + 1 = (2 * N + 1) + 2 := by
        omega
      rw [he, pow_add]
      field_simp [hden]
      <;> ring

end ChronosAnalytic

#print axioms ChronosAnalytic.negative_log_bound
#print axioms ChronosAnalytic.finite_remainder_bound
#print axioms ChronosAnalytic.finite_geometric_remainder
