import PhysicalNDomainAssembly
import Mathlib.Tactic

open MeasureTheory Set
open scoped ENNReal

namespace ChronosFinite

open Chronos.FourEvent
open Chronos.NullCoordinates

noncomputable section

set_option maxHeartbeats 8000000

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


private theorem partial_fiber_reduction
    (c d : ℝ)
    (hc : c ∈ Ioo (0 : ℝ) d)
    (hd : d ∈ Ioo (0 : ℝ) 1) :

    (∫⁻ w in triangle, nPartialPart ((c,d),w)) =
      ∫⁻ b in Ioo c d,
        ∫⁻ a in Ioo (0 : ℝ) c,
          ENNReal.ofReal (144*nPartialPolynomial a b c d) := by

  classical

  have hm :
      Measurable (fun w : Plane => nPartialPart ((c,d),w)) :=
    physical_n_partial_part_measurable.comp
      (measurable_const.prodMk measurable_id)

  rw [n_triangle_iterated _ hm]

  have hL :
      (∫⁻ b in Ioo (0 : ℝ) 1,
        ∫⁻ a in Ioo (0 : ℝ) b,
          nPartialPart ((c,d),(a,b))) =
      ∫⁻ b,
        (Ioo (0 : ℝ) 1).indicator
          (fun b =>
            ∫⁻ a in Ioo (0 : ℝ) b,
              nPartialPart ((c,d),(a,b))) b := by
    rw [lintegral_indicator measurableSet_Ioo]

  have hR :
      (∫⁻ b in Ioo c d,
        ∫⁻ a in Ioo (0 : ℝ) c,
          ENNReal.ofReal (144*nPartialPolynomial a b c d)) =
      ∫⁻ b,
        (Ioo c d).indicator
          (fun b =>
            ∫⁻ a in Ioo (0 : ℝ) c,
              ENNReal.ofReal
                (144*nPartialPolynomial a b c d)) b := by
    rw [lintegral_indicator measurableSet_Ioo]

  rw [hL,hR]

  apply lintegral_congr
  intro b

  by_cases hb : b ∈ Ioo c d

  · have hb1 : b ∈ Ioo (0 : ℝ) 1 :=
      ⟨lt_trans hc.1 hb.1,lt_trans hb.2 hd.2⟩

    rw [Set.indicator_of_mem hb1,
      Set.indicator_of_mem hb]

    have hLA :
        (∫⁻ a in Ioo (0 : ℝ) b,
          nPartialPart ((c,d),(a,b))) =
        ∫⁻ a,
          (Ioo (0 : ℝ) b).indicator
            (fun a => nPartialPart ((c,d),(a,b))) a := by
      rw [lintegral_indicator measurableSet_Ioo]

    have hRA :
        (∫⁻ a in Ioo (0 : ℝ) c,
          ENNReal.ofReal (144*nPartialPolynomial a b c d)) =
        ∫⁻ a,
          (Ioo (0 : ℝ) c).indicator
            (fun a =>
              ENNReal.ofReal
                (144*nPartialPolynomial a b c d)) a := by
      rw [lintegral_indicator measurableSet_Ioo]

    rw [hLA,hRA]

    apply lintegral_congr
    intro a

    by_cases ha : a ∈ Ioo (0 : ℝ) c

    · have hab : a ∈ Ioo (0 : ℝ) b :=
        ⟨ha.1,lt_trans ha.2 hb.1⟩

      rw [Set.indicator_of_mem hab,
        Set.indicator_of_mem ha]

      have hp : c < b ∧ a < c ∧ b < d :=
        ⟨hb.1,ha.2,hb.2⟩

      change nPartialPart ((c,d),(a,b)) = _
      unfold nPartialPart
      exact if_pos hp

    · rw [Set.indicator_of_notMem ha]

      by_cases hab : a ∈ Ioo (0 : ℝ) b

      · rw [Set.indicator_of_mem hab]

        have hn : ¬ (c < b ∧ a < c ∧ b < d) :=
          fun h => ha ⟨hab.1,h.2.1⟩

        change nPartialPart ((c,d),(a,b)) = 0
        unfold nPartialPart
        exact if_neg hn

      · rw [Set.indicator_of_notMem hab]

  · rw [Set.indicator_of_notMem hb]

    by_cases hb1 : b ∈ Ioo (0 : ℝ) 1

    · rw [Set.indicator_of_mem hb1]

      calc
        _ = ∫⁻ a in Ioo (0 : ℝ) b, (0 : ℝ≥0∞) := by
          apply lintegral_congr
          intro a

          have hn : ¬ (c < b ∧ a < c ∧ b < d) :=
            fun h => hb ⟨h.1,h.2.2⟩

          change nPartialPart ((c,d),(a,b)) = 0
          unfold nPartialPart
          exact if_neg hn
        _ = 0 := lintegral_zero

    · rw [Set.indicator_of_notMem hb1]


private theorem ordered_pair_integral_swap
    (d : ℝ)
    (F : Plane → ℝ≥0∞)
    (hF : Measurable F) :

    (∫⁻ c in Ioo (0 : ℝ) d,
      ∫⁻ b in Ioo c d, F (c,b)) =
      ∫⁻ b in Ioo (0 : ℝ) d,
        ∫⁻ c in Ioo (0 : ℝ) b, F (c,b) := by

  classical

  let S : Set Plane :=
    {p | 0 < p.1 ∧ p.1 < p.2 ∧ p.2 < d}

  have hs : MeasurableSet S := by

    have h1 :
        IsOpen {p : Plane | 0 < p.1} :=
      isOpen_lt continuous_const continuous_fst

    have h2 :
        IsOpen {p : Plane | p.1 < p.2} :=
      isOpen_lt continuous_fst continuous_snd

    have h3 :
        IsOpen {p : Plane | p.2 < d} :=
      isOpen_lt continuous_snd continuous_const

    exact (h1.inter (h2.inter h3)).measurableSet

  let H : Plane → ℝ≥0∞ := S.indicator F

  have hH : Measurable H := hF.indicator hs

  have hleft :
      (∫⁻ p, H p
        ∂((volume : Measure ℝ).prod
          (volume : Measure ℝ))) =
      ∫⁻ c in Ioo (0 : ℝ) d,
        ∫⁻ b in Ioo c d, F (c,b) := by

    rw [lintegral_prod _ hH.aemeasurable]
    rw [← lintegral_indicator measurableSet_Ioo]

    apply lintegral_congr
    intro c

    by_cases hc : c ∈ Ioo (0 : ℝ) d

    · rw [Set.indicator_of_mem hc]
      rw [← lintegral_indicator measurableSet_Ioo]

      apply lintegral_congr
      intro b

      by_cases hb : b ∈ Ioo c d

      · have hp : (c,b) ∈ S :=
          ⟨hc.1,hb.1,hb.2⟩

        change S.indicator F (c,b) = _
        rw [Set.indicator_of_mem hp,
          Set.indicator_of_mem hb]

      · have hn : (c,b) ∉ S :=
          fun h => hb ⟨h.2.1,h.2.2⟩

        change S.indicator F (c,b) = _
        rw [Set.indicator_of_notMem hn,
          Set.indicator_of_notMem hb]

    · rw [Set.indicator_of_notMem hc]

      have hn : ∀ b : ℝ, (c,b) ∉ S := by
        intro b h
        exact hc ⟨h.1,lt_trans h.2.1 h.2.2⟩

      simp only [H,
        Set.indicator_of_notMem (hn _),
        lintegral_zero]

  have hright :
      (∫⁻ p, H p
        ∂((volume : Measure ℝ).prod
          (volume : Measure ℝ))) =
      ∫⁻ b in Ioo (0 : ℝ) d,
        ∫⁻ c in Ioo (0 : ℝ) b, F (c,b) := by

    rw [lintegral_prod_symm _ hH.aemeasurable]
    rw [← lintegral_indicator measurableSet_Ioo]

    apply lintegral_congr
    intro b

    by_cases hb : b ∈ Ioo (0 : ℝ) d

    · rw [Set.indicator_of_mem hb]
      rw [← lintegral_indicator measurableSet_Ioo]

      apply lintegral_congr
      intro c

      by_cases hc : c ∈ Ioo (0 : ℝ) b

      · have hp : (c,b) ∈ S :=
          ⟨hc.1,hc.2,hb.2⟩

        change S.indicator F (c,b) = _
        rw [Set.indicator_of_mem hp,
          Set.indicator_of_mem hc]

      · have hn : (c,b) ∉ S :=
          fun h => hc ⟨h.1,h.2.1⟩

        change S.indicator F (c,b) = _
        rw [Set.indicator_of_notMem hn,
          Set.indicator_of_notMem hc]

    · rw [Set.indicator_of_notMem hb]

      have hn : ∀ c : ℝ, (c,b) ∉ S := by
        intro c h
        exact hb ⟨lt_trans h.1 h.2.1,h.2.2⟩

      simp only [H,
        Set.indicator_of_notMem (hn _),
        lintegral_zero]

  exact hleft.symm.trans hright


private theorem partial_inner_measurable (d : ℝ) :
    Measurable
      (fun p : Plane =>
        ∫⁻ a in Ioo (0 : ℝ) p.1,
          ENNReal.ofReal
            (144*nPartialPolynomial a p.2 p.1 d)) := by

  classical

  let K : Plane × ℝ → ℝ≥0∞ :=
    fun p =>
      if 0 < p.2 ∧ p.2 < p.1.1 then
        ENNReal.ofReal
          (144*nPartialPolynomial
            p.2 p.1.2 p.1.1 d)
      else 0

  have hK : Measurable K := by

    have h1 :
        Continuous (fun p : Plane × ℝ => p.2) :=
      continuous_snd

    have h2 :
        Continuous (fun p : Plane × ℝ => p.1.1) :=
      continuous_fst.comp continuous_fst

    have hs :
        MeasurableSet
          {p : Plane × ℝ |
            0 < p.2 ∧ p.2 < p.1.1} :=
      ((isOpen_lt continuous_const h1).inter
        (isOpen_lt h1 h2)).measurableSet

    unfold K
    apply Measurable.ite hs _ measurable_const
    unfold nPartialPolynomial
    fun_prop

  have he :
      (fun p : Plane =>
        ∫⁻ a in Ioo (0 : ℝ) p.1,
          ENNReal.ofReal
            (144*nPartialPolynomial a p.2 p.1 d)) =
      fun p : Plane => ∫⁻ a, K (p,a) := by

    funext p

    rw [← lintegral_indicator measurableSet_Ioo]

    apply lintegral_congr
    intro a

    by_cases ha : a ∈ Ioo (0 : ℝ) p.1

    · have h : 0 < a ∧ a < p.1 := ha

      rw [Set.indicator_of_mem ha]

      change _ =
        (if 0 < a ∧ a < p.1 then
          ENNReal.ofReal
            (144*nPartialPolynomial a p.2 p.1 d)
        else 0)

      rw [if_pos h]

    · have h : ¬ (0 < a ∧ a < p.1) := ha

      rw [Set.indicator_of_notMem ha]

      change 0 =
        (if 0 < a ∧ a < p.1 then
          ENNReal.ofReal
            (144*nPartialPolynomial a p.2 p.1 d)
        else 0)

      rw [if_neg h]

  rw [he]

  exact Measurable.lintegral_prod_right' hK


theorem physical_n_partial_ordered_domain :

    (∫⁻ z in triangle,
      ∫⁻ w in triangle, nPartialPart (z,w)) =

      ∫⁻ d in Ioo (0 : ℝ) 1,
        ∫⁻ b in Ioo (0 : ℝ) d,
          ∫⁻ c in Ioo (0 : ℝ) b,
            ∫⁻ a in Ioo (0 : ℝ) c,
              ENNReal.ofReal
                (144*nPartialPolynomial a b c d) := by

  have hm :
      Measurable
        (fun z : Plane =>
          ∫⁻ w in triangle, nPartialPart (z,w)) :=
    Measurable.lintegral_prod_right'
      (ν := (volume : Measure Plane).restrict triangle)
      physical_n_partial_part_measurable

  rw [n_triangle_iterated _ hm]

  apply setLIntegral_congr_fun measurableSet_Ioo
  intro d hd

  change
    (∫⁻ c in Ioo (0 : ℝ) d,
      ∫⁻ w in triangle, nPartialPart ((c,d),w)) = _

  have hstep :
      (∫⁻ c in Ioo (0 : ℝ) d,
        ∫⁻ w in triangle, nPartialPart ((c,d),w)) =
      ∫⁻ c in Ioo (0 : ℝ) d,
        ∫⁻ b in Ioo c d,
          ∫⁻ a in Ioo (0 : ℝ) c,
            ENNReal.ofReal
              (144*nPartialPolynomial a b c d) := by

    apply setLIntegral_congr_fun measurableSet_Ioo
    intro c hc

    exact partial_fiber_reduction c d hc hd

  rw [hstep]

  exact ordered_pair_integral_swap d
    (fun p : Plane =>
      ∫⁻ a in Ioo (0 : ℝ) p.1,
        ENNReal.ofReal
          (144*nPartialPolynomial a p.2 p.1 d))
    (partial_inner_measurable d)

end
end ChronosFinite

#print axioms ChronosFinite.physical_n_partial_ordered_domain
