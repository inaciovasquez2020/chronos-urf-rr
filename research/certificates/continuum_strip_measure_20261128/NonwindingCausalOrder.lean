import Mathlib.Data.Real.Basic
import Mathlib.Tactic

namespace Chronos.CosmologyBridge

/-- If the time and lifted circle coordinates of both events lie in the
    diamond, a causal circle displacement cannot use a deck translate. -/
theorem diamond_deck_offset_eq_zero
    (L δ s t y z : ℝ) (j : ℤ)
    (hL : 0 < L) (hwidth : 2 * δ < L)
    (hs : |s| + |y| ≤ δ) (ht : |t| + |z| ≤ δ)
    (hcausal : |z - y + (j : ℝ) * L| ≤ |t - s|) :
    j = 0 := by
  by_contra hj
  have hjabs : (1 : ℝ) ≤ |(j : ℝ)| := by
    exact_mod_cast Int.one_le_abs hj
  have hsep : |t - s| + |z - y| ≤ 2 * δ := by
    linarith [abs_sub t s, abs_sub z y]
  have htriangle : |(j : ℝ) * L| ≤ |z - y + (j : ℝ) * L| + |z - y| := by
    simpa only [add_sub_cancel_left] using abs_sub (z - y + (j : ℝ) * L) (z - y)
  rw [abs_mul, abs_of_pos hL] at htriangle
  have hmin : L ≤ |(j : ℝ)| * L := by
    simpa only [one_mul] using mul_le_mul_of_nonneg_right hjabs hL.le
  linarith

/-- The directed covering-space causal inequality is equivalent to the
    quotient inequality on the nonwinding diamond. The same nonnegative
    visible squared separation enters both inequalities. -/
theorem diamond_translated_causal_iff
    (L δ s t y z visibleSq : ℝ)
    (hL : 0 < L) (hwidth : 2 * δ < L)
    (hs : |s| + |y| ≤ δ) (ht : |t| + |z| ≤ δ)
    (hvis : 0 ≤ visibleSq) :
    (∃ j : ℤ, 0 ≤ t - s ∧ visibleSq + (z - y + (j : ℝ) * L)^2 ≤ (t - s)^2) ↔
      0 ≤ t - s ∧ visibleSq + (z - y)^2 ≤ (t - s)^2 := by
  constructor
  · rintro ⟨j, htime, hspace⟩
    have habs : |z - y + (j : ℝ) * L| ≤ |t - s| :=
      sq_le_sq.mp (by linarith)
    have hzero := diamond_deck_offset_eq_zero L δ s t y z j hL hwidth hs ht habs
    subst j
    simpa using And.intro htime hspace
  · intro h
    exact ⟨0, by simpa using h⟩

/-- An interval inside a single nonwinding diamond has at most one
    representative at each point of the quotient circle. -/
theorem diamond_deck_coordinate_injective
    (L δ y z : ℝ) (j : ℤ) (hL : 0 < L) (hwidth : 2 * δ < L)
    (hy : |y| ≤ δ) (hz : |z| ≤ δ) (heq : z = y + (j : ℝ) * L) :
    y = z := by
  have hj : j = 0 :=
    diamond_deck_offset_eq_zero L δ 0 0 z y j hL hwidth
      (by simpa using hz) (by simpa using hy)
      (by rw [show y - z + (j : ℝ) * L = 0 by linarith]; simp)
  simpa [hj] using heq.symm

#print axioms diamond_deck_coordinate_injective
#print axioms diamond_deck_offset_eq_zero
#print axioms diamond_translated_causal_iff

end Chronos.CosmologyBridge
