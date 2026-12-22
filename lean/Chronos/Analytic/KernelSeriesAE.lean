import Chronos.Analytic.SquarePowerIntegrable

open MeasureTheory Set Filter
open scoped BigOperators Topology

namespace ChronosAnalytic

theorem squareMonomial_ae_nonnegative
    (m n j : ℕ) :
    ∀ᵐ z ∂unitSquareMeasure,
      0 ≤ z.1 ^ (m + j) * z.2 ^ (n + j) := by
  filter_upwards [unitSquare_ae_open] with z hz
  exact squareMonomial_nonnegative
    m n j z.1 z.2
    (le_of_lt hz.1.1)
    (le_of_lt hz.2.1)

theorem squareKernel_ae_nonnegative
    (m n : ℕ) :
    ∀ᵐ z ∂unitSquareMeasure,
      0 ≤ squareKernel m n z := by
  filter_upwards [unitSquare_ae_open] with z hz
  obtain ⟨h0, h1⟩ :=
    openUnitSquare_product_bounds
      z.1 z.2 hz.1 hz.2
  exact squareKernel_nonnegative
    m n z.1 z.2
    (le_of_lt hz.1.1)
    (le_of_lt hz.2.1)
    (le_of_lt h1)

theorem squareKernel_ae_hasSum
    (m n : ℕ) :
    ∀ᵐ z ∂unitSquareMeasure,
      HasSum
        (fun j : ℕ =>
          z.1 ^ (m + j) * z.2 ^ (n + j))
        (squareKernel m n z) := by
  filter_upwards [unitSquare_ae_open] with z hz
  exact openUnitSquare_kernel_hasSum
    m n z.1 z.2 hz.1 hz.2

theorem squareKernel_ae_tsum
    (m n : ℕ) :
    (fun z : ℝ × ℝ =>
      ∑' j : ℕ,
        z.1 ^ (m + j) * z.2 ^ (n + j))
      =ᵐ[unitSquareMeasure]
        squareKernel m n := by
  filter_upwards [squareKernel_ae_hasSum m n] with z hz
  exact hz.tsum_eq

end ChronosAnalytic

#print axioms ChronosAnalytic.squareMonomial_ae_nonnegative
#print axioms ChronosAnalytic.squareKernel_ae_nonnegative
#print axioms ChronosAnalytic.squareKernel_ae_hasSum
#print axioms ChronosAnalytic.squareKernel_ae_tsum
