import Chronos.Analytic.OffDiagonalFractions

open MeasureTheory Set Filter
open scoped BigOperators Topology

namespace ChronosAnalytic

theorem harmonicOne_succ (n : ℕ) :
    harmonicOne (n + 1) =
      harmonicOne n + 1 / ((n : ℝ) + 1) := by
  unfold harmonicOne
  rw [Finset.sum_range_succ]

theorem harmonicOne_shifted_sum (m K : ℕ) :
    (∑ j ∈ Finset.range K,
      1 / ((m : ℝ) + j + 1)) =
      harmonicOne (m + K) - harmonicOne m := by
  induction K with
  | zero =>
      simp
  | succ K ih =>
      rw [Finset.sum_range_succ, ih]
      have he : m + (K + 1) = (m + K) + 1 := by omega
      rw [he, harmonicOne_succ]
      push_cast
      ring

theorem monomial_finite_telescoping
    (m n K : ℕ) :
    ((n : ℝ) - m) *
      (∑ j ∈ Finset.range K, monomialTerm m n j) =
      harmonicOne n - harmonicOne m +
      (harmonicOne (m + K) -
        harmonicOne (n + K)) := by
  rw [Finset.mul_sum]
  calc
    (∑ j ∈ Finset.range K,
      ((n : ℝ) - m) * monomialTerm m n j) =
      ∑ j ∈ Finset.range K,
        (1 / ((m : ℝ) + j + 1) -
         1 / ((n : ℝ) + j + 1)) := by
          apply Finset.sum_congr rfl
          intro j hj
          exact monomialTerm_partial_fraction m n j
    _ = _ := by
      rw [Finset.sum_sub_distrib,
          harmonicOne_shifted_sum,
          harmonicOne_shifted_sum]
      ring

end ChronosAnalytic

#print axioms ChronosAnalytic.harmonicOne_succ
#print axioms ChronosAnalytic.harmonicOne_shifted_sum
#print axioms ChronosAnalytic.monomial_finite_telescoping
