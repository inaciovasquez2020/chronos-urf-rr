import PhysicalPositiveTransport
import Mathlib.Tactic

open MeasureTheory Set
open scoped ENNReal

namespace ChronosAnalytic

noncomputable def triangularPhysicalIntegrand
    (h u v : ℝ) : ℝ≥0∞ :=
  ∫⁻ q in Ioo (u * h / v) 1,
    ENNReal.ofReal
      (physicalOriginalDensity u v h *
        q^5 *
        (physicalOriginalPolynomial u v h q)^2)

noncomputable def triangularPhysicalIntegral : ℝ≥0∞ :=
  ENNReal.ofReal 72 *
    ∫⁻ h in Ioo (0 : ℝ) 1,
      ∫⁻ v in Ioo (0 : ℝ) h,
        ∫⁻ u in Ioo (0 : ℝ) (v / h),
          triangularPhysicalIntegrand h u v

noncomputable def substitutedPhysicalIntegral : ℝ≥0∞ :=
  ENNReal.ofReal 72 *
    ∫⁻ h in Ioo (0 : ℝ) 1,
      ∫⁻ k in Ioo (0 : ℝ) 1,
        ENNReal.ofReal h *
          (∫⁻ r in Ioo (0 : ℝ) 1,
            ENNReal.ofReal k *
              (∫⁻ q in Ioo r 1,
                ENNReal.ofReal
                  (physicalOriginalDensity
                    (k * r) (h * k) h *
                    q^5 *
                    (physicalOriginalPolynomial
                      (k * r) (h * k) h q)^2)))

theorem triangular_integrand_substitution
    (h k r : ℝ)
    (hh : 0 < h)
    (hk : 0 < k) :
    triangularPhysicalIntegrand h (k * r) (h * k) =
      ∫⁻ q in Ioo r 1,
        ENNReal.ofReal
          (physicalOriginalDensity
            (k * r) (h * k) h *
            q^5 *
            (physicalOriginalPolynomial
              (k * r) (h * k) h q)^2) := by
  have hb : (k * r) * h / (h * k) = r := by
    field_simp [ne_of_gt hh, ne_of_gt hk] <;> ring
  unfold triangularPhysicalIntegrand
  rw [hb]

theorem triangular_physical_integral_substitution :
    triangularPhysicalIntegral =
      substitutedPhysicalIntegral := by
  unfold triangularPhysicalIntegral
    substitutedPhysicalIntegral
  congr 1
  apply setLIntegral_congr_fun measurableSet_Ioo
  intro h hh
  dsimp only
  rw [physical_triangular_lintegral_substitution
    h hh.1 (triangularPhysicalIntegrand h)]
  apply setLIntegral_congr_fun measurableSet_Ioo
  intro k hk
  dsimp only
  apply congrArg (fun z : ℝ≥0∞ => ENNReal.ofReal h * z)
  apply setLIntegral_congr_fun measurableSet_Ioo
  intro r hr
  dsimp only
  rw [triangular_integrand_substitution
    h k r hh.1 hk.1]

end ChronosAnalytic

#print axioms ChronosAnalytic.triangular_integrand_substitution
#print axioms ChronosAnalytic.triangular_physical_integral_substitution
