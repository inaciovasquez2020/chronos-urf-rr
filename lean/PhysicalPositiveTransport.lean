import PhysicalDomainClosure
import Mathlib.Tactic

namespace ChronosAnalytic

theorem physical_original_denominator_pos
    (u v h : ℝ)
    (hh : 0 < h)
    (hh1 : h < 1)
    (hv : 0 < v)
    (hu : 0 < u)
    (huv : u < v / h) :
    0 < v - u * h^2 := by
  have h1 : u * h < v :=
    (lt_div_iff₀ hh).1 huv
  have h2 : 0 < u * h :=
    mul_pos hu hh
  have h3 : 0 < (u * h) * (1 - h) :=
    mul_pos h2 (sub_pos.mpr hh1)
  nlinarith only [h1, h3]

theorem physical_cube_denominator_pos
    (r h k : ℝ)
    (hr : 0 < r)
    (hr1 : r < 1)
    (hh : 0 < h)
    (hh1 : h < 1)
    (hk : 0 < k) :
    0 < k * h - (k * r) * h^2 := by
  have h1 : 0 < h * (1 - r) :=
    mul_pos hh (sub_pos.mpr hr1)
  have h2 : 0 < 1 - r * h := by
    nlinarith only [h1, hh1]
  have h3 : 0 < k * h * (1 - r * h) :=
    mul_pos (mul_pos hk hh) h2
  nlinarith only [h3]

theorem physical_weighted_transport_on_cube
    (r h k q : ℝ)
    (hr : 0 < r)
    (hr1 : r < 1)
    (hh : 0 < h)
    (hh1 : h < 1)
    (hk : 0 < k) :
    physicalOriginalDensity (k * r) (k * h) h *
      q^5 *
      (physicalOriginalPolynomial (k * r) (k * h) h q)^2 *
      (k * h) =
    (r^4 * h^4 / (1 - r * h)) *
      (k^6 * (1 - k * r) * (1 - k * h)) *
      physicalPolynomialIntegrand r h q := by
  have h1 : 0 < h * (1 - r) :=
    mul_pos hh (sub_pos.mpr hr1)
  have h2 : 0 < 1 - r * h := by
    nlinarith only [h1, hh1]
  exact physical_weighted_transformation r h k q
    (ne_of_gt hh) (ne_of_gt hk) (ne_of_gt h2)

end ChronosAnalytic

#print axioms ChronosAnalytic.physical_original_denominator_pos
#print axioms ChronosAnalytic.physical_cube_denominator_pos
#print axioms ChronosAnalytic.physical_weighted_transport_on_cube
