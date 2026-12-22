import Chronos.Analytic.RationalKernelIntegrability

open MeasureTheory Set Filter
open scoped BigOperators Topology

namespace ChronosAnalytic

theorem rationalSquareKernel_integral_sum :
    (∫ z : ℝ × ℝ, rationalSquareKernel z
      ∂unitSquareMeasure) = rationalKernelIntegralSum := by
  unfold rationalSquareKernel rationalKernelIntegralSum
  have h0 : Integrable
      (fun z : ℝ × ℝ => (((81 : ℝ) / 28) * squareKernel 4 4 z))
      unitSquareMeasure := by
    simpa only [smul_eq_mul] using
      (squareKernel_integrable 4 4).const_mul ((81 : ℝ) / 28)
  have h1 : Integrable
      (fun z : ℝ × ℝ => (((-1335 : ℝ) / 224) * squareKernel 4 5 z))
      unitSquareMeasure := by
    simpa only [smul_eq_mul] using
      (squareKernel_integrable 4 5).const_mul ((-1335 : ℝ) / 224)
  have h2 : Integrable
      (fun z : ℝ × ℝ => (((141 : ℝ) / 35) * squareKernel 4 6 z))
      unitSquareMeasure := by
    simpa only [smul_eq_mul] using
      (squareKernel_integrable 4 6).const_mul ((141 : ℝ) / 35)
  have h3 : Integrable
      (fun z : ℝ × ℝ => (((-9 : ℝ) / 10) * squareKernel 4 7 z))
      unitSquareMeasure := by
    simpa only [smul_eq_mul] using
      (squareKernel_integrable 4 7).const_mul ((-9 : ℝ) / 10)
  have h4 : Integrable
      (fun z : ℝ × ℝ => (((-10881 : ℝ) / 1568) * squareKernel 5 4 z))
      unitSquareMeasure := by
    simpa only [smul_eq_mul] using
      (squareKernel_integrable 5 4).const_mul ((-10881 : ℝ) / 1568)
  have h5 : Integrable
      (fun z : ℝ × ℝ => (((381 : ℝ) / 28) * squareKernel 5 5 z))
      unitSquareMeasure := by
    simpa only [smul_eq_mul] using
      (squareKernel_integrable 5 5).const_mul ((381 : ℝ) / 28)
  have h6 : Integrable
      (fun z : ℝ × ℝ => (((-14527 : ℝ) / 1680) * squareKernel 5 6 z))
      unitSquareMeasure := by
    simpa only [smul_eq_mul] using
      (squareKernel_integrable 5 6).const_mul ((-14527 : ℝ) / 1680)
  have h7 : Integrable
      (fun z : ℝ × ℝ => (((9 : ℝ) / 5) * squareKernel 5 7 z))
      unitSquareMeasure := by
    simpa only [smul_eq_mul] using
      (squareKernel_integrable 5 7).const_mul ((9 : ℝ) / 5)
  have h8 : Integrable
      (fun z : ℝ × ℝ => (((39 : ℝ) / 7) * squareKernel 6 4 z))
      unitSquareMeasure := by
    simpa only [smul_eq_mul] using
      (squareKernel_integrable 6 4).const_mul ((39 : ℝ) / 7)
  have h9 : Integrable
      (fun z : ℝ × ℝ => (((-8103 : ℝ) / 784) * squareKernel 6 5 z))
      unitSquareMeasure := by
    simpa only [smul_eq_mul] using
      (squareKernel_integrable 6 5).const_mul ((-8103 : ℝ) / 784)
  have h10 : Integrable
      (fun z : ℝ × ℝ => (((171 : ℝ) / 28) * squareKernel 6 6 z))
      unitSquareMeasure := by
    simpa only [smul_eq_mul] using
      (squareKernel_integrable 6 6).const_mul ((171 : ℝ) / 28)
  have h11 : Integrable
      (fun z : ℝ × ℝ => (((-337 : ℝ) / 288) * squareKernel 6 7 z))
      unitSquareMeasure := by
    simpa only [smul_eq_mul] using
      (squareKernel_integrable 6 7).const_mul ((-337 : ℝ) / 288)
  have h12 : Integrable
      (fun z : ℝ × ℝ => (((-3 : ℝ) / 2) * squareKernel 7 4 z))
      unitSquareMeasure := by
    simpa only [smul_eq_mul] using
      (squareKernel_integrable 7 4).const_mul ((-3 : ℝ) / 2)
  have h13 : Integrable
      (fun z : ℝ × ℝ => (((55 : ℝ) / 21) * squareKernel 7 5 z))
      unitSquareMeasure := by
    simpa only [smul_eq_mul] using
      (squareKernel_integrable 7 5).const_mul ((55 : ℝ) / 21)
  have h14 : Integrable
      (fun z : ℝ × ℝ => (((-319 : ℝ) / 224) * squareKernel 7 6 z))
      unitSquareMeasure := by
    simpa only [smul_eq_mul] using
      (squareKernel_integrable 7 6).const_mul ((-319 : ℝ) / 224)
  have h15 : Integrable
      (fun z : ℝ × ℝ => (((1 : ℝ) / 4) * squareKernel 7 7 z))
      unitSquareMeasure := by
    simpa only [smul_eq_mul] using
      (squareKernel_integrable 7 7).const_mul ((1 : ℝ) / 4)
  have h16 : Integrable
      (fun z : ℝ × ℝ => (((-39 : ℝ) / 196) * squareKernel 12 4 z))
      unitSquareMeasure := by
    simpa only [smul_eq_mul] using
      (squareKernel_integrable 12 4).const_mul ((-39 : ℝ) / 196)
  have h17 : Integrable
      (fun z : ℝ × ℝ => (((39 : ℝ) / 224) * squareKernel 12 5 z))
      unitSquareMeasure := by
    simpa only [smul_eq_mul] using
      (squareKernel_integrable 12 5).const_mul ((39 : ℝ) / 224)
  have h18 : Integrable
      (fun z : ℝ × ℝ => (((39 : ℝ) / 224) * squareKernel 13 4 z))
      unitSquareMeasure := by
    simpa only [smul_eq_mul] using
      (squareKernel_integrable 13 4).const_mul ((39 : ℝ) / 224)
  have h19 : Integrable
      (fun z : ℝ × ℝ => (((143 : ℝ) / 588) * squareKernel 13 5 z))
      unitSquareMeasure := by
    simpa only [smul_eq_mul] using
      (squareKernel_integrable 13 5).const_mul ((143 : ℝ) / 588)
  have h20 : Integrable
      (fun z : ℝ × ℝ => (((-39 : ℝ) / 112) * squareKernel 13 6 z))
      unitSquareMeasure := by
    simpa only [smul_eq_mul] using
      (squareKernel_integrable 13 6).const_mul ((-39 : ℝ) / 112)
  have h21 : Integrable
      (fun z : ℝ × ℝ => (((-39 : ℝ) / 112) * squareKernel 14 5 z))
      unitSquareMeasure := by
    simpa only [smul_eq_mul] using
      (squareKernel_integrable 14 5).const_mul ((-39 : ℝ) / 112)
  have h22 : Integrable
      (fun z : ℝ × ℝ => (((43 : ℝ) / 420) * squareKernel 14 6 z))
      unitSquareMeasure := by
    simpa only [smul_eq_mul] using
      (squareKernel_integrable 14 6).const_mul ((43 : ℝ) / 420)
  have h23 : Integrable
      (fun z : ℝ × ℝ => (((29 : ℝ) / 160) * squareKernel 14 7 z))
      unitSquareMeasure := by
    simpa only [smul_eq_mul] using
      (squareKernel_integrable 14 7).const_mul ((29 : ℝ) / 160)
  have h24 : Integrable
      (fun z : ℝ × ℝ => (((29 : ℝ) / 160) * squareKernel 15 6 z))
      unitSquareMeasure := by
    simpa only [smul_eq_mul] using
      (squareKernel_integrable 15 6).const_mul ((29 : ℝ) / 160)
  have h25 : Integrable
      (fun z : ℝ × ℝ => (((-29 : ℝ) / 180) * squareKernel 15 7 z))
      unitSquareMeasure := by
    simpa only [smul_eq_mul] using
      (squareKernel_integrable 15 7).const_mul ((-29 : ℝ) / 180)
  have hs1 := h0.add h1
  have hs2 := hs1.add h2
  have hs3 := hs2.add h3
  have hs4 := hs3.add h4
  have hs5 := hs4.add h5
  have hs6 := hs5.add h6
  have hs7 := hs6.add h7
  have hs8 := hs7.add h8
  have hs9 := hs8.add h9
  have hs10 := hs9.add h10
  have hs11 := hs10.add h11
  have hs12 := hs11.add h12
  have hs13 := hs12.add h13
  have hs14 := hs13.add h14
  have hs15 := hs14.add h15
  have hs16 := hs15.add h16
  have hs17 := hs16.add h17
  have hs18 := hs17.add h18
  have hs19 := hs18.add h19
  have hs20 := hs19.add h20
  have hs21 := hs20.add h21
  have hs22 := hs21.add h22
  have hs23 := hs22.add h23
  have hs24 := hs23.add h24
  have hi25 := integral_add hs24 h25
  simp only [Pi.add_apply] at hi25
  rw [hi25]
  have hi24 := integral_add hs23 h24
  simp only [Pi.add_apply] at hi24
  rw [hi24]
  have hi23 := integral_add hs22 h23
  simp only [Pi.add_apply] at hi23
  rw [hi23]
  have hi22 := integral_add hs21 h22
  simp only [Pi.add_apply] at hi22
  rw [hi22]
  have hi21 := integral_add hs20 h21
  simp only [Pi.add_apply] at hi21
  rw [hi21]
  have hi20 := integral_add hs19 h20
  simp only [Pi.add_apply] at hi20
  rw [hi20]
  have hi19 := integral_add hs18 h19
  simp only [Pi.add_apply] at hi19
  rw [hi19]
  have hi18 := integral_add hs17 h18
  simp only [Pi.add_apply] at hi18
  rw [hi18]
  have hi17 := integral_add hs16 h17
  simp only [Pi.add_apply] at hi17
  rw [hi17]
  have hi16 := integral_add hs15 h16
  simp only [Pi.add_apply] at hi16
  rw [hi16]
  have hi15 := integral_add hs14 h15
  simp only [Pi.add_apply] at hi15
  rw [hi15]
  have hi14 := integral_add hs13 h14
  simp only [Pi.add_apply] at hi14
  rw [hi14]
  have hi13 := integral_add hs12 h13
  simp only [Pi.add_apply] at hi13
  rw [hi13]
  have hi12 := integral_add hs11 h12
  simp only [Pi.add_apply] at hi12
  rw [hi12]
  have hi11 := integral_add hs10 h11
  simp only [Pi.add_apply] at hi11
  rw [hi11]
  have hi10 := integral_add hs9 h10
  simp only [Pi.add_apply] at hi10
  rw [hi10]
  have hi9 := integral_add hs8 h9
  simp only [Pi.add_apply] at hi9
  rw [hi9]
  have hi8 := integral_add hs7 h8
  simp only [Pi.add_apply] at hi8
  rw [hi8]
  have hi7 := integral_add hs6 h7
  simp only [Pi.add_apply] at hi7
  rw [hi7]
  have hi6 := integral_add hs5 h6
  simp only [Pi.add_apply] at hi6
  rw [hi6]
  have hi5 := integral_add hs4 h5
  simp only [Pi.add_apply] at hi5
  rw [hi5]
  have hi4 := integral_add hs3 h4
  simp only [Pi.add_apply] at hi4
  rw [hi4]
  have hi3 := integral_add hs2 h3
  simp only [Pi.add_apply] at hi3
  rw [hi3]
  have hi2 := integral_add hs1 h2
  simp only [Pi.add_apply] at hi2
  rw [hi2]
  have hi1 := integral_add h0 h1
  simp only [Pi.add_apply] at hi1
  rw [hi1]
  simp only [integral_const_mul]

theorem rationalSquareKernel_integral_exact :
    (∫ z : ℝ × ℝ, rationalSquareKernel z
      ∂unitSquareMeasure) =
      80 * Real.pi^2 / 21 - 3316139 / 88200 := by
  rw [rationalSquareKernel_integral_sum]
  exact rationalKernelIntegralSum_exact

end ChronosAnalytic

#print axioms ChronosAnalytic.rationalSquareKernel_integral_sum
#print axioms ChronosAnalytic.rationalSquareKernel_integral_exact
