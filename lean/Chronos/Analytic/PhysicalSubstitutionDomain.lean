import Chronos.Analytic.PhysicalKernelIdentity

namespace ChronosAnalytic

theorem physical_substitution_forward
    (r h k : ℝ)
    (hr : 0 < r) (hr1 : r < 1)
    (hh : 0 < h) (hh1 : h < 1)
    (hk : 0 < k) (hk1 : k < 1) :
    0 < k*r ∧ k*r < 1 ∧
    0 < k*h ∧ k*h < 1 ∧
    k*h < h ∧
    (k*r)*h < k*h := by
  have hkr : k*r < k := by
    simpa using mul_lt_mul_of_pos_left hr1 hk
  have hkh : k*h < h := by
    simpa using mul_lt_mul_of_pos_right hk1 hh
  exact ⟨mul_pos hk hr, lt_trans hkr hk1,
    mul_pos hk hh, lt_trans hkh hh1,
    hkh, mul_lt_mul_of_pos_right hkr hh⟩

theorem physical_substitution_inverse
    (u v h : ℝ)
    (hu : 0 < u)
    (hv : 0 < v)
    (hh : 0 < h)
    (hh1 : h < 1)
    (hvh : v < h)
    (huvh : u*h < v) :
    0 < u*h/v ∧ u*h/v < 1 ∧
    0 < v/h ∧ v/h < 1 ∧
    (v/h)*(u*h/v) = u ∧
    (v/h)*h = v := by
  refine ⟨div_pos (mul_pos hu hh) hv,
    (div_lt_iff₀ hv).2 (by simpa using huvh),
    div_pos hv hh,
    (div_lt_iff₀ hh).2 (by simpa using hvh),
    ?_, ?_⟩
  · field_simp [ne_of_gt hv, ne_of_gt hh]
    <;> ring
  · field_simp [ne_of_gt hh]

theorem physical_substitution_jacobian_algebra
    (r h k : ℝ) :
    k*h-r*0 = k*h := by
  ring

theorem physical_substitution_polynomial
    (r h k q : ℝ) (hh : h ≠ 0) :
    -(k*r) +
      q*(3*(h*k)+(k*r)*h^2)/(2*h)
      -(h*k)*q^2 =
    k*(-r+q*(3+r*h)/2-h*q^2) := by
  field_simp [hh]
  <;> ring

theorem physical_substitution_lower_bound
    (r h k : ℝ)
    (hh : h ≠ 0) (hk : k ≠ 0) :
    (k*r)*h/(h*k) = r := by
  field_simp [hh, hk]
  <;> ring

end ChronosAnalytic

#print axioms ChronosAnalytic.physical_substitution_forward
#print axioms ChronosAnalytic.physical_substitution_inverse
#print axioms ChronosAnalytic.physical_substitution_jacobian_algebra
#print axioms ChronosAnalytic.physical_substitution_polynomial
#print axioms ChronosAnalytic.physical_substitution_lower_bound
