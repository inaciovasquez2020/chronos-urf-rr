import Chronos.Analytic.GeneralMomentDecomposition

open MeasureTheory Set Filter
open scoped BigOperators Topology

namespace ChronosAnalytic

theorem moment_integral_exact (N : ℕ) :
    momentIntegral N =
      Real.pi^2 / 24 - partialValue N := by
  have h := moment_finite_decomposition N
  rw [base_integral_exact] at h
  linarith

theorem moment_integral_recurrence (N : ℕ) :
    momentIntegral (N + 1) =
      momentIntegral N -
        1 / ((2 : ℝ) * (N + 1))^2 := by
  rw [moment_integral_exact, moment_integral_exact]
  unfold partialValue
  rw [Finset.sum_range_succ]
  ring

theorem moment_integral_nonnegative (N : ℕ) :
    0 ≤ momentIntegral N := by
  rw [moment_integral_exact]
  have h := (integrated_remainder_bound N).1
  rw [base_integral_exact] at h
  exact h

theorem moment_integral_upper_bound (N : ℕ) :
    momentIntegral N ≤ 1 / ((2 : ℝ) * N + 1) := by
  rw [moment_integral_exact]
  have h := (integrated_remainder_bound N).2
  rw [base_integral_exact] at h
  exact h

theorem moment_integral_antitone :
    Antitone momentIntegral := by
  apply antitone_nat_of_succ_le
  intro N
  rw [moment_integral_recurrence]
  have h :
      0 ≤ 1 / ((2 : ℝ) * (N + 1))^2 := by positivity
  linarith

end ChronosAnalytic

#print axioms ChronosAnalytic.moment_integral_exact
#print axioms ChronosAnalytic.moment_integral_recurrence
#print axioms ChronosAnalytic.moment_integral_nonnegative
#print axioms ChronosAnalytic.moment_integral_upper_bound
#print axioms ChronosAnalytic.moment_integral_antitone
