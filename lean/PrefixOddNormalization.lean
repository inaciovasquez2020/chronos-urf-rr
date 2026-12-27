import PrefixReversal

open MeasureTheory

namespace ChronosFinite.Perturbation

noncomputable section

theorem physical_reverse_integral
    (f : PrefixEvent → ℝ)
    (hf : Measurable f) :
    (∫ x, f (physicalReverseEvent x)
      ∂Chronos.FourEvent.uniform) =
    ∫ x, f x ∂Chronos.FourEvent.uniform := by
  have h := physical_reverse_uniform_preserving
  have hm :
      AEStronglyMeasurable f
        (Measure.map physicalReverseEvent
          Chronos.FourEvent.uniform) :=
    hf.aestronglyMeasurable
  calc
    _ = ∫ x, f x ∂Measure.map
          physicalReverseEvent
          Chronos.FourEvent.uniform :=
      (integral_map h.measurable.aemeasurable hm).symm
    _ = _ := by rw [h.map_eq]

theorem physical_odd_mean_zero
    (f : PrefixEvent → ℝ)
    (hf : Measurable f)
    (hodd : ∀ x,
      f (physicalReverseEvent x) = -f x) :
    (∫ x, f x ∂Chronos.FourEvent.uniform) = 0 := by
  have h := physical_reverse_integral f hf
  have he :
      (∫ x, f (physicalReverseEvent x)
        ∂Chronos.FourEvent.uniform) =
      ∫ x, -f x ∂Chronos.FourEvent.uniform := by
    apply integral_congr_ae
    exact Filter.Eventually.of_forall hodd
  rw [he, integral_neg] at h
  linarith only [h]

def physicalOddPart
    (h : PrefixEvent → ℝ)
    (x : PrefixEvent) : ℝ :=
  h x - h (physicalReverseEvent x)

theorem physical_odd_part_measurable
    (h : PrefixEvent → ℝ)
    (hh : Measurable h) :
    Measurable (physicalOddPart h) := by
  exact hh.sub
    (hh.comp physical_reverse_uniform_preserving.measurable)

theorem physical_odd_part_reversal
    (h : PrefixEvent → ℝ)
    (x : PrefixEvent) :
    physicalOddPart h (physicalReverseEvent x) =
      -physicalOddPart h x := by
  unfold physicalOddPart
  rw [physical_reverse_involution]
  ring

theorem physical_odd_part_bounds
    (h : PrefixEvent → ℝ)
    (hb : ∀ x, 0 ≤ h x ∧ h x ≤ 1)
    (x : PrefixEvent) :
    |physicalOddPart h x| ≤ 1 := by
  unfold physicalOddPart
  obtain ⟨h0, h1⟩ := hb x
  obtain ⟨r0, r1⟩ := hb (physicalReverseEvent x)
  apply abs_le.mpr
  constructor <;> linarith

theorem physical_odd_part_mean_zero
    (h : PrefixEvent → ℝ)
    (hh : Measurable h) :
    (∫ x, physicalOddPart h x
      ∂Chronos.FourEvent.uniform) = 0 := by
  exact physical_odd_mean_zero
    (physicalOddPart h)
    (physical_odd_part_measurable h hh)
    (physical_odd_part_reversal h)

end

end ChronosFinite.Perturbation
