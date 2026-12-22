import PhysicalIntegralTransport
import Mathlib.MeasureTheory.Integral.Lebesgue.Add
import Mathlib.Tactic

open MeasureTheory Set
open scoped ENNReal

namespace ChronosAnalytic

noncomputable def weightedCubeIntegral : ℝ≥0∞ :=
  ENNReal.ofReal 72 *
    ∫⁻ h in Ioo (0 : ℝ) 1,
      ∫⁻ k in Ioo (0 : ℝ) 1,
        ∫⁻ r in Ioo (0 : ℝ) 1,
          ∫⁻ q in Ioo r 1,
            ENNReal.ofReal
              ((r^4*h^4/(1-r*h)) *
                (k^6*(1-k*r)*(1-k*h)) *
                physicalPolynomialIntegrand r h q)

theorem physical_weighted_integral_transport :
    substitutedPhysicalIntegral =
      weightedCubeIntegral := by
  unfold substitutedPhysicalIntegral weightedCubeIntegral
  apply congrArg (fun z : ℝ≥0∞ => ENNReal.ofReal 72 * z)
  apply setLIntegral_congr_fun measurableSet_Ioo
  intro h hh
  dsimp only
  apply setLIntegral_congr_fun measurableSet_Ioo
  intro k hk
  dsimp only
  rw [← lintegral_const_mul'
    (ENNReal.ofReal h) _ ENNReal.ofReal_ne_top]
  apply setLIntegral_congr_fun measurableSet_Ioo
  intro r hr
  dsimp only
  rw [← mul_assoc,
    ← ENNReal.ofReal_mul (le_of_lt hh.1),
    ← lintegral_const_mul'
      (ENNReal.ofReal (h*k)) _ ENNReal.ofReal_ne_top]
  apply setLIntegral_congr_fun measurableSet_Ioo
  intro q hq
  dsimp only
  rw [← ENNReal.ofReal_mul
    (mul_nonneg (le_of_lt hh.1) (le_of_lt hk.1))]
  have he :=
    physical_weighted_transport_on_cube
      r h k q hr.1 hr.2 hh.1 hh.2 hk.1
  have hm :
      h*k *
        (physicalOriginalDensity (k*r) (h*k) h *
          q^5 *
          (physicalOriginalPolynomial (k*r) (h*k) h q)^2) =
      (r^4*h^4/(1-r*h)) *
        (k^6*(1-k*r)*(1-k*h)) *
        physicalPolynomialIntegrand r h q := by
    calc
      _ =
        physicalOriginalDensity (k*r) (k*h) h *
          q^5 *
          (physicalOriginalPolynomial (k*r) (k*h) h q)^2 *
          (k*h) := by
            rw [mul_comm h k]
            ring
      _ = _ := he
  exact congrArg ENNReal.ofReal hm

theorem triangular_physical_integral_weighted_cube :
    triangularPhysicalIntegral =
      weightedCubeIntegral :=
  triangular_physical_integral_substitution.trans
    physical_weighted_integral_transport

end ChronosAnalytic

#print axioms ChronosAnalytic.physical_weighted_integral_transport
#print axioms ChronosAnalytic.triangular_physical_integral_weighted_cube
