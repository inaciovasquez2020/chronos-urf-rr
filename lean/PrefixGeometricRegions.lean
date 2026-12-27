import PrefixAnchorRealization

open Set MeasureTheory
open scoped ENNReal

namespace ChronosFinite.Perturbation

noncomputable section

def prefixInnerDiamond (δ : ℝ) : Set PrefixEvent :=
  {x | ‖x.2‖ + δ < x.1 ∧
       ‖x.2‖ + δ < 1 - x.1}

def prefixPastCap (δ : ℝ) : Set PrefixEvent :=
  Chronos.FourEvent.diamond ∩
    {x | x.1 + ‖x.2‖ < δ}

theorem prefix_inner_diamond_open (δ : ℝ) :
    IsOpen (prefixInnerDiamond δ) := by
  unfold prefixInnerDiamond
  exact
    (isOpen_lt
      (f := fun x : PrefixEvent => ‖x.2‖ + δ)
      (g := fun x : PrefixEvent => x.1)
      (by fun_prop) (by fun_prop)).inter
    (isOpen_lt
      (f := fun x : PrefixEvent => ‖x.2‖ + δ)
      (g := fun x : PrefixEvent => 1 - x.1)
      (by fun_prop) (by fun_prop))

theorem prefix_past_cap_open (δ : ℝ) :
    IsOpen (prefixPastCap δ) := by
  unfold prefixPastCap
  exact Chronos.FourEvent.diamond_isOpen.inter
    (isOpen_lt
      (f := fun x : PrefixEvent => x.1 + ‖x.2‖)
      (g := fun _ : PrefixEvent => δ)
      (by fun_prop) (by fun_prop))

theorem prefix_inner_diamond_subset
    (δ : ℝ) (hδ : 0 ≤ δ) :
    prefixInnerDiamond δ ⊆ Chronos.FourEvent.diamond := by
  intro x hx
  change ‖x.2‖ + δ < x.1 ∧
    ‖x.2‖ + δ < 1 - x.1 at hx
  change ‖x.2‖ < x.1 ∧
    ‖x.2‖ < 1 - x.1
  constructor <;> linarith [hx.1, hx.2]

theorem prefix_inner_diamond_antitone :
    Antitone prefixInnerDiamond := by
  intro a b hab x hx
  change ‖x.2‖ + b < x.1 ∧
    ‖x.2‖ + b < 1 - x.1 at hx
  change ‖x.2‖ + a < x.1 ∧
    ‖x.2‖ + a < 1 - x.1
  constructor <;> linarith [hx.1, hx.2]

theorem prefix_past_cap_subset (δ : ℝ) :
    prefixPastCap δ ⊆ Chronos.FourEvent.diamond := by
  intro x hx
  exact hx.1

theorem prefix_past_cap_nonempty
    (δ : ℝ) (hδ : 0 < δ) (hδ1 : δ < 1) :
    (prefixPastCap δ).Nonempty := by
  refine ⟨(δ / 2, 0), ?_⟩
  change
    (‖(0 : EuclideanSpace ℝ (Fin 3))‖ < δ / 2 ∧
     ‖(0 : EuclideanSpace ℝ (Fin 3))‖ < 1 - δ / 2) ∧
    δ / 2 + ‖(0 : EuclideanSpace ℝ (Fin 3))‖ < δ
  simp only [norm_zero, add_zero]
  constructor
  · constructor <;> linarith
  · linarith

theorem prefix_past_cap_volume_positive
    (δ : ℝ) (hδ : 0 < δ) (hδ1 : δ < 1) :
    0 < (volume : Measure PrefixEvent) (prefixPastCap δ) := by
  exact (prefix_past_cap_open δ).measure_pos volume
    (prefix_past_cap_nonempty δ hδ hδ1)

theorem prefix_past_cap_uniform_positive
    (δ : ℝ) (hδ : 0 < δ) (hδ1 : δ < 1) :
    0 < Chronos.FourEvent.uniform (prefixPastCap δ) := by
  unfold Chronos.FourEvent.uniform
  rw [Measure.smul_apply,
      Measure.restrict_apply
        (prefix_past_cap_open δ).measurableSet]
  rw [Set.inter_eq_left.mpr (prefix_past_cap_subset δ)]
  change
    0 < ((volume : Measure PrefixEvent)
      Chronos.FourEvent.diamond)⁻¹ *
      (volume : Measure PrefixEvent) (prefixPastCap δ)
  exact ENNReal.mul_pos
    (ne_of_gt (ENNReal.inv_pos.mpr
      (ne_of_lt Chronos.FourEvent.diamond_volume_lt_top)))
    (ne_of_gt (prefix_past_cap_volume_positive δ hδ hδ1))

theorem prefix_cap_precedes_inner
    (δ : ℝ) (x y : PrefixEvent)
    (hx : x ∈ prefixPastCap δ)
    (hy : y ∈ prefixInnerDiamond δ) :
    physicalChronologicalBefore x y := by
  have hx' : x.1 + ‖x.2‖ < δ := hx.2
  have hy' : ‖y.2‖ + δ < y.1 := hy.1
  unfold physicalChronologicalBefore
  calc
    ‖y.2 - x.2‖ ≤ ‖y.2‖ + ‖x.2‖ :=
      norm_sub_le _ _
    _ < y.1 - x.1 := by linarith

theorem prefix_inner_reverse_mem
    (δ : ℝ) (x : PrefixEvent)
    (hx : x ∈ prefixInnerDiamond δ) :
    physicalReverseEvent x ∈ prefixInnerDiamond δ := by
  change ‖x.2‖ + δ < x.1 ∧
    ‖x.2‖ + δ < 1 - x.1 at hx
  change ‖-x.2‖ + δ < 1 - x.1 ∧
    ‖-x.2‖ + δ < 1 - (1 - x.1)
  rw [norm_neg]
  constructor <;> linarith [hx.1, hx.2]

theorem prefix_inner_precedes_reverse_cap
    (δ : ℝ) (x y : PrefixEvent)
    (hx : x ∈ prefixPastCap δ)
    (hy : y ∈ prefixInnerDiamond δ) :
    physicalChronologicalBefore y (physicalReverseEvent x) := by
  have h :=
    prefix_cap_precedes_inner δ x
      (physicalReverseEvent y) hx
      (prefix_inner_reverse_mem δ y hy)
  have hr :=
    (physical_reverse_chronology
      x (physicalReverseEvent y)).mpr h
  rw [physical_reverse_involution] at hr
  exact hr

end

end ChronosFinite.Perturbation
