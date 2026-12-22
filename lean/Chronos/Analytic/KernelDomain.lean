import Chronos.Analytic.PointwiseKernelSeries

open MeasureTheory Set Filter
open scoped BigOperators Topology

namespace ChronosAnalytic

theorem squareMonomial_measurable
    (m n j : ℕ) :
    Measurable
      (fun z : ℝ × ℝ =>
        z.1 ^ (m + j) * z.2 ^ (n + j)) := by
  fun_prop

theorem squareKernel_measurable
    (m n : ℕ) :
    Measurable (squareKernel m n) := by
  unfold squareKernel
  fun_prop

theorem squareMonomial_nonnegative
    (m n j : ℕ) (x y : ℝ)
    (hx : 0 ≤ x) (hy : 0 ≤ y) :
    0 ≤ x ^ (m + j) * y ^ (n + j) := by
  exact mul_nonneg
    (pow_nonneg hx _)
    (pow_nonneg hy _)

theorem squareKernel_nonnegative
    (m n : ℕ) (x y : ℝ)
    (hx : 0 ≤ x) (hy : 0 ≤ y)
    (hxy : x * y ≤ 1) :
    0 ≤ squareKernel m n (x, y) := by
  unfold squareKernel
  exact div_nonneg
    (mul_nonneg (pow_nonneg hx _) (pow_nonneg hy _))
    (sub_nonneg.mpr hxy)

theorem openUnitSquare_product_bounds
    (x y : ℝ)
    (hx : x ∈ Ioo (0 : ℝ) 1)
    (hy : y ∈ Ioo (0 : ℝ) 1) :
    0 ≤ x * y ∧ x * y < 1 := by
  constructor
  · exact mul_nonneg (le_of_lt hx.1) (le_of_lt hy.1)
  · calc
      x * y < 1 * y := by
        exact mul_lt_mul_of_pos_right hx.2 hy.1
      _ = y := one_mul y
      _ < 1 := hy.2

theorem openUnitSquare_kernel_hasSum
    (m n : ℕ) (x y : ℝ)
    (hx : x ∈ Ioo (0 : ℝ) 1)
    (hy : y ∈ Ioo (0 : ℝ) 1) :
    HasSum
      (fun j : ℕ =>
        x ^ (m + j) * y ^ (n + j))
      (squareKernel m n (x, y)) := by
  obtain ⟨h0, h1⟩ :=
    openUnitSquare_product_bounds x y hx hy
  exact squareKernel_hasSum m n x y h0 h1

end ChronosAnalytic

#print axioms ChronosAnalytic.squareMonomial_measurable
#print axioms ChronosAnalytic.squareKernel_measurable
#print axioms ChronosAnalytic.squareMonomial_nonnegative
#print axioms ChronosAnalytic.squareKernel_nonnegative
#print axioms ChronosAnalytic.openUnitSquare_product_bounds
#print axioms ChronosAnalytic.openUnitSquare_kernel_hasSum
