import PhysicalReducedMass
import Mathlib.Tactic
import Mathlib.Topology.Order.IntermediateValue

open MeasureTheory Set
open scoped ENNReal

namespace ChronosAnalytic

noncomputable def reducedAngularLimit
    (u v q : ℝ) : ℝ :=
  min 1 (q*v/u)

noncomputable def reducedAngularCutoff
    (u v q : ℝ) : ℝ :=
  (u+q^2*v)/2

noncomputable def reducedSupportLower
    (u v q : ℝ) : ℝ :=
  max
    (invariantDotLower (u,1) (q*v,q))
    (reducedAngularCutoff u v q)

theorem reduced_angular_endpoint_upper
    (u v q : ℝ)
    (hv : 0 < v) :
    reducedDotParameter u v q v =
      invariantDotUpper (u,1) (q*v,q) := by
  unfold reducedDotParameter invariantDotUpper
  dsimp only
  field_simp [hv.ne'] <;> ring

theorem reduced_angular_endpoint_lower
    (u v q : ℝ)
    (hu : 0 < u)
    (hv : 0 < v)
    (hq : 0 < q)
    (hq1 : q < 1) :
    reducedDotParameter u v q
      (reducedAngularLimit u v q) =
      reducedSupportLower u v q := by

  have he :
      reducedAngularCutoff u v q -
        invariantDotLower (u,1) (q*v,q) =
      (1-q)*(u-q*v)/2 := by
    unfold reducedAngularCutoff invariantDotLower
    dsimp only
    ring

  unfold reducedAngularLimit reducedSupportLower

  by_cases h : 1 ≤ q*v/u

  · have huq : u ≤ q*v := by
      have H := (le_div_iff₀ hu).1 h
      simpa using H

    have hc :
        reducedAngularCutoff u v q ≤
          invariantDotLower (u,1) (q*v,q) := by
      have H :=
        mul_nonneg (sub_nonneg.mpr hq1.le)
          (sub_nonneg.mpr huq)
      nlinarith only [he,H]

    rw [min_eq_left h,max_eq_left hc]
    unfold reducedDotParameter invariantDotLower
    dsimp only
    ring

  · have huq : q*v ≤ u := by
      have H :=
        (div_le_iff₀ hu).1 (le_of_not_ge h)
      simpa using H

    have hc :
        invariantDotLower (u,1) (q*v,q) ≤
          reducedAngularCutoff u v q := by
      have H :=
        mul_nonneg (sub_nonneg.mpr hq1.le)
          (sub_nonneg.mpr huq)
      nlinarith only [he,H]

    rw [min_eq_right (le_of_not_ge h),
        max_eq_right hc]

    unfold reducedDotParameter reducedAngularCutoff
    field_simp [hu.ne',hv.ne',hq.ne'] <;> ring

theorem reduced_angular_strictAntiOn
    (u v q : ℝ)
    (hu : 0 < u)
    (hv : 0 < v)
    (hq : 0 < q)
    (hq1 : q < 1) :
    StrictAntiOn
      (reducedDotParameter u v q)
      (Icc v (reducedAngularLimit u v q)) := by

  intro x hx y hy hxy

  have hxpos : 0 < x := lt_of_lt_of_le hv hx.1
  have hypos : 0 < y := lt_of_lt_of_le hv hy.1

  have hx1 : x ≤ 1 :=
    le_trans hx.2 (min_le_left _ _)

  have hyq : y ≤ q*v/u :=
    le_trans hy.2 (min_le_right _ _)

  have huy : u*y ≤ q*v := by
    have H := (le_div_iff₀ hu).1 hyq
    simpa [mul_comm] using H

  have huv : u*x*y < v := by
    calc
      u*x*y = (u*y)*x := by ring
      _ ≤ (u*y)*1 :=
        mul_le_mul_of_nonneg_left hx1
          (mul_nonneg hu.le hypos.le)
      _ = u*y := by ring
      _ ≤ q*v := huy
      _ < v := by
        simpa using mul_lt_mul_of_pos_right hq1 hv

  have he :
      reducedDotParameter u v q x -
        reducedDotParameter u v q y =
      q*(y-x)*(v-u*x*y)/(2*x*y) := by

    unfold reducedDotParameter
    field_simp [hxpos.ne',hypos.ne'] <;> ring

  apply sub_pos.mp
  rw [he]

  exact div_pos
    (mul_pos
      (mul_pos hq (sub_pos.mpr hxy))
      (sub_pos.mpr huv))
    (by positivity)

theorem reduced_angular_continuousOn
    (u v q : ℝ)
    (hv : 0 < v) :
    ContinuousOn
      (reducedDotParameter u v q)
      (Icc v (reducedAngularLimit u v q)) := by

  intro h hh

  have hd :=
    reduced_angular_hasDerivAt u v q h
      (lt_of_lt_of_le hv hh.1)

  exact hd.continuousAt.continuousWithinAt

theorem reduced_angular_image_exact
    (u v q : ℝ)
    (hu : 0 < u)
    (hv : 0 < v) (hv1 : v < 1)
    (hq : 0 < q) (hq1 : q < 1) :
    (reducedDotParameter u v q) ''
      Ioo v (reducedAngularLimit u v q) =
      Ioo
        (reducedSupportLower u v q)
        (invariantDotUpper (u,1) (q*v,q)) := by

  have hleft :=
    reduced_angular_endpoint_lower
      u v q hu hv hq hq1

  have hright :=
    reduced_angular_endpoint_upper u v q hv

  have hanti :=
    reduced_angular_strictAntiOn
      u v q hu hv hq hq1

  by_cases hdom : v < reducedAngularLimit u v q

  · rw [← hleft,← hright]

    have hcont :=
      reduced_angular_continuousOn u v q hv

    ext t
    constructor

    · rintro ⟨x,hx,rfl⟩

      have hx' :
          x ∈ Icc v (reducedAngularLimit u v q) :=
        ⟨hx.1.le,hx.2.le⟩

      exact ⟨
        hanti hx'
          ⟨hdom.le,le_rfl⟩ hx.2,
        hanti ⟨le_rfl,hdom.le⟩ hx' hx.1⟩

    · intro ht

      have hneg :
          -t ∈ Icc
            (-reducedDotParameter u v q v)
            (-reducedDotParameter u v q
              (reducedAngularLimit u v q)) := by

        exact ⟨by linarith [ht.2],
          by linarith [ht.1]⟩

      obtain ⟨x,hx,he⟩ :=
        intermediate_value_Icc
          hdom.le hcont.neg hneg

      have he' :
          reducedDotParameter u v q x = t := by
        linarith

      have hxv : v < x := by
        apply lt_of_le_of_ne hx.1
        intro hn
        have H :
            reducedDotParameter u v q v = t := by
          simpa [← hn] using he'
        exact (ne_of_lt ht.2) H.symm

      have hxh : x < reducedAngularLimit u v q := by
        apply lt_of_le_of_ne hx.2
        intro hn
        have H :
            reducedDotParameter u v q
              (reducedAngularLimit u v q) = t := by
          simpa [hn] using he'
        exact (ne_of_lt ht.1) H

      exact ⟨x,⟨hxv,hxh⟩,he'⟩

  · have hqu : q ≤ u := by
      by_contra! hh

      have hqv : v < q*v/u := by
        apply (lt_div_iff₀ hu).2
        simpa [mul_comm] using
          mul_lt_mul_of_pos_right hh hv

      exact hdom (lt_min hv1 hqv)

    have hqv : q*v < 1 :=
      lt_trans
        (by simpa using mul_lt_mul_of_pos_right hq1 hv)
        hv1

    have he :
        reducedAngularCutoff u v q -
          invariantDotUpper (u,1) (q*v,q) =
        (u-q)*(1-q*v)/2 := by
      unfold reducedAngularCutoff invariantDotUpper
      dsimp only
      ring

    have hCU :
        invariantDotUpper (u,1) (q*v,q) ≤
          reducedAngularCutoff u v q := by
      have H :=
        mul_nonneg (sub_nonneg.mpr hqu)
          (sub_nonneg.mpr hqv.le)
      nlinarith only [he,H]

    have hLU :
        invariantDotUpper (u,1) (q*v,q) ≤
          reducedSupportLower u v q :=
      le_trans hCU (le_max_right _ _)

    ext t
    constructor

    · rintro ⟨x,hx,rfl⟩
      exact (hdom (lt_trans hx.1 hx.2)).elim

    · intro ht
      exact
        ((not_lt_of_ge hLU)
          (lt_trans ht.1 ht.2)).elim

theorem reduced_angular_cutoff_integral
    (u v q : ℝ) :
    (∫⁻ t in Ioo
      (invariantDotLower (u,1) (q*v,q))
      (invariantDotUpper (u,1) (q*v,q)),
      invariantDotKernel (u,1) (q*v,q) t) =
    (∫⁻ t in Ioo
      (reducedSupportLower u v q)
      (invariantDotUpper (u,1) (q*v,q)),
      invariantDotKernel (u,1) (q*v,q) t) := by

  rw [← lintegral_indicator
    (s := Ioo
      (invariantDotLower (u,1) (q*v,q))
      (invariantDotUpper (u,1) (q*v,q)))
    measurableSet_Ioo]

  rw [← lintegral_indicator
    (s := Ioo
      (reducedSupportLower u v q)
      (invariantDotUpper (u,1) (q*v,q)))
    measurableSet_Ioo]

  apply lintegral_congr
  intro t

  by_cases ht :
      t ∈ Ioo
        (invariantDotLower (u,1) (q*v,q))
        (invariantDotUpper (u,1) (q*v,q))

  · rw [Set.indicator_of_mem ht]

    by_cases hc : reducedAngularCutoff u v q < t

    · have ht' :
          t ∈ Ioo
            (reducedSupportLower u v q)
            (invariantDotUpper (u,1) (q*v,q)) :=
        ⟨max_lt ht.1 hc,ht.2⟩

      rw [Set.indicator_of_mem ht']

    · have ht' :
          t ∉ Ioo
            (reducedSupportLower u v q)
            (invariantDotUpper (u,1) (q*v,q)) := by
        intro H
        exact hc
          (lt_of_le_of_lt (le_max_right _ _) H.1)

      rw [Set.indicator_of_notMem ht']

      have hS : ¬ u+q*v*q-2*t < 0 := by
        intro H
        apply hc
        unfold reducedAngularCutoff
        nlinarith only [H]

      unfold invariantDotKernel
      dsimp only
      simp only [mul_one,if_neg hS]

  · have ht' :
        t ∉ Ioo
          (reducedSupportLower u v q)
          (invariantDotUpper (u,1) (q*v,q)) := by
      intro H
      exact ht
        ⟨lt_of_le_of_lt (le_max_left _ _) H.1,H.2⟩

    rw [Set.indicator_of_notMem ht,
        Set.indicator_of_notMem ht']

theorem reduced_angular_integral_exact
    (u v q : ℝ)
    (hu : 0 < u)
    (hv : 0 < v) (hv1 : v < 1)
    (hq : 0 < q) (hq1 : q < 1) :
    (∫⁻ t in Ioo
      (invariantDotLower (u,1) (q*v,q))
      (invariantDotUpper (u,1) (q*v,q)),
      invariantDotKernel (u,1) (q*v,q) t) =
    ∫⁻ h in Ioo v (reducedAngularLimit u v q),
      ENNReal.ofReal
        (2*u^4*q^3*h^4 *
          (physicalOriginalPolynomial u v h q)^2 /
          (v-u*h^2)) := by

  rw [reduced_angular_cutoff_integral]

  have hanti :=
    reduced_angular_strictAntiOn
      u v q hu hv hq hq1

  have hi :
      InjOn (reducedDotParameter u v q)
        (Ioo v (reducedAngularLimit u v q)) :=
    hanti.injOn.mono Ioo_subset_Icc_self

  have hd :
      ∀ h ∈ Ioo v (reducedAngularLimit u v q),
        HasDerivWithinAt
          (reducedDotParameter u v q)
          (-reducedAngularJacobian u v q h)
          (Ioo v (reducedAngularLimit u v q)) h := by
    intro h hh
    exact
      (reduced_angular_hasDerivAt u v q h
        (lt_trans hv hh.1)).hasDerivWithinAt

  have H :=
    lintegral_image_eq_lintegral_abs_deriv_mul
      measurableSet_Ioo hd hi
      (invariantDotKernel (u,1) (q*v,q))

  rw [reduced_angular_image_exact
    u v q hu hv hv1 hq hq1] at H

  rw [H]

  apply setLIntegral_congr_fun measurableSet_Ioo

  intro h hh
  dsimp only

  have hhpos : 0 < h := lt_trans hv hh.1

  have hh1 : h < 1 :=
    lt_of_lt_of_le hh.2 (min_le_left _ _)

  have hcut : u*h < q*v := by
    have H :=
      (lt_div_iff₀ hu).1
        (lt_of_lt_of_le hh.2 (min_le_right _ _))
    simpa [mul_comm] using H

  have hden :=
    reduced_physical_denominator_pos
      u v q h hv hq hq1 hhpos hh1 hcut

  have hJ : 0 ≤ reducedAngularJacobian u v q h := by
    unfold reducedAngularJacobian
    positivity

  rw [abs_neg,abs_of_nonneg hJ]

  exact reduced_angular_weight_exact
    u v q h hu hv hq hq1 hhpos hh1 hcut

end ChronosAnalytic

#print axioms ChronosAnalytic.reduced_angular_endpoint_upper
#print axioms ChronosAnalytic.reduced_angular_endpoint_lower
#print axioms ChronosAnalytic.reduced_angular_strictAntiOn
#print axioms ChronosAnalytic.reduced_angular_continuousOn
#print axioms ChronosAnalytic.reduced_angular_image_exact
#print axioms ChronosAnalytic.reduced_angular_cutoff_integral
#print axioms ChronosAnalytic.reduced_angular_integral_exact

