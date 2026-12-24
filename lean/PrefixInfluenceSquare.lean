import PrefixOddNormalization

open MeasureTheory

namespace ChronosFinite.Perturbation

noncomputable section

theorem odd_part_cross_integrable
    (h : PrefixEvent → ℝ)
    (hh : Measurable h)
    (hb : ∀ x, 0 ≤ h x ∧ h x ≤ 1) :
    Integrable
      (fun x => h x * physicalOddPart h x)
      Chronos.FourEvent.uniform := by
  apply bounded_observable_integrable
    Chronos.FourEvent.uniform _ 1
  · exact
      (hh.mul
        (physical_odd_part_measurable h hh)).aestronglyMeasurable
  · apply Filter.Eventually.of_forall
    intro x
    rw [Real.norm_eq_abs, abs_mul,
      abs_of_nonneg (hb x).1]
    calc
      _ ≤ h x * 1 :=
        mul_le_mul_of_nonneg_left
          (physical_odd_part_bounds h hb x) (hb x).1
      _ ≤ 1 := by simpa using (hb x).2

theorem odd_part_reverse_cross_integrable
    (h : PrefixEvent → ℝ)
    (hh : Measurable h)
    (hb : ∀ x, 0 ≤ h x ∧ h x ≤ 1) :
    Integrable
      (fun x => h (physicalReverseEvent x) *
        physicalOddPart h x)
      Chronos.FourEvent.uniform := by
  apply bounded_observable_integrable
    Chronos.FourEvent.uniform _ 1
  · exact
      ((hh.comp
        physical_reverse_uniform_preserving.measurable).mul
        (physical_odd_part_measurable h hh)).aestronglyMeasurable
  · apply Filter.Eventually.of_forall
    intro x
    rw [Real.norm_eq_abs, abs_mul,
      abs_of_nonneg (hb (physicalReverseEvent x)).1]
    calc
      _ ≤ h (physicalReverseEvent x) * 1 :=
        mul_le_mul_of_nonneg_left
          (physical_odd_part_bounds h hb x)
          (hb (physicalReverseEvent x)).1
      _ ≤ 1 := by
        simpa using (hb (physicalReverseEvent x)).2

theorem odd_part_reverse_cross_identity
    (h : PrefixEvent → ℝ)
    (hh : Measurable h) :
    (∫ x, h (physicalReverseEvent x) *
      physicalOddPart h x ∂Chronos.FourEvent.uniform) =
    -(∫ x, h x * physicalOddPart h x
      ∂Chronos.FourEvent.uniform) := by
  let g : PrefixEvent → ℝ :=
    fun x => h x * physicalOddPart h x
  have hg : Measurable g :=
    hh.mul (physical_odd_part_measurable h hh)
  have H := physical_reverse_integral g hg
  have E :
      (∫ x, g (physicalReverseEvent x)
        ∂Chronos.FourEvent.uniform) =
      -(∫ x, h (physicalReverseEvent x) *
        physicalOddPart h x
        ∂Chronos.FourEvent.uniform) := by
    rw [← integral_neg]
    apply integral_congr_ae
    apply Filter.Eventually.of_forall
    intro x
    change h (physicalReverseEvent x) *
      physicalOddPart h (physicalReverseEvent x) =
      -(h (physicalReverseEvent x) * physicalOddPart h x)
    rw [physical_odd_part_reversal]
    ring
  rw [E] at H
  change
    -(∫ x, h (physicalReverseEvent x) *
      physicalOddPart h x ∂Chronos.FourEvent.uniform) =
    ∫ x, h x * physicalOddPart h x
      ∂Chronos.FourEvent.uniform at H
  linarith only [H]

theorem canonical_odd_square_identity
    (h : PrefixEvent → ℝ)
    (hh : Measurable h)
    (hb : ∀ x, 0 ≤ h x ∧ h x ≤ 1) :
    2 * (∫ x, h x * physicalOddPart h x
      ∂Chronos.FourEvent.uniform) =
    ∫ x, physicalOddPart h x ^ 2
      ∂Chronos.FourEvent.uniform := by
  have hi := odd_part_cross_integrable h hh hb
  have hj := odd_part_reverse_cross_integrable h hh hb
  have H := integral_sub hi hj
  simp only [Pi.sub_apply] at H
  have E :
      (∫ x, physicalOddPart h x ^ 2
        ∂Chronos.FourEvent.uniform) =
      ∫ x, h x * physicalOddPart h x -
        h (physicalReverseEvent x) * physicalOddPart h x
        ∂Chronos.FourEvent.uniform := by
    apply integral_congr_ae
    apply Filter.Eventually.of_forall
    intro x
    unfold physicalOddPart
    ring
  rw [E, H, odd_part_reverse_cross_identity h hh]
  ring

theorem canonical_odd_cross_nonnegative
    (h : PrefixEvent → ℝ)
    (hh : Measurable h)
    (hb : ∀ x, 0 ≤ h x ∧ h x ≤ 1) :
    0 ≤ ∫ x, h x * physicalOddPart h x
      ∂Chronos.FourEvent.uniform := by
  have H := canonical_odd_square_identity h hh hb
  have hn :
      0 ≤ ∫ x, physicalOddPart h x ^ 2
        ∂Chronos.FourEvent.uniform :=
    integral_nonneg (fun x => sq_nonneg _)
  linarith only [H, hn]

end

end ChronosFinite.Perturbation
