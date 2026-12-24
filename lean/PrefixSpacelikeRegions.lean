import PrefixGeometricRegions

open Set MeasureTheory
open scoped ENNReal

namespace ChronosFinite.Perturbation

noncomputable section

abbrev PrefixSpace := EuclideanSpace ℝ (Fin 3)

def prefixSpacelikeBox (c : PrefixSpace) : Set PrefixEvent :=
  {x | |x.1 - 1 / 2| < 1 / 32 ∧
       ‖x.2 - c‖ < 1 / 32}

theorem prefix_spacelike_box_open (c : PrefixSpace) :
    IsOpen (prefixSpacelikeBox c) := by
  unfold prefixSpacelikeBox
  exact
    (isOpen_lt
      (f := fun x : PrefixEvent => |x.1 - 1 / 2|)
      (g := fun _ : PrefixEvent => (1 / 32 : ℝ))
      (by fun_prop) (by fun_prop)).inter
    (isOpen_lt
      (f := fun x : PrefixEvent => ‖x.2 - c‖)
      (g := fun _ : PrefixEvent => (1 / 32 : ℝ))
      (by fun_prop) (by fun_prop))

theorem prefix_spacelike_box_nonempty (c : PrefixSpace) :
    (prefixSpacelikeBox c).Nonempty := by
  refine ⟨(1 / 2, c), ?_⟩
  change |(1 / 2 : ℝ) - 1 / 2| < 1 / 32 ∧
    ‖c - c‖ < 1 / 32
  norm_num

theorem prefix_spacelike_box_inner
    (c : PrefixSpace) (hc : ‖c‖ ≤ 1 / 4) :
    prefixSpacelikeBox c ⊆
      prefixInnerDiamond (1 / 8) := by
  intro x hx
  change |x.1 - 1 / 2| < 1 / 32 ∧
    ‖x.2 - c‖ < 1 / 32 at hx
  have ht := abs_lt.mp hx.1
  have hn : ‖x.2‖ ≤ ‖x.2 - c‖ + ‖c‖ := by
    calc
      ‖x.2‖ = ‖(x.2 - c) + c‖ := by
        rw [sub_add_cancel]
      _ ≤ ‖x.2 - c‖ + ‖c‖ := norm_add_le _ _
  change ‖x.2‖ + 1 / 8 < x.1 ∧
    ‖x.2‖ + 1 / 8 < 1 - x.1
  constructor <;> linarith [ht.1, ht.2, hx.2]

theorem prefix_spacelike_box_diamond
    (c : PrefixSpace) (hc : ‖c‖ ≤ 1 / 4) :
    prefixSpacelikeBox c ⊆ Chronos.FourEvent.diamond := by
  exact (prefix_spacelike_box_inner c hc).trans
    (prefix_inner_diamond_subset (1 / 8) (by norm_num))

theorem prefix_spacelike_box_volume_positive
    (c : PrefixSpace) :
    0 < (volume : Measure PrefixEvent)
      (prefixSpacelikeBox c) := by
  exact (prefix_spacelike_box_open c).measure_pos volume
    (prefix_spacelike_box_nonempty c)

theorem prefix_spacelike_box_uniform_positive
    (c : PrefixSpace) (hc : ‖c‖ ≤ 1 / 4) :
    0 < Chronos.FourEvent.uniform
      (prefixSpacelikeBox c) := by
  unfold Chronos.FourEvent.uniform
  rw [Measure.smul_apply,
      Measure.restrict_apply
        (prefix_spacelike_box_open c).measurableSet]
  rw [Set.inter_eq_left.mpr
    (prefix_spacelike_box_diamond c hc)]
  change
    0 < ((volume : Measure PrefixEvent)
      Chronos.FourEvent.diamond)⁻¹ *
      (volume : Measure PrefixEvent)
        (prefixSpacelikeBox c)
  exact ENNReal.mul_pos
    (ne_of_gt (ENNReal.inv_pos.mpr
      (ne_of_lt Chronos.FourEvent.diamond_volume_lt_top)))
    (ne_of_gt (prefix_spacelike_box_volume_positive c))

theorem prefix_spacelike_box_separation
    (c d : PrefixSpace)
    (hcd : 1 / 4 ≤ ‖d - c‖)
    (x y : PrefixEvent)
    (hx : x ∈ prefixSpacelikeBox c)
    (hy : y ∈ prefixSpacelikeBox d) :
    ¬ physicalChronologicalBefore x y ∧
    ¬ physicalChronologicalBefore y x := by
  change |x.1 - 1 / 2| < 1 / 32 ∧
    ‖x.2 - c‖ < 1 / 32 at hx
  change |y.1 - 1 / 2| < 1 / 32 ∧
    ‖y.2 - d‖ < 1 / 32 at hy

  have htx := abs_lt.mp hx.1
  have hty := abs_lt.mp hy.1

  have hd : ‖d - y.2‖ = ‖y.2 - d‖ := by
    exact norm_sub_rev _ _

  have hsum :
      d - c =
        (d - y.2) + (y.2 - x.2) + (x.2 - c) := by
    abel

  have hn :
      ‖d - c‖ ≤
        ‖d - y.2‖ + ‖y.2 - x.2‖ +
          ‖x.2 - c‖ := by
    calc
      ‖d - c‖ =
          ‖(d - y.2) + (y.2 - x.2) +
            (x.2 - c)‖ := by rw [hsum]
      _ ≤ ‖(d - y.2) + (y.2 - x.2)‖ +
            ‖x.2 - c‖ := norm_add_le _ _
      _ ≤ ‖d - y.2‖ + ‖y.2 - x.2‖ +
            ‖x.2 - c‖ := by
        have htriangle :
            ‖(d - y.2) + (y.2 - x.2)‖ ≤
              ‖d - y.2‖ + ‖y.2 - x.2‖ :=
          norm_add_le (d - y.2) (y.2 - x.2)
        linarith only [htriangle]

  rw [hd] at hn

  have hspace : (3 / 16 : ℝ) < ‖y.2 - x.2‖ := by
    linarith [hx.2, hy.2]

  constructor
  · intro h
    unfold physicalChronologicalBefore at h
    linarith [htx.1, htx.2, hty.1, hty.2]
  · intro h
    unfold physicalChronologicalBefore at h
    rw [norm_sub_rev x.2 y.2] at h
    linarith [htx.1, htx.2, hty.1, hty.2]

theorem prefix_space_unit_vector :
    ∃ u : PrefixSpace, ‖u‖ = 1 := by
  obtain ⟨v, hv⟩ := exists_ne (0 : PrefixSpace)
  have hp : 0 < ‖v‖ := norm_pos_iff.mpr hv
  refine ⟨‖v‖⁻¹ • v, ?_⟩
  rw [norm_smul, Real.norm_eq_abs,
      abs_of_nonneg (inv_nonneg.mpr hp.le)]
  exact inv_mul_cancel₀ hp.ne'

theorem prefix_three_spacelike_centers :
    ∃ a b c : PrefixSpace,
      ‖a‖ ≤ 1 / 4 ∧
      ‖b‖ ≤ 1 / 4 ∧
      ‖c‖ ≤ 1 / 4 ∧
      1 / 4 ≤ ‖b - a‖ ∧
      1 / 4 ≤ ‖c - a‖ ∧
      1 / 4 ≤ ‖c - b‖ := by
  obtain ⟨u, hu⟩ := prefix_space_unit_vector

  have h (r : ℝ) : ‖r • u‖ = |r| := by
    rw [norm_smul, Real.norm_eq_abs, hu, mul_one]

  refine ⟨(-1 / 4 : ℝ) • u, 0,
    (1 / 4 : ℝ) • u, ?_⟩

  have hdiff :
      (1 / 4 : ℝ) • u - (-1 / 4 : ℝ) • u =
        (1 / 2 : ℝ) • u := by
    rw [← sub_smul]
    congr 1 <;> norm_num

  simp only [zero_sub, sub_zero, norm_neg,
    norm_zero, hdiff, h]
  norm_num

theorem prefix_three_spacelike_regions :
    ∃ A B C : Set PrefixEvent,
      IsOpen A ∧ IsOpen B ∧ IsOpen C ∧
      A ⊆ prefixInnerDiamond (1 / 8) ∧
      B ⊆ prefixInnerDiamond (1 / 8) ∧
      C ⊆ prefixInnerDiamond (1 / 8) ∧
      0 < Chronos.FourEvent.uniform A ∧
      0 < Chronos.FourEvent.uniform B ∧
      0 < Chronos.FourEvent.uniform C ∧
      (∀ x ∈ A, ∀ y ∈ B,
        ¬ physicalChronologicalBefore x y ∧
        ¬ physicalChronologicalBefore y x) ∧
      (∀ x ∈ A, ∀ y ∈ C,
        ¬ physicalChronologicalBefore x y ∧
        ¬ physicalChronologicalBefore y x) ∧
      (∀ x ∈ B, ∀ y ∈ C,
        ¬ physicalChronologicalBefore x y ∧
        ¬ physicalChronologicalBefore y x) := by
  obtain ⟨a, b, c, ha, hb, hc, hab, hac, hbc⟩ :=
    prefix_three_spacelike_centers

  exact ⟨prefixSpacelikeBox a,
    prefixSpacelikeBox b,
    prefixSpacelikeBox c,
    prefix_spacelike_box_open a,
    prefix_spacelike_box_open b,
    prefix_spacelike_box_open c,
    prefix_spacelike_box_inner a ha,
    prefix_spacelike_box_inner b hb,
    prefix_spacelike_box_inner c hc,
    prefix_spacelike_box_uniform_positive a ha,
    prefix_spacelike_box_uniform_positive b hb,
    prefix_spacelike_box_uniform_positive c hc,
    fun x hx y hy =>
      prefix_spacelike_box_separation a b hab x y hx hy,
    fun x hx y hy =>
      prefix_spacelike_box_separation a c hac x y hx hy,
    fun x hx y hy =>
      prefix_spacelike_box_separation b c hbc x y hx hy⟩

end

end ChronosFinite.Perturbation
