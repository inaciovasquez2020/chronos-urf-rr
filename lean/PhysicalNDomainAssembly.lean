import PhysicalNJointTransport
import Mathlib.Tactic

open MeasureTheory Set
open scoped ENNReal

namespace ChronosFinite

open Chronos.FourEvent
open Chronos.NullCoordinates

noncomputable section

set_option maxHeartbeats 8000000

def nFullPolynomial
    (a b c d : ℝ) : ℝ :=
  (1-a)^2*(1-b)^2*c^2*d^2*
    (b-a)^2*(d-c)^2

def nPartialPolynomial
    (a b c d : ℝ) : ℝ :=
  (1-a)^2*(1-b)^2*c^2*d^2*
    (b-a)*(d-c)*(c-a)*(d-b)

def nFullPart
    (p : Plane × Plane) : ℝ≥0∞ :=
  if p.2.2 ≤ p.1.1 then
    ENNReal.ofReal
      (144*nFullPolynomial
        p.2.1 p.2.2 p.1.1 p.1.2)
  else 0

def nPartialPart
    (p : Plane × Plane) : ℝ≥0∞ :=
  if p.1.1 < p.2.2 ∧
      p.2.1 < p.1.1 ∧
      p.2.2 < p.1.2 then
    ENNReal.ofReal
      (144*nPartialPolynomial
        p.2.1 p.2.2 p.1.1 p.1.2)
  else 0

theorem physical_n_full_part_measurable :
    Measurable nFullPart := by

  have h₁ :
      Continuous
        (fun p : Plane × Plane => p.2.2) := by
    fun_prop

  have h₂ :
      Continuous
        (fun p : Plane × Plane => p.1.1) := by
    fun_prop

  have hs :
      MeasurableSet
        {p : Plane × Plane |
          p.2.2 ≤ p.1.1} :=
    (isClosed_le h₁ h₂).measurableSet

  unfold nFullPart

  apply Measurable.ite hs _ measurable_const

  unfold nFullPolynomial

  fun_prop

theorem physical_n_partial_part_measurable :
    Measurable nPartialPart := by

  have h₁ :
      Continuous
        (fun p : Plane × Plane => p.1.1) := by
    fun_prop

  have h₂ :
      Continuous
        (fun p : Plane × Plane => p.2.2) := by
    fun_prop

  have h₃ :
      Continuous
        (fun p : Plane × Plane => p.2.1) := by
    fun_prop

  have h₄ :
      Continuous
        (fun p : Plane × Plane => p.1.2) := by
    fun_prop

  have hs :
      MeasurableSet
        {p : Plane × Plane |
          p.1.1 < p.2.2 ∧
          p.2.1 < p.1.1 ∧
          p.2.2 < p.1.2} :=
    ((isOpen_lt h₁ h₂).inter
      ((isOpen_lt h₃ h₁).inter
        (isOpen_lt h₂ h₄))).measurableSet

  unfold nPartialPart

  apply Measurable.ite hs _ measurable_const

  unfold nPartialPolynomial

  fun_prop

theorem physical_n_weighted_domain_partition
    (z w : Plane)
    (hz : z ∈ triangle)
    (hw : w ∈ triangle) :
    ENNReal.ofReal (12*(z.2-z.1)^2) *
      (ENNReal.ofReal (12*(w.2-w.1)^2) *
        (nNullWeight z w *
          nAngularFraction
            w.1 w.2 z.1 z.2)) =
      nFullPart (z,w) +
        nPartialPart (z,w) := by

  classical

  have hzlt : z.1 < z.2 := hz.2.1
  have hwlt : w.1 < w.2 := hw.2.1

  have hz0 :
      0 < z.2-z.1 :=
    sub_pos.mpr hzlt

  have hw0 :
      0 < w.2-w.1 :=
    sub_pos.mpr hwlt

  have hzρ :
      0 ≤ 12*(z.2-z.1)^2 := by
    positivity

  have hwρ :
      0 ≤ 12*(w.2-w.1)^2 := by
    positivity

  by_cases hfull : w.2 ≤ z.1

  · have ha : w.1 < z.1 :=
      lt_of_lt_of_le hwlt hfull

    have hb : w.2 < z.2 :=
      lt_of_le_of_lt hfull hzlt

    have hpartial :
        ¬ (z.1 < w.2 ∧
          w.1 < z.1 ∧
          w.2 < z.2) :=
      fun h => (not_lt_of_ge hfull) h.1

    unfold nFullPart nPartialPart
      nNullWeight nAngularFraction

    simp only [if_pos hfull,
      if_pos (And.intro ha hb),
      if_neg hpartial,
      mul_one,add_zero]

    rw [← ENNReal.ofReal_mul
          (sq_nonneg
            ((1-w.1)*(1-w.2))),
        ← ENNReal.ofReal_mul hwρ,
        ← ENNReal.ofReal_mul hzρ]

    congr 1

    unfold nFullPolynomial

    ring

  · have hcb : z.1 < w.2 :=
      lt_of_not_ge hfull

    by_cases hpartial :
        w.1 < z.1 ∧ w.2 < z.2

    · have hp :
          z.1 < w.2 ∧
            w.1 < z.1 ∧
            w.2 < z.2 :=
        ⟨hcb,hpartial.1,hpartial.2⟩

      unfold nFullPart nPartialPart
        nNullWeight nAngularFraction

      simp only [if_neg hfull,
        if_pos hpartial,
        if_pos hp,zero_add]

      rw [← ENNReal.ofReal_mul
            (sq_nonneg
              ((1-w.1)*(1-w.2))),
          ← ENNReal.ofReal_mul
            (show 0 ≤
              ((1-w.1)*(1-w.2))^2 *
                (z.1*z.2)^2 by positivity),
          ← ENNReal.ofReal_mul hwρ,
          ← ENNReal.ofReal_mul hzρ]

      congr 1

      unfold nPartialPolynomial

      field_simp [ne_of_gt hz0,ne_of_gt hw0] <;> ring

    · have hp :
          ¬ (z.1 < w.2 ∧
            w.1 < z.1 ∧
            w.2 < z.2) :=
        fun h => hpartial h.2

      unfold nFullPart nPartialPart
        nNullWeight nAngularFraction

      simp only [if_neg hfull,
        if_neg hpartial,if_neg hp,
        mul_zero,zero_add]

theorem physical_n_split_null_integral :
    ENNReal.ofReal
      (physicalLabeledExpectation physicalNEdges) =
      (∫⁻ z in triangle,
        ∫⁻ w in triangle,
          nFullPart (z,w)) +
      (∫⁻ z in triangle,
        ∫⁻ w in triangle,
          nPartialPart (z,w)) := by

  rw [physical_n_joint_null_integral]

  have he :
      (∫⁻ z in triangle,
        ENNReal.ofReal
          (12*(z.2-z.1)^2) *
          (∫⁻ w in triangle,
            ENNReal.ofReal
              (12*(w.2-w.1)^2) *
              (nNullWeight z w *
                nAngularFraction
                  w.1 w.2 z.1 z.2))) =
      ∫⁻ z in triangle,
        ∫⁻ w in triangle,
          (nFullPart (z,w)+
            nPartialPart (z,w)) := by

    apply setLIntegral_congr_fun
      triangle_measurable

    intro z hz

    change
      ENNReal.ofReal (12*(z.2-z.1)^2) *
        (∫⁻ w in triangle,
          ENNReal.ofReal
            (12*(w.2-w.1)^2) *
            (nNullWeight z w *
              nAngularFraction
                w.1 w.2 z.1 z.2)) =
        _

    rw [← lintegral_const_mul' _ _
      ENNReal.ofReal_ne_top]

    apply setLIntegral_congr_fun
      triangle_measurable

    intro w hw

    exact physical_n_weighted_domain_partition
      z w hz hw

  rw [he]

  have hf :
      Measurable
        (fun z : Plane =>
          ∫⁻ w in triangle, nFullPart (z,w)) :=
    Measurable.lintegral_prod_right'
      (ν := (volume : Measure Plane).restrict
        triangle)
      physical_n_full_part_measurable

  have hi :
      ∀ z : Plane,
        (∫⁻ w in triangle,
          nFullPart (z,w) +
            nPartialPart (z,w)) =
        (∫⁻ w in triangle,
          nFullPart (z,w)) +
        (∫⁻ w in triangle,
          nPartialPart (z,w)) := by

    intro z

    have hm :
        Measurable
          (fun w : Plane =>
            nFullPart (z,w)) :=
      physical_n_full_part_measurable.comp
        (measurable_const.prodMk measurable_id)

    exact lintegral_add_left hm _

  simp_rw [hi]

  exact lintegral_add_left hf _

private theorem n_triangle_fibers :
    triangle =
      {z : Plane |
        z.2 ∈ Ioo (0 : ℝ) 1 ∧
        z.1 ∈ Ioo (0 : ℝ) z.2} := by

  ext z

  simp only [triangle,mem_setOf_eq,mem_Ioo]

  constructor

  · rintro ⟨ha,hab,hb⟩
    exact ⟨⟨lt_trans ha hab,hb⟩,⟨ha,hab⟩⟩

  · rintro ⟨⟨_,hb⟩,ha,hab⟩
    exact ⟨ha,hab,hb⟩

private theorem n_triangle_iterated
    (F : Plane → ℝ≥0∞)
    (hF : Measurable F) :
    (∫⁻ z in triangle,F z) =
      ∫⁻ b in Ioo (0 : ℝ) 1,
        ∫⁻ a in Ioo (0 : ℝ) b,F (a,b) := by

  rw [← lintegral_indicator
    triangle_measurable]

  rw [Measure.volume_eq_prod]

  rw [lintegral_prod_symm _
    (hF.indicator
      triangle_measurable).aemeasurable]

  rw [← lintegral_indicator measurableSet_Ioo]

  apply lintegral_congr

  intro b

  by_cases hb : b ∈ Ioo (0 : ℝ) 1

  · rw [Set.indicator_of_mem hb]

    rw [← lintegral_indicator measurableSet_Ioo]

    apply lintegral_congr

    intro a

    have he :
        (a,b) ∈ triangle ↔
          a ∈ Ioo (0 : ℝ) b := by
      rw [n_triangle_fibers]
      change
        (b ∈ Ioo (0 : ℝ) 1 ∧
          a ∈ Ioo (0 : ℝ) b) ↔
        a ∈ Ioo (0 : ℝ) b

      exact ⟨fun h => h.2,
        fun h => ⟨hb,h⟩⟩

    by_cases ha : a ∈ Ioo (0 : ℝ) b

    · rw [Set.indicator_of_mem (he.mpr ha),
        Set.indicator_of_mem ha]

    · have hn : (a,b) ∉ triangle :=
        fun h => ha (he.mp h)

      rw [Set.indicator_of_notMem hn,
        Set.indicator_of_notMem ha]

  · rw [Set.indicator_of_notMem hb]

    have hn :
        ∀ a : ℝ, (a,b) ∉ triangle := by

      intro a ha

      rw [n_triangle_fibers] at ha

      exact hb ha.1

    simp only [Set.indicator_of_notMem (hn _)]

    simp

theorem physical_n_full_ordered_domain :
    (∫⁻ z in triangle,
      ∫⁻ w in triangle,
        nFullPart (z,w)) =
      ∫⁻ d in Ioo (0 : ℝ) 1,
        ∫⁻ c in Ioo (0 : ℝ) d,
          ∫⁻ b in Ioo (0 : ℝ) c,
            ∫⁻ a in Ioo (0 : ℝ) b,
              ENNReal.ofReal
                (144*nFullPolynomial a b c d) := by

  have hm :
      Measurable
        (fun z : Plane =>
          ∫⁻ w in triangle,nFullPart (z,w)) :=
    Measurable.lintegral_prod_right'
      (ν := (volume : Measure Plane).restrict
        triangle)
      physical_n_full_part_measurable

  rw [n_triangle_iterated _ hm]

  apply setLIntegral_congr_fun measurableSet_Ioo

  intro d hd

  apply setLIntegral_congr_fun measurableSet_Ioo

  intro c hc

  have hcd : c < d := hc.2
  have hc1 : c < 1 := lt_trans hcd hd.2

  have hm' :
      Measurable
        (fun w : Plane =>
          nFullPart ((c,d),w)) :=
    physical_n_full_part_measurable.comp
      (measurable_const.prodMk measurable_id)

  change
    (∫⁻ w in triangle,nFullPart ((c,d),w)) = _

  rw [n_triangle_iterated _ hm']

  change
    (∫⁻ b in Ioo (0 : ℝ) 1,
      ∫⁻ a in Ioo (0 : ℝ) b,
        nFullPart ((c,d),(a,b))) =
    (∫⁻ b in Ioo (0 : ℝ) c,
      ∫⁻ a in Ioo (0 : ℝ) b,
        ENNReal.ofReal (144*nFullPolynomial a b c d))
  have hrestrict :
      (volume : Measure ℝ).restrict (Ioo (0 : ℝ) c) =
        (volume : Measure ℝ).restrict (Ioc (0 : ℝ) c) := by
    rw [restrict_Ioo_eq_restrict_Ioc]
  rw [hrestrict]

  rw [← lintegral_indicator measurableSet_Ioo,
    ← lintegral_indicator measurableSet_Ioc]

  apply lintegral_congr

  intro b

  by_cases hb : b ∈ Ioc (0 : ℝ) c

  · have hb1 : b ∈ Ioo (0 : ℝ) 1 :=
      ⟨hb.1,lt_of_le_of_lt hb.2 hc1⟩

    rw [Set.indicator_of_mem hb1,
      Set.indicator_of_mem hb]

    apply setLIntegral_congr_fun
      measurableSet_Ioo

    intro a ha

    change
      nFullPart ((c,d),(a,b)) =
        ENNReal.ofReal
          (144*nFullPolynomial a b c d)

    unfold nFullPart

    exact if_pos hb.2

  · rw [Set.indicator_of_notMem hb]

    by_cases hb1 : b ∈ Ioo (0 : ℝ) 1

    · rw [Set.indicator_of_mem hb1]

      have hn : ¬ b ≤ c :=
        fun h => hb ⟨hb1.1,h⟩

      simp [nFullPart,hn]

    · rw [Set.indicator_of_notMem hb1]

end
end ChronosFinite

#print axioms ChronosFinite.physical_n_full_part_measurable
#print axioms ChronosFinite.physical_n_partial_part_measurable
#print axioms ChronosFinite.physical_n_weighted_domain_partition
#print axioms ChronosFinite.physical_n_split_null_integral
#print axioms ChronosFinite.physical_n_full_ordered_domain
