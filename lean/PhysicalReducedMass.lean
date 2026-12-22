import PhysicalRadialScaleClosure
import Mathlib.Tactic

open MeasureTheory Set
open scoped ENNReal

namespace ChronosAnalytic

open Chronos.FourEvent

noncomputable def reducedDotParameter
    (u v q h : ℝ) : ℝ :=
  q*(v/h+u*h)/2

noncomputable def reducedAngularJacobian
    (u v q h : ℝ) : ℝ :=
  q*(v-u*h^2)/(2*h^2)

noncomputable def reducedPhysicalMass
    (u v q h : ℝ) : ℝ :=
  2*u^2*q*h^3 *
    physicalOriginalPolynomial u v h q /
      (v-u*h^2)

theorem reduced_physical_denominator_pos
    (u v q h : ℝ)
    (hv : 0 < v)
    (hq : 0 < q) (hq1 : q < 1)
    (hh : 0 < h) (hh1 : h < 1)
    (hcut : u*h < q*v) :
    0 < v-u*h^2 := by

  have hqh : q*h < 1 :=
    lt_trans
      (by simpa using mul_lt_mul_of_pos_right hq1 hh)
      hh1

  have H :
      (u*h)*h < (q*v)*h :=
    mul_lt_mul_of_pos_right hcut hh

  have H' : (q*h)*v < v := by
    simpa using mul_lt_mul_of_pos_right hqh hv

  apply sub_pos.mpr
  calc
    u*h^2 = (u*h)*h := by ring
    _ < (q*v)*h := H
    _ = (q*h)*v := by ring
    _ < v := H'

theorem reduced_physical_spacelike
    (u v q h : ℝ)
    (hq1 : q < 1)
    (hh : 0 < h) (hh1 : h < 1)
    (hcut : u*h < q*v) :
    u+q^2*v-2*reducedDotParameter u v q h < 0 := by

  have hqh : q*h < 1 :=
    lt_trans
      (by simpa using mul_lt_mul_of_pos_right hq1 hh)
      hh1

  have hp :
      0 < (q*v-u*h)*(1-q*h) :=
    mul_pos (sub_pos.mpr hcut) (sub_pos.mpr hqh)

  have he :
      h*(u+q^2*v-2*reducedDotParameter u v q h) =
        -(q*v-u*h)*(1-q*h) := by
    unfold reducedDotParameter
    field_simp [hh.ne'] <;> ring

  by_contra! hn
  have H := mul_nonneg hh.le hn
  rw [he] at H
  nlinarith only [H,hp]

theorem reduced_physical_polynomial_pos
    (u v q h : ℝ)
    (hv : 0 < v)
    (hq : 0 < q) (hq1 : q < 1)
    (hh : 0 < h) (hh1 : h < 1)
    (hcut : u*h < q*v) :
    0 < physicalOriginalPolynomial u v h q := by

  have hd :=
    reduced_physical_denominator_pos
      u v q h hv hq hq1 hh hh1 hcut

  have hqh : q*h < 1 :=
    lt_trans
      (by simpa using mul_lt_mul_of_pos_right hq1 hh)
      hh1

  have ha : 0 < q*v/h-u :=
    sub_pos.mpr ((lt_div_iff₀ hh).2 hcut)

  have he :
      physicalOriginalPolynomial u v h q =
        (q*v/h-u)*(1-q*h) +
          q*(v-u*h^2)/(2*h) := by
    unfold physicalOriginalPolynomial
    field_simp [hh.ne'] <;> ring

  rw [he]
  exact add_pos
    (mul_pos ha (sub_pos.mpr hqh))
    (div_pos (mul_pos hq hd) (by positivity))

theorem reduced_angular_hasDerivAt
    (u v q h : ℝ)
    (hh : 0 < h) :
    HasDerivAt
      (fun x => reducedDotParameter u v q x)
      (-reducedAngularJacobian u v q h) h := by

  unfold reducedDotParameter reducedAngularJacobian

  convert
    (((hasDerivAt_const h v).div
      (hasDerivAt_id h) hh.ne').add
      ((hasDerivAt_id h).const_mul u)).const_mul
        (q/2) using 1

  · funext x
    simp only [Pi.add_apply, Pi.div_apply, id_eq]
    ring

  · simp only [id_eq]
    field_simp [hh.ne'] <;> ring

theorem reduced_physical_mass_exact
    (u v q h : ℝ)
    (hu : 0 < u)
    (hv : 0 < v)
    (hq : 0 < q) (hq1 : q < 1)
    (hh : 0 < h) (hh1 : h < 1)
    (hcut : u*h < q*v) :
    massFromInvariants
      u (q^2*v)
      (u+q^2*v-2*reducedDotParameter u v q h) =
        ENNReal.ofReal (reducedPhysicalMass u v q h) := by

  let a := Real.sqrt u
  let c := Real.sqrt v
  let A := a*h/c
  let S := u+q^2*v-2*reducedDotParameter u v q h

  have ha : 0 < a := Real.sqrt_pos.2 hu
  have hc : 0 < c := Real.sqrt_pos.2 hv

  have ha2 : a^2 = u := Real.sq_sqrt hu.le
  have hc2 : c^2 = v := Real.sq_sqrt hv.le

  have hqc : 0 < q*c := mul_pos hq hc

  have hA : 0 < A :=
    div_pos (mul_pos ha hh) hc

  have hd :=
    reduced_physical_denominator_pos
      u v q h hv hq hq1 hh hh1 hcut

  have hA2 : A^2 = u*h^2/v := by
    change (a*h/c)^2 = _
    rw [div_pow,mul_pow,ha2,hc2]

  have hA2lt : A^2 < 1 := by
    rw [hA2]
    apply (div_lt_iff₀ hv).2
    simpa using sub_pos.mp hd

  have hA1 : A < 1 := by
    nlinarith [sq_nonneg (A-1)]

  have hηpos : 0 < -Real.log A :=
    neg_pos.mpr (Real.log_neg hA hA1)

  have hR : 0 < q^2*v :=
    mul_pos (pow_pos hq 2) hv

  have hS : S < 0 :=
    reduced_physical_spacelike
      u v q h hq1 hh hh1 hcut

  have hRsqrt :
      Real.sqrt (q^2*v) = q*c := by
    rw [Real.sqrt_mul (sq_nonneg q),
        Real.sqrt_sq hq.le]

  have hcos :
      invariantCos u (q^2*v) S =
        (v+u*h^2)/(2*a*c*h) := by
    unfold invariantCos
    rw [show Real.sqrt u = a by rfl,hRsqrt]
    unfold S reducedDotParameter
    field_simp [
      ha.ne',hc.ne',hq.ne',hh.ne'] <;> ring

  have hcosh :
      Real.cosh (-Real.log A) =
        invariantCos u (q^2*v) S := by

    rw [Real.cosh_eq, neg_neg, Real.exp_neg,
        Real.exp_log hA, hcos]

    rw [← ha2, ← hc2]
    unfold A
    field_simp [ha.ne',hc.ne',hh.ne'] <;> ring

  obtain ⟨heta,hrel⟩ :=
    invariant_relative_rapidity u (q^2*v) S hu hR hS

  have heq :
      Real.cosh (relativeEta u (q^2*v) S) =
        Real.cosh (-Real.log A) :=
    hrel.trans hcosh.symm

  have habs :
      |relativeEta u (q^2*v) S| =
        |-Real.log A| :=
    le_antisymm
      (Real.cosh_le_cosh.mp heq.le)
      (Real.cosh_le_cosh.mp heq.ge)

  have he :
      relativeEta u (q^2*v) S = -Real.log A := by
    simpa only [
      abs_of_pos heta,abs_of_pos hηpos] using habs

  have hsinh :
      Real.sinh (relativeEta u (q^2*v) S) =
        (v-u*h^2)/(2*a*c*h) := by

    rw [he,Real.sinh_eq,neg_neg,
      Real.exp_neg,Real.exp_log hA]

    rw [← ha2, ← hc2]
    unfold A
    field_simp [ha.ne',hc.ne',hh.ne'] <;> ring

  have hdiff :
      logRadius u-logRadius (q^2*v) =
        Real.log (q*c)-Real.log a := by
    unfold logRadius
    rw [show Real.sqrt u = a by rfl,hRsqrt]
    ring

  have hdiffcosh :
      Real.cosh (logRadius u-logRadius (q^2*v)) =
        (u+q^2*v)/(2*q*a*c) := by

    rw [hdiff,Real.cosh_eq]
    rw [show
        -(Real.log (q*c)-Real.log a) =
        Real.log a-Real.log (q*c) by ring]

    rw [Real.exp_sub,Real.exp_sub,
      Real.exp_log hqc,Real.exp_log ha]

    rw [← ha2, ← hc2]
    field_simp [ha.ne',hc.ne',hq.ne'] <;> ring

  have hbase :
      Real.exp
        (-2*logRadius u-2*logRadius (q^2*v)-
          2*relativeEta u (q^2*v) S) =
        u^2*q^2*h^2 := by

    rw [he]
    unfold logRadius
    rw [show Real.sqrt u = a by rfl,hRsqrt]

    rw [show
        -2*(-Real.log a)-2*(-Real.log (q*c))-
          2*(-Real.log A) =
        Real.log a+Real.log a+
        Real.log (q*c)+Real.log (q*c)+
        Real.log A+Real.log A by ring]

    simp only [
      Real.exp_add,Real.exp_log ha,
      Real.exp_log hqc,Real.exp_log hA]

    rw [← ha2]
    unfold A
    field_simp [hc.ne'] <;> ring

  change massFromInvariants u (q^2*v) S = _
  unfold massFromInvariants rapidityMassFormula
    reducedPhysicalMass

  rw [hbase,hrel,hcos,hdiffcosh,hsinh]

  unfold physicalOriginalPolynomial
  congr 1

  field_simp [
    ha.ne',hc.ne',hq.ne',hh.ne',hd.ne'] <;> ring

theorem reduced_invariant_kernel_exact
    (u v q h : ℝ)
    (hu : 0 < u)
    (hv : 0 < v)
    (hq : 0 < q) (hq1 : q < 1)
    (hh : 0 < h) (hh1 : h < 1)
    (hcut : u*h < q*v) :
    invariantDotKernel
      (u,1) (q*v,q) (reducedDotParameter u v q h) =
        (ENNReal.ofReal
          (reducedPhysicalMass u v q h))^2 := by

  unfold invariantDotKernel
  dsimp only
  simp only [mul_one]

  rw [show q*v*q = q^2*v by ring]

  rw [if_pos (reduced_physical_spacelike
    u v q h hq1 hh hh1 hcut)]

  rw [reduced_physical_mass_exact
    u v q h hu hv hq hq1 hh hh1 hcut]

theorem reduced_angular_weight_exact
    (u v q h : ℝ)
    (hu : 0 < u)
    (hv : 0 < v)
    (hq : 0 < q) (hq1 : q < 1)
    (hh : 0 < h) (hh1 : h < 1)
    (hcut : u*h < q*v) :
    ENNReal.ofReal (reducedAngularJacobian u v q h) *
      invariantDotKernel
        (u,1) (q*v,q) (reducedDotParameter u v q h) =
      ENNReal.ofReal
        (2*u^4*q^3*h^4 *
          (physicalOriginalPolynomial u v h q)^2 /
          (v-u*h^2)) := by

  have hd :=
    reduced_physical_denominator_pos
      u v q h hv hq hq1 hh hh1 hcut

  have hp :=
    reduced_physical_polynomial_pos
      u v q h hv hq hq1 hh hh1 hcut

  have hm : 0 ≤ reducedPhysicalMass u v q h := by
    unfold reducedPhysicalMass
    positivity

  have hj : 0 ≤ reducedAngularJacobian u v q h := by
    unfold reducedAngularJacobian
    positivity

  rw [reduced_invariant_kernel_exact
    u v q h hu hv hq hq1 hh hh1 hcut]

  rw [pow_two,← ENNReal.ofReal_mul hm,
      ← ENNReal.ofReal_mul hj]

  congr 1
  unfold reducedAngularJacobian reducedPhysicalMass

  field_simp [hh.ne',hd.ne'] <;> ring

end ChronosAnalytic

#print axioms ChronosAnalytic.reduced_physical_denominator_pos
#print axioms ChronosAnalytic.reduced_physical_spacelike
#print axioms ChronosAnalytic.reduced_physical_polynomial_pos
#print axioms ChronosAnalytic.reduced_angular_hasDerivAt
#print axioms ChronosAnalytic.reduced_physical_mass_exact
#print axioms ChronosAnalytic.reduced_invariant_kernel_exact
#print axioms ChronosAnalytic.reduced_angular_weight_exact

