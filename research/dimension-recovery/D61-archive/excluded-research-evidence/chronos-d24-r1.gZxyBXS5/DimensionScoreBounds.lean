import DimensionAbsoluteRecovery

namespace Chronos.DimensionScoreBounds

open Chronos.DimensionFinite
open Chronos.DimensionBridge

noncomputable section

set_option maxRecDepth 8192 in
set_option maxHeartbeats 8000000 in
theorem finite_count_bounds :
    ∀ k : Code,
      prefixCount (decode k.val) ≤
        extensionCount (decode k.val) ∧
      extensionCount (decode k.val) ≤ 24 := by
  decide

theorem front_nonnegative (k : Code) :
    0 ≤ front k := by
  unfold front
  positivity

theorem front_upper (k : Code) :
    front k ≤ 1 := by
  have hc := (finite_count_bounds k).1
  unfold front
  by_cases hz : extensionCount (decode k.val) = 0
  · simp [hz]
  · have hb :
        (0 : ℝ) <
          (extensionCount (decode k.val) : ℝ) := by
      exact_mod_cast (Nat.pos_of_ne_zero hz)
    apply (div_le_iff₀ hb).2
    rw [one_mul]
    exact_mod_cast hc

theorem front_positive_floor
    (k : Code) (h : 0 < front k) :
    (1 / 24 : ℝ) ≤ front k := by
  have hc := (finite_count_bounds k).2
  have ha : prefixCount (decode k.val) ≠ 0 := by
    intro hz
    simp [front, hz] at h
  have hb : extensionCount (decode k.val) ≠ 0 := by
    intro hz
    simp [front, hz] at h
  have haR :
      (1 : ℝ) ≤
        (prefixCount (decode k.val) : ℝ) := by
    exact_mod_cast (Nat.pos_of_ne_zero ha)
  have hbR :
      (0 : ℝ) <
        (extensionCount (decode k.val) : ℝ) := by
    exact_mod_cast (Nat.pos_of_ne_zero hb)
  have hcR :
      (extensionCount (decode k.val) : ℝ) ≤ 24 := by
    exact_mod_cast hc
  unfold front
  apply (le_div_iff₀ hbR).2
  linarith

theorem front_range (k : Code) :
    0 ≤ front k ∧ front k ≤ 1 :=
  ⟨front_nonnegative k, front_upper k⟩

theorem front_zero_or_floor (k : Code) :
    front k = 0 ∨ (1 / 24 : ℝ) ≤ front k := by
  by_cases h : front k = 0
  · exact Or.inl h
  · exact Or.inr
      (front_positive_floor k
        (lt_of_le_of_ne (front_nonnegative k) (Ne.symm h)))

theorem expectation_front_nonnegative (L : Law) :
    0 ≤ expectation L front := by
  unfold expectation
  exact Finset.sum_nonneg fun k _ =>
    mul_nonneg (L.nonnegative k) (front_nonnegative k)

theorem expectation_front_upper (L : Law) :
    expectation L front ≤ 1 := by
  unfold expectation
  calc
    (∑ k, L.weight k * front k) ≤
        ∑ k, L.weight k := by
      apply Finset.sum_le_sum
      intro k _
      calc
        L.weight k * front k ≤ L.weight k * 1 :=
          mul_le_mul_of_nonneg_left
            (front_upper k) (L.nonnegative k)
        _ = L.weight k := mul_one _
    _ = 1 := L.normalized

theorem physical_score_range (d : ℕ) :
    0 ≤ Chronos.DimensionPhysicalTail.p d ∧
      Chronos.DimensionPhysicalTail.p d ≤ 1 := by
  exact ⟨
    expectation_front_nonnegative
      (Chronos.DimensionPhysicalTail.law d),
    expectation_front_upper
      (Chronos.DimensionPhysicalTail.law d)⟩

end

end Chronos.DimensionScoreBounds
