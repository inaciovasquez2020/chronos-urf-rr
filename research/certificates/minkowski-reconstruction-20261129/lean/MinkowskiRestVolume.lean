import MinkowskiAnchorSampling
import Mathlib.MeasureTheory.Measure.Lebesgue.VolumeOfBalls
import Mathlib.Analysis.SpecialFunctions.Integrals.Basic

open MeasureTheory Set
open scoped ENNReal Interval

noncomputable section

namespace Chronos.ContinuumCertificate

abbrev RestCoordinates := ℝ × EuclideanSpace ℝ (Fin 3)

def restDiamond (T : ℝ) : Set RestCoordinates :=
  {z | ‖z.2‖ < z.1 ∧ ‖z.2‖ < T - z.1}

theorem restDiamond_isOpen (T : ℝ) : IsOpen (restDiamond T) := by
  have hn : Continuous (fun z : RestCoordinates => ‖z.2‖) := continuous_snd.norm
  exact (isOpen_lt hn continuous_fst).inter (isOpen_lt hn (continuous_const.sub continuous_fst))

private def sliceCubic (T t : ℝ) : ℝ := (max 0 (min t (T-t))) ^ (3 : ℕ)

private theorem sliceCubic_indicator (T : ℝ) :
    (Set.Ioc (0 : ℝ) T).indicator (sliceCubic T) = sliceCubic T := by
  ext t
  by_cases ht : t ∈ Set.Ioc (0 : ℝ) T
  · exact Set.indicator_of_mem ht _
  · rw [Set.indicator_of_notMem ht]
    change ¬(0 < t ∧ t ≤ T) at ht
    unfold sliceCubic
    have h : min t (T-t) ≤ 0 := by
      by_cases ht0 : t ≤ 0
      · exact (min_le_left _ _).trans ht0
      · exact (min_le_right _ _).trans (by linarith [lt_of_not_ge (fun htT => ht ⟨lt_of_not_ge ht0, htT⟩)])
    rw [max_eq_left h, zero_pow (by norm_num)]


private theorem sliceCubic_integral (T : ℝ) (hT : 0 < T) :
    (∫ t : ℝ, sliceCubic T t) = T^4/32 := by
  have hc : Continuous (sliceCubic T) := by
    exact (continuous_const.max (continuous_id.min (continuous_const.sub continuous_id))).pow 3
  have hwhole : (∫ t : ℝ, sliceCubic T t) = ∫ t in (0 : ℝ)..T, sliceCubic T t := by
    rw [intervalIntegral.integral_of_le hT.le, ← integral_indicator measurableSet_Ioc,
      sliceCubic_indicator]
  have h0 : 0 ≤ T/2 := by positivity
  have h2T : T/2 ≤ T := by linarith
  have hleft : (∫ t in (0 : ℝ)..T/2, sliceCubic T t) =
      ∫ t in (0 : ℝ)..T/2, t^3 := by
    apply intervalIntegral.integral_congr
    intro t ht
    rw [uIcc_of_le h0] at ht
    unfold sliceCubic
    rw [min_eq_left (by linarith [ht.2]), max_eq_right ht.1]
  have hright : (∫ t in T/2..T, sliceCubic T t) =
      ∫ t in T/2..T, (T-t)^3 := by
    apply intervalIntegral.integral_congr
    intro t ht
    rw [uIcc_of_le h2T] at ht
    unfold sliceCubic
    rw [min_eq_right (by linarith [ht.1]), max_eq_right (sub_nonneg.mpr ht.2)]
  have hreflect : (∫ t in T/2..T, (T-t)^3) = ∫ t in (0 : ℝ)..T/2, t^3 := by
    rw [intervalIntegral.integral_comp_sub_left (f := fun t => t^3) T, sub_self,
      show T - T/2 = T/2 by ring]
  rw [hwhole, ← intervalIntegral.integral_add_adjacent_intervals
      (hc.intervalIntegrable (0 : ℝ) (T/2)) (hc.intervalIntegrable (T/2) T),
      hleft, hright, hreflect, integral_pow]
  ring

/-- Exact four-dimensional Lebesgue volume of the rest-frame interval,
obtained by slicing it into three-balls at each time. -/
theorem restDiamond_volume (T : ℝ) (hT : 0 < T) :
    (volume : Measure RestCoordinates) (restDiamond T) =
      ENNReal.ofReal (Real.pi * T^4/24) := by
  let C := Real.pi * 4 / 3
  have hC : 0 ≤ C := by dsimp [C]; positivity
  have hsection (t : ℝ) : Prod.mk t ⁻¹' restDiamond T =
      Metric.ball (0 : EuclideanSpace ℝ (Fin 3)) (min t (T-t)) := by
    ext z
    simp [restDiamond, Metric.mem_ball, dist_zero_right]
  have hpow (t : ℝ) : ENNReal.ofReal (min t (T-t)) ^ (3 : ℕ) * ENNReal.ofReal C =
      ENNReal.ofReal (C * sliceCubic T t) := by
    by_cases h : 0 ≤ min t (T-t)
    · rw [sliceCubic, max_eq_right h, ENNReal.ofReal_mul hC, ENNReal.ofReal_pow h, mul_comm]
    · have hle := le_of_not_ge h
      simp [sliceCubic, max_eq_left hle, ENNReal.ofReal_eq_zero.mpr hle]
  change ((volume : Measure ℝ).prod (volume : Measure (EuclideanSpace ℝ (Fin 3))))
      (restDiamond T) = _
  rw [Measure.prod_apply (restDiamond_isOpen T).measurableSet]
  simp_rw [hsection, EuclideanSpace.volume_ball_fin_three, ← show C = Real.pi * 4 / 3 from rfl, hpow]
  have hc : Continuous (sliceCubic T) :=
    (continuous_const.max (continuous_id.min (continuous_const.sub continuous_id))).pow 3
  have hI : Integrable (sliceCubic T) volume := by
    rw [← sliceCubic_indicator T]
    exact (hc.intervalIntegrable 0 T).1.integrable_indicator measurableSet_Ioc
  rw [← ofReal_integral_eq_lintegral_ofReal (hI.const_mul C)
      (ae_of_all _ (fun t => mul_nonneg hC (pow_nonneg (le_max_left _ _) _))),
    integral_const_mul, sliceCubic_integral T hT]
  congr 1
  dsimp [C]
  ring

end Chronos.ContinuumCertificate

#print axioms Chronos.ContinuumCertificate.restDiamond_isOpen
#print axioms Chronos.ContinuumCertificate.restDiamond_volume
