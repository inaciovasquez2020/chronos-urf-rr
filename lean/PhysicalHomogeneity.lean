import PhysicalOrderedDomain
import Mathlib.Tactic

open MeasureTheory Set
open scoped ENNReal

namespace ChronosAnalytic

open Chronos.FourEvent

noncomputable def scaledNull
    (s : ℝ) (z : ℝ × ℝ) : ℝ × ℝ :=
  (s*z.1,s*z.2)

theorem physical_logRadius_scale
    (s P : ℝ)
    (hs : 0 < s)
    (hp : 0 < P) :
    logRadius (s^2*P) =
      logRadius P - Real.log s := by
  unfold logRadius
  rw [Real.sqrt_mul (sq_nonneg s),
      Real.sqrt_sq hs.le]
  rw [Real.log_mul hs.ne'
    (Real.sqrt_pos.2 hp).ne']
  ring

theorem physical_invariantCos_scale
    (s P R S : ℝ)
    (hs : 0 < s)
    (hp : 0 < P)
    (hr : 0 < R) :
    invariantCos (s^2*P) (s^2*R) (s^2*S) =
      invariantCos P R S := by
  unfold invariantCos
  rw [Real.sqrt_mul (sq_nonneg s),
      Real.sqrt_mul (sq_nonneg s)]
  simp only [Real.sqrt_sq hs.le]
  field_simp [
    hs.ne',
    (Real.sqrt_pos.2 hp).ne',
    (Real.sqrt_pos.2 hr).ne'] <;> ring

theorem physical_relativeEta_scale
    (s P R S : ℝ)
    (hs : 0 < s)
    (hp : 0 < P)
    (hr : 0 < R) :
    relativeEta (s^2*P) (s^2*R) (s^2*S) =
      relativeEta P R S := by
  unfold relativeEta
  rw [physical_invariantCos_scale
    s P R S hs hp hr]

theorem physical_rapidityMass_shift
    (s lam mu eta : ℝ)
    (hs : 0 < s) :
    rapidityMassFormula
      (lam-Real.log s)
      (mu-Real.log s) eta =
      ENNReal.ofReal (s^4) *
        rapidityMassFormula lam mu eta := by
  unfold rapidityMassFormula

  have he :
      -2*(lam-Real.log s) -
        2*(mu-Real.log s) - 2*eta =
      4*Real.log s + (-2*lam-2*mu-2*eta) := by
    ring

  have hs4 :
      Real.exp (4*Real.log s) = s^4 := by
    rw [show (4 : ℝ)*Real.log s =
      Real.log s + Real.log s +
      Real.log s + Real.log s by ring]
    simp only [Real.exp_add, Real.exp_log hs]
    ring

  rw [he, Real.exp_add, hs4]
  rw [show
      (lam-Real.log s)-(mu-Real.log s) =
      lam-mu by ring]
  rw [← ENNReal.ofReal_mul (pow_nonneg hs.le 4)]
  congr 1
  ring

theorem physical_invariant_mass_scale
    (s P R S : ℝ)
    (hs : 0 < s)
    (hp : 0 < P)
    (hr : 0 < R) :
    massFromInvariants
      (s^2*P) (s^2*R) (s^2*S) =
      ENNReal.ofReal (s^4) *
        massFromInvariants P R S := by
  unfold massFromInvariants
  rw [physical_logRadius_scale s P hs hp,
      physical_logRadius_scale s R hs hr,
      physical_relativeEta_scale
        s P R S hs hp hr]
  exact physical_rapidityMass_shift s _ _ _ hs

theorem invariantDotLower_scale
    (s : ℝ) (z w : ℝ × ℝ) :
    invariantDotLower
      (scaledNull s z) (scaledNull s w) =
      s^2 * invariantDotLower z w := by
  unfold invariantDotLower scaledNull
  dsimp only
  ring

theorem invariantDotUpper_scale
    (s : ℝ) (z w : ℝ × ℝ) :
    invariantDotUpper
      (scaledNull s z) (scaledNull s w) =
      s^2 * invariantDotUpper z w := by
  unfold invariantDotUpper scaledNull
  dsimp only
  ring

theorem invariantDotKernel_scale
    (s : ℝ) (z w : ℝ × ℝ) (t : ℝ)
    (hs : 0 < s)
    (hz : 0 < z.1*z.2)
    (hw : 0 < w.1*w.2) :
    invariantDotKernel
      (scaledNull s z) (scaledNull s w) (s^2*t) =
      ENNReal.ofReal (s^8) *
        invariantDotKernel z w t := by
  have hP :
      (s*z.1)*(s*z.2) = s^2*(z.1*z.2) := by ring

  have hR :
      (s*w.1)*(s*w.2) = s^2*(w.1*w.2) := by ring

  have hS :
      (s*z.1)*(s*z.2) +
        (s*w.1)*(s*w.2) - 2*(s^2*t) =
      s^2*(z.1*z.2+w.1*w.2-2*t) := by ring

  unfold invariantDotKernel
  dsimp only [scaledNull]
  rw [hS,hP,hR]

  by_cases h : z.1*z.2+w.1*w.2-2*t < 0

  · have hscaled :
        s^2*(z.1*z.2+w.1*w.2-2*t) < 0 :=
      mul_neg_of_pos_of_neg (pow_pos hs 2) h

    rw [if_pos hscaled, if_pos h]

    rw [physical_invariant_mass_scale
      s (z.1*z.2) (w.1*w.2)
      (z.1*z.2+w.1*w.2-2*t)
      hs hz hw]

    rw [mul_pow]

    have he :
        (ENNReal.ofReal (s^4))^2 =
          ENNReal.ofReal (s^8) := by
      rw [pow_two,
        ← ENNReal.ofReal_mul (pow_nonneg hs.le 4)]
      congr 1
      ring

    rw [he]

  · have hscaled :
        ¬ s^2*(z.1*z.2+w.1*w.2-2*t) < 0 :=
      not_lt_of_ge
        (mul_nonneg (sq_nonneg s) (le_of_not_gt h))

    simp only [if_neg hscaled, if_neg h, mul_zero]

theorem physical_dot_angular_integral_scale
    (s : ℝ) (z w : ℝ × ℝ)
    (hs : 0 < s)
    (hz : 0 < z.1*z.2)
    (hw : 0 < w.1*w.2) :
    (∫⁻ t in Ioo
      (invariantDotLower
        (scaledNull s z) (scaledNull s w))
      (invariantDotUpper
        (scaledNull s z) (scaledNull s w)),
      invariantDotKernel
        (scaledNull s z) (scaledNull s w) t) =
      ENNReal.ofReal (s^2) *
      (ENNReal.ofReal (s^8) *
        (∫⁻ t in Ioo
          (invariantDotLower z w)
          (invariantDotUpper z w),
          invariantDotKernel z w t)) := by
  rw [invariantDotLower_scale,
      invariantDotUpper_scale]

  rw [physical_positive_interval_scale
    _ _ _ (pow_pos hs 2)]

  apply congrArg
    (fun x : ℝ≥0∞ => ENNReal.ofReal (s^2)*x)

  rw [← lintegral_const_mul' _ _ (by simp)]

  apply setLIntegral_congr_fun measurableSet_Ioo
  intro t ht
  exact invariantDotKernel_scale s z w t hs hz hw

theorem physical_dot_density_coefficient_scale
    (s : ℝ) (z w : ℝ × ℝ) :
    ENNReal.ofReal
      (288*
        ((scaledNull s z).2-(scaledNull s z).1)*
        ((scaledNull s w).2-(scaledNull s w).1)) =
    ENNReal.ofReal (s^2) *
      ENNReal.ofReal
        (288*(z.2-z.1)*(w.2-w.1)) := by
  rw [← ENNReal.ofReal_mul (sq_nonneg s)]
  congr 1
  unfold scaledNull
  dsimp only
  ring

theorem symmetricDotDensity_scale
    (s : ℝ) (z w : ℝ × ℝ)
    (hs : 0 < s)
    (hz : 0 < z.1*z.2)
    (hw : 0 < w.1*w.2) :
    symmetricDotDensity
      (scaledNull s z) (scaledNull s w) =
      ENNReal.ofReal (s^12) *
        symmetricDotDensity z w := by
  have hdegree :
      ENNReal.ofReal (s^2) *
        ENNReal.ofReal (s^2) *
        ENNReal.ofReal (s^8) =
        ENNReal.ofReal (s^12) := by
    rw [← ENNReal.ofReal_mul (sq_nonneg s)]
    rw [← ENNReal.ofReal_mul
      (mul_nonneg (sq_nonneg s) (sq_nonneg s))]
    congr 1
    ring

  unfold symmetricDotDensity
  rw [physical_dot_density_coefficient_scale,
      physical_dot_angular_integral_scale s z w hs hz hw,
      ← hdegree]
  ac_rfl

theorem orderedDotDensity_scale
    (s : ℝ) (z w : ℝ × ℝ)
    (hs : 0 < s)
    (hz : 0 < z.1*z.2)
    (hw : 0 < w.1*w.2) :
    orderedDotDensity
      (scaledNull s z) (scaledNull s w) =
      ENNReal.ofReal (s^12) *
        orderedDotDensity z w := by
  unfold orderedDotDensity
  by_cases h : w.2 < z.2

  · have hscaled :
        (scaledNull s w).2 <
          (scaledNull s z).2 :=
      mul_lt_mul_of_pos_left h hs

    rw [if_pos hscaled, if_pos h]
    exact symmetricDotDensity_scale s z w hs hz hw

  · have hscaled :
        ¬ (scaledNull s w).2 <
          (scaledNull s z).2 :=
      not_lt_of_ge
        (mul_le_mul_of_nonneg_left
          (le_of_not_gt h) hs.le)

    rw [if_neg hscaled, if_neg h, mul_zero]

theorem physical_radial_scale_degree
    (s : ℝ)
    (hs : 0 < s) :
    ENNReal.ofReal (s^3) *
      ENNReal.ofReal (s^12) =
      ENNReal.ofReal (s^15) := by
  rw [← ENNReal.ofReal_mul (pow_nonneg hs.le 3)]
  congr 1
  ring

end ChronosAnalytic

#print axioms ChronosAnalytic.physical_logRadius_scale
#print axioms ChronosAnalytic.physical_invariantCos_scale
#print axioms ChronosAnalytic.physical_relativeEta_scale
#print axioms ChronosAnalytic.physical_rapidityMass_shift
#print axioms ChronosAnalytic.physical_invariant_mass_scale
#print axioms ChronosAnalytic.invariantDotLower_scale
#print axioms ChronosAnalytic.invariantDotUpper_scale
#print axioms ChronosAnalytic.invariantDotKernel_scale
#print axioms ChronosAnalytic.physical_dot_angular_integral_scale
#print axioms ChronosAnalytic.physical_dot_density_coefficient_scale
#print axioms ChronosAnalytic.symmetricDotDensity_scale
#print axioms ChronosAnalytic.orderedDotDensity_scale
#print axioms ChronosAnalytic.physical_radial_scale_degree

