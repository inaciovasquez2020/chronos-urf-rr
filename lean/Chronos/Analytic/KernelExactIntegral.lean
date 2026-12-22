import Chronos.Analytic.KernelIntegrability

open MeasureTheory Set Filter
open scoped BigOperators Topology ENNReal

namespace ChronosAnalytic

theorem squareKernel_integral_series
    (m n : ℕ) :
    (∫ z : ℝ × ℝ,
      squareKernel m n z
      ∂unitSquareMeasure) =
      ∑' j : ℕ, monomialTerm m n j := by
  have hn :
      0 ≤ ∑' j : ℕ, monomialTerm m n j :=
    tsum_nonneg (monomialTerm_nonnegative m n)
  calc
    _ = (∫⁻ z : ℝ × ℝ,
          ENNReal.ofReal (squareKernel m n z)
          ∂unitSquareMeasure).toReal :=
      integral_eq_lintegral_of_nonneg_ae
        (squareKernel_ae_nonnegative m n)
        (squareKernel_measurable m n).aestronglyMeasurable
    _ = _ := by
      rw [squareKernel_lintegral_ofReal]
      exact ENNReal.toReal_ofReal hn

theorem squareKernel_integral_exact
    (m n : ℕ) :
    (∫ z : ℝ × ℝ,
      squareKernel m n z
      ∂unitSquareMeasure) =
      if m = n then
        Real.pi^2 / 6 - harmonicTwo n
      else
        (harmonicOne n - harmonicOne m) /
          ((n : ℝ) - m) := by
  rw [squareKernel_integral_series]
  exact monomial_series_tsum m n

theorem squareKernel_integral_diagonal
    (n : ℕ) :
    (∫ z : ℝ × ℝ,
      squareKernel n n z
      ∂unitSquareMeasure) =
      Real.pi^2 / 6 - harmonicTwo n := by
  simpa using squareKernel_integral_exact n n

theorem squareKernel_integral_offDiagonal
    (m n : ℕ) (hmn : m ≠ n) :
    (∫ z : ℝ × ℝ,
      squareKernel m n z
      ∂unitSquareMeasure) =
      (harmonicOne n - harmonicOne m) /
        ((n : ℝ) - m) := by
  simpa [hmn] using squareKernel_integral_exact m n

theorem squareKernel_integral_zero_zero :
    (∫ z : ℝ × ℝ,
      squareKernel 0 0 z
      ∂unitSquareMeasure) =
      Real.pi^2 / 6 := by
  simpa [harmonicTwo] using
    squareKernel_integral_diagonal 0

end ChronosAnalytic

#print axioms ChronosAnalytic.squareKernel_integral_series
#print axioms ChronosAnalytic.squareKernel_integral_exact
#print axioms ChronosAnalytic.squareKernel_integral_diagonal
#print axioms ChronosAnalytic.squareKernel_integral_offDiagonal
#print axioms ChronosAnalytic.squareKernel_integral_zero_zero
