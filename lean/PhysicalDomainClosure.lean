import UnifiedClosure
import Mathlib.Tactic

namespace ChronosAnalytic

theorem physical_domain_reorder_exact
    (u v h q : ℝ) :
    (0 < u ∧ u < 1 ∧
     0 < v ∧ v < 1 ∧
     0 < h ∧ h < 1 ∧
     0 < q ∧ q < 1 ∧
     v < h ∧ u * h < v ∧ u * h < q * v)
    ↔
    (0 < h ∧ h < 1 ∧
     0 < v ∧ v < h ∧
     0 < u ∧ u < v / h ∧
     u * h / v < q ∧ q < 1) := by
  constructor
  · rintro ⟨hu, hu1, hv, hv1, hh, hh1,
      hq, hq1, hvh, huv, huq⟩
    exact ⟨hh, hh1, hv, hvh, hu,
      (lt_div_iff₀ hh).2 huv,
      (div_lt_iff₀ hv).2 huq, hq1⟩
  · rintro ⟨hh, hh1, hv, hvh, hu,
      huv, huq, hq1⟩
    have huv' := (lt_div_iff₀ hh).1 huv
    have huq' := (div_lt_iff₀ hv).1 huq
    have hv1 : v < 1 := lt_trans hvh hh1
    have hratio : v / h < 1 :=
      (div_lt_iff₀ hh).2 (by simpa using hvh)
    have hu1 : u < 1 := lt_trans huv hratio
    have hpos : 0 < u * h / v :=
      div_pos (mul_pos hu hh) hv
    have hq : 0 < q := lt_trans hpos huq
    exact ⟨hu, hu1, hv, hv1, hh, hh1,
      hq, hq1, hvh, huv', huq'⟩

theorem physical_domain_cube_exact
    (r h k q : ℝ)
    (hh : 0 < h) (hh1 : h < 1)
    (hk : 0 < k) (hk1 : k < 1) :
    (0 < k * h ∧ k * h < h ∧
     0 < k * r ∧ k * r < (k * h) / h ∧
     (k * r) * h / (k * h) < q ∧ q < 1)
    ↔
    (0 < r ∧ r < 1 ∧ r < q ∧ q < 1) := by
  have hv : 0 < k * h := mul_pos hk hh
  have hvh : k * h < h := by
    simpa using mul_lt_mul_of_pos_right hk1 hh
  have hc : (k * h) / h = k := by
    field_simp
  have hrq : (k * r) * h / (k * h) = r := by
    field_simp
    <;> ring
  rw [hc, hrq]
  constructor
  · rintro ⟨_, _, hr, hr1, hrq', hq1⟩
    have hr' : 0 < r :=
      pos_of_mul_pos_left (by simpa [mul_comm] using hr) hk.le
    have hr1' : r < 1 := by
      by_contra hn
      have hnonneg : 0 ≤ r - 1 := by linarith
      have hp := mul_nonneg hk.le hnonneg
      nlinarith only [hp, hr1]
    exact ⟨hr', hr1', hrq', hq1⟩
  · rintro ⟨hr, hr1, hrq', hq1⟩
    have hkr : k * r < k := by
      simpa using mul_lt_mul_of_pos_left hr1 hk
    exact ⟨hv, hvh, mul_pos hk hr, hkr, hrq', hq1⟩

end ChronosAnalytic

#print axioms ChronosAnalytic.physical_domain_reorder_exact
#print axioms ChronosAnalytic.physical_domain_cube_exact
