import Chronos.Analytic.RationalKernelArithmetic

open MeasureTheory Set Filter
open scoped BigOperators Topology

namespace ChronosAnalytic

noncomputable def rationalSquareKernel (z : ℝ × ℝ) : ℝ :=
  (((81 : ℝ) / 28) * squareKernel 4 4 z) +
  (((-1335 : ℝ) / 224) * squareKernel 4 5 z) +
  (((141 : ℝ) / 35) * squareKernel 4 6 z) +
  (((-9 : ℝ) / 10) * squareKernel 4 7 z) +
  (((-10881 : ℝ) / 1568) * squareKernel 5 4 z) +
  (((381 : ℝ) / 28) * squareKernel 5 5 z) +
  (((-14527 : ℝ) / 1680) * squareKernel 5 6 z) +
  (((9 : ℝ) / 5) * squareKernel 5 7 z) +
  (((39 : ℝ) / 7) * squareKernel 6 4 z) +
  (((-8103 : ℝ) / 784) * squareKernel 6 5 z) +
  (((171 : ℝ) / 28) * squareKernel 6 6 z) +
  (((-337 : ℝ) / 288) * squareKernel 6 7 z) +
  (((-3 : ℝ) / 2) * squareKernel 7 4 z) +
  (((55 : ℝ) / 21) * squareKernel 7 5 z) +
  (((-319 : ℝ) / 224) * squareKernel 7 6 z) +
  (((1 : ℝ) / 4) * squareKernel 7 7 z) +
  (((-39 : ℝ) / 196) * squareKernel 12 4 z) +
  (((39 : ℝ) / 224) * squareKernel 12 5 z) +
  (((39 : ℝ) / 224) * squareKernel 13 4 z) +
  (((143 : ℝ) / 588) * squareKernel 13 5 z) +
  (((-39 : ℝ) / 112) * squareKernel 13 6 z) +
  (((-39 : ℝ) / 112) * squareKernel 14 5 z) +
  (((43 : ℝ) / 420) * squareKernel 14 6 z) +
  (((29 : ℝ) / 160) * squareKernel 14 7 z) +
  (((29 : ℝ) / 160) * squareKernel 15 6 z) +
  (((-29 : ℝ) / 180) * squareKernel 15 7 z)

theorem rationalSquareKernel_integrable :
    Integrable rationalSquareKernel unitSquareMeasure := by
  unfold rationalSquareKernel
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
  exact (((((((((((((((((((((((((h0.add h1).add h2).add h3).add h4).add h5).add h6).add h7).add h8).add h9).add h10).add h11).add h12).add h13).add h14).add h15).add h16).add h17).add h18).add h19).add h20).add h21).add h22).add h23).add h24).add h25)

end ChronosAnalytic

#print axioms ChronosAnalytic.rationalSquareKernel_integrable
