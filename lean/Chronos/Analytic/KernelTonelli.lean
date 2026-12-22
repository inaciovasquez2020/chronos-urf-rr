import Chronos.Analytic.MonomialLIntegral
import Mathlib.MeasureTheory.Integral.Lebesgue.Add

open MeasureTheory Set Filter
open scoped BigOperators Topology ENNReal

namespace ChronosAnalytic

theorem squareKernel_ae_ennreal_tsum
    (m n : ℕ) :
    (fun z : ℝ × ℝ =>
      ENNReal.ofReal (squareKernel m n z))
      =ᵐ[unitSquareMeasure]
    (fun z : ℝ × ℝ =>
      ∑' j : ℕ,
        ENNReal.ofReal
          (z.1 ^ (m + j) * z.2 ^ (n + j))) := by
  filter_upwards [unitSquare_ae_open] with z hz
  have hs :=
    openUnitSquare_kernel_hasSum
      m n z.1 z.2 hz.1 hz.2
  have hn : ∀ j : ℕ,
      0 ≤ z.1 ^ (m + j) * z.2 ^ (n + j) := by
    intro j
    exact squareMonomial_nonnegative
      m n j z.1 z.2
      (le_of_lt hz.1.1)
      (le_of_lt hz.2.1)
  calc
    ENNReal.ofReal (squareKernel m n z) =
        ENNReal.ofReal
          (∑' j : ℕ,
            z.1 ^ (m + j) * z.2 ^ (n + j)) :=
      congrArg ENNReal.ofReal hs.tsum_eq.symm
    _ = _ :=
      ENNReal.ofReal_tsum_of_nonneg hn hs.summable

theorem squareKernel_lintegral_series
    (m n : ℕ) :
    (∫⁻ z : ℝ × ℝ,
      ENNReal.ofReal (squareKernel m n z)
      ∂unitSquareMeasure) =
      ∑' j : ℕ,
        ENNReal.ofReal (monomialTerm m n j) := by
  have hm : ∀ j : ℕ,
      AEMeasurable
        (fun z : ℝ × ℝ =>
          ENNReal.ofReal
            (z.1 ^ (m + j) * z.2 ^ (n + j)))
        unitSquareMeasure := by
    intro j
    exact
      (ENNReal.continuous_ofReal.measurable.comp
        (squareMonomial_measurable m n j)).aemeasurable
  calc
    _ = (∫⁻ z : ℝ × ℝ,
          ∑' j : ℕ,
            ENNReal.ofReal
              (z.1 ^ (m + j) * z.2 ^ (n + j))
          ∂unitSquareMeasure) :=
      lintegral_congr_ae
        (squareKernel_ae_ennreal_tsum m n)
    _ = (∑' j : ℕ,
          ∫⁻ z : ℝ × ℝ,
            ENNReal.ofReal
              (z.1 ^ (m + j) * z.2 ^ (n + j))
            ∂unitSquareMeasure) :=
      lintegral_tsum hm
    _ = _ := by
      simp only [square_monomial_lintegral]

end ChronosAnalytic

#print axioms ChronosAnalytic.squareKernel_ae_ennreal_tsum
#print axioms ChronosAnalytic.squareKernel_lintegral_series
