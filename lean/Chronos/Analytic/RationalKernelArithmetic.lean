import Chronos.Analytic.KernelExactIntegral
import Mathlib.Tactic

open MeasureTheory Set Filter
open scoped BigOperators Topology

namespace ChronosAnalytic

noncomputable def rationalKernelIntegralSum : ℝ :=
  (((81 : ℝ) / 28) * (∫ z : ℝ × ℝ, squareKernel 4 4 z ∂unitSquareMeasure)) +
  (((-1335 : ℝ) / 224) * (∫ z : ℝ × ℝ, squareKernel 4 5 z ∂unitSquareMeasure)) +
  (((141 : ℝ) / 35) * (∫ z : ℝ × ℝ, squareKernel 4 6 z ∂unitSquareMeasure)) +
  (((-9 : ℝ) / 10) * (∫ z : ℝ × ℝ, squareKernel 4 7 z ∂unitSquareMeasure)) +
  (((-10881 : ℝ) / 1568) * (∫ z : ℝ × ℝ, squareKernel 5 4 z ∂unitSquareMeasure)) +
  (((381 : ℝ) / 28) * (∫ z : ℝ × ℝ, squareKernel 5 5 z ∂unitSquareMeasure)) +
  (((-14527 : ℝ) / 1680) * (∫ z : ℝ × ℝ, squareKernel 5 6 z ∂unitSquareMeasure)) +
  (((9 : ℝ) / 5) * (∫ z : ℝ × ℝ, squareKernel 5 7 z ∂unitSquareMeasure)) +
  (((39 : ℝ) / 7) * (∫ z : ℝ × ℝ, squareKernel 6 4 z ∂unitSquareMeasure)) +
  (((-8103 : ℝ) / 784) * (∫ z : ℝ × ℝ, squareKernel 6 5 z ∂unitSquareMeasure)) +
  (((171 : ℝ) / 28) * (∫ z : ℝ × ℝ, squareKernel 6 6 z ∂unitSquareMeasure)) +
  (((-337 : ℝ) / 288) * (∫ z : ℝ × ℝ, squareKernel 6 7 z ∂unitSquareMeasure)) +
  (((-3 : ℝ) / 2) * (∫ z : ℝ × ℝ, squareKernel 7 4 z ∂unitSquareMeasure)) +
  (((55 : ℝ) / 21) * (∫ z : ℝ × ℝ, squareKernel 7 5 z ∂unitSquareMeasure)) +
  (((-319 : ℝ) / 224) * (∫ z : ℝ × ℝ, squareKernel 7 6 z ∂unitSquareMeasure)) +
  (((1 : ℝ) / 4) * (∫ z : ℝ × ℝ, squareKernel 7 7 z ∂unitSquareMeasure)) +
  (((-39 : ℝ) / 196) * (∫ z : ℝ × ℝ, squareKernel 12 4 z ∂unitSquareMeasure)) +
  (((39 : ℝ) / 224) * (∫ z : ℝ × ℝ, squareKernel 12 5 z ∂unitSquareMeasure)) +
  (((39 : ℝ) / 224) * (∫ z : ℝ × ℝ, squareKernel 13 4 z ∂unitSquareMeasure)) +
  (((143 : ℝ) / 588) * (∫ z : ℝ × ℝ, squareKernel 13 5 z ∂unitSquareMeasure)) +
  (((-39 : ℝ) / 112) * (∫ z : ℝ × ℝ, squareKernel 13 6 z ∂unitSquareMeasure)) +
  (((-39 : ℝ) / 112) * (∫ z : ℝ × ℝ, squareKernel 14 5 z ∂unitSquareMeasure)) +
  (((43 : ℝ) / 420) * (∫ z : ℝ × ℝ, squareKernel 14 6 z ∂unitSquareMeasure)) +
  (((29 : ℝ) / 160) * (∫ z : ℝ × ℝ, squareKernel 14 7 z ∂unitSquareMeasure)) +
  (((29 : ℝ) / 160) * (∫ z : ℝ × ℝ, squareKernel 15 6 z ∂unitSquareMeasure)) +
  (((-29 : ℝ) / 180) * (∫ z : ℝ × ℝ, squareKernel 15 7 z ∂unitSquareMeasure))

theorem rationalKernelIntegralSum_exact :
    rationalKernelIntegralSum =
      80 * Real.pi^2 / 21 - 3316139 / 88200 := by
  unfold rationalKernelIntegralSum
  simp only [squareKernel_integral_exact]
  norm_num [harmonicOne, harmonicTwo, Finset.sum_range_succ]
  <;> ring

end ChronosAnalytic

#print axioms ChronosAnalytic.rationalKernelIntegralSum_exact
