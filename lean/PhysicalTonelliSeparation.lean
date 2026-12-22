import PhysicalWeightedIntegral
import Mathlib.MeasureTheory.Measure.Prod
import Mathlib.MeasureTheory.Integral.Bochner.Basic
import Mathlib.Tactic

open MeasureTheory Set
open scoped ENNReal

namespace ChronosAnalytic

noncomputable def cubeRadialFactor (r h : ℝ) : ℝ :=
  r^4*h^4/(1-r*h)

noncomputable def cubeScalePolynomial
    (r h k : ℝ) : ℝ :=
  k^6*(1-k*r)*(1-k*h)

noncomputable def cubePolynomialMass
    (r h : ℝ) : ℝ≥0∞ :=
  ∫⁻ q in Ioo r 1,
    ENNReal.ofReal (physicalPolynomialIntegrand r h q)

noncomputable def cubeScaleMass
    (r h : ℝ) : ℝ≥0∞ :=
  ∫⁻ k in Ioo (0 : ℝ) 1,
    ENNReal.ofReal (cubeScalePolynomial r h k)

theorem cubeRadialFactor_nonnegative
    (r h : ℝ)
    (hr : r ∈ Ioo (0 : ℝ) 1)
    (hh : h ∈ Ioo (0 : ℝ) 1) :
    0 ≤ cubeRadialFactor r h := by
  have ht : r*h < h := by
    simpa using mul_lt_mul_of_pos_right hr.2 hh.1
  have hd : 0 < 1-r*h :=
    sub_pos.mpr (lt_trans ht hh.2)
  unfold cubeRadialFactor
  exact div_nonneg
    (mul_nonneg (pow_nonneg hr.1.le _) (pow_nonneg hh.1.le _))
    hd.le

theorem cubeScalePolynomial_nonnegative
    (r h k : ℝ)
    (hr : r ∈ Ioo (0 : ℝ) 1)
    (hh : h ∈ Ioo (0 : ℝ) 1)
    (hk : k ∈ Ioo (0 : ℝ) 1) :
    0 ≤ cubeScalePolynomial r h k := by
  have hkr : k*r < r := by
    simpa using mul_lt_mul_of_pos_right hk.2 hr.1
  have hkh : k*h < h := by
    simpa using mul_lt_mul_of_pos_right hk.2 hh.1
  unfold cubeScalePolynomial
  exact mul_nonneg
    (mul_nonneg
      (pow_nonneg hk.1.le _)
      (sub_nonneg.mpr (lt_trans hkr hr.2).le))
    (sub_nonneg.mpr (lt_trans hkh hh.2).le)

theorem cube_inner_polynomial_separation
    (r h k : ℝ)
    (hr : r ∈ Ioo (0 : ℝ) 1)
    (hh : h ∈ Ioo (0 : ℝ) 1)
    (hk : k ∈ Ioo (0 : ℝ) 1) :
    (∫⁻ q in Ioo r 1,
      ENNReal.ofReal
        ((r^4*h^4/(1-r*h)) *
          (k^6*(1-k*r)*(1-k*h)) *
          physicalPolynomialIntegrand r h q)) =
    ENNReal.ofReal (cubeRadialFactor r h) *
      ENNReal.ofReal (cubeScalePolynomial r h k) *
      cubePolynomialMass r h := by
  have ha := cubeRadialFactor_nonnegative r h hr hh
  have hs := cubeScalePolynomial_nonnegative r h k hr hh hk
  unfold cubePolynomialMass
  rw [← ENNReal.ofReal_mul ha]
  rw [← lintegral_const_mul'
    (ENNReal.ofReal
      (cubeRadialFactor r h * cubeScalePolynomial r h k))
    _ ENNReal.ofReal_ne_top]
  apply setLIntegral_congr_fun measurableSet_Ioo
  intro q hq
  dsimp only
  rw [← ENNReal.ofReal_mul (mul_nonneg ha hs)]
  rfl

noncomputable def polynomialSeparatedCubeIntegral : ℝ≥0∞ :=
  ENNReal.ofReal 72 *
    ∫⁻ h in Ioo (0 : ℝ) 1,
      ∫⁻ k in Ioo (0 : ℝ) 1,
        ∫⁻ r in Ioo (0 : ℝ) 1,
          ENNReal.ofReal (cubeRadialFactor r h) *
            ENNReal.ofReal (cubeScalePolynomial r h k) *
            cubePolynomialMass r h

theorem weighted_cube_polynomial_separation :
    weightedCubeIntegral =
      polynomialSeparatedCubeIntegral := by
  unfold weightedCubeIntegral polynomialSeparatedCubeIntegral
  apply congrArg (fun z : ℝ≥0∞ => ENNReal.ofReal 72 * z)
  apply setLIntegral_congr_fun measurableSet_Ioo
  intro h hh
  dsimp only
  apply setLIntegral_congr_fun measurableSet_Ioo
  intro k hk
  dsimp only
  apply setLIntegral_congr_fun measurableSet_Ioo
  intro r hr
  dsimp only
  exact cube_inner_polynomial_separation r h k hr hh hk

theorem cubePolynomialMass_measurable
    (h : ℝ) :
    Measurable (fun r : ℝ => cubePolynomialMass r h) := by
  have hm :
      Measurable
        (fun z : ℝ × ℝ =>
          if z.1 < z.2 ∧ z.2 < 1 then
            ENNReal.ofReal
              (physicalPolynomialIntegrand z.1 h z.2)
          else 0) := by
    apply Measurable.ite
    · exact
        (measurableSet_lt measurable_fst measurable_snd).inter
          (measurableSet_lt measurable_snd measurable_const)
    · unfold physicalPolynomialIntegrand
      fun_prop
    · exact measurable_const
  have he :
      (fun r : ℝ => cubePolynomialMass r h) =
      (fun r : ℝ =>
        ∫⁻ q : ℝ,
          if r < q ∧ q < 1 then
            ENNReal.ofReal (physicalPolynomialIntegrand r h q)
          else 0) := by
    funext r
    unfold cubePolynomialMass
    rw [← lintegral_indicator measurableSet_Ioo]
    apply lintegral_congr
    intro q
    simp only [Set.indicator, Set.mem_Ioo]
  rw [he]
  exact hm.lintegral_prod_right

noncomputable def fullySeparatedCubeIntegral : ℝ≥0∞ :=
  ENNReal.ofReal 72 *
    ∫⁻ h in Ioo (0 : ℝ) 1,
      ∫⁻ r in Ioo (0 : ℝ) 1,
        ENNReal.ofReal (cubeRadialFactor r h) *
          cubeScaleMass r h *
          cubePolynomialMass r h

theorem cube_tonelli_factor_separation :
    polynomialSeparatedCubeIntegral =
      fullySeparatedCubeIntegral := by
  unfold polynomialSeparatedCubeIntegral fullySeparatedCubeIntegral
  apply congrArg (fun z : ℝ≥0∞ => ENNReal.ofReal 72 * z)
  apply setLIntegral_congr_fun measurableSet_Ioo
  intro h hh
  dsimp only
  have hm :
      Measurable
        (Function.uncurry
          (fun k r : ℝ =>
            ENNReal.ofReal (cubeRadialFactor r h) *
              ENNReal.ofReal (cubeScalePolynomial r h k) *
              cubePolynomialMass r h)) := by
    change Measurable
      (fun z : ℝ × ℝ =>
        ENNReal.ofReal (cubeRadialFactor z.2 h) *
          ENNReal.ofReal (cubeScalePolynomial z.2 h z.1) *
          cubePolynomialMass z.2 h)
    apply Measurable.mul
    · unfold cubeRadialFactor cubeScalePolynomial
      fun_prop
    · exact (cubePolynomialMass_measurable h).comp measurable_snd
  rw [lintegral_lintegral_swap hm.aemeasurable]
  apply setLIntegral_congr_fun measurableSet_Ioo
  intro r hr
  dsimp only
  unfold cubeScaleMass
  have hs :
      Measurable
        (fun k : ℝ =>
          ENNReal.ofReal (cubeScalePolynomial r h k)) := by
    unfold cubeScalePolynomial
    fun_prop
  rw [lintegral_mul_const
    (cubePolynomialMass r h)
    (measurable_const.mul hs)]
  rw [lintegral_const_mul _ hs]

theorem triangular_physical_integral_fully_separated :
    triangularPhysicalIntegral =
      fullySeparatedCubeIntegral :=
  triangular_physical_integral_weighted_cube.trans
    (weighted_cube_polynomial_separation.trans
      cube_tonelli_factor_separation)

end ChronosAnalytic

#print axioms ChronosAnalytic.cubeRadialFactor_nonnegative
#print axioms ChronosAnalytic.cubeScalePolynomial_nonnegative
#print axioms ChronosAnalytic.cube_inner_polynomial_separation
#print axioms ChronosAnalytic.weighted_cube_polynomial_separation
#print axioms ChronosAnalytic.cubePolynomialMass_measurable
#print axioms ChronosAnalytic.cube_tonelli_factor_separation
#print axioms ChronosAnalytic.triangular_physical_integral_fully_separated
