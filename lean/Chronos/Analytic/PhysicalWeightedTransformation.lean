import Chronos.Analytic.PhysicalSubstitutionDerivatives

open MeasureTheory Set Filter
open scoped Topology

namespace ChronosAnalytic

noncomputable def physicalOriginalDensity
    (u v h : ℝ) : ℝ :=
  u^4*(1-u)*(1-v)*h^4/(v-u*h^2)

noncomputable def physicalOriginalPolynomial
    (u v h q : ℝ) : ℝ :=
  -u + q*(3*v+u*h^2)/(2*h)-v*q^2

theorem physical_transformed_denominator_positive
    (r h k : ℝ)
    (hr : 0 < r) (hr1 : r < 1)
    (hh : 0 < h) (hh1 : h < 1)
    (hk : 0 < k) :
    0 < k*h-(k*r)*h^2 := by
  have hrh : r*h < 1 := by
    have ht : r*h < h := by
      simpa using mul_lt_mul_of_pos_right hr1 hh
    exact lt_trans ht hh1
  have he :
      k*h-(k*r)*h^2 = k*h*(1-r*h) := by
    ring
  rw [he]
  exact mul_pos (mul_pos hk hh) (sub_pos.mpr hrh)

theorem physical_density_transformation
    (r h k : ℝ)
    (hh : h ≠ 0)
    (hk : k ≠ 0)
    (hrh : 1-r*h ≠ 0) :
    physicalOriginalDensity (k*r) (k*h) h =
      k^3*r^4*h^3*(1-k*r)*(1-k*h)/(1-r*h) := by
  have he :
      k*h-(k*r)*h^2 = k*h*(1-r*h) := by
    ring
  unfold physicalOriginalDensity
  rw [he]
  field_simp [hh, hk, hrh]
  <;> ring

theorem physical_polynomial_transformation
    (r h k q : ℝ)
    (hh : h ≠ 0) :
    physicalOriginalPolynomial (k*r) (k*h) h q =
      k*(-r+q*(3+r*h)/2-h*q^2) := by
  unfold physicalOriginalPolynomial
  field_simp [hh]
  <;> ring

theorem physical_weighted_transformation
    (r h k q : ℝ)
    (hh : h ≠ 0)
    (hk : k ≠ 0)
    (hrh : 1-r*h ≠ 0) :
    physicalOriginalDensity (k*r) (k*h) h *
      q^5 *
      (physicalOriginalPolynomial (k*r) (k*h) h q)^2 *
      (k*h) =
    (r^4*h^4/(1-r*h)) *
      (k^6*(1-k*r)*(1-k*h)) *
      physicalPolynomialIntegrand r h q := by
  rw [physical_density_transformation r h k hh hk hrh,
    physical_polynomial_transformation r h k q hh]
  unfold physicalPolynomialIntegrand
  ring

theorem physical_scale_and_polynomial_assembly
    (r h : ℝ) :
    72*r^4*h^4 *
      (∫ k in (0 : ℝ)..1,
        k^6*(1-k*r)*(1-k*h)) *
      (∫ q in r..1,
        physicalPolynomialIntegrand r h q) /
      (1-r*h) =
    physicalCandidateKernel (r,h) := by
  rw [physical_scale_integral_exact,
    physicalPolynomial_integral_exact]
  rfl

end ChronosAnalytic

#print axioms ChronosAnalytic.physical_transformed_denominator_positive
#print axioms ChronosAnalytic.physical_density_transformation
#print axioms ChronosAnalytic.physical_polynomial_transformation
#print axioms ChronosAnalytic.physical_weighted_transformation
#print axioms ChronosAnalytic.physical_scale_and_polynomial_assembly
