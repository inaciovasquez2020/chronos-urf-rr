import PhysicalNormalization
import ExplicitSpacelikeIntegral
import Mathlib.Tactic

open MeasureTheory Set
open scoped ENNReal

namespace ChronosAnalytic

open Chronos.FourEvent
open Chronos.NullCoordinates

theorem physical_radial_weighted_transport
    (G : (ℝ × ℝ) → ℝ≥0∞)
    (hG : Measurable G) :
    (∫⁻ p in rapidityRegion,
      rapidityWeight p * G p) =
      ∫⁻ z in triangle,
        Chronos.RadialMeasure.density
          ((z.2-z.1)/2) *
        G (inverseRapidity z) := by
  let F : (ℝ × ℝ) → ℝ≥0∞ :=
    fun z =>
      Chronos.RadialMeasure.density
        ((z.2-z.1)/2) *
      G (inverseRapidity z)
  have hF : Measurable F := by
    unfold F
    have hd : Measurable
        (fun z : ℝ × ℝ =>
          Chronos.RadialMeasure.density
            ((z.2-z.1)/2)) := by
      unfold Chronos.RadialMeasure.density
      fun_prop
    exact hd.mul
      (hG.comp inverseRapidity_measurable)
  change
    (∫⁻ p in rapidityRegion,
      rapidityWeight p * G p) =
      ∫⁻ z in triangle, F z
  rw [null_rapidity_integral F hF]
  apply lintegral_congr
  intro p
  dsimp only [F]
  rw [inverseRapidity_null_left]
  unfold rapidityWeight rapidityRadial
  change
    (ENNReal.ofReal (2*Real.exp (-2*p.1)) *
      Chronos.RadialMeasure.density
        (((rapidityNull p).2 -
          (rapidityNull p).1)/2)) * G p =
    ENNReal.ofReal (2*Real.exp (-2*p.1)) *
      (Chronos.RadialMeasure.density
        (((rapidityNull p).2 -
          (rapidityNull p).1)/2) * G p)
  exact mul_assoc _ _ _

theorem physical_normalized_radial_transport
    (G : (ℝ × ℝ) → ℝ≥0∞)
    (hG : Measurable G) :
    ENNReal.ofReal (16 : ℝ) *
      (∫⁻ p in rapidityRegion,
        rapidityWeight p * G p) =
      ∫⁻ z in triangle,
        ENNReal.ofReal (12*(z.2-z.1)^2) *
          G (inverseRapidity z) := by
  rw [physical_radial_weighted_transport G hG]
  rw [← lintegral_const_mul'
    (ENNReal.ofReal (16 : ℝ)) _
    ENNReal.ofReal_ne_top]
  apply lintegral_congr
  intro z
  dsimp only
  unfold Chronos.RadialMeasure.density
  rw [← mul_assoc]
  rw [← ENNReal.ofReal_mul
    (by norm_num : (0 : ℝ) ≤ 16)]
  congr 2
  ring

end ChronosAnalytic

#print axioms ChronosAnalytic.physical_radial_weighted_transport
#print axioms ChronosAnalytic.physical_normalized_radial_transport
