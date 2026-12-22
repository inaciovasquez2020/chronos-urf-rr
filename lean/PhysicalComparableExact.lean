import PhysicalNormalizedNullMoment
import Mathlib.Tactic

open MeasureTheory Set
open scoped ENNReal Interval

namespace ChronosFinite

open Chronos.FourEvent
open Chronos.NullCoordinates

noncomputable section

set_option maxHeartbeats 8000000

private theorem comparable_triangle_fibers :
    triangle =
      {z : ℝ × ℝ |
        z.2 ∈ Ioo (0 : ℝ) 1 ∧
        z.1 ∈ Ioo (0 : ℝ) z.2} := by
  ext z
  simp only [triangle, mem_setOf_eq, mem_Ioo]

  constructor
  · intro h
    have ha : 0 < z.1 := by aesop
    have hab : z.1 < z.2 := by aesop
    have hb : z.2 < 1 := by aesop
    exact ⟨⟨lt_trans ha hab,hb⟩,⟨ha,hab⟩⟩
  · intro h
    aesop

private theorem comparable_triangle_iterated_lintegral
    (F : ℝ × ℝ → ℝ≥0∞)
    (hF : Measurable F) :
    (∫⁻ z in triangle, F z) =
      ∫⁻ s in Ioo (0 : ℝ) 1,
        ∫⁻ x in Ioo (0 : ℝ) s, F (x,s) := by
  rw [← lintegral_indicator
    Chronos.NullCoordinates.triangle_measurable]

  rw [Measure.volume_eq_prod]

  rw [lintegral_prod_symm _
    (hF.indicator
      Chronos.NullCoordinates.triangle_measurable).aemeasurable]

  rw [← lintegral_indicator measurableSet_Ioo]

  apply lintegral_congr
  intro s

  by_cases hs : s ∈ Ioo (0 : ℝ) 1

  · rw [Set.indicator_of_mem hs]
    rw [← lintegral_indicator measurableSet_Ioo]
    apply lintegral_congr
    intro x

    have he :
        (x,s) ∈ triangle ↔
          x ∈ Ioo (0 : ℝ) s := by
      rw [comparable_triangle_fibers]
      change
        (s ∈ Ioo (0 : ℝ) 1 ∧
          x ∈ Ioo (0 : ℝ) s) ↔
        x ∈ Ioo (0 : ℝ) s
      exact ⟨fun h => h.2,
        fun h => ⟨hs,h⟩⟩

    by_cases hx : x ∈ Ioo (0 : ℝ) s
    · rw [Set.indicator_of_mem (he.mpr hx),
          Set.indicator_of_mem hx]
    · have hn : (x,s) ∉ triangle :=
        fun h => hx (he.mp h)
      rw [Set.indicator_of_notMem hn,
          Set.indicator_of_notMem hx]

  · rw [Set.indicator_of_notMem hs]

    have hz :
        ∀ x : ℝ, (x,s) ∉ triangle := by
      intro x hx
      rw [comparable_triangle_fibers] at hx
      exact hs hx.1

    simp only [Set.indicator_of_notMem (hz _)]
    simp

def comparablePoly (a b : ℝ) : ℝ :=
  12*(b-a)^2 *
    ((1-a)*(1-b))^2 *
    (a*b)^4

def comparableOuterPoly (b : ℝ) : ℝ :=
  12*b^4*(1-b)^2 *
    (b^7/105-b^8/84+b^9/252)

theorem comparable_inner_integral (b : ℝ) :
    (∫ a : ℝ in (0 : ℝ)..b,
      comparablePoly a b) =
      comparableOuterPoly b := by
  let c : ℝ := 12*b^4*(1-b)^2
  let A : ℝ → ℝ :=
    fun a =>
      (c*b^2/5)*a^5 +
      (c*(-2*b^2-2*b)/6)*a^6 +
      (c*(b^2+4*b+1)/7)*a^7 +
      (c*(-2*b-2)/8)*a^8 +
      (c/9)*a^9
  calc
    _ = A b - A 0 := by
      apply intervalIntegral.integral_eq_sub_of_hasDerivAt
        (a := (0 : ℝ))
        (b := b)
        (f := A)
        (f' := fun a => comparablePoly a b)
      · intro a hx
        have hd :=
          (((((hasDerivAt_id a).pow 5).const_mul
            (c*b^2/5)).add
            (((hasDerivAt_id a).pow 6).const_mul
              (c*(-2*b^2-2*b)/6))).add
            (((hasDerivAt_id a).pow 7).const_mul
              (c*(b^2+4*b+1)/7))).add
            (((hasDerivAt_id a).pow 8).const_mul
              (c*(-2*b-2)/8))
        have hd' :=
          hd.add
            (((hasDerivAt_id a).pow 9).const_mul
              (c/9))
        convert hd' using 1 <;>
          (try funext z) <;>
          (try simp only [
            A, c, comparablePoly,
            Pi.add_apply, Pi.pow_apply, id_eq]) <;>
          ring
      · apply Continuous.intervalIntegrable
        unfold comparablePoly
        fun_prop
    _ = _ := by
      dsimp [A,c,comparableOuterPoly]
      ring

theorem comparable_outer_integral :
    (∫ b : ℝ in (0 : ℝ)..1,
      comparableOuterPoly b) =
      (1 : ℝ)/35280 := by
  let A : ℝ → ℝ :=
    fun b =>
      (1/105 : ℝ)*b^12 +
      (-1/35 : ℝ)*b^13 +
      (47/1470 : ℝ)*b^14 +
      (-1/63 : ℝ)*b^15 +
      (1/336 : ℝ)*b^16
  calc
    _ = A 1 - A 0 := by
      apply intervalIntegral.integral_eq_sub_of_hasDerivAt
        (a := (0 : ℝ))
        (b := 1)
        (f := A)
        (f' := comparableOuterPoly)
      · intro b hb
        have hd :=
          (((((hasDerivAt_id b).pow 12).const_mul
            (1/105 : ℝ)).add
            (((hasDerivAt_id b).pow 13).const_mul
              (-1/35 : ℝ))).add
            (((hasDerivAt_id b).pow 14).const_mul
              (47/1470 : ℝ))).add
            (((hasDerivAt_id b).pow 15).const_mul
              (-1/63 : ℝ))
        have hd' :=
          hd.add
            (((hasDerivAt_id b).pow 16).const_mul
              (1/336 : ℝ))
        convert hd' using 1 <;>
          (try funext z) <;>
          (try simp only [
            A, comparableOuterPoly,
            Pi.add_apply, Pi.pow_apply, id_eq]) <;>
          ring
      · apply Continuous.intervalIntegrable
        unfold comparableOuterPoly
        fun_prop
    _ = _ := by
      norm_num [A]

theorem comparable_inner_lintegral
    (b : ℝ) (hb : 0 ≤ b) :
    (∫⁻ a in Ioo (0 : ℝ) b,
      ENNReal.ofReal (comparablePoly a b)) =
      ENNReal.ofReal (comparableOuterPoly b) := by
  have hc :
      Continuous (fun a : ℝ => comparablePoly a b) := by
    unfold comparablePoly
    fun_prop
  have hi :
      IntervalIntegrable
        (fun a : ℝ => comparablePoly a b)
        volume 0 b :=
    hc.intervalIntegrable _ _
  have hn :
      0 ≤ᵐ[volume.restrict (Ioc (0 : ℝ) b)]
        (fun a : ℝ => comparablePoly a b) := by
    filter_upwards [] with a
    unfold comparablePoly
    positivity
  rw [restrict_Ioo_eq_restrict_Ioc,
    ← ofReal_integral_eq_lintegral_ofReal hi.1 hn,
    ← intervalIntegral.integral_of_le hb,
    comparable_inner_integral]

theorem physical_comparable_exact :
    physicalComparableMoment =
      ENNReal.ofReal ((1 : ℝ)/35280) := by
  rw [physical_comparable_null_moment]
  change
    (∫⁻ z in triangle,
      ENNReal.ofReal (comparablePoly z.1 z.2)) = _
  have hm :
      Measurable
        (fun z : Plane =>
          ENNReal.ofReal (comparablePoly z.1 z.2)) := by
    unfold comparablePoly
    fun_prop
  rw [comparable_triangle_iterated_lintegral
    (fun z : Plane =>
      ENNReal.ofReal (comparablePoly z.1 z.2)) hm]
  have he :
      (∫⁻ b in Ioo (0 : ℝ) 1,
        ∫⁻ a in Ioo (0 : ℝ) b,
          ENNReal.ofReal (comparablePoly a b)) =
      ∫⁻ b in Ioo (0 : ℝ) 1,
        ENNReal.ofReal (comparableOuterPoly b) := by
    apply lintegral_congr_ae
    filter_upwards
      [ae_restrict_mem measurableSet_Ioo]
      with b hb
    exact comparable_inner_lintegral b hb.1.le
  rw [he]
  have hc : Continuous comparableOuterPoly := by
    unfold comparableOuterPoly
    fun_prop
  have hi :
      IntervalIntegrable
        comparableOuterPoly volume 0 1 :=
    hc.intervalIntegrable _ _
  have hn :
      0 ≤ᵐ[volume.restrict (Ioc (0 : ℝ) 1)]
        comparableOuterPoly := by
    filter_upwards
      [ae_restrict_mem measurableSet_Ioc]
      with b hb
    rw [← comparable_inner_integral b]
    apply intervalIntegral.integral_nonneg_of_forall hb.1.le
    intro a
    unfold comparablePoly
    positivity
  rw [restrict_Ioo_eq_restrict_Ioc,
    ← ofReal_integral_eq_lintegral_ofReal hi.1 hn,
    ← intervalIntegral.integral_of_le zero_le_one,
    comparable_outer_integral]

end

end ChronosFinite

#print axioms ChronosFinite.comparable_inner_integral
#print axioms ChronosFinite.comparable_outer_integral
#print axioms ChronosFinite.comparable_inner_lintegral
#print axioms ChronosFinite.physical_comparable_exact
