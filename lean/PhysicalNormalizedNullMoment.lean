import PhysicalPastMomentClosure
import PhysicalMomentsBase

open MeasureTheory Set
open scoped ENNReal

namespace ChronosFinite

open Chronos.FourEvent
open Chronos.PhysicalMoments
open Chronos.NullCoordinates

noncomputable section

set_option maxHeartbeats 8000000

theorem physical_radial_density_transport
    (g : Plane → ℝ≥0∞)
    (hg : Measurable g) :
    (∫⁻ p in region, g p
      ∂((volume : Measure ℝ).prod radialLaw)) =
      ∫⁻ p in sourceRegion,
        Chronos.RadialMeasure.density p.2 * g p
        ∂volume := by
  have hd :
      Measurable Chronos.RadialMeasure.density := by
    unfold Chronos.RadialMeasure.density
    apply Measurable.ennreal_ofReal
    fun_prop
  have hp :
      (volume : Measure ℝ).prod
        (volume.restrict (Ioc (0:ℝ) 1)) =
      (volume : Measure Plane).restrict
        ((Set.univ : Set ℝ) ×ˢ
          Ioc (0:ℝ) 1) := by
    rw [Measure.volume_eq_prod]
    simpa only [Measure.restrict_univ] using
      (Measure.prod_restrict
        (μ := (volume : Measure ℝ))
        (ν := (volume : Measure ℝ))
        Set.univ (Ioc (0:ℝ) 1))
  rw [radialLaw, prod_withDensity_right hd,
    hp, restrict_withDensity
      region_open.measurableSet,
    Measure.restrict_restrict
      region_open.measurableSet]
  exact lintegral_withDensity_eq_lintegral_mul
    _
    (show Measurable
      (fun z : Plane =>
        Chronos.RadialMeasure.density z.2)
      from hd.comp measurable_snd)
    hg


theorem physical_radial_null_transport
    (G : Plane → ℝ≥0∞)
    (hG : Measurable G) :
    (∫⁻ p in region, G (nullMap p)
      ∂((volume : Measure ℝ).prod radialLaw)) =
      ENNReal.ofReal (1/2) *
        (∫⁻ z in triangle,
          ENNReal.ofReal
            ((3/4 : ℝ)*(z.2-z.1)^2) * G z) := by
  have hm :
      Measurable (fun p : Plane => G (nullMap p)) :=
    hG.comp nullMap_measurable
  rw [physical_radial_density_transport
    (fun p : Plane => G (nullMap p)) hm]
  let W : Plane → ℝ≥0∞ :=
    fun z =>
      ENNReal.ofReal
        ((3/4 : ℝ)*(z.2-z.1)^2) * G z
  have hW : Measurable W := by
    unfold W
    apply Measurable.mul _ hG
    fun_prop
  calc
    _ = ∫⁻ p in sourceRegion, W (nullMap p) := by
      apply lintegral_congr
      intro p
      unfold W Chronos.RadialMeasure.density
      rw [null_radial_weight]
    _ = _ :=
      null_change_of_variables W hW

theorem physical_normalized_null_integral
    (G : Plane → ℝ≥0∞)
    (hG : Measurable G) :
    (∫⁻ x : Event,
      G (nullMap (radialMap x)) ∂uniform) =
      ∫⁻ z in triangle,
        ENNReal.ofReal (12*(z.2-z.1)^2) * G z := by
  have hdim : Module.finrank ℝ Space = 3 := by
    simp
  let B : ℝ≥0∞ :=
    (volume : Measure Space)
      (Metric.closedBall 0 1)
  let D : ℝ≥0∞ :=
    (volume : Measure Event) diamond
  have hD : D = B * ENNReal.ofReal (1/32) := by
    unfold D B
    rw [physical_generic_diamond_match]
    exact Chronos.NormalizedMoments.physical_diamond_mass
      (volume : Measure Space) hdim
  have hD0 : D ≠ 0 := by
    exact physical_diamond_volume_nonzero
  have hDt : D ≠ ⊤ := by
    first
    | exact physical_diamond_volume_finite
    | exact ne_of_lt physical_diamond_volume_finite
  have hB : B = D * ENNReal.ofReal 32 := by
    rw [hD, mul_assoc,
      ← ENNReal.ofReal_mul
        (show (0 : ℝ) ≤ 1/32 by norm_num)]
    norm_num
  unfold uniform
  rw [lintegral_smul_measure]
  change
    D⁻¹ *
      (∫⁻ x in diamond,
        G (nullMap (radialMap x)) ∂volume) = _
  rw [physical_generic_diamond_match]
  change
    D⁻¹ *
      (∫⁻ x in
        Chronos.MinkowskiDiamond.diamond
          (0 : ℝ × Space)
          Chronos.MinkowskiDiamond.tip,
        G (nullMap (radialMap x))
        ∂((volume : Measure ℝ).prod
          (volume : Measure Space))) = _
  have hm :
      Measurable (fun p : Plane => G (nullMap p)) :=
    hG.comp nullMap_measurable
  rw [physical_radial_integral
      (volume : Measure Space) hdim
      (fun p : Plane => G (nullMap p)) hm,
    physical_radial_null_transport G hG]
  change
    D⁻¹ * (B *
      (ENNReal.ofReal (1/2) *
        ∫⁻ z in triangle,
          ENNReal.ofReal
            ((3/4 : ℝ)*(z.2-z.1)^2) * G z)) = _
  calc
    _ = (D⁻¹ * D) *
        ((ENNReal.ofReal 32 *
          ENNReal.ofReal (1/2)) *
          ∫⁻ z in triangle,
            ENNReal.ofReal
              ((3/4 : ℝ)*(z.2-z.1)^2) * G z) := by
          rw [hB]
          ac_rfl
    _ = ENNReal.ofReal 16 *
          (∫⁻ z in triangle,
            ENNReal.ofReal
              ((3/4 : ℝ)*(z.2-z.1)^2) * G z) := by
          rw [ENNReal.inv_mul_cancel hD0 hDt,
            one_mul,
            ← ENNReal.ofReal_mul
              (show (0 : ℝ) ≤ 32 by norm_num)]
          norm_num
    _ = _ := by
      rw [← lintegral_const_mul'
        (ENNReal.ofReal 16) _
        ENNReal.ofReal_ne_top]
      apply lintegral_congr
      intro z
      rw [← mul_assoc,
        ← ENNReal.ofReal_mul
          (show (0 : ℝ) ≤ 16 by norm_num)]
      congr 2
      ring

theorem physical_comparable_null_moment :
    physicalComparableMoment =
      ∫⁻ z in triangle,
        ENNReal.ofReal
          (12*(z.2-z.1)^2 *
            ((1-z.1)*(1-z.2))^2 *
            (z.1*z.2)^4) := by
  let G : Plane → ℝ≥0∞ :=
    fun z =>
      ENNReal.ofReal
        (((1-z.1)*(1-z.2))^2 *
          (z.1*z.2)^4)
  have hG : Measurable G := by
    unfold G
    fun_prop
  rw [physical_comparable_polynomial_moment]
  calc
    _ = ∫⁻ x : Event,
          G (nullMap (radialMap x))
          ∂uniform := by
      apply lintegral_congr
      intro x
      unfold G nullMap radialMap
      rw [← ENNReal.ofReal_pow
        (sq_nonneg _) 2,
        ← ENNReal.ofReal_mul (sq_nonneg _)]
      congr 1
      ring
    _ = ∫⁻ z in triangle,
          ENNReal.ofReal
            (12*(z.2-z.1)^2) * G z :=
      physical_normalized_null_integral G hG
    _ = _ := by
      apply lintegral_congr
      intro z
      unfold G
      rw [← ENNReal.ofReal_mul
        (mul_nonneg
          (by norm_num)
          (sq_nonneg _))]
      congr 1
      ring

end

end ChronosFinite

#print axioms ChronosFinite.physical_radial_density_transport
#print axioms ChronosFinite.physical_radial_null_transport
#print axioms ChronosFinite.physical_normalized_null_integral
#print axioms ChronosFinite.physical_comparable_null_moment
