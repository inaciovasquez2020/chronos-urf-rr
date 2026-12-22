import PhysicalFinalAngularDomain
import Mathlib.Tactic

open MeasureTheory Set
open scoped ENNReal

namespace ChronosAnalytic

noncomputable def bridgeBase
    (u v h q : ℝ) : ℝ≥0∞ :=
  ENNReal.ofReal
    (physicalOriginalDensity u v h *
      q^5 *
      (physicalOriginalPolynomial u v h q)^2)

noncomputable def bridgeOrderedMass : ℝ≥0∞ :=
  ∫⁻ u in Ioo (0 : ℝ) 1,
    ∫⁻ q in Ioo (0 : ℝ) 1,
      ∫⁻ v in Ioo (0 : ℝ) 1,
        ∫⁻ h in Ioo v (reducedAngularLimit u v q),
          bridgeBase u v h q

theorem physical_bridge_weight_identity
    (u v q h : ℝ)
    (hu : u ∈ Ioo (0 : ℝ) 1)
    (hv : v ∈ Ioo (0 : ℝ) 1)
    (hq : q ∈ Ioo (0 : ℝ) 1) :
    ENNReal.ofReal q *
      (ENNReal.ofReal
        (288*(1-u)*(q-q*v)) *
      ENNReal.ofReal
        (2*u^4*q^3*h^4 *
          (physicalOriginalPolynomial u v h q)^2 /
          (v-u*h^2))) =
    ENNReal.ofReal (576 : ℝ) *
      bridgeBase u v h q := by

  have hqv : 0 ≤ q-q*v := by
    rw [show q-q*v = q*(1-v) by ring]
    exact mul_nonneg hq.1.le (sub_nonneg.mpr hv.2.le)

  have hc : 0 ≤ (288 : ℝ)*(1-u)*(q-q*v) :=
    mul_nonneg
      (mul_nonneg (by norm_num)
        (sub_nonneg.mpr hu.2.le))
      hqv

  unfold bridgeBase

  rw [← ENNReal.ofReal_mul hc,
      ← ENNReal.ofReal_mul hq.1.le,
      ← ENNReal.ofReal_mul
        (show (0 : ℝ) ≤ 576 by norm_num)]

  congr 1
  unfold physicalOriginalDensity
  ring

theorem normalizedRadialMass_bridge :
    normalizedRadialMass =
      ENNReal.ofReal (576 : ℝ) * bridgeOrderedMass := by

  unfold normalizedRadialMass bridgeOrderedMass

  simp_rw [← lintegral_const_mul'
    (ENNReal.ofReal (576 : ℝ)) _ (by simp)]

  apply setLIntegral_congr_fun measurableSet_Ioo
  intro u hu
  dsimp only

  apply setLIntegral_congr_fun measurableSet_Ioo
  intro q hq
  dsimp only

  rw [physical_positive_scale_lintegral q hq.1]

  apply setLIntegral_congr_fun measurableSet_Ioo
  intro v hv
  dsimp only

  unfold symmetricDotDensity
  dsimp only

  rw [reduced_angular_integral_exact
    u v q hu.1 hv.1 hv.2 hq.1 hq.2]

  rw [← lintegral_const_mul'
    (ENNReal.ofReal
      (288*(1-u)*(q-q*v))) _ (by simp)]

  rw [← lintegral_const_mul'
    (ENNReal.ofReal q) _ (by simp)]

  apply setLIntegral_congr_fun measurableSet_Ioo
  intro h hh
  dsimp only

  exact physical_bridge_weight_identity
    u v q h hu hv hq

noncomputable def bridgeCube
    (p : (ℝ × ℝ) × (ℝ × ℝ)) : ℝ≥0∞ :=
  if p.2.1 < p.2.2 ∧
      p.1.1*p.2.2 < p.1.2*p.2.1
  then bridgeBase
    p.1.1 p.2.1 p.2.2 p.1.2
  else 0

theorem bridgeCube_measurable :
    Measurable bridgeCube := by

  unfold bridgeCube
  apply Measurable.ite

  · have h1 :
        MeasurableSet
          {p : (ℝ × ℝ) × (ℝ × ℝ) |
            p.2.1 < p.2.2} :=
      measurableSet_lt
        (show Measurable
          (fun p : (ℝ × ℝ) × (ℝ × ℝ) =>
            p.2.1) by fun_prop)
        (show Measurable
          (fun p : (ℝ × ℝ) × (ℝ × ℝ) =>
            p.2.2) by fun_prop)

    have h2 :
        MeasurableSet
          {p : (ℝ × ℝ) × (ℝ × ℝ) |
            p.1.1*p.2.2 < p.1.2*p.2.1} :=
      measurableSet_lt
        (show Measurable
          (fun p : (ℝ × ℝ) × (ℝ × ℝ) =>
            p.1.1*p.2.2) by fun_prop)
        (show Measurable
          (fun p : (ℝ × ℝ) × (ℝ × ℝ) =>
            p.1.2*p.2.1) by fun_prop)

    exact h1.inter h2

  · unfold bridgeBase physicalOriginalDensity
      physicalOriginalPolynomial
    fun_prop

  · exact measurable_const

theorem bridge_angular_cube_membership
    (u v q h : ℝ)
    (hu : 0 < u)
    (hv : 0 < v) :
    h ∈ Ioo v (reducedAngularLimit u v q) ↔
      h ∈ Ioo (0 : ℝ) 1 ∧
        v < h ∧ u*h < q*v := by

  unfold reducedAngularLimit
  constructor

  · intro H

    have hhalf : h < q*v/u :=
      lt_of_lt_of_le H.2 (min_le_right _ _)

    have hcut : u*h < q*v := by
      simpa [mul_comm] using
        (lt_div_iff₀ hu).1 hhalf

    exact ⟨
      ⟨lt_trans hv H.1,
        lt_of_lt_of_le H.2 (min_le_left _ _)⟩,
      H.1,hcut⟩

  · rintro ⟨hh,hvh,hcut⟩

    have H : h < q*v/u :=
      (lt_div_iff₀ hu).2
        (by simpa [mul_comm] using hcut)

    exact ⟨hvh,lt_min hh.2 H⟩

theorem bridge_angular_cube_integral
    (u v q : ℝ)
    (hu : 0 < u)
    (hv : 0 < v) :
    (∫⁻ h in Ioo v (reducedAngularLimit u v q),
      bridgeBase u v h q) =
    ∫⁻ h in Ioo (0 : ℝ) 1,
      bridgeCube ((u,q),(v,h)) := by

  rw [← lintegral_indicator
    (s := Ioo v (reducedAngularLimit u v q))
    measurableSet_Ioo]

  rw [← lintegral_indicator
    (s := Ioo (0 : ℝ) 1) measurableSet_Ioo]

  apply lintegral_congr
  intro h

  have he :=
    bridge_angular_cube_membership u v q h hu hv

  by_cases hh : h ∈ Ioo v (reducedAngularLimit u v q)

  · obtain ⟨hunit,hvh,hcut⟩ := he.mp hh

    rw [Set.indicator_of_mem hh,
      Set.indicator_of_mem hunit]

    simp [bridgeCube,hvh,hcut]

  · rw [Set.indicator_of_notMem hh]

    by_cases hunit : h ∈ Ioo (0 : ℝ) 1

    · rw [Set.indicator_of_mem hunit]

      have hc : ¬ (v<h ∧ u*h<q*v) :=
        fun H => hh (he.mpr ⟨hunit,H.1,H.2⟩)

      simp [bridgeCube,hc]

    · rw [Set.indicator_of_notMem hunit]

theorem bridgeOrderedMass_cube :
    bridgeOrderedMass =
      ∫⁻ u in Ioo (0 : ℝ) 1,
        ∫⁻ q in Ioo (0 : ℝ) 1,
          ∫⁻ v in Ioo (0 : ℝ) 1,
            ∫⁻ h in Ioo (0 : ℝ) 1,
              bridgeCube ((u,q),(v,h)) := by

  unfold bridgeOrderedMass

  apply setLIntegral_congr_fun measurableSet_Ioo
  intro u hu
  dsimp only

  apply setLIntegral_congr_fun measurableSet_Ioo
  intro q hq
  dsimp only

  apply setLIntegral_congr_fun measurableSet_Ioo
  intro v hv
  dsimp only

  exact bridge_angular_cube_integral
    u v q hu.1 hv.1

theorem bridgeCube_tonelli_reorder :
    (∫⁻ u in Ioo (0 : ℝ) 1,
      ∫⁻ q in Ioo (0 : ℝ) 1,
        ∫⁻ v in Ioo (0 : ℝ) 1,
          ∫⁻ h in Ioo (0 : ℝ) 1,
            bridgeCube ((u,q),(v,h))) =
    ∫⁻ h in Ioo (0 : ℝ) 1,
      ∫⁻ v in Ioo (0 : ℝ) 1,
        ∫⁻ u in Ioo (0 : ℝ) 1,
          ∫⁻ q in Ioo (0 : ℝ) 1,
            bridgeCube ((u,q),(v,h)) := by

  let μ : Measure ℝ := volume.restrict (Ioo 0 1)
  let ν : Measure (ℝ × ℝ) := μ.prod μ

  have hF : Measurable bridgeCube :=
    bridgeCube_measurable

  have hFs :
      Measurable
        (fun p : (ℝ × ℝ) × (ℝ × ℝ) =>
          bridgeCube p.swap) :=
    hF.comp measurable_swap

  have hleft :
      Measurable
        (fun a : ℝ × ℝ =>
          ∫⁻ b, bridgeCube (a,b) ∂ν) := by
    have hm :
        Measurable
          (Function.uncurry
            (fun a b : ℝ × ℝ =>
              bridgeCube (a,b))) :=
      hF
    exact hm.lintegral_prod_right

  have hright :
      Measurable
        (fun b : ℝ × ℝ =>
          ∫⁻ a, bridgeCube (a,b) ∂ν) :=
    hFs.lintegral_prod_right

  change
    (∫⁻ u, ∫⁻ q, ∫⁻ v, ∫⁻ h,
        bridgeCube ((u,q),(v,h)) ∂μ ∂μ ∂μ ∂μ) =
    (∫⁻ h, ∫⁻ v, ∫⁻ u, ∫⁻ q,
        bridgeCube ((u,q),(v,h)) ∂μ ∂μ ∂μ ∂μ)

  calc
    _ = (∫⁻ a, ∫⁻ b, bridgeCube (a,b) ∂ν ∂ν) := by

      rw [lintegral_prod _ hleft.aemeasurable]

      apply lintegral_congr
      intro u

      apply lintegral_congr
      intro q

      have hm :
          Measurable
            (fun b : ℝ × ℝ =>
              bridgeCube ((u,q),b)) := by

        have hp :
            Measurable
              (fun b : ℝ × ℝ => ((u,q),b)) := by
          fun_prop

        exact hF.comp hp

      symm
      exact lintegral_prod _ hm.aemeasurable

    _ = (∫⁻ b, ∫⁻ a, bridgeCube (a,b) ∂ν ∂ν) :=
      (lintegral_prod _
        hF.aemeasurable).symm.trans
        (lintegral_prod_symm _ hF.aemeasurable)

    _ = _ := by

      rw [lintegral_prod_symm _ hright.aemeasurable]

      apply lintegral_congr
      intro h

      apply lintegral_congr
      intro v

      have hm :
          Measurable
            (fun a : ℝ × ℝ =>
              bridgeCube (a,(v,h))) := by

        have hp :
            Measurable
              (fun a : ℝ × ℝ => (a,(v,h))) := by
          fun_prop

        exact hF.comp hp

      exact lintegral_prod _ hm.aemeasurable

theorem bridgeCube_q_restrict
    (u v h : ℝ)
    (hu : 0 < u)
    (hv : 0 < v)
    (hh : 0 < h)
    (hvh : v < h) :
    (∫⁻ q in Ioo (0 : ℝ) 1,
      bridgeCube ((u,q),(v,h))) =
    triangularPhysicalIntegrand h u v := by

  unfold triangularPhysicalIntegrand

  rw [← lintegral_indicator
    (s := Ioo (0 : ℝ) 1) measurableSet_Ioo]

  rw [← lintegral_indicator
    (s := Ioo (u*h/v) (1 : ℝ)) measurableSet_Ioo]

  apply lintegral_congr
  intro q

  by_cases ht : q ∈ Ioo (u*h/v) (1 : ℝ)

  · have hc : u*h < q*v :=
      (div_lt_iff₀ hv).1 ht.1

    have hq : q ∈ Ioo (0 : ℝ) 1 :=
      ⟨lt_trans (div_pos (mul_pos hu hh) hv)
        ht.1,ht.2⟩

    rw [Set.indicator_of_mem hq,
        Set.indicator_of_mem ht]

    simp [bridgeCube,bridgeBase,hvh,hc]

  · rw [Set.indicator_of_notMem ht]

    by_cases hq : q ∈ Ioo (0 : ℝ) 1

    · rw [Set.indicator_of_mem hq]

      have hc : ¬ u*h < q*v := by
        intro H
        exact ht ⟨(div_lt_iff₀ hv).2 H,hq.2⟩

      simp [bridgeCube,hc]

    · rw [Set.indicator_of_notMem hq]

theorem bridgeCube_u_restrict
    (v h : ℝ)
    (hh : h ∈ Ioo (0 : ℝ) 1)
    (hv : v ∈ Ioo (0 : ℝ) h) :
    (∫⁻ u in Ioo (0 : ℝ) 1,
      ∫⁻ q in Ioo (0 : ℝ) 1,
        bridgeCube ((u,q),(v,h))) =
    ∫⁻ u in Ioo (0 : ℝ) (v/h),
      triangularPhysicalIntegrand h u v := by

  rw [← lintegral_indicator
    (s := Ioo (0 : ℝ) 1) measurableSet_Ioo]

  rw [← lintegral_indicator
    (s := Ioo (0 : ℝ) (v/h)) measurableSet_Ioo]

  apply lintegral_congr
  intro u

  by_cases ht : u ∈ Ioo (0 : ℝ) (v/h)

  · have huv : v/h < 1 := by
      apply (div_lt_iff₀ hh.1).2
      simpa using hv.2

    have hu : u ∈ Ioo (0 : ℝ) 1 :=
      ⟨ht.1,lt_trans ht.2 huv⟩

    rw [Set.indicator_of_mem hu,
        Set.indicator_of_mem ht]

    exact bridgeCube_q_restrict
      u v h ht.1 hv.1 hh.1 hv.2

  · rw [Set.indicator_of_notMem ht]

    by_cases hu : u ∈ Ioo (0 : ℝ) 1

    · rw [Set.indicator_of_mem hu]

      calc
        _ = (∫⁻ q in Ioo (0 : ℝ) 1, (0 : ℝ≥0∞)) := by

          apply setLIntegral_congr_fun measurableSet_Ioo

          intro q hq

          have hc : ¬ u*h < q*v := by
            intro H

            have hqv : q*v < v := by
              simpa using
                mul_lt_mul_of_pos_right hq.2 hv.1

            have H' : u < v/h :=
              (lt_div_iff₀ hh.1).2
                (lt_trans H hqv)

            exact ht ⟨hu.1,H'⟩

          simp [bridgeCube,hc]

        _ = 0 := by simp

    · rw [Set.indicator_of_notMem hu]

theorem bridgeCube_v_restrict
    (h : ℝ)
    (hh : h ∈ Ioo (0 : ℝ) 1) :
    (∫⁻ v in Ioo (0 : ℝ) 1,
      ∫⁻ u in Ioo (0 : ℝ) 1,
        ∫⁻ q in Ioo (0 : ℝ) 1,
          bridgeCube ((u,q),(v,h))) =
    ∫⁻ v in Ioo (0 : ℝ) h,
      ∫⁻ u in Ioo (0 : ℝ) (v/h),
        triangularPhysicalIntegrand h u v := by

  rw [← lintegral_indicator
    (s := Ioo (0 : ℝ) 1) measurableSet_Ioo]

  rw [← lintegral_indicator
    (s := Ioo (0 : ℝ) h) measurableSet_Ioo]

  apply lintegral_congr
  intro v

  by_cases ht : v ∈ Ioo (0 : ℝ) h

  · have hv : v ∈ Ioo (0 : ℝ) 1 :=
      ⟨ht.1,lt_trans ht.2 hh.2⟩

    rw [Set.indicator_of_mem hv,
        Set.indicator_of_mem ht]

    exact bridgeCube_u_restrict v h hh ht

  · rw [Set.indicator_of_notMem ht]

    by_cases hv : v ∈ Ioo (0 : ℝ) 1

    · rw [Set.indicator_of_mem hv]

      have hnv : ¬ v < h :=
        fun H => ht ⟨hv.1,H⟩

      simp [bridgeCube,hnv]

    · rw [Set.indicator_of_notMem hv]

theorem bridgeOrderedMass_triangular :
    bridgeOrderedMass =
      ∫⁻ h in Ioo (0 : ℝ) 1,
        ∫⁻ v in Ioo (0 : ℝ) h,
          ∫⁻ u in Ioo (0 : ℝ) (v/h),
            triangularPhysicalIntegrand h u v := by

  rw [bridgeOrderedMass_cube,
      bridgeCube_tonelli_reorder]

  apply setLIntegral_congr_fun measurableSet_Ioo

  intro h hh
  exact bridgeCube_v_restrict h hh

theorem physical_endpoint_normalization :
    (2 : ℝ≥0∞) *
      ENNReal.ofReal (1/16 : ℝ) *
      ENNReal.ofReal (576 : ℝ) =
        ENNReal.ofReal (72 : ℝ) := by

  have h2 : (2 : ℝ≥0∞) =
      ENNReal.ofReal (2 : ℝ) := by
    norm_num

  rw [h2,
      ← ENNReal.ofReal_mul
        (show (0 : ℝ) ≤ 2 by norm_num),
      ← ENNReal.ofReal_mul
        (show (0 : ℝ) ≤ 2*(1/16) by norm_num)]

  norm_num

theorem spacelikeMoment_eq_triangularPhysicalIntegral :
    Chronos.FourEvent.spacelikeMoment =
      triangularPhysicalIntegral := by

  rw [spacelikeMoment_global_scale_integrated,
      normalizedRadialMass_bridge,
      ← mul_assoc,
      physical_endpoint_normalization,
      bridgeOrderedMass_triangular]

  rfl

theorem spacelikeMoment_unconditional_exact :
    Chronos.FourEvent.spacelikeMoment =
      ENNReal.ofReal
        (80*Real.pi^2/21-3316139/88200) := by

  rw [spacelikeMoment_eq_triangularPhysicalIntegral]
  exact triangular_physical_integral_exact

end ChronosAnalytic

#print axioms ChronosAnalytic.physical_bridge_weight_identity
#print axioms ChronosAnalytic.normalizedRadialMass_bridge
#print axioms ChronosAnalytic.bridgeCube_measurable
#print axioms ChronosAnalytic.bridge_angular_cube_membership
#print axioms ChronosAnalytic.bridge_angular_cube_integral
#print axioms ChronosAnalytic.bridgeOrderedMass_cube
#print axioms ChronosAnalytic.bridgeCube_tonelli_reorder
#print axioms ChronosAnalytic.bridgeCube_q_restrict
#print axioms ChronosAnalytic.bridgeCube_u_restrict
#print axioms ChronosAnalytic.bridgeCube_v_restrict
#print axioms ChronosAnalytic.bridgeOrderedMass_triangular
#print axioms ChronosAnalytic.physical_endpoint_normalization
#print axioms ChronosAnalytic.spacelikeMoment_eq_triangularPhysicalIntegral
#print axioms ChronosAnalytic.spacelikeMoment_unconditional_exact

