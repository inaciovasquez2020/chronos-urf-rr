import Chronos.Analytic.DiagonalMomentAlgebra

open MeasureTheory Set Filter
open scoped BigOperators Topology

namespace ChronosAnalytic

noncomputable def monomialTerm
    (m n j : ℕ) : ℝ :=
  1 / (((m : ℝ) + j + 1) *
       ((n : ℝ) + j + 1))

theorem monomialTerm_nonnegative (m n j : ℕ) :
    0 ≤ monomialTerm m n j := by
  unfold monomialTerm
  positivity

theorem monomialTerm_symmetric (m n j : ℕ) :
    monomialTerm m n j = monomialTerm n m j := by
  unfold monomialTerm
  rw [mul_comm]

theorem monomialTerm_partial_fraction
    (m n j : ℕ) :
    ((n : ℝ) - m) * monomialTerm m n j =
      1 / ((m : ℝ) + j + 1) -
      1 / ((n : ℝ) + j + 1) := by
  have hm : (m : ℝ) + j + 1 ≠ 0 := by positivity
  have hn : (n : ℝ) + j + 1 ≠ 0 := by positivity
  unfold monomialTerm
  field_simp [hm, hn]
  <;> ring

theorem monomialTerm_diagonal (n j : ℕ) :
    monomialTerm n n j =
      1 / ((n : ℝ) + j + 1)^2 := by
  unfold monomialTerm
  rw [pow_two]

end ChronosAnalytic

#print axioms ChronosAnalytic.monomialTerm_nonnegative
#print axioms ChronosAnalytic.monomialTerm_symmetric
#print axioms ChronosAnalytic.monomialTerm_partial_fraction
#print axioms ChronosAnalytic.monomialTerm_diagonal
