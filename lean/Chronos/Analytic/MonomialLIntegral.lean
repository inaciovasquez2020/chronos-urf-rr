import Chronos.Analytic.KernelSeriesAE

open MeasureTheory Set Filter
open scoped BigOperators Topology ENNReal

namespace ChronosAnalytic

theorem square_monomial_lintegral
    (m n j : ℕ) :
    (∫⁻ z : ℝ × ℝ,
      ENNReal.ofReal
        (z.1 ^ (m + j) * z.2 ^ (n + j))
      ∂unitSquareMeasure) =
      ENNReal.ofReal (monomialTerm m n j) := by
  have hi :=
    square_power_integrable (m + j) (n + j)
  have hn :=
    squareMonomial_ae_nonnegative m n j
  calc
    _ = ENNReal.ofReal
          (∫ z : ℝ × ℝ,
            z.1 ^ (m + j) * z.2 ^ (n + j)
            ∂unitSquareMeasure) :=
      (ofReal_integral_eq_lintegral_ofReal hi hn).symm
    _ = _ := by
      rw [product_monomialTerm_integral]

end ChronosAnalytic

#print axioms ChronosAnalytic.square_monomial_lintegral
