import PhysicalNAngularExact
import PhysicalJointAssembly
import Mathlib.Tactic

open MeasureTheory Set
open scoped ENNReal

namespace ChronosFinite

open Chronos.FourEvent
open Chronos.NullCoordinates

noncomputable section

set_option maxHeartbeats 8000000

def nRadialKernel
    (p : JointInput) : ℝ≥0∞ :=
  if 0 < p.2.1.1-p.1.1 ∧
      p.1.2^2 + p.2.1.2^2 -
        2*p.1.2*p.2.1.2*p.2.2 <
          (p.2.1.1-p.1.1)^2 then
    ENNReal.ofReal
      ((p.2.1.1^2-p.2.1.2^2)^2) *
    ENNReal.ofReal
      (((1-p.1.1)^2-p.1.2^2)^2)
  else 0

theorem nRadialKernel_measurable :
    Measurable nRadialKernel := by

  have h₁ :
      Continuous
        (fun p : JointInput =>
          p.2.1.1-p.1.1) := by
    fun_prop

  have h₂ :
      Continuous
        (fun p : JointInput =>
          p.1.2^2 + p.2.1.2^2 -
            2*p.1.2*p.2.1.2*p.2.2) := by
    fun_prop

  have h₃ :
      Continuous
        (fun p : JointInput =>
          (p.2.1.1-p.1.1)^2) := by
    fun_prop

  have hs :
      MeasurableSet
        {p : JointInput |
          0 < p.2.1.1-p.1.1 ∧
          p.1.2^2 + p.2.1.2^2 -
            2*p.1.2*p.2.1.2*p.2.2 <
              (p.2.1.1-p.1.1)^2} :=
    ((isOpen_lt continuous_const h₁).inter
      (isOpen_lt h₂ h₃)).measurableSet

  unfold nRadialKernel

  apply Measurable.ite hs _ measurable_const

  fun_prop

theorem physical_n_radial_kernel_match
    (x y : Event)
    (hx : x.2 ≠ 0)
    (hy : y.2 ≠ 0) :
    starIndicator .outgoing (x,y) *
      (ENNReal.ofReal
        ((y.1^2-‖y.2‖^2)^2) *
       ENNReal.ofReal
        (((1-x.1)^2-‖x.2‖^2)^2)) =
    nRadialKernel
      ((x.1,‖x.2‖),
        ((y.1,‖y.2‖),
          (@Inner.inner ℝ Space _ (spatialDirection x) y.2)/‖y.2‖)) := by
  classical

  let q : ℝ :=
    (@Inner.inner ℝ Space _ (spatialDirection x) y.2)/‖y.2‖

  have hsep :=
    radialSeparation_eq x y hx hy

  have hs :
      (y.1-x.1)^2 -
        (‖x.2‖^2+‖y.2‖^2 -
          2*‖x.2‖*‖y.2‖*q) =
        (y.1-x.1)^2-‖y.2-x.2‖^2 := by
    change
      radialSeparation
        (x.1,‖x.2‖)
        (y.1,‖y.2‖) q =
      invariantSq (y-x) at hsep
    change
      radialSeparation
        (x.1,‖x.2‖)
        (y.1,‖y.2‖) q =
      (y.1-x.1)^2-‖y.2-x.2‖^2 at hsep
    rw [← hsep]
    unfold radialSeparation
    ring

  have hiff :
      physicalChronologicalBefore x y ↔
        0 < y.1-x.1 ∧
        ‖x.2‖^2+‖y.2‖^2 -
          2*‖x.2‖*‖y.2‖*q <
            (y.1-x.1)^2 := by

    change
      ‖y.2-x.2‖ < y.1-x.1 ↔ _

    constructor

    · intro h

      have ht : 0 < y.1-x.1 :=
        lt_of_le_of_lt (norm_nonneg _) h

      have hp :
          0 < ((y.1-x.1)-‖y.2-x.2‖) *
            ((y.1-x.1)+‖y.2-x.2‖) :=
        mul_pos (sub_pos.mpr h)
          (by linarith [norm_nonneg (y.2-x.2)])

      refine ⟨ht,?_⟩
      nlinarith only [hs,hp]

    · rintro ⟨ht,hr⟩

      by_contra hn

      have hle :
          y.1-x.1 ≤ ‖y.2-x.2‖ :=
        le_of_not_gt hn

      have hp :
          0 ≤ (‖y.2-x.2‖-(y.1-x.1)) *
            (‖y.2-x.2‖+(y.1-x.1)) :=
        mul_nonneg (sub_nonneg.mpr hle)
          (by linarith [norm_nonneg (y.2-x.2)])

      nlinarith only [hs,hr,hp]

  by_cases h : physicalChronologicalBefore x y

  · have hr := hiff.mp h
    dsimp only [q] at hr
    simp only [starIndicator,nRadialKernel,
      if_pos h,if_pos hr,one_mul]

  · have hr :
        ¬ (0 < y.1-x.1 ∧
          ‖x.2‖^2+‖y.2‖^2 -
            2*‖x.2‖*‖y.2‖*q <
              (y.1-x.1)^2) :=
      fun hp => h (hiff.mpr hp)

    dsimp only [q] at hr
    simp only [starIndicator,nRadialKernel,
      if_neg h,if_neg hr,zero_mul]

theorem physical_second_null_transport
    (F : JointInput → ℝ≥0∞)
    (hF : Measurable F)
    (p : ℝ × ℝ) :
    secondRapidityAverage F p =
      ∫⁻ z in triangle,
        ENNReal.ofReal (12*(z.2-z.1)^2) *
          jointAngularAverage F
            (p,nullInverse z) := by

  let G : (ℝ × ℝ) → ℝ≥0∞ :=
    fun q =>
      jointAngularAverage F
        (p,rapidityRadial q)

  have hG : Measurable G := by
    unfold G
    exact
      (jointAngularAverage_measurable F hF).comp
        (measurable_const.prodMk
          rapidityRadial_measurable)

  unfold secondRapidityAverage

  change
    ENNReal.ofReal (16 : ℝ) *
      (∫⁻ q in rapidityRegion,
        rapidityWeight q * G q) = _

  rw [ChronosAnalytic.physical_normalized_radial_transport
    G hG]

  apply setLIntegral_congr_fun triangle_measurable

  intro z hz

  dsimp only [G]

  rw [ChronosAnalytic.physical_inverse_radial_coordinates
    z hz]

theorem physical_joint_null_transport
    (F : JointInput → ℝ≥0∞)
    (hF : Measurable F) :
    (∫⁻ x : Event,
      ∫⁻ y : Event,
        F ((x.1,‖x.2‖),
          ((y.1,‖y.2‖),
            (@Inner.inner ℝ Space _ (spatialDirection x) y.2) /
              ‖y.2‖))
        ∂uniform ∂uniform) =
      ∫⁻ z in triangle,
        ENNReal.ofReal (12*(z.2-z.1)^2) *
          (∫⁻ w in triangle,
            ENNReal.ofReal (12*(w.2-w.1)^2) *
              jointAngularAverage F
                (nullInverse z,nullInverse w)) := by

  rw [joint_physical_rapidity_integral F hF]

  let G : (ℝ × ℝ) → ℝ≥0∞ :=
    fun p =>
      secondRapidityAverage F
        (rapidityRadial p)

  have hG : Measurable G := by
    unfold G
    exact
      (secondRapidityAverage_measurable F hF).comp
        rapidityRadial_measurable

  change
    ENNReal.ofReal (16 : ℝ) *
      (∫⁻ p in rapidityRegion,
        rapidityWeight p * G p) = _

  rw [ChronosAnalytic.physical_normalized_radial_transport
    G hG]

  apply setLIntegral_congr_fun triangle_measurable

  intro z hz

  dsimp only [G]

  rw [ChronosAnalytic.physical_inverse_radial_coordinates
    z hz]

  rw [physical_second_null_transport F hF]

def nNullWeight
    (z w : ℝ × ℝ) : ℝ≥0∞ :=
  ENNReal.ofReal
    (((1-w.1)*(1-w.2))^2) *
  ENNReal.ofReal
    ((z.1*z.2)^2)

theorem physical_n_joint_angular_average
    (z w : ℝ × ℝ)
    (hz : z ∈ triangle)
    (hw : w ∈ triangle) :
    jointAngularAverage nRadialKernel
      (nullInverse z,nullInverse w) =
      nNullWeight z w *
        nAngularFraction w.1 w.2 z.1 z.2 := by

  classical

  have htime :
      (nullInverse w).1-(nullInverse z).1 =
        (z.1+z.2-w.1-w.2)/2 := by
    unfold nullInverse
    ring

  have hpast :
      ((nullInverse w).1^2 -
        (nullInverse w).2^2)^2 =
        ((1-w.1)*(1-w.2))^2 := by
    unfold nullInverse
    ring

  have hfuture :
      (((1-(nullInverse z).1)^2 -
        (nullInverse z).2^2)^2) =
        (z.1*z.2)^2 := by
    unfold nullInverse
    ring

  let A : ℝ → ℝ≥0∞ :=
    fun q =>
      if 0 < (z.1+z.2-w.1-w.2)/2 ∧
        ((z.2-z.1)/2)^2 +
          ((w.2-w.1)/2)^2 -
          2*((z.2-z.1)/2)*
            ((w.2-w.1)/2)*q <
              ((z.1+z.2-w.1-w.2)/2)^2
      then 1 else 0

  have he :
      (∫⁻ q in Ioo (-1 : ℝ) 1,
        nRadialKernel
          (nullInverse z,(nullInverse w,q))) =
      ∫⁻ q in Ioo (-1 : ℝ) 1,
        nNullWeight z w * A q := by

    apply lintegral_congr
    intro q

    unfold nRadialKernel

    dsimp only

    have hzrad :
        (nullInverse z).2 =
          (z.2-z.1)/2 := rfl

    have hwrad :
        (nullInverse w).2 =
          (w.2-w.1)/2 := rfl

    rw [hwrad] at hpast
    rw [hzrad] at hfuture

    simp only [htime,hzrad,hwrad]
    simp only [hpast,hfuture]

    unfold A nNullWeight

    by_cases h :
        0 < (z.1+z.2-w.1-w.2)/2 ∧
        ((z.2-z.1)/2)^2 +
          ((w.2-w.1)/2)^2 -
          2*((z.2-z.1)/2)*
            ((w.2-w.1)/2)*q <
              ((z.1+z.2-w.1-w.2)/2)^2

    · simp only [if_pos h, mul_one]
    · simp only [if_neg h, mul_zero]

  have hfin : nNullWeight z w ≠ ⊤ := by
    unfold nNullWeight
    exact ENNReal.mul_ne_top
      ENNReal.ofReal_ne_top
      ENNReal.ofReal_ne_top

  unfold jointAngularAverage angularAverage

  change
    ENNReal.ofReal (1/2 : ℝ) *
      (∫⁻ q in Ioo (-1 : ℝ) 1,
        nRadialKernel
          (nullInverse z,(nullInverse w,q))) =
      _

  rw [he,lintegral_const_mul' _ _ hfin]

  calc
    _ = nNullWeight z w *
          (ENNReal.ofReal (1/2 : ℝ) *
            ∫⁻ q in Ioo (-1 : ℝ) 1, A q) := by
        ac_rfl

    _ = _ := by
      unfold A
      rw [physical_n_angular_fraction_exact
        w.1 w.2 z.1 z.2 hw.2.1 hz.2.1]

theorem physical_n_joint_null_integral :
    ENNReal.ofReal
      (physicalLabeledExpectation physicalNEdges) =
      ∫⁻ z in triangle,
        ENNReal.ofReal (12*(z.2-z.1)^2) *
          (∫⁻ w in triangle,
            ENNReal.ofReal (12*(w.2-w.1)^2) *
              (nNullWeight z w *
                nAngularFraction
                  w.1 w.2 z.1 z.2)) := by

  rw [physical_n_motif_polynomial_kernel]

  calc
    _ = ∫⁻ x : Event,
          ∫⁻ y : Event,
            nRadialKernel
              ((x.1,‖x.2‖),
                ((y.1,‖y.2‖),
                  (@Inner.inner ℝ Space _ (spatialDirection x) y.2) /
                    ‖y.2‖))
            ∂uniform ∂uniform := by

      apply lintegral_congr_ae

      filter_upwards [spatial_nonzero_ae]
        with x hx

      apply lintegral_congr_ae

      filter_upwards [spatial_nonzero_ae]
        with y hy

      exact physical_n_radial_kernel_match
        x y hx hy

    _ = _ := by

      rw [physical_joint_null_transport
        nRadialKernel nRadialKernel_measurable]

      apply setLIntegral_congr_fun
        triangle_measurable

      intro z hz

      have he :
          (∫⁻ w in triangle,
            ENNReal.ofReal (12*(w.2-w.1)^2) *
              jointAngularAverage nRadialKernel
                (nullInverse z,nullInverse w)) =
          ∫⁻ w in triangle,
            ENNReal.ofReal (12*(w.2-w.1)^2) *
              (nNullWeight z w *
                nAngularFraction
                  w.1 w.2 z.1 z.2) := by

        apply setLIntegral_congr_fun
          triangle_measurable

        intro w hw

        change
          ENNReal.ofReal (12*(w.2-w.1)^2) *
            jointAngularAverage nRadialKernel
              (nullInverse z,nullInverse w) =
          ENNReal.ofReal (12*(w.2-w.1)^2) *
            (nNullWeight z w *
              nAngularFraction
                w.1 w.2 z.1 z.2)

        rw [physical_n_joint_angular_average
          z w hz hw]

      exact congrArg
        (fun t : ℝ≥0∞ =>
          ENNReal.ofReal (12*(z.2-z.1)^2) * t)
        he

end
end ChronosFinite

#print axioms ChronosFinite.nRadialKernel_measurable
#print axioms ChronosFinite.physical_n_radial_kernel_match
#print axioms ChronosFinite.physical_second_null_transport
#print axioms ChronosFinite.physical_joint_null_transport
#print axioms ChronosFinite.physical_n_joint_angular_average
#print axioms ChronosFinite.physical_n_joint_null_integral
