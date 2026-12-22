import PhysicalTriangularExact
import NullRapidityMeasure
import Mathlib.Tactic

open MeasureTheory Set
open scoped ENNReal

namespace ChronosAnalytic

open Chronos.FourEvent
open Chronos.NullCoordinates

noncomputable def inverseRapidity
    (z : ℝ × ℝ) : ℝ × ℝ :=
  (-(Real.log z.1 + Real.log z.2)/2,
    (Real.log z.2 - Real.log z.1)/2)

theorem inverseRapidity_measurable :
    Measurable inverseRapidity := by
  unfold inverseRapidity
  fun_prop

theorem inverseRapidity_null_left
    (p : ℝ × ℝ) :
    inverseRapidity (rapidityNull p) = p := by
  change
    (-(Real.log (Real.exp (-p.1-p.2)) +
        Real.log (Real.exp (-p.1+p.2)))/2,
      (Real.log (Real.exp (-p.1+p.2)) -
        Real.log (Real.exp (-p.1-p.2)))/2) = p
  rw [Real.log_exp, Real.log_exp]
  apply Prod.ext
  · dsimp
    ring
  · dsimp
    ring

theorem inverseRapidity_null_right
    (z : ℝ × ℝ)
    (hu : 0 < z.1)
    (hv : 0 < z.2) :
    rapidityNull (inverseRapidity z) = z := by
  change
    (Real.exp
      (-(-(Real.log z.1 + Real.log z.2)/2) -
        (Real.log z.2 - Real.log z.1)/2),
     Real.exp
      (-(-(Real.log z.1 + Real.log z.2)/2) +
        (Real.log z.2 - Real.log z.1)/2)) = z
  apply Prod.ext
  · dsimp
    rw [show
      -(-(Real.log z.1 + Real.log z.2)/2) -
        (Real.log z.2 - Real.log z.1)/2 =
        Real.log z.1 by ring]
    exact Real.exp_log hu
  · dsimp
    rw [show
      -(-(Real.log z.1 + Real.log z.2)/2) +
        (Real.log z.2 - Real.log z.1)/2 =
        Real.log z.2 by ring]
    exact Real.exp_log hv

theorem rapidity_null_jacobian
    (p : ℝ × ℝ) :
    2 * (rapidityNull p).1 * (rapidityNull p).2 =
      2 * Real.exp (-2*p.1) := by
  change
    2 * Real.exp (-p.1-p.2) *
      Real.exp (-p.1+p.2) =
      2 * Real.exp (-2*p.1)
  rw [mul_assoc, ← Real.exp_add]
  congr 1
  ring

theorem inverse_rapidity_lintegral
    (G : (ℝ × ℝ) → ℝ≥0∞)
    (hG : Measurable G) :
    (∫⁻ p in rapidityRegion, G p) =
      ∫⁻ z in triangle,
        ENNReal.ofReal (1/(2*z.1*z.2)) *
          G (inverseRapidity z) := by
  let F : (ℝ × ℝ) → ℝ≥0∞ :=
    fun z =>
      ENNReal.ofReal (1/(2*z.1*z.2)) *
        G (inverseRapidity z)
  have hF : Measurable F := by
    unfold F
    exact
      (show Measurable
        (fun z : ℝ × ℝ =>
          ENNReal.ofReal (1/(2*z.1*z.2)))
        from by fun_prop).mul
        (hG.comp inverseRapidity_measurable)
  change
    (∫⁻ p in rapidityRegion, G p) =
      ∫⁻ z in triangle, F z
  rw [null_rapidity_integral F hF]
  have hregion : MeasurableSet rapidityRegion := by
    unfold rapidityRegion
    exact
      (isOpen_lt
        (f := fun _ : ℝ × ℝ => (0 : ℝ))
        (g := fun p : ℝ × ℝ => p.2)
        continuous_const
        continuous_snd).measurableSet.inter
      (isOpen_lt
        (f := fun p : ℝ × ℝ => p.2)
        (g := fun p : ℝ × ℝ => p.1)
        continuous_snd
        continuous_fst).measurableSet
  apply setLIntegral_congr_fun hregion
  intro p hp
  dsimp only [F]
  rw [inverseRapidity_null_left]
  rw [rapidity_null_jacobian]
  have hpos : 0 < 2 * Real.exp (-2*p.1) :=
    mul_pos (by norm_num) (Real.exp_pos _)
  rw [← mul_assoc, ← ENNReal.ofReal_mul hpos.le]
  rw [show
    (2 * Real.exp (-2*p.1)) *
      (1/(2 * Real.exp (-2*p.1))) = 1 by
        field_simp [ne_of_gt hpos]]
  simp

end ChronosAnalytic

#print axioms ChronosAnalytic.inverseRapidity_measurable
#print axioms ChronosAnalytic.inverseRapidity_null_left
#print axioms ChronosAnalytic.inverseRapidity_null_right
#print axioms ChronosAnalytic.rapidity_null_jacobian
#print axioms ChronosAnalytic.inverse_rapidity_lintegral
