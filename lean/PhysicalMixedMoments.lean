import PhysicalElementaryMoments
import PhysicalBipartiteExact
import PhysicalFinalScalar
import PhysicalRadialScaleClosure
import Mathlib.Tactic

open MeasureTheory Set
open scoped ENNReal Interval

namespace ChronosFinite

open Chronos.FourEvent
open Chronos.PhysicalMoments
open Chronos.NullCoordinates

noncomputable section

set_option maxHeartbeats 8000000

def physicalPastFutureMoment
    (r s : ℕ) : ℝ≥0∞ :=
  ∫⁻ x : Event,
    (physicalPastMass x)^r *
      (futureMass x x)^s ∂uniform

def mixedMomentPoly
    (r s : ℕ) (a b : ℝ) : ℝ :=
  12*(b-a)^2 *
    (((1-a)*(1-b))^2)^r *
    ((a*b)^2)^s

theorem physical_mixed_null_moment
    (r s : ℕ) :
    physicalPastFutureMoment r s =
      ∫⁻ z in triangle,
        ENNReal.ofReal
          (mixedMomentPoly r s z.1 z.2) := by
  let G : Plane → ℝ≥0∞ :=
    fun z =>
      ENNReal.ofReal
        ((((1-z.1)*(1-z.2))^2)^r *
          ((z.1*z.2)^2)^s)
  have hG : Measurable G := by
    unfold G
    fun_prop
  unfold physicalPastFutureMoment
  calc
    _ = ∫⁻ x : Event,
          G (nullMap (radialMap x)) ∂uniform := by
      apply lintegral_congr_ae
      filter_upwards
        [physical_uniform_ae_diamond]
        with x hx
      rw [physical_causal_past_polynomial x hx,
        physical_single_future_polynomial x hx,
        ← ENNReal.ofReal_pow (sq_nonneg _) r,
        ← ENNReal.ofReal_pow (sq_nonneg _) s,
        ← ENNReal.ofReal_mul
          (pow_nonneg (sq_nonneg _) _)]
      have hP :
          x.1^2-‖x.2‖^2 =
            (1-(nullMap (radialMap x)).1) *
            (1-(nullMap (radialMap x)).2) := by
        unfold nullMap radialMap
        ring
      have hF :
          (1-x.1)^2-‖x.2‖^2 =
            (nullMap (radialMap x)).1 *
            (nullMap (radialMap x)).2 := by
        unfold nullMap radialMap
        ring
      unfold G
      rw [hP,hF]
    _ = ∫⁻ z in triangle,
          ENNReal.ofReal (12*(z.2-z.1)^2) *
            G z :=
      physical_normalized_null_integral G hG
    _ = _ := by
      apply lintegral_congr
      intro z
      unfold G mixedMomentPoly
      rw [← ENNReal.ofReal_mul
        (show 0 ≤ (12 : ℝ)*(z.2-z.1)^2 by
          positivity)]
      congr 1
      ring

theorem physical_triangle_nonnegative_exact
    (f : ℝ → ℝ → ℝ)
    (hc : Continuous
      (fun z : Plane => f z.1 z.2))
    (hn : ∀ a b, 0 ≤ f a b)
    (v : ℝ)
    (hv : 0 < v)
    (he :
      (∫ b : ℝ in (0 : ℝ)..1,
        ∫ a : ℝ in (0 : ℝ)..b, f a b) = v) :
    (∫⁻ z in triangle,
      ENNReal.ofReal (f z.1 z.2)) =
      ENNReal.ofReal v := by
  have hm :
      Measurable
        (fun z : Plane =>
          ENNReal.ofReal (f z.1 z.2)) :=
    hc.measurable.ennreal_ofReal
  rw [ChronosAnalytic.physical_triangle_iterated_lintegral
    (fun z : Plane =>
      ENNReal.ofReal (f z.1 z.2)) hm]
  have hi (b : ℝ) (hb : 0 ≤ b) :
      (∫⁻ a in Ioo (0 : ℝ) b,
        ENNReal.ofReal (f a b)) =
        ENNReal.ofReal
          (∫ a : ℝ in (0 : ℝ)..b, f a b) := by
    have hca :
        Continuous (fun a : ℝ => f a b) :=
      hc.comp
        (continuous_id.prodMk continuous_const)
    have hia :
        IntervalIntegrable
          (fun a : ℝ => f a b) volume 0 b :=
      hca.intervalIntegrable _ _
    have hna :
        0 ≤ᵐ[volume.restrict (Ioc (0 : ℝ) b)]
          (fun a : ℝ => f a b) := by
      filter_upwards [] with a
      exact hn a b
    rw [restrict_Ioo_eq_restrict_Ioc,
      ← ofReal_integral_eq_lintegral_ofReal
        hia.1 hna,
      ← intervalIntegral.integral_of_le hb]
  have hh :
      (∫⁻ b in Ioo (0 : ℝ) 1,
        ∫⁻ a in Ioo (0 : ℝ) b,
          ENNReal.ofReal (f a b)) =
      ∫⁻ b in Ioo (0 : ℝ) 1,
        ENNReal.ofReal
          (∫ a : ℝ in (0 : ℝ)..b, f a b) := by
    apply lintegral_congr_ae
    filter_upwards
      [ae_restrict_mem measurableSet_Ioo]
      with b hb
    exact hi b hb.1.le
  rw [hh]
  have hint :
      IntervalIntegrable
        (fun b : ℝ =>
          ∫ a : ℝ in (0 : ℝ)..b, f a b)
        volume 0 1 := by
    by_contra hbad
    rw [intervalIntegral.integral_undef hbad] at he
    linarith
  have hno :
      0 ≤ᵐ[volume.restrict (Ioc (0 : ℝ) 1)]
        (fun b : ℝ =>
          ∫ a : ℝ in (0 : ℝ)..b, f a b) := by
    filter_upwards
      [ae_restrict_mem measurableSet_Ioc]
      with b hb
    exact intervalIntegral.integral_nonneg_of_forall
      hb.1.le (fun a => hn a b)
  rw [restrict_Ioo_eq_restrict_Ioc,
    ← ofReal_integral_eq_lintegral_ofReal
      hint.1 hno,
    ← intervalIntegral.integral_of_le zero_le_one,
    he]


theorem physical_past_first_exact :
    physicalPastFutureMoment 1 0 =
      ENNReal.ofReal ((1 : ℝ)/20) := by
  rw [physical_mixed_null_moment]
  apply physical_triangle_nonnegative_exact
    (mixedMomentPoly 1 0)
  · unfold mixedMomentPoly
    fun_prop
  · intro a b
    unfold mixedMomentPoly
    positivity
  · norm_num
  · convert ChronosFinalScalar.scalarMoment_0_1
      using 1
    apply intervalIntegral.integral_congr
    intro b hb
    apply intervalIntegral.integral_congr
    intro a ha
    unfold mixedMomentPoly
    ring


theorem physical_past_second_exact :
    physicalPastFutureMoment 2 0 =
      ENNReal.ofReal ((1 : ℝ)/105) := by
  rw [physical_mixed_null_moment]
  apply physical_triangle_nonnegative_exact
    (mixedMomentPoly 2 0)
  · unfold mixedMomentPoly
    fun_prop
  · intro a b
    unfold mixedMomentPoly
    positivity
  · norm_num
  · convert ChronosFinalScalar.scalarMoment_0_2
      using 1
    apply intervalIntegral.integral_congr
    intro b hb
    apply intervalIntegral.integral_congr
    intro a ha
    unfold mixedMomentPoly
    ring


theorem physical_past_third_exact :
    physicalPastFutureMoment 3 0 =
      ENNReal.ofReal ((1 : ℝ)/336) := by
  rw [physical_mixed_null_moment]
  apply physical_triangle_nonnegative_exact
    (mixedMomentPoly 3 0)
  · unfold mixedMomentPoly
    fun_prop
  · intro a b
    unfold mixedMomentPoly
    positivity
  · norm_num
  · convert ChronosFinalScalar.scalarMoment_0_3
      using 1
    apply intervalIntegral.integral_congr
    intro b hb
    apply intervalIntegral.integral_congr
    intro a ha
    unfold mixedMomentPoly
    ring


theorem physical_mixed_11_exact :
    physicalPastFutureMoment 1 1 =
      ENNReal.ofReal ((1 : ℝ)/2100) := by
  rw [physical_mixed_null_moment]
  apply physical_triangle_nonnegative_exact
    (mixedMomentPoly 1 1)
  · unfold mixedMomentPoly
    fun_prop
  · intro a b
    unfold mixedMomentPoly
    positivity
  · norm_num
  · convert ChronosFinalScalar.scalarMoment_1_1
      using 1
    apply intervalIntegral.integral_congr
    intro b hb
    apply intervalIntegral.integral_congr
    intro a ha
    unfold mixedMomentPoly
    ring


theorem physical_mixed_21_exact :
    physicalPastFutureMoment 2 1 =
      ENNReal.ofReal ((1 : ℝ)/35280) := by
  rw [physical_mixed_null_moment]
  apply physical_triangle_nonnegative_exact
    (mixedMomentPoly 2 1)
  · unfold mixedMomentPoly
    fun_prop
  · intro a b
    unfold mixedMomentPoly
    positivity
  · norm_num
  · convert ChronosFinalScalar.scalarMoment_1_2
      using 1
    apply intervalIntegral.integral_congr
    intro b hb
    apply intervalIntegral.integral_congr
    intro a ha
    unfold mixedMomentPoly
    ring


theorem physical_mixed_12_exact :
    physicalPastFutureMoment 1 2 =
      ENNReal.ofReal ((1 : ℝ)/35280) := by
  unfold physicalPastFutureMoment
  simp only [pow_one]
  rw [← physical_comparable_past_future_moment,
    physical_comparable_exact]

end

end ChronosFinite

#print axioms ChronosFinite.physical_mixed_null_moment
#print axioms ChronosFinite.physical_triangle_nonnegative_exact
#print axioms ChronosFinite.physical_past_first_exact
#print axioms ChronosFinite.physical_past_second_exact
#print axioms ChronosFinite.physical_past_third_exact
#print axioms ChronosFinite.physical_mixed_11_exact
#print axioms ChronosFinite.physical_mixed_21_exact
#print axioms ChronosFinite.physical_mixed_12_exact
