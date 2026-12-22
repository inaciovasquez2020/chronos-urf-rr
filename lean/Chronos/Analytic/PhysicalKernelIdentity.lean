import Chronos.Analytic.ProbabilityAssemblyAlgebra
import Mathlib.Tactic

open MeasureTheory Set Filter
open scoped BigOperators Topology

namespace ChronosAnalytic

noncomputable def physicalPolynomialPrimitive
    (r h q : ℝ) : ℝ :=
  r^2 * q^6 / 6
  - 2*r*((3+r*h)/2)*q^7/7
  + (((3+r*h)/2)^2+2*r*h)*q^8/8
  - 2*((3+r*h)/2)*h*q^9/9
  + h^2*q^10/10

noncomputable def physicalPolynomialBracket
    (r h : ℝ) : ℝ :=
  physicalPolynomialPrimitive r h 1
  - physicalPolynomialPrimitive r h r

noncomputable def physicalScaleFactor
    (r h : ℝ) : ℝ :=
  1/7 - (r+h)/8 + r*h/9

noncomputable def physicalCandidateKernel
    (z : ℝ × ℝ) : ℝ :=
  72*z.1^4*z.2^4 *
    physicalScaleFactor z.1 z.2 *
    physicalPolynomialBracket z.1 z.2 /
    (1-z.1*z.2)

theorem physicalCandidateKernel_eq_rationalSquareKernel
    (z : ℝ × ℝ) :
    physicalCandidateKernel z =
      rationalSquareKernel z := by
  unfold physicalCandidateKernel physicalScaleFactor
    physicalPolynomialBracket physicalPolynomialPrimitive
    rationalSquareKernel squareKernel
  simp only [div_eq_mul_inv]
  ring

theorem physicalCandidateKernel_integrable :
    Integrable physicalCandidateKernel unitSquareMeasure := by
  have heq :
      physicalCandidateKernel = rationalSquareKernel :=
    funext physicalCandidateKernel_eq_rationalSquareKernel
  rw [heq]
  exact rationalSquareKernel_integrable

theorem physicalCandidateKernel_integral_exact :
    (∫ z : ℝ × ℝ, physicalCandidateKernel z
      ∂unitSquareMeasure) =
      80 * Real.pi^2 / 21 - 3316139 / 88200 := by
  have heq :
      physicalCandidateKernel = rationalSquareKernel :=
    funext physicalCandidateKernel_eq_rationalSquareKernel
  rw [heq]
  exact rationalSquareKernel_integral_exact

end ChronosAnalytic

#print axioms ChronosAnalytic.physicalCandidateKernel_eq_rationalSquareKernel
#print axioms ChronosAnalytic.physicalCandidateKernel_integrable
#print axioms ChronosAnalytic.physicalCandidateKernel_integral_exact
