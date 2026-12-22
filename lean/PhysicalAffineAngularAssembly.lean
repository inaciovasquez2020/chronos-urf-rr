import PhysicalJointAssembly
import Mathlib.MeasureTheory.Function.JacobianOneDim
import Mathlib.Tactic

open MeasureTheory Set
open scoped ENNReal

namespace ChronosAnalytic

open Chronos.FourEvent
open Chronos.NullCoordinates

noncomputable section

def nullProperRadius (z : ℝ × ℝ) : ℝ :=
  Real.sqrt (z.1*z.2)

def angularCenter (z w : ℝ × ℝ) : ℝ :=
  (z.1+z.2)*(w.1+w.2)/(4*nullProperRadius z)

def angularWidth (z w : ℝ × ℝ) : ℝ :=
  (z.2-z.1)*(w.2-w.1)/(4*nullProperRadius z)

def invariantAngularKernel
    (z w : ℝ × ℝ) (b : ℝ) : ℝ≥0∞ :=
  let S := z.1*z.2 + w.1*w.2 -
    2*nullProperRadius z*b
  if S < 0 then
    (massFromInvariants
      (z.1*z.2) (w.1*w.2) S)^2
  else 0

theorem physical_affine_angular_image
    (A B : ℝ) (hB : 0 < B) :
    (fun c : ℝ => A-B*c) '' Ioo (-1 : ℝ) 1 =
      Ioo (A-B) (A+B) := by
  ext b
  constructor
  · rintro ⟨c,hc,rfl⟩
    exact ⟨by nlinarith [hc.2],
      by nlinarith [hc.1]⟩
  · intro hb
    refine ⟨(A-b)/B,⟨?_,?_⟩,?_⟩
    · apply (lt_div_iff₀ hB).2
      linarith [hb.2]
    · apply (div_lt_iff₀ hB).2
      linarith [hb.1]
    · field_simp [hB.ne'] <;> ring

theorem physical_affine_angular_lintegral
    (A B : ℝ) (hB : 0 < B)
    (F : ℝ → ℝ≥0∞) :
    (∫⁻ c in Ioo (-1 : ℝ) 1,
      F (A-B*c)) =
      ENNReal.ofReal (1/B) *
        (∫⁻ b in Ioo (A-B) (A+B), F b) := by
  have hd :
      ∀ c ∈ Ioo (-1 : ℝ) 1,
        HasDerivWithinAt
          (fun x : ℝ => A-B*x) (-B)
          (Ioo (-1 : ℝ) 1) c := by
    intro c hc
    simpa using
      ((hasDerivAt_const c A).sub
        ((hasDerivAt_id c).const_mul B)).hasDerivWithinAt
  have hi :
      InjOn (fun c : ℝ => A-B*c)
        (Ioo (-1 : ℝ) 1) := by
    intro x hx y hy he
    change A-B*x = A-B*y at he
    have h : B*(x-y) = 0 := by
      nlinarith [he]
    exact sub_eq_zero.mp
      ((mul_eq_zero.mp h).resolve_left hB.ne')
  have ht :=
    lintegral_image_eq_lintegral_abs_deriv_mul
      measurableSet_Ioo hd hi F
  rw [physical_affine_angular_image A B hB] at ht
  simp only [abs_neg,abs_of_pos hB] at ht
  rw [lintegral_const_mul'
    (ENNReal.ofReal B) _
    ENNReal.ofReal_ne_top] at ht
  rw [ht,← mul_assoc]
  have h :
      ENNReal.ofReal (1/B) *
        ENNReal.ofReal B = 1 := by
    rw [← ENNReal.ofReal_mul
      (by positivity : 0 ≤ 1/B)]
    have he : (1/B)*B = 1 := by
      field_simp [hB.ne']
    rw [he,ENNReal.ofReal_one]
  rw [h,one_mul]

theorem physical_null_angular_kernel
    (z w : ℝ × ℝ)
    (hz : z ∈ triangle)
    (c : ℝ) :
    spacelikeRadialKernel
      (nullInverse z,(nullInverse w,c)) =
    invariantAngularKernel z w
      (angularCenter z w-angularWidth z w*c) := by
  have ha : 0 < nullProperRadius z := by
    unfold nullProperRadius
    exact Real.sqrt_pos.2
      (mul_pos hz.1 (hz.1.trans hz.2.1))
  have hp :
      radialProperSq (nullInverse z) =
        z.1*z.2 := by
    unfold radialProperSq nullInverse
    dsimp only
    ring
  have hq :
      radialProperSq (nullInverse w) =
        w.1*w.2 := by
    unfold radialProperSq nullInverse
    dsimp only
    ring
  have hs :
      radialSeparation
        (nullInverse z) (nullInverse w) c =
      z.1*z.2+w.1*w.2 -
        2*nullProperRadius z*
          (angularCenter z w-angularWidth z w*c) := by
    unfold radialSeparation nullInverse
      angularCenter angularWidth
    dsimp only
    field_simp [ha.ne'] <;> ring
  unfold spacelikeRadialKernel invariantAngularKernel
  dsimp only
  rw [hp,hq,hs]

theorem physical_joint_angular_assembly
    (z w : ℝ × ℝ)
    (hz : z ∈ triangle)
    (hw : w ∈ triangle) :
    jointAngularAverage spacelikeRadialKernel
      (nullInverse z,nullInverse w) =
      ENNReal.ofReal
        (2*nullProperRadius z /
          ((z.2-z.1)*(w.2-w.1))) *
        (∫⁻ b in
          Ioo (angularCenter z w-angularWidth z w)
              (angularCenter z w+angularWidth z w),
          invariantAngularKernel z w b) := by
  have ha : 0 < nullProperRadius z := by
    unfold nullProperRadius
    exact Real.sqrt_pos.2
      (mul_pos hz.1 (hz.1.trans hz.2.1))
  have hz' : 0 < z.2-z.1 :=
    sub_pos.mpr hz.2.1
  have hw' : 0 < w.2-w.1 :=
    sub_pos.mpr hw.2.1
  have hB : 0 < angularWidth z w := by
    unfold angularWidth
    positivity
  unfold jointAngularAverage angularAverage
  dsimp only
  have hk :
      (∫⁻ c in Ioo (-1 : ℝ) 1,
        spacelikeRadialKernel
          (nullInverse z,(nullInverse w,c))) =
      ∫⁻ c in Ioo (-1 : ℝ) 1,
        invariantAngularKernel z w
          (angularCenter z w-angularWidth z w*c) := by
    apply lintegral_congr
    intro c
    exact physical_null_angular_kernel z w hz c
  rw [hk,physical_affine_angular_lintegral
    (angularCenter z w)
    (angularWidth z w) hB]
  rw [← mul_assoc,← ENNReal.ofReal_mul
    (by norm_num : (0:ℝ) ≤ 1/2)]
  have hc :
      (1/2 : ℝ)*(1/angularWidth z w) =
        2*nullProperRadius z /
          ((z.2-z.1)*(w.2-w.1)) := by
    unfold angularWidth
    field_simp [ha.ne',hz'.ne',hw'.ne'] <;> ring
  rw [hc]

theorem spacelikeMoment_physical_normalized :
    spacelikeMoment =
      ∫⁻ z in triangle,
        ∫⁻ w in triangle,
          ENNReal.ofReal
            (288*nullProperRadius z*
              (z.2-z.1)*(w.2-w.1)) *
          (∫⁻ b in
            Ioo (angularCenter z w-angularWidth z w)
                (angularCenter z w+angularWidth z w),
            invariantAngularKernel z w b) := by
  rw [spacelikeMoment_joint_null_integral]
  apply setLIntegral_congr_fun triangle_measurable
  intro z hz
  dsimp only
  rw [← lintegral_const_mul'
    (ENNReal.ofReal (12*(z.2-z.1)^2)) _
    ENNReal.ofReal_ne_top]
  apply setLIntegral_congr_fun triangle_measurable
  intro w hw
  dsimp only
  rw [physical_joint_angular_assembly z w hz hw]
  simp only [← mul_assoc]
  rw [physical_joint_normalization_ennreal
    z.1 z.2 w.1 w.2
    (nullProperRadius z)
    hz.2.1 hw.2.1
    (Real.sqrt_nonneg _)]

end

end ChronosAnalytic

#print axioms ChronosAnalytic.physical_affine_angular_image
#print axioms ChronosAnalytic.physical_affine_angular_lintegral
#print axioms ChronosAnalytic.physical_null_angular_kernel
#print axioms ChronosAnalytic.physical_joint_angular_assembly
#print axioms ChronosAnalytic.spacelikeMoment_physical_normalized
