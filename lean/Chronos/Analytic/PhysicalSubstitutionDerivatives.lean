import Chronos.Analytic.PhysicalPolynomialFTC

open MeasureTheory Set Filter
open scoped Topology

namespace ChronosAnalytic

theorem physical_substitution_r_derivative
    (k r : ℝ) :
    HasDerivAt (fun x : ℝ => k*x) k r := by
  simpa using (hasDerivAt_id r).const_mul k

theorem physical_substitution_k_derivative
    (h k : ℝ) :
    HasDerivAt (fun x : ℝ => x*h) h k := by
  simpa using (hasDerivAt_id k).mul_const h

theorem physical_substitution_inverse_r_derivative
    (k u : ℝ) :
    HasDerivAt (fun x : ℝ => x/k) (1/k) u := by
  simpa using (hasDerivAt_id u).div_const k

theorem physical_substitution_inverse_k_derivative
    (h v : ℝ) :
    HasDerivAt (fun x : ℝ => x/h) (1/h) v := by
  simpa using (hasDerivAt_id v).div_const h

theorem physical_substitution_absolute_weight
    (h k : ℝ) (hh : 0 < h) (hk : 0 < k) :
    |k| * |h| = k*h := by
  rw [abs_of_pos hk, abs_of_pos hh]

noncomputable def physicalScalePrimitive
    (r h k : ℝ) : ℝ :=
  k^7/7 - (r+h)*k^8/8 + (r*h)*k^9/9

theorem physicalScalePrimitive_hasDerivAt
    (r h k : ℝ) :
    HasDerivAt (physicalScalePrimitive r h)
      (k^6*(1-k*r)*(1-k*h)) k := by
  unfold physicalScalePrimitive
  convert
    ((((hasDerivAt_pow 7 k).div_const 7).sub
      (((hasDerivAt_pow 8 k).const_mul
        (r+h)).div_const 8)).add
      (((hasDerivAt_pow 9 k).const_mul
        (r*h)).div_const 9))
    using 1 <;> ring

theorem physicalScaleIntegrand_continuous
    (r h : ℝ) :
    Continuous
      (fun k : ℝ => k^6*(1-k*r)*(1-k*h)) := by
  fun_prop

theorem physical_scale_integral_exact
    (r h : ℝ) :
    (∫ k in (0 : ℝ)..1,
      k^6*(1-k*r)*(1-k*h)) =
      physicalScaleFactor r h := by
  have hi :
      (∫ k in (0 : ℝ)..1,
        k^6*(1-k*r)*(1-k*h)) =
      physicalScalePrimitive r h 1 -
        physicalScalePrimitive r h 0 := by
    apply intervalIntegral.integral_eq_sub_of_hasDerivAt
    · intro x hx
      exact physicalScalePrimitive_hasDerivAt r h x
    · exact (physicalScaleIntegrand_continuous r h).intervalIntegrable 0 1
  rw [hi]
  unfold physicalScalePrimitive physicalScaleFactor
  ring

end ChronosAnalytic

#print axioms ChronosAnalytic.physical_substitution_r_derivative
#print axioms ChronosAnalytic.physical_substitution_k_derivative
#print axioms ChronosAnalytic.physical_substitution_inverse_r_derivative
#print axioms ChronosAnalytic.physical_substitution_inverse_k_derivative
#print axioms ChronosAnalytic.physical_substitution_absolute_weight
#print axioms ChronosAnalytic.physicalScalePrimitive_hasDerivAt
#print axioms ChronosAnalytic.physicalScaleIntegrand_continuous
#print axioms ChronosAnalytic.physical_scale_integral_exact
