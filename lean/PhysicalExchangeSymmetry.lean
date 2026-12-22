import PhysicalSymmetryScale
import Mathlib.Tactic
import Mathlib.MeasureTheory.Function.JacobianOneDim

open MeasureTheory Set
open scoped ENNReal

namespace ChronosAnalytic

open Chronos.FourEvent

theorem physical_rapidity_mass_swap
    (lam mu eta : ℝ) :
    rapidityMassFormula lam mu eta =
      rapidityMassFormula mu lam eta := by
  unfold rapidityMassFormula
  rw [show -2*lam-2*mu-2*eta =
      -2*mu-2*lam-2*eta by ring]
  rw [show lam-mu = -(mu-lam) by ring]
  rw [Real.cosh_neg]

theorem physical_invariant_cos_swap
    (P R S : ℝ) :
    invariantCos P R S =
      invariantCos R P S := by
  unfold invariantCos
  simp only [mul_assoc, add_comm P R,
    mul_comm P R,
    mul_comm (Real.sqrt P) (Real.sqrt R)]

theorem physical_relative_eta_swap
    (P R S : ℝ) :
    relativeEta P R S =
      relativeEta R P S := by
  unfold relativeEta
  rw [physical_invariant_cos_swap P R S]

theorem physical_invariant_mass_swap
    (P R S : ℝ) :
    massFromInvariants P R S =
      massFromInvariants R P S := by
  unfold massFromInvariants
  rw [physical_relative_eta_swap P R S]
  exact physical_rapidity_mass_swap _ _ _

noncomputable def invariantDotKernel
    (z w : ℝ × ℝ) (t : ℝ) : ℝ≥0∞ :=
  let S := z.1*z.2 + w.1*w.2 - 2*t
  if S < 0 then
    (massFromInvariants
      (z.1*z.2) (w.1*w.2) S)^2
  else 0

theorem invariantDotKernel_swap
    (z w : ℝ × ℝ) (t : ℝ) :
    invariantDotKernel z w t =
      invariantDotKernel w z t := by
  unfold invariantDotKernel
  dsimp only
  rw [show z.1*z.2+w.1*w.2-2*t =
      w.1*w.2+z.1*z.2-2*t by ring]
  rw [physical_invariant_mass_swap
    (z.1*z.2) (w.1*w.2)]

noncomputable def invariantDotLower
    (z w : ℝ × ℝ) : ℝ :=
  ((z.1+z.2)*(w.1+w.2) -
    (z.2-z.1)*(w.2-w.1))/4

noncomputable def invariantDotUpper
    (z w : ℝ × ℝ) : ℝ :=
  ((z.1+z.2)*(w.1+w.2) +
    (z.2-z.1)*(w.2-w.1))/4

theorem invariantDotLower_swap
    (z w : ℝ × ℝ) :
    invariantDotLower z w =
      invariantDotLower w z := by
  unfold invariantDotLower
  ring

theorem invariantDotUpper_swap
    (z w : ℝ × ℝ) :
    invariantDotUpper z w =
      invariantDotUpper w z := by
  unfold invariantDotUpper
  ring

theorem physical_positive_interval_scale
    (a L U : ℝ)
    (ha : 0 < a)
    (F : ℝ → ℝ≥0∞) :
    (∫⁻ t in Ioo (a*L) (a*U), F t) =
      ENNReal.ofReal a *
        (∫⁻ b in Ioo L U, F (a*b)) := by
  have himage :
      (fun b : ℝ => a*b) '' Ioo L U =
        Ioo (a*L) (a*U) := by
    ext t
    constructor
    · rintro ⟨b, hb, rfl⟩
      exact ⟨mul_lt_mul_of_pos_left hb.1 ha,
        mul_lt_mul_of_pos_left hb.2 ha⟩
    · intro ht
      refine ⟨t/a, ⟨?_, ?_⟩, ?_⟩
      · apply (lt_div_iff₀ ha).2
        simpa [mul_comm] using ht.1
      · apply (div_lt_iff₀ ha).2
        simpa [mul_comm] using ht.2
      · field_simp [ne_of_gt ha]

  have hd :
      ∀ b ∈ Ioo L U,
        HasDerivWithinAt
          (fun x : ℝ => a*x) a
          (Ioo L U) b := by
    intro b hb
    have H :
        HasDerivAt (fun x : ℝ => a*x) a b := by
      simpa using (hasDerivAt_id b).const_mul a
    exact H.hasDerivWithinAt

  have hj :
      InjOn (fun b : ℝ => a*b) (Ioo L U) :=
    (physical_positive_scale_injective a ha).injOn

  have H :=
    lintegral_image_eq_lintegral_abs_deriv_mul
      measurableSet_Ioo hd hj F

  rw [himage] at H
  simp only [abs_of_pos ha] at H
  rw [lintegral_const_mul' _ _ (by simp)] at H
  exact H

theorem physical_dot_lower_transport
    (z w : ℝ × ℝ)
    (hz : 0 < nullProperRadius z) :
    nullProperRadius z *
      (angularCenter z w - angularWidth z w) =
        invariantDotLower z w := by
  unfold angularCenter angularWidth invariantDotLower
  field_simp [ne_of_gt hz] <;> ring

theorem physical_dot_upper_transport
    (z w : ℝ × ℝ)
    (hz : 0 < nullProperRadius z) :
    nullProperRadius z *
      (angularCenter z w + angularWidth z w) =
        invariantDotUpper z w := by
  unfold angularCenter angularWidth invariantDotUpper
  field_simp [ne_of_gt hz] <;> ring

theorem physical_angular_to_dot_integral
    (z w : ℝ × ℝ)
    (hz : 0 < nullProperRadius z) :
    ENNReal.ofReal (nullProperRadius z) *
      (∫⁻ b in Ioo
        (angularCenter z w-angularWidth z w)
        (angularCenter z w+angularWidth z w),
        invariantAngularKernel z w b) =
    ∫⁻ t in Ioo
      (invariantDotLower z w)
      (invariantDotUpper z w),
      invariantDotKernel z w t := by
  rw [← physical_dot_lower_transport z w hz,
      ← physical_dot_upper_transport z w hz]
  rw [physical_positive_interval_scale
    _ _ _ hz]
  apply congrArg
    (fun x : ℝ≥0∞ =>
      ENNReal.ofReal (nullProperRadius z) * x)
  apply setLIntegral_congr_fun measurableSet_Ioo
  intro b hb
  dsimp only
  simp only [invariantAngularKernel,
    invariantDotKernel, mul_assoc]

noncomputable def normalizedAngularDensity
    (z w : ℝ × ℝ) : ℝ≥0∞ :=
  ENNReal.ofReal
    (288 * nullProperRadius z *
      (z.2-z.1) * (w.2-w.1)) *
  (∫⁻ b in Ioo
    (angularCenter z w-angularWidth z w)
    (angularCenter z w+angularWidth z w),
    invariantAngularKernel z w b)

theorem normalizedAngularDensity_dot
    (z w : ℝ × ℝ)
    (hz : 0 < nullProperRadius z)
    (hzord : z.1 ≤ z.2)
    (hword : w.1 ≤ w.2) :
    normalizedAngularDensity z w =
      ENNReal.ofReal
        (288*(z.2-z.1)*(w.2-w.1)) *
      (∫⁻ t in Ioo
        (invariantDotLower z w)
        (invariantDotUpper z w),
        invariantDotKernel z w t) := by
  unfold normalizedAngularDensity
  rw [show
      288*nullProperRadius z*
        (z.2-z.1)*(w.2-w.1) =
      (288*(z.2-z.1)*(w.2-w.1)) *
        nullProperRadius z by ring]
  have hnonneg :
      0 ≤ (288 : ℝ)*(z.2-z.1)*(w.2-w.1) :=
    mul_nonneg
      (mul_nonneg
        (by norm_num)
        (sub_nonneg.mpr hzord))
      (sub_nonneg.mpr hword)
  rw [ENNReal.ofReal_mul hnonneg]
  rw [mul_assoc]
  rw [physical_angular_to_dot_integral z w hz]

theorem normalizedAngularDensity_swap
    (z w : ℝ × ℝ)
    (hz : 0 < nullProperRadius z)
    (hw : 0 < nullProperRadius w)
    (hzord : z.1 ≤ z.2)
    (hword : w.1 ≤ w.2) :
    normalizedAngularDensity z w =
      normalizedAngularDensity w z := by
  rw [normalizedAngularDensity_dot z w hz hzord hword,
      normalizedAngularDensity_dot w z hw hword hzord]
  rw [invariantDotLower_swap z w,
      invariantDotUpper_swap z w]
  rw [show
      288*(z.2-z.1)*(w.2-w.1) =
      288*(w.2-w.1)*(z.2-z.1) by ring]
  apply congrArg
    (fun x : ℝ≥0∞ =>
      ENNReal.ofReal
        (288*(w.2-w.1)*(z.2-z.1))*x)
  apply setLIntegral_congr_fun measurableSet_Ioo
  intro t ht
  exact invariantDotKernel_swap z w t

end ChronosAnalytic

#print axioms ChronosAnalytic.physical_rapidity_mass_swap
#print axioms ChronosAnalytic.physical_invariant_cos_swap
#print axioms ChronosAnalytic.physical_relative_eta_swap
#print axioms ChronosAnalytic.physical_invariant_mass_swap
#print axioms ChronosAnalytic.invariantDotKernel_swap
#print axioms ChronosAnalytic.invariantDotLower_swap
#print axioms ChronosAnalytic.invariantDotUpper_swap
#print axioms ChronosAnalytic.physical_positive_interval_scale
#print axioms ChronosAnalytic.physical_dot_lower_transport
#print axioms ChronosAnalytic.physical_dot_upper_transport
#print axioms ChronosAnalytic.physical_angular_to_dot_integral
#print axioms ChronosAnalytic.normalizedAngularDensity_dot
#print axioms ChronosAnalytic.normalizedAngularDensity_swap

