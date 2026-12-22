import Chronos.Analytic.GeneralMomentExact

open MeasureTheory Set Filter
open scoped BigOperators Topology

namespace ChronosAnalytic

noncomputable def harmonicOne (n : ℕ) : ℝ :=
  ∑ j ∈ Finset.range n, 1 / ((j : ℝ) + 1)

noncomputable def harmonicTwo (n : ℕ) : ℝ :=
  ∑ j ∈ Finset.range n, 1 / ((j : ℝ) + 1)^2

theorem partialValue_harmonicTwo (n : ℕ) :
    4 * partialValue n = harmonicTwo n := by
  unfold partialValue harmonicTwo
  rw [Finset.mul_sum]
  apply Finset.sum_congr rfl
  intro j hj
  have hj0 : (j : ℝ) + 1 ≠ 0 := by positivity
  field_simp [hj0]
  <;> ring

theorem diagonal_moment_value (n : ℕ) :
    4 * momentIntegral n =
      Real.pi^2 / 6 - harmonicTwo n := by
  rw [moment_integral_exact]
  have h := partialValue_harmonicTwo n
  linarith

theorem diagonal_moment_zero :
    4 * momentIntegral 0 = Real.pi^2 / 6 := by
  rw [diagonal_moment_value]
  simp [harmonicTwo]

end ChronosAnalytic

#print axioms ChronosAnalytic.partialValue_harmonicTwo
#print axioms ChronosAnalytic.diagonal_moment_value
#print axioms ChronosAnalytic.diagonal_moment_zero
