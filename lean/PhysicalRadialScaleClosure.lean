import PhysicalHomogeneity
import Mathlib.Tactic

open MeasureTheory Set
open scoped ENNReal

namespace ChronosAnalytic

open Chronos.FourEvent
open Chronos.NullCoordinates

theorem physical_triangle_fibers :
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

theorem physical_triangle_iterated_lintegral
    (F : ℝ × ℝ → ℝ≥0∞)
    (hF : Measurable F) :
    (∫⁻ z in triangle, F z) =
      ∫⁻ s in Ioo (0 : ℝ) 1,
        ∫⁻ x in Ioo (0 : ℝ) s, F (x,s) := by
  rw [← lintegral_indicator
    physical_null_triangle_measurable]

  rw [Measure.volume_eq_prod]

  rw [lintegral_prod_symm _
    (hF.indicator
      physical_null_triangle_measurable).aemeasurable]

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
      rw [physical_triangle_fibers]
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
      rw [physical_triangle_fibers] at hx
      exact hs hx.1

    simp only [Set.indicator_of_notMem (hz _)]
    simp

theorem physical_ordered_inner_fibers
    (x s : ℝ)
    (hs : s ∈ Ioo (0 : ℝ) 1) :
    (∫⁻ w in triangle,
      orderedDotDensity (x,s) w) =
      ∫⁻ q in Ioo (0 : ℝ) s,
        ∫⁻ p in Ioo (0 : ℝ) q,
          symmetricDotDensity (x,s) (p,q) := by

  have hm :
      Measurable
        (fun w : ℝ × ℝ =>
          orderedDotDensity (x,s) w) := by
    have hpair :
        Measurable
          (fun w : ℝ × ℝ => ((x,s),w)) := by
      fun_prop
    exact orderedDotDensity_measurable.comp hpair

  rw [physical_triangle_iterated_lintegral _ hm]

  rw [← lintegral_indicator
    (s := Ioo (0 : ℝ) 1) measurableSet_Ioo]

  rw [← lintegral_indicator
    (s := Ioo (0 : ℝ) s) measurableSet_Ioo]

  apply lintegral_congr
  intro q

  by_cases hq : q ∈ Ioo (0 : ℝ) 1

  · rw [Set.indicator_of_mem hq]
    by_cases hqs : q < s

    · have hq' : q ∈ Ioo (0 : ℝ) s :=
        ⟨hq.1,hqs⟩

      rw [Set.indicator_of_mem hq']
      apply setLIntegral_congr_fun measurableSet_Ioo
      intro p hp
      simp [orderedDotDensity,hqs]

    · have hq' : q ∉ Ioo (0 : ℝ) s :=
        fun h => hqs h.2

      rw [Set.indicator_of_notMem hq']
      simp [orderedDotDensity,hqs]

  · have hq' : q ∉ Ioo (0 : ℝ) s := by
      intro h
      exact hq ⟨h.1,lt_trans h.2 hs.2⟩

    rw [Set.indicator_of_notMem hq,
        Set.indicator_of_notMem hq']

theorem spacelikeMoment_radial_fibers :
    Chronos.FourEvent.spacelikeMoment =
      2 * (∫⁻ s in Ioo (0 : ℝ) 1,
        ∫⁻ x in Ioo (0 : ℝ) s,
          ∫⁻ q in Ioo (0 : ℝ) s,
            ∫⁻ p in Ioo (0 : ℝ) q,
              symmetricDotDensity (x,s) (p,q)) := by
  rw [spacelikeMoment_ordered_dot]

  have hm :
      Measurable
        (fun z : ℝ × ℝ =>
          ∫⁻ w in triangle, orderedDotDensity z w) :=
    orderedDotDensity_measurable.lintegral_prod_right

  rw [physical_triangle_iterated_lintegral _ hm]

  apply congrArg (fun x : ℝ≥0∞ => 2*x)
  apply setLIntegral_congr_fun measurableSet_Ioo

  intro s hs
  dsimp only

  apply setLIntegral_congr_fun measurableSet_Ioo

  intro x hx
  dsimp only

  exact physical_ordered_inner_fibers x s hs

noncomputable def normalizedRadialMass : ℝ≥0∞ :=
  ∫⁻ u in Ioo (0 : ℝ) 1,
    ∫⁻ q in Ioo (0 : ℝ) 1,
      ∫⁻ p in Ioo (0 : ℝ) q,
        symmetricDotDensity (u,1) (p,q)

theorem physical_radial_scale_jacobian
    (s : ℝ)
    (hs : 0 < s) :
    ENNReal.ofReal (s^3) =
      ENNReal.ofReal s *
      ENNReal.ofReal s *
      ENNReal.ofReal s := by
  rw [← ENNReal.ofReal_mul hs.le]
  rw [← ENNReal.ofReal_mul (mul_nonneg hs.le hs.le)]
  congr 1
  ring

theorem physical_radial_fiber_scale
    (s : ℝ)
    (hs : 0 < s) :
    (∫⁻ x in Ioo (0 : ℝ) s,
      ∫⁻ q in Ioo (0 : ℝ) s,
        ∫⁻ p in Ioo (0 : ℝ) q,
          symmetricDotDensity (x,s) (p,q)) =
      ENNReal.ofReal (s^15) *
        normalizedRadialMass := by

  rw [physical_positive_scale_lintegral s hs]

  have htransport :
      (∫⁻ u in Ioo (0 : ℝ) 1,
        ENNReal.ofReal s *
          (∫⁻ q in Ioo (0 : ℝ) s,
            ∫⁻ p in Ioo (0 : ℝ) q,
              symmetricDotDensity (s*u,s) (p,q))) =
      (∫⁻ u in Ioo (0 : ℝ) 1,
        ENNReal.ofReal s *
          (∫⁻ q in Ioo (0 : ℝ) 1,
            ENNReal.ofReal s *
              (∫⁻ p in Ioo (0 : ℝ) q,
                ENNReal.ofReal s *
                  (ENNReal.ofReal (s^12) *
                    symmetricDotDensity (u,1) (p,q))))) := by

    apply setLIntegral_congr_fun measurableSet_Ioo
    intro u hu
    dsimp only
    apply congrArg
      (fun x : ℝ≥0∞ => ENNReal.ofReal s*x)

    rw [physical_positive_scale_lintegral s hs]

    apply setLIntegral_congr_fun measurableSet_Ioo
    intro q hq
    dsimp only
    apply congrArg
      (fun x : ℝ≥0∞ => ENNReal.ofReal s*x)

    have H :=
      physical_positive_interval_scale
        s 0 q hs
        (fun p =>
          symmetricDotDensity (s*u,s) (p,s*q))

    simp only [mul_zero] at H
    rw [H]

    rw [← lintegral_const_mul'
      (ENNReal.ofReal s) _ (by simp)]

    apply setLIntegral_congr_fun measurableSet_Ioo
    intro p hp
    dsimp only

    have hz : 0 < u*(1 : ℝ) := by
      simpa using hu.1

    have hw : 0 < p*q :=
      mul_pos hp.1 hq.1

    have hhom :=
      symmetricDotDensity_scale
        s (u,1) (p,q) hs hz hw

    simp only [scaledNull,mul_one] at hhom
    rw [hhom]

  rw [htransport]

  simp_rw [
    lintegral_const_mul'
      (ENNReal.ofReal s) _ (by simp),
    lintegral_const_mul'
      (ENNReal.ofReal (s^12)) _ (by simp)]

  unfold normalizedRadialMass

  rw [← physical_radial_scale_degree s hs,
      physical_radial_scale_jacobian s hs]

  ac_rfl

theorem spacelikeMoment_global_scale_integrated :
    Chronos.FourEvent.spacelikeMoment =
      2 * ENNReal.ofReal (1/16 : ℝ) *
        normalizedRadialMass := by

  rw [spacelikeMoment_radial_fibers]

  have he :
      (∫⁻ s in Ioo (0 : ℝ) 1,
        ∫⁻ x in Ioo (0 : ℝ) s,
          ∫⁻ q in Ioo (0 : ℝ) s,
            ∫⁻ p in Ioo (0 : ℝ) q,
              symmetricDotDensity (x,s) (p,q)) =
      (∫⁻ s in Ioo (0 : ℝ) 1,
        ENNReal.ofReal (s^15) *
          normalizedRadialMass) := by
    apply setLIntegral_congr_fun measurableSet_Ioo
    intro s hs
    exact physical_radial_fiber_scale s hs.1

  rw [he]

  have hm :
      Measurable
        (fun s : ℝ => ENNReal.ofReal (s^15)) := by
    fun_prop

  rw [lintegral_mul_const _ hm,
      physical_global_scale_mass]

  rw [mul_assoc]

end ChronosAnalytic

#print axioms ChronosAnalytic.physical_triangle_fibers
#print axioms ChronosAnalytic.physical_triangle_iterated_lintegral
#print axioms ChronosAnalytic.physical_ordered_inner_fibers
#print axioms ChronosAnalytic.spacelikeMoment_radial_fibers
#print axioms ChronosAnalytic.physical_radial_scale_jacobian
#print axioms ChronosAnalytic.physical_radial_fiber_scale
#print axioms ChronosAnalytic.spacelikeMoment_global_scale_integrated

