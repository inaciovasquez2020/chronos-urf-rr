import PhysicalExchangeSymmetry
import Mathlib.Tactic

open MeasureTheory Set Filter
open scoped ENNReal

namespace ChronosAnalytic

open Chronos.FourEvent
open Chronos.NullCoordinates

noncomputable def symmetricDotDensity
    (z w : ℝ × ℝ) : ℝ≥0∞ :=
  ENNReal.ofReal
    (288*(z.2-z.1)*(w.2-w.1)) *
  (∫⁻ t in Ioo
    (invariantDotLower z w)
    (invariantDotUpper z w),
    invariantDotKernel z w t)

theorem symmetricDotDensity_swap
    (z w : ℝ × ℝ) :
    symmetricDotDensity z w =
      symmetricDotDensity w z := by
  unfold symmetricDotDensity
  rw [invariantDotLower_swap z w,
      invariantDotUpper_swap z w]
  rw [show
      288*(z.2-z.1)*(w.2-w.1) =
      288*(w.2-w.1)*(z.2-z.1) by ring]
  apply congrArg
    (fun x : ℝ≥0∞ =>
      ENNReal.ofReal
        (288*(w.2-w.1)*(z.2-z.1))*x)
  apply setLIntegral_congr_fun measurableSet_Ioo
  intro t ht
  exact invariantDotKernel_swap z w t

theorem invariantDotKernel_joint_measurable :
    Measurable
      (fun p : ((ℝ × ℝ) × (ℝ × ℝ)) × ℝ =>
        invariantDotKernel p.1.1 p.1.2 p.2) := by
  unfold invariantDotKernel
  dsimp only
  apply Measurable.ite
  · apply measurableSet_lt
    · fun_prop
    · exact measurable_const
  · unfold massFromInvariants rapidityMassFormula
      relativeEta invariantCos logRadius
    fun_prop
  · exact measurable_const

theorem symmetricDotDensity_measurable :
    Measurable
      (fun p : (ℝ × ℝ) × (ℝ × ℝ) =>
        symmetricDotDensity p.1 p.2) := by
  let G :
      ((ℝ × ℝ) × (ℝ × ℝ)) × ℝ → ℝ≥0∞ :=
    fun p =>
      if p.2 ∈ Ioo
        (invariantDotLower p.1.1 p.1.2)
        (invariantDotUpper p.1.1 p.1.2)
      then invariantDotKernel p.1.1 p.1.2 p.2
      else 0

  have hG : Measurable G := by
    unfold G
    apply Measurable.ite
    · change MeasurableSet
        {p : ((ℝ × ℝ) × (ℝ × ℝ)) × ℝ |
          invariantDotLower p.1.1 p.1.2 < p.2 ∧
          p.2 < invariantDotUpper p.1.1 p.1.2}
      have hL :
          Measurable
            (fun p : ((ℝ × ℝ) × (ℝ × ℝ)) × ℝ =>
              invariantDotLower p.1.1 p.1.2) := by
        unfold invariantDotLower
        fun_prop

      have hU :
          Measurable
            (fun p : ((ℝ × ℝ) × (ℝ × ℝ)) × ℝ =>
              invariantDotUpper p.1.1 p.1.2) := by
        unfold invariantDotUpper
        fun_prop

      have ht :
          Measurable
            (fun p : ((ℝ × ℝ) × (ℝ × ℝ)) × ℝ =>
              p.2) :=
        measurable_snd

      exact (measurableSet_lt hL ht).inter
        (measurableSet_lt ht hU)
    · exact invariantDotKernel_joint_measurable
    · exact measurable_const

  have hinner :
      Measurable
        (fun p : (ℝ × ℝ) × (ℝ × ℝ) =>
          ∫⁻ t : ℝ, G (p,t)) :=
    hG.lintegral_prod_right

  have he :
      (fun p : (ℝ × ℝ) × (ℝ × ℝ) =>
        ∫⁻ t in Ioo
          (invariantDotLower p.1 p.2)
          (invariantDotUpper p.1 p.2),
          invariantDotKernel p.1 p.2 t) =
      (fun p : (ℝ × ℝ) × (ℝ × ℝ) =>
        ∫⁻ t : ℝ, G (p,t)) := by
    funext p
    rw [← lintegral_indicator measurableSet_Ioo]
    apply lintegral_congr
    intro t
    simp [G, Set.indicator]

  unfold symmetricDotDensity
  apply Measurable.mul
  · fun_prop
  · rw [he]
    exact hinner

noncomputable def orderedDotDensity
    (z w : ℝ × ℝ) : ℝ≥0∞ :=
  if w.2 < z.2 then symmetricDotDensity z w
  else 0

theorem orderedDotDensity_measurable :
    Measurable
      (fun p : (ℝ × ℝ) × (ℝ × ℝ) =>
        orderedDotDensity p.1 p.2) := by
  unfold orderedDotDensity
  apply Measurable.ite
  · apply measurableSet_lt <;> fun_prop
  · exact symmetricDotDensity_measurable
  · exact measurable_const

theorem physical_order_coordinate_null
    (s : Set (ℝ × ℝ)) (a : ℝ) :
    ((volume : Measure (ℝ × ℝ)).restrict s)
      {w | w.2 = a} = 0 := by
  have he :
      {w : ℝ × ℝ | w.2 = a} =
        (univ : Set ℝ) ×ˢ ({a} : Set ℝ) := by
    ext w
    simp

  have hn :
      (volume : Measure (ℝ × ℝ))
        {w | w.2 = a} = 0 := by
    rw [he, Measure.volume_eq_prod,
      Measure.prod_prod]
    simp

  have hm :
      MeasurableSet {w : ℝ × ℝ | w.2 = a} :=
    measurableSet_eq_fun measurable_snd measurable_const

  rw [Measure.restrict_apply hm]
  exact measure_mono_null inter_subset_left hn

theorem physical_order_coordinate_ae_ne
    (s : Set (ℝ × ℝ)) (a : ℝ) :
    ∀ᵐ w : ℝ × ℝ ∂volume.restrict s,
      w.2 ≠ a := by
  rw [ae_iff]
  simpa only [not_ne_iff] using
    physical_order_coordinate_null s a

theorem physical_dot_density_split
    (z w : ℝ × ℝ)
    (hne : w.2 ≠ z.2) :
    symmetricDotDensity z w =
      orderedDotDensity z w +
      orderedDotDensity w z := by
  rcases lt_or_gt_of_ne hne with h | h
  · unfold orderedDotDensity
    rw [if_pos h, if_neg (not_lt_of_ge h.le)]
    simp
  · unfold orderedDotDensity
    rw [if_neg (not_lt_of_ge h.le), if_pos h]
    simp only [zero_add]
    exact symmetricDotDensity_swap z w

theorem physical_symmetric_integral_ordered
    (s : Set (ℝ × ℝ)) :
    (∫⁻ z in s, ∫⁻ w in s,
      symmetricDotDensity z w) =
    2 * (∫⁻ z in s, ∫⁻ w in s,
      orderedDotDensity z w) := by
  let μ : Measure (ℝ × ℝ) := volume.restrict s

  change
    (∫⁻ z, ∫⁻ w, symmetricDotDensity z w ∂μ ∂μ) =
      2 * (∫⁻ z, ∫⁻ w, orderedDotDensity z w ∂μ ∂μ)

  let G : (ℝ × ℝ) × (ℝ × ℝ) → ℝ≥0∞ :=
    fun p => orderedDotDensity p.1 p.2

  have hG : Measurable G :=
    orderedDotDensity_measurable

  have hGs :
      Measurable
        (fun p : (ℝ × ℝ) × (ℝ × ℝ) =>
          G p.swap) :=
    hG.comp measurable_swap

  calc
    _ = (∫⁻ z, ∫⁻ w,
          orderedDotDensity z w +
          orderedDotDensity w z ∂μ ∂μ) := by
      apply lintegral_congr
      intro z
      apply lintegral_congr_ae
      filter_upwards
        [physical_order_coordinate_ae_ne s z.2]
        with w hw
      exact physical_dot_density_split z w hw

    _ = (∫⁻ p, G p + G p.swap ∂μ.prod μ) := by
      symm
      exact lintegral_prod _
        (hG.add hGs).aemeasurable

    _ = (∫⁻ p, G p ∂μ.prod μ) +
        (∫⁻ p, G p.swap ∂μ.prod μ) := by
      rw [lintegral_add_left hG]

    _ = 2 * (∫⁻ z, ∫⁻ w,
        orderedDotDensity z w ∂μ ∂μ) := by
      rw [lintegral_prod_swap G]
      rw [lintegral_prod G hG.aemeasurable]
      rw [two_mul]

theorem physical_null_triangle_measurable :
    MeasurableSet triangle := by
  unfold triangle
  measurability

theorem physical_null_triangle_positive
    (z : ℝ × ℝ) (hz : z ∈ triangle) :
    0 < nullProperRadius z ∧ z.1 ≤ z.2 := by
  unfold triangle at hz
  simp only [mem_setOf_eq] at hz

  have h1 : 0 < z.1 := by
    aesop

  have hord : z.1 < z.2 := by
    aesop

  constructor
  · unfold nullProperRadius
    exact Real.sqrt_pos.2 (mul_pos h1 (lt_trans h1 hord))
  · exact hord.le

theorem spacelikeMoment_symmetric_dot :
    Chronos.FourEvent.spacelikeMoment =
      ∫⁻ z in triangle, ∫⁻ w in triangle,
        symmetricDotDensity z w := by
  rw [spacelikeMoment_physical_normalized]
  apply setLIntegral_congr_fun physical_null_triangle_measurable
  intro z hz
  dsimp only
  apply setLIntegral_congr_fun physical_null_triangle_measurable
  intro w hw
  dsimp only

  obtain ⟨hzpos, hzord⟩ :=
    physical_null_triangle_positive z hz

  obtain ⟨hwpos, hword⟩ :=
    physical_null_triangle_positive w hw

  change normalizedAngularDensity z w =
    symmetricDotDensity z w

  exact normalizedAngularDensity_dot z w
    hzpos hzord hword

theorem spacelikeMoment_ordered_dot :
    Chronos.FourEvent.spacelikeMoment =
      2 * (∫⁻ z in triangle, ∫⁻ w in triangle,
        orderedDotDensity z w) := by
  rw [spacelikeMoment_symmetric_dot]
  exact physical_symmetric_integral_ordered triangle

end ChronosAnalytic

#print axioms ChronosAnalytic.symmetricDotDensity_swap
#print axioms ChronosAnalytic.invariantDotKernel_joint_measurable
#print axioms ChronosAnalytic.symmetricDotDensity_measurable
#print axioms ChronosAnalytic.orderedDotDensity_measurable
#print axioms ChronosAnalytic.physical_order_coordinate_null
#print axioms ChronosAnalytic.physical_order_coordinate_ae_ne
#print axioms ChronosAnalytic.physical_dot_density_split
#print axioms ChronosAnalytic.physical_symmetric_integral_ordered
#print axioms ChronosAnalytic.physical_null_triangle_measurable
#print axioms ChronosAnalytic.physical_null_triangle_positive
#print axioms ChronosAnalytic.spacelikeMoment_symmetric_dot
#print axioms ChronosAnalytic.spacelikeMoment_ordered_dot

