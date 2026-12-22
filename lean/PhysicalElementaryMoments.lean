import PhysicalNormalizedNullMoment
import PhysicalMomentsBase
import Mathlib.Tactic

open MeasureTheory Set
open scoped ENNReal Interval

namespace ChronosFinite

open Chronos.FourEvent

noncomputable section

theorem physical_future_diagonal_moment
    (s : ℕ) :
    (∫⁻ x : Event,
      (futureMass x x)^s ∂uniform) =
      ENNReal.ofReal
        (Chronos.RadialMoments.reducedMoment s) := by
  have hdim : Module.finrank ℝ Space = 3 := by
    simp
  calc
    _ =
        ∫⁻ x : Event,
          ENNReal.ofReal
            (((1-x.1)^2-‖x.2‖^2)^(2*s))
          ∂uniform := by
      apply lintegral_congr_ae
      filter_upwards
        [physical_uniform_ae_diamond]
        with x hx
      rw [physical_single_future_polynomial x hx,
        ← ENNReal.ofReal_pow (sq_nonneg _) s,
        ← pow_mul]
    _ = _ := by
      have h :=
        Chronos.NormalizedMoments.normalized_physical_moment
          (volume : Measure Space) hdim s
      unfold Chronos.GeometricTransport.normalized at h
      rw [Measure.restrict_apply_univ] at h
      unfold uniform
      rw [physical_generic_diamond_match]
      exact h

theorem physical_future_first_exact :
    (∫⁻ x : Event,
      futureMass x x ∂uniform) =
      ENNReal.ofReal ((1 : ℝ)/20) := by
  simpa only [
    pow_one,
    Chronos.RadialMoments.moment_one]
    using physical_future_diagonal_moment 1

theorem physical_future_second_exact :
    (∫⁻ x : Event,
      (futureMass x x)^2 ∂uniform) =
      ENNReal.ofReal ((1 : ℝ)/105) := by
  rw [physical_future_diagonal_moment,
    Chronos.RadialMoments.moment_two]

theorem physical_future_third_exact :
    (∫⁻ x : Event,
      (futureMass x x)^3 ∂uniform) =
      ENNReal.ofReal ((1 : ℝ)/336) := by
  rw [physical_future_diagonal_moment]
  congr 1
  unfold Chronos.RadialMoments.reducedMoment
  change
    (12 * ∫ y in (0 : ℝ)..1,
      Chronos.RadialMoments.inner 6 y) = _
  have he (y : ℝ) :
      Chronos.RadialMoments.inner 6 y =
        y^15/252 := by
    rw [Chronos.RadialMoments.inner_formula]
    norm_num <;> ring
  simp_rw [he]
  rw [intervalIntegral.integral_div, integral_pow]
  norm_num

end

end ChronosFinite

#print axioms ChronosFinite.physical_future_diagonal_moment
#print axioms ChronosFinite.physical_future_first_exact
#print axioms ChronosFinite.physical_future_second_exact
#print axioms ChronosFinite.physical_future_third_exact
