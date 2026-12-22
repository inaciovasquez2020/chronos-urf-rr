import Chronos.Analytic.ProductMonomialIntegral
import Mathlib.Analysis.SpecificLimits.Basic

open MeasureTheory Set Filter
open scoped BigOperators Topology

namespace ChronosAnalytic

noncomputable def squareKernel
    (m n : ℕ) (z : ℝ × ℝ) : ℝ :=
  z.1 ^ m * z.2 ^ n / (1 - z.1 * z.2)

theorem squareKernel_hasSum
    (m n : ℕ) (x y : ℝ)
    (hxy0 : 0 ≤ x * y)
    (hxy1 : x * y < 1) :
    HasSum
      (fun j : ℕ =>
        x ^ (m + j) * y ^ (n + j))
      (squareKernel m n (x, y)) := by
  have h :=
    (hasSum_geometric_of_lt_one hxy0 hxy1).mul_left
      (x ^ m * y ^ n)
  have he :
      (fun j : ℕ =>
        x ^ (m + j) * y ^ (n + j)) =
      (fun j : ℕ =>
        (x ^ m * y ^ n) * (x * y) ^ j) := by
    funext j
    rw [pow_add, pow_add, mul_pow]
    ring
  rw [he]
  simpa [squareKernel, div_eq_mul_inv] using h

theorem squareKernel_tsum
    (m n : ℕ) (x y : ℝ)
    (hxy0 : 0 ≤ x * y)
    (hxy1 : x * y < 1) :
    (∑' j : ℕ,
      x ^ (m + j) * y ^ (n + j)) =
      squareKernel m n (x, y) :=
  (squareKernel_hasSum m n x y hxy0 hxy1).tsum_eq

end ChronosAnalytic

#print axioms ChronosAnalytic.squareKernel_hasSum
#print axioms ChronosAnalytic.squareKernel_tsum
