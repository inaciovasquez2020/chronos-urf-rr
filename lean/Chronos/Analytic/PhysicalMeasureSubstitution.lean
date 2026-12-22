import Chronos.Analytic.PhysicalWeightedTransformation
import Mathlib.MeasureTheory.Function.JacobianOneDim

open MeasureTheory Set Filter
open scoped ENNReal Topology

namespace ChronosAnalytic

theorem physical_positive_scale_image
    (a : ℝ) (ha : 0 < a) :
    (fun x : ℝ => a*x) '' Ioo (0 : ℝ) 1 =
      Ioo (0 : ℝ) a := by
  ext y
  constructor
  · rintro ⟨x, hx, rfl⟩
    exact ⟨mul_pos ha hx.1,
      by simpa using mul_lt_mul_of_pos_left hx.2 ha⟩
  · intro hy
    refine ⟨y/a, ⟨div_pos hy.1 ha, ?_⟩, ?_⟩
    · apply (div_lt_iff₀ ha).2
      simpa using hy.2
    · field_simp [ne_of_gt ha]

theorem physical_positive_scale_injective
    (a : ℝ) (ha : 0 < a) :
    Function.Injective (fun x : ℝ => a*x) := by
  intro x y hxy
  change a*x = a*y at hxy
  nlinarith [mul_pos ha (show 0 < a from ha)]

theorem physical_positive_scale_lintegral
    (a : ℝ) (ha : 0 < a)
    (F : ℝ → ℝ≥0∞) :
    (∫⁻ y in Ioo (0 : ℝ) a, F y) =
      ∫⁻ x in Ioo (0 : ℝ) 1,
        ENNReal.ofReal a * F (a*x) := by
  have hd :
      ∀ x ∈ Ioo (0 : ℝ) 1,
        HasDerivWithinAt
          (fun y : ℝ => a*y) a
          (Ioo (0 : ℝ) 1) x := by
    intro x hx
    have H :
        HasDerivAt (fun y : ℝ => a*y) a x := by
      simpa using (hasDerivAt_id x).const_mul a
    exact H.hasDerivWithinAt
  have hi :
      InjOn (fun x : ℝ => a*x)
        (Ioo (0 : ℝ) 1) :=
    (physical_positive_scale_injective a ha).injOn
  have H :=
    lintegral_image_eq_lintegral_abs_deriv_mul
      measurableSet_Ioo hd hi F
  rw [physical_positive_scale_image a ha] at H
  simpa only [abs_of_pos ha] using H

theorem physical_triangular_lintegral_substitution
    (h : ℝ) (hh : 0 < h)
    (F : ℝ → ℝ → ℝ≥0∞) :
    (∫⁻ v in Ioo (0 : ℝ) h,
      ∫⁻ u in Ioo (0 : ℝ) (v/h), F u v) =
    ∫⁻ k in Ioo (0 : ℝ) 1,
      ENNReal.ofReal h *
        (∫⁻ r in Ioo (0 : ℝ) 1,
          ENNReal.ofReal k * F (k*r) (h*k)) := by
  rw [physical_positive_scale_lintegral h hh]
  apply setLIntegral_congr_fun measurableSet_Ioo
  intro k hk
  dsimp only
  have he : h*k/h = k := by
    field_simp [ne_of_gt hh]
  rw [he]
  rw [physical_positive_scale_lintegral k hk.1]

end ChronosAnalytic

#print axioms ChronosAnalytic.physical_positive_scale_image
#print axioms ChronosAnalytic.physical_positive_scale_injective
#print axioms ChronosAnalytic.physical_positive_scale_lintegral
#print axioms ChronosAnalytic.physical_triangular_lintegral_substitution
