import Chronos.Analytic.PhysicalSubstitutionDomain
import Mathlib.MeasureTheory.Integral.IntervalIntegral.FundThmCalculus

open MeasureTheory Set Filter
open scoped Topology

namespace ChronosAnalytic

noncomputable def physicalPolynomialIntegrand
    (r h q : ℝ) : ℝ :=
  q^5 * (-r + q*(3+r*h)/2-h*q^2)^2

theorem physicalPolynomialPrimitive_hasDerivAt
    (r h q : ℝ) :
    HasDerivAt (physicalPolynomialPrimitive r h)
      (physicalPolynomialIntegrand r h q) q := by
  unfold physicalPolynomialPrimitive
    physicalPolynomialIntegrand
  convert
    (((((hasDerivAt_pow 6 q).const_mul (r^2)).div_const 6).sub
      (((hasDerivAt_pow 7 q).const_mul
        (2*r*((3+r*h)/2))).div_const 7)).add
      (((hasDerivAt_pow 8 q).const_mul
        (((3+r*h)/2)^2+2*r*h)).div_const 8)).sub
      (((hasDerivAt_pow 9 q).const_mul
        (2*((3+r*h)/2)*h)).div_const 9) |>.add
      (((hasDerivAt_pow 10 q).const_mul (h^2)).div_const 10)
    using 1 <;> ring

theorem physicalPolynomialIntegrand_continuous
    (r h : ℝ) :
    Continuous (physicalPolynomialIntegrand r h) := by
  unfold physicalPolynomialIntegrand
  fun_prop

theorem physicalPolynomial_integral_exact
    (r h : ℝ) :
    (∫ q in r..1, physicalPolynomialIntegrand r h q) =
      physicalPolynomialBracket r h := by
  unfold physicalPolynomialBracket
  apply intervalIntegral.integral_eq_sub_of_hasDerivAt
  · intro x hx
    exact physicalPolynomialPrimitive_hasDerivAt r h x
  · exact
      (physicalPolynomialIntegrand_continuous r h).intervalIntegrable r 1

end ChronosAnalytic

#print axioms ChronosAnalytic.physicalPolynomialPrimitive_hasDerivAt
#print axioms ChronosAnalytic.physicalPolynomialIntegrand_continuous
#print axioms ChronosAnalytic.physicalPolynomial_integral_exact
