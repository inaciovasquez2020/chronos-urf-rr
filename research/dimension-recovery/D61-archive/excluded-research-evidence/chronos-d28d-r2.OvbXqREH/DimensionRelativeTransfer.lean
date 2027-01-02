import DimensionStability
import Mathlib.Tactic

namespace Chronos.DimensionRelativeTransfer

open Chronos.DimensionMoments
open Chronos.DimensionPhysicalTail
open Chronos.DimensionIdentification
open Chronos.DimensionStability

noncomputable section

theorem physical_uniform_comparison
    (d : ℕ) (hd : 2 ≤ d) :
    (403 / 840 : ℝ) * R (d : ℝ) ≤ p d := by
  by_cases h2 : d = 2
  · subst d
    norm_num [r_two]
    linarith [physical_two_lower]
  by_cases h3 : d = 3
  · subst d
    norm_num [r_three]
    linarith [physical_three_bounds.1]
  have h4 : 4 ≤ d := by omega
  have h := (physical_tail_separation d h4).2
  have hr := R_pos (d : ℝ) (by positivity)
  linarith

theorem physical_uniform_reciprocal
    (d : ℕ) (hd : 2 ≤ d) :
    R (d : ℝ) ≤ (840 / 403 : ℝ) * p d := by
  have h := physical_uniform_comparison d hd
  linarith

theorem physical_uniform_comparison_weaker
    (d : ℕ) (hd : 2 ≤ d) :
    R (d : ℝ) / 18 ≤ p d := by
  have h := physical_uniform_comparison d hd
  have hr := R_pos (d : ℝ) (by positivity)
  linarith

theorem physical_comparability_relative_transfer
    (d : ℕ) (hd : 2 ≤ d)
    (q A B : ℝ)
    (hB : 0 ≤ B)
    (herr :
      |q - p d| ≤
        A * p d + B * R (d : ℝ)) :
    |q - p d| ≤
      (A + (840 / 403 : ℝ) * B) * p d := by
  have h := physical_uniform_reciprocal d hd
  have hm := mul_le_mul_of_nonneg_left h hB
  calc
    |q - p d| ≤
        A * p d + B * R (d : ℝ) := herr
    _ ≤ A * p d +
        B * ((840 / 403 : ℝ) * p d) :=
      by linarith only [hm]
    _ = (A + (840 / 403 : ℝ) * B) * p d := by
      ring

theorem rational_distortion_budget
    (d : ℕ) (hd : 2 ≤ d)
    (a : ℝ)
    (ha : 0 ≤ a)
    (hscale : (d : ℝ) * a ≤ 1 / 2500) :
    (249 : ℝ) * (d : ℝ) * a ≤ 1 / 10 := by
  nlinarith only [hscale]

theorem rational_curvature_budget
    (d : ℕ) (hd : 2 ≤ d)
    (a k : ℝ)
    (ha : 0 ≤ a)
    (hk : 0 ≤ k)
    (hmetric : a ≤ (2 / 5 : ℝ) * k)
    (hscale : (d : ℝ) * k ≤ 1 / 1000) :
    (d : ℝ) * a ≤ 1 / 2500 := by
  have hd0 : 0 ≤ (d : ℝ) := by positivity
  have h := mul_le_mul_of_nonneg_left hmetric hd0
  nlinarith only [h, hscale]

theorem physical_one_tenth_identification
    (d e : ℕ)
    (hd : 2 ≤ d) (he : 2 ≤ e)
    (y : ℝ)
    (hy_d : |y - p d| ≤ p d / 10)
    (hy_e : |y - p e| ≤ p e / 10) :
    d = e := by
  have hp := physical_positive_all d (by omega)
  have hq := physical_positive_all e (by omega)
  apply physical_relative_error_identification
    d e (by omega) (by omega) y
  · linarith
  · linarith

theorem physical_scaled_error_identification
    (d e : ℕ)
    (hd : 2 ≤ d) (he : 2 ≤ e)
    (y a b : ℝ)
    (ha : 0 ≤ a) (hb : 0 ≤ b)
    (hda : (d : ℝ) * a ≤ 1 / 2500)
    (heb : (e : ℝ) * b ≤ 1 / 2500)
    (hy_d :
      |y - p d| ≤
        249 * (d : ℝ) * a * p d)
    (hy_e :
      |y - p e| ≤
        249 * (e : ℝ) * b * p e) :
    d = e := by
  have hp := physical_positive_all d (by omega)
  have hq := physical_positive_all e (by omega)
  have h1 := rational_distortion_budget d hd a ha hda
  have h2 := rational_distortion_budget e he b hb heb
  have hm1 := mul_le_mul_of_nonneg_right h1 hp.le
  have hm2 := mul_le_mul_of_nonneg_right h2 hq.le
  apply physical_one_tenth_identification d e hd he y
  · linarith only [hy_d, hm1]
  · linarith only [hy_e, hm2]

end

end Chronos.DimensionRelativeTransfer

#print axioms Chronos.DimensionRelativeTransfer.physical_uniform_comparison
#print axioms Chronos.DimensionRelativeTransfer.physical_uniform_reciprocal
#print axioms Chronos.DimensionRelativeTransfer.physical_uniform_comparison_weaker
#print axioms Chronos.DimensionRelativeTransfer.physical_comparability_relative_transfer
#print axioms Chronos.DimensionRelativeTransfer.rational_distortion_budget
#print axioms Chronos.DimensionRelativeTransfer.rational_curvature_budget
#print axioms Chronos.DimensionRelativeTransfer.physical_one_tenth_identification
#print axioms Chronos.DimensionRelativeTransfer.physical_scaled_error_identification
