import Mathlib

/-
Candidate only. Target: Lean 4.29.0, mathlib
69cbc416b3f58ba11e331db067644d0508e78341.
NOT_RUN. No continuum or measure-theoretic formalization claimed.
-/
namespace Chronos.AlgebraicEmergenceCandidate

def pairProb (j : ℕ) : ℚ := (1 / 2) ^ j
def chainProb (j : ℕ) : ℚ := (1 / 6) ^ j

theorem pairProb_tail (k : ℕ) : pairProb (5 + k) ≤ 1 / 32 := by
  induction k with
  | zero => norm_num [pairProb]
  | succ k ih =>
    have heq : pairProb (5 + (k + 1)) = pairProb (5 + k) * (1 / 2) := by
      rw [show 5 + (k + 1) = (5 + k) + 1 by omega]
      simp [pairProb, pow_succ]
    change pairProb (5 + (k + 1)) ≤ 1 / 32
    rw [heq]
    linarith

theorem independent_order_affine_bound (j : ℕ) :
    (5 / 81 : ℚ) * pairProb j - 1 / 324 ≤ chainProb j := by
  by_cases h : j < 5
  · interval_cases j <;> norm_num [pairProb, chainProb]
  · have hj : j = 5 + (j - 5) := by omega
    have hp : pairProb j ≤ 1 / 32 := by
      calc
        pairProb j = pairProb (5 + (j - 5)) := congrArg pairProb hj
        _ ≤ 1 / 32 := pairProb_tail (j - 5)
    have hq : 0 ≤ chainProb j := by unfold chainProb; positivity
    linarith

theorem sharp_pair_match :
    (3 / 5 : ℚ) * pairProb 3 + (2 / 5 : ℚ) * pairProb 4 = 1 / 10 ∧
    (3 / 5 : ℚ) * chainProb 3 + (2 / 5 : ℚ) * chainProb 4 = 1 / 324 ∧
    (1 / 324 : ℚ) - 1 / 350 = 13 / 56700 := by
  norm_num [pairProb, chainProb]

theorem determinant_identity (a b x y : ℝ) :
    (a + b)^2 - ((a - b)^2 + 4*x^2 + 4*y^2) = 4*(a*b - x^2 - y^2) := by
  ring

theorem algebraic_cone_iff (a b x y : ℝ) :
    (0 < a ∧ 0 < b ∧ x^2 + y^2 < a*b) ↔
    (0 < a+b ∧ (a-b)^2 + 4*x^2 + 4*y^2 < (a+b)^2) := by
  constructor
  · rintro ⟨ha, hb, hdet⟩
    constructor <;> nlinarith
  · rintro ⟨ht, hc⟩
    have hd : x^2+y^2 < a*b := by nlinarith
    have hab : 0 < a*b := by nlinarith [sq_nonneg x, sq_nonneg y]
    have ha : 0 < a := by
      by_contra! h
      have hb : 0 < b := by linarith
      have hz := mul_nonpos_of_nonpos_of_nonneg h (le_of_lt hb)
      linarith
    have hb : 0 < b := by
      by_contra! h
      have hz := mul_nonpos_of_nonneg_of_nonpos (le_of_lt ha) h
      linarith
    exact ⟨ha,hb,hd⟩

#print axioms independent_order_affine_bound
#print axioms sharp_pair_match
#print axioms determinant_identity
#print axioms algebraic_cone_iff
end Chronos.AlgebraicEmergenceCandidate
