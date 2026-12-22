import Chronos.Analytic.OffDiagonalSeries

open MeasureTheory Set Filter
open scoped BigOperators Topology

namespace ChronosAnalytic

theorem monomial_diagonal_hasSum (n : ℕ) :
    HasSum (monomialTerm n n)
      (Real.pi^2 / 6 - harmonicTwo n) := by
  have hs :
      HasSum
        (fun j : ℕ => 1 / ((j : ℝ) + 1)^2)
        (Real.pi^2 / 6) := by
    have h := (hasSum_nat_add_iff' 1).2 hasSum_zeta_two
    simpa using h

  have ht := (hasSum_nat_add_iff' n).2 hs

  convert ht using 1
  · funext j
    rw [monomialTerm_diagonal]
    push_cast
    ring

theorem monomial_series_exact (m n : ℕ) :
    HasSum (monomialTerm m n)
      (if m = n then
        Real.pi^2 / 6 - harmonicTwo n
      else
        (harmonicOne n - harmonicOne m) /
          ((n : ℝ) - m)) := by
  by_cases h : m = n
  · subst m
    simpa using monomial_diagonal_hasSum n
  · simpa [h] using monomial_offDiagonal_hasSum m n h

theorem monomial_series_summable (m n : ℕ) :
    Summable (monomialTerm m n) :=
  (monomial_series_exact m n).summable

theorem monomial_series_tsum (m n : ℕ) :
    (∑' j : ℕ, monomialTerm m n j) =
      (if m = n then
        Real.pi^2 / 6 - harmonicTwo n
      else
        (harmonicOne n - harmonicOne m) /
          ((n : ℝ) - m)) :=
  (monomial_series_exact m n).tsum_eq

end ChronosAnalytic

#print axioms ChronosAnalytic.monomial_diagonal_hasSum
#print axioms ChronosAnalytic.monomial_series_exact
#print axioms ChronosAnalytic.monomial_series_summable
#print axioms ChronosAnalytic.monomial_series_tsum
