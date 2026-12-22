import Chronos.Analytic.KernelTonelli

open MeasureTheory Set Filter
open scoped BigOperators Topology ENNReal

namespace ChronosAnalytic

theorem squareKernel_lintegral_ofReal
    (m n : ℕ) :
    (∫⁻ z : ℝ × ℝ,
      ENNReal.ofReal (squareKernel m n z)
      ∂unitSquareMeasure) =
      ENNReal.ofReal
        (∑' j : ℕ, monomialTerm m n j) := by
  rw [squareKernel_lintegral_series]
  exact
    (ENNReal.ofReal_tsum_of_nonneg
      (monomialTerm_nonnegative m n)
      (monomial_series_summable m n)).symm

theorem squareKernel_lintegral_ne_top
    (m n : ℕ) :
    (∫⁻ z : ℝ × ℝ,
      ENNReal.ofReal (squareKernel m n z)
      ∂unitSquareMeasure) ≠ ∞ := by
  rw [squareKernel_lintegral_ofReal]
  exact ENNReal.ofReal_ne_top

theorem squareKernel_integrable
    (m n : ℕ) :
    Integrable (squareKernel m n)
      unitSquareMeasure := by
  exact
    (lintegral_ofReal_ne_top_iff_integrable
      (squareKernel_measurable m n).aestronglyMeasurable
      (squareKernel_ae_nonnegative m n)).mp
      (squareKernel_lintegral_ne_top m n)

end ChronosAnalytic

#print axioms ChronosAnalytic.squareKernel_lintegral_ofReal
#print axioms ChronosAnalytic.squareKernel_lintegral_ne_top
#print axioms ChronosAnalytic.squareKernel_integrable
