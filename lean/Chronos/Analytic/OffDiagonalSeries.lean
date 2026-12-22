import Chronos.Analytic.HarmonicTailLimit

open MeasureTheory Set Filter
open scoped BigOperators Topology

namespace ChronosAnalytic

theorem monomial_offDiagonal_hasSum
    (m n : ℕ) (hmn : m ≠ n) :
    HasSum (monomialTerm m n)
      ((harmonicOne n - harmonicOne m) /
        ((n : ℝ) - m)) := by
  have hd : (n : ℝ) - m ≠ 0 := by
    intro h
    apply hmn
    have he : (n : ℝ) = (m : ℝ) :=
      sub_eq_zero.mp h
    exact_mod_cast he.symm

  have htail :=
    harmonic_shift_difference_tendsto_zero m n

  have hsum :
      Tendsto
        (fun K : ℕ =>
          harmonicOne n - harmonicOne m +
            (harmonicOne (m + K) -
              harmonicOne (n + K)))
        atTop
        (𝓝 (harmonicOne n - harmonicOne m)) := by
    simpa using
      (tendsto_const_nhds.add htail)

  have hdiv :=
    hsum.div_const ((n : ℝ) - m)

  have he :
      (fun K : ℕ =>
        ∑ j ∈ Finset.range K, monomialTerm m n j) =
      (fun K : ℕ =>
        (harmonicOne n - harmonicOne m +
          (harmonicOne (m + K) -
            harmonicOne (n + K))) /
          ((n : ℝ) - m)) := by
    funext K
    apply (eq_div_iff hd).2
    rw [mul_comm]
    exact monomial_finite_telescoping m n K

  apply (hasSum_iff_tendsto_nat_of_nonneg
    (fun j => monomialTerm_nonnegative m n j)
    ((harmonicOne n - harmonicOne m) /
      ((n : ℝ) - m))).2
  rw [he]
  exact hdiv

theorem monomial_offDiagonal_tsum
    (m n : ℕ) (hmn : m ≠ n) :
    (∑' j : ℕ, monomialTerm m n j) =
      (harmonicOne n - harmonicOne m) /
        ((n : ℝ) - m) :=
  (monomial_offDiagonal_hasSum m n hmn).tsum_eq

end ChronosAnalytic

#print axioms ChronosAnalytic.monomial_offDiagonal_hasSum
#print axioms ChronosAnalytic.monomial_offDiagonal_tsum
