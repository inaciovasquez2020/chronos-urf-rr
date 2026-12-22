import PhysicalNMotif
import Mathlib.Tactic

open MeasureTheory Set
open scoped ENNReal

namespace ChronosFinite

noncomputable section

set_option maxHeartbeats 8000000

def nAngularThreshold
    (a b c d : ℝ) : ℝ :=
  1 - 2*((c-a)*(d-b))/((b-a)*(d-c))

def nAngularFraction
    (a b c d : ℝ) : ℝ≥0∞ :=
  if a < c ∧ b < d then
    if b ≤ c then 1
    else ENNReal.ofReal
      (((c-a)*(d-b))/((b-a)*(d-c)))
  else 0

theorem n_angular_denominator_positive
    (a b c d : ℝ)
    (hab : a < b)
    (hcd : c < d) :
    0 < (b-a)*(d-c) := by
  exact mul_pos (sub_pos.mpr hab)
    (sub_pos.mpr hcd)

theorem n_angular_numerator_difference
    (a b c d : ℝ) :
    (c-a)*(d-b)-(b-a)*(d-c) =
      (c-b)*(d-a) := by
  ring

theorem n_angular_causal_iff
    (a b c d q : ℝ)
    (hab : a < b)
    (hcd : c < d)
    (hq : q ∈ Ioo (-1 : ℝ) 1) :
    (0 < (c+d-a-b)/2 ∧
      ((d-c)/2)^2 + ((b-a)/2)^2 -
        2*((d-c)/2)*((b-a)/2)*q <
          ((c+d-a-b)/2)^2) ↔
      a < c ∧ b < d ∧
        nAngularThreshold a b c d < q := by
  let K : ℝ := (c-a)*(d-b)
  let D : ℝ := (b-a)*(d-c)

  have hD : 0 < D :=
    n_angular_denominator_positive
      a b c d hab hcd

  have hid :
      2*(((c+d-a-b)/2)^2 -
        (((d-c)/2)^2 + ((b-a)/2)^2 -
          2*((d-c)/2)*((b-a)/2)*q)) =
        2*K-(1-q)*D := by
    dsimp [K,D]
    ring

  constructor
  · rintro ⟨ht,hs⟩

    have hp : 0 < (1-q)*D :=
      mul_pos (sub_pos.mpr hq.2) hD

    have hineq : (1-q)*D < 2*K := by
      linarith only [hid,hs]

    have hK : 0 < K := by
      linarith only [hp,hineq]

    have ha : a < c := by
      by_contra hn
      have hn' : c-a ≤ 0 := by
        linarith
      have hd' : 0 ≤ d-b := by
        linarith
      have hbad : K ≤ 0 :=
        mul_nonpos_of_nonpos_of_nonneg hn' hd'
      exact (not_lt_of_ge hbad) hK

    have hb : b < d := by
      by_contra hn
      have hn' : d-b ≤ 0 := by
        linarith
      have ha' : 0 ≤ c-a := by
        linarith
      have hbad : K ≤ 0 :=
        mul_nonpos_of_nonneg_of_nonpos ha' hn'
      exact (not_lt_of_ge hbad) hK

    have hr : 1-q < 2*K/D :=
      (lt_div_iff₀ hD).2 hineq

    refine ⟨ha,hb,?_⟩
    change 1-2*K/D < q
    linarith

  · rintro ⟨ha,hb,hq'⟩

    have ht : 0 < (c+d-a-b)/2 := by
      linarith

    change 1-2*K/D < q at hq'

    have hr : 1-q < 2*K/D := by
      linarith

    have hineq : (1-q)*D < 2*K :=
      (lt_div_iff₀ hD).1 hr

    refine ⟨ht,?_⟩
    linarith only [hid,hineq]

private theorem n_threshold_integral
    (T : ℝ) :
    (∫⁻ q in Ioo (-1 : ℝ) 1,
      if T < q then (1 : ℝ≥0∞) else 0) =
      volume (Ioi T ∩ Ioo (-1 : ℝ) 1) := by
  classical

  have he :
      (fun q : ℝ =>
        if T < q then (1 : ℝ≥0∞) else 0) =
      (Ioi T).indicator
        (fun _ : ℝ => (1 : ℝ≥0∞)) := by
    funext q
    by_cases h : T < q
    · have hm : q ∈ Ioi T := h
      rw [if_pos h,
        Set.indicator_of_mem hm]
    · have hm : q ∉ Ioi T := h
      rw [if_neg h,
        Set.indicator_of_notMem hm]

  rw [he,
    lintegral_indicator measurableSet_Ioi,
    lintegral_const,
    one_mul,
    Measure.restrict_apply_univ,
    Measure.restrict_apply measurableSet_Ioi]

private theorem n_threshold_full
    (T : ℝ)
    (hT : T ≤ -1) :
    ENNReal.ofReal (1/2 : ℝ) *
      (∫⁻ q in Ioo (-1 : ℝ) 1,
        if T < q then (1 : ℝ≥0∞) else 0) =
      1 := by
  rw [n_threshold_integral]

  have he :
      Ioi T ∩ Ioo (-1 : ℝ) 1 =
        Ioo (-1 : ℝ) 1 := by
    ext q
    constructor
    · intro h
      exact h.2
    · intro h
      exact ⟨lt_of_le_of_lt hT h.1,h⟩

  rw [he,Real.volume_Ioo]
  norm_num
  calc
    ENNReal.ofReal (1/2 : ℝ) * 2 =
        ENNReal.ofReal (1/2 : ℝ) *
          ENNReal.ofReal (2 : ℝ) := by norm_num
    _ = ENNReal.ofReal ((1/2 : ℝ)*2) := by
      rw [← ENNReal.ofReal_mul
        (by norm_num : (0 : ℝ) ≤ 1/2)]
    _ = 1 := by norm_num

private theorem n_threshold_partial
    (T : ℝ)
    (hT₁ : -1 < T)
    (hT₂ : T < 1) :
    ENNReal.ofReal (1/2 : ℝ) *
      (∫⁻ q in Ioo (-1 : ℝ) 1,
        if T < q then (1 : ℝ≥0∞) else 0) =
      ENNReal.ofReal ((1-T)/2) := by
  rw [n_threshold_integral]

  have he :
      Ioi T ∩ Ioo (-1 : ℝ) 1 =
        Ioo T 1 := by
    ext q
    constructor
    · intro h
      exact ⟨h.1,h.2.2⟩
    · intro h
      exact ⟨h.1,
        lt_trans hT₁ h.1,h.2⟩

  rw [he,Real.volume_Ioo,
    ← ENNReal.ofReal_mul
      (by norm_num : (0 : ℝ) ≤ 1/2)]

  congr 1
  ring

theorem physical_n_angular_threshold_exact
    (a b c d : ℝ)
    (hab : a < b)
    (hcd : c < d) :
    ENNReal.ofReal (1/2 : ℝ) *
      (∫⁻ q in Ioo (-1 : ℝ) 1,
        if a < c ∧ b < d ∧
          nAngularThreshold a b c d < q
        then (1 : ℝ≥0∞) else 0) =
      nAngularFraction a b c d := by
  classical

  let K : ℝ := (c-a)*(d-b)
  let D : ℝ := (b-a)*(d-c)

  have hD : 0 < D :=
    n_angular_denominator_positive
      a b c d hab hcd

  by_cases h : a < c ∧ b < d

  · have hK : 0 < K :=
      mul_pos (sub_pos.mpr h.1)
        (sub_pos.mpr h.2)

    have he :
        (fun q : ℝ =>
          if a < c ∧ b < d ∧
            nAngularThreshold a b c d < q
          then (1 : ℝ≥0∞) else 0) =
        fun q : ℝ =>
          if nAngularThreshold a b c d < q
          then (1 : ℝ≥0∞) else 0 := by
      funext q
      simp [h.1,h.2]

    rw [he]
    unfold nAngularFraction
    rw [if_pos h]

    by_cases hf : b ≤ c

    · rw [if_pos hf]

      have hda : 0 ≤ d-a := by
        linarith [h.1,h.2]

      have hprod :
          0 ≤ (c-b)*(d-a) :=
        mul_nonneg (sub_nonneg.mpr hf) hda

      have hdiff : K-D = (c-b)*(d-a) := by
        dsimp [K,D]
        exact n_angular_numerator_difference
          a b c d

      have hDK : D ≤ K := by
        linarith only [hprod,hdiff]

      have hratio : 1 ≤ K/D := by
        apply (le_div_iff₀ hD).2
        simpa only [one_mul] using hDK

      have hT :
          nAngularThreshold a b c d ≤ -1 := by
        change 1-2*K/D ≤ -1
        rw [mul_div_assoc]
        linarith

      exact n_threshold_full _ hT

    · rw [if_neg hf]

      have hcb : c < b := lt_of_not_ge hf

      have hda : 0 < d-a := by
        linarith [h.1,h.2]

      have hprod :
          (c-b)*(d-a) < 0 :=
        mul_neg_of_neg_of_pos
          (sub_neg.mpr hcb) hda

      have hdiff : K-D = (c-b)*(d-a) := by
        dsimp [K,D]
        exact n_angular_numerator_difference
          a b c d

      have hKD : K < D := by
        linarith only [hprod,hdiff]

      have hr₁ : 0 < K/D :=
        div_pos hK hD

      have hr₂ : K/D < 1 := by
        apply (div_lt_iff₀ hD).2
        simpa only [one_mul] using hKD

      have hT₁ :
          -1 < nAngularThreshold a b c d := by
        change -1 < 1-2*K/D
        rw [mul_div_assoc]
        linarith

      have hT₂ :
          nAngularThreshold a b c d < 1 := by
        change 1-2*K/D < 1
        rw [mul_div_assoc]
        linarith

      rw [n_threshold_partial _ hT₁ hT₂]

      congr 1
      change
        (1-(1-2*K/D))/2 = K/D
      ring

  · have he :
        (fun q : ℝ =>
          if a < c ∧ b < d ∧
            nAngularThreshold a b c d < q
          then (1 : ℝ≥0∞) else 0) =
        fun _ : ℝ => 0 := by
      funext q
      have hn :
          ¬ (a < c ∧ b < d ∧
            nAngularThreshold a b c d < q) :=
        fun hp => h ⟨hp.1,hp.2.1⟩
      exact if_neg hn

    rw [he]
    simp [nAngularFraction,h]

theorem physical_n_angular_fraction_exact
    (a b c d : ℝ)
    (hab : a < b)
    (hcd : c < d) :
    ENNReal.ofReal (1/2 : ℝ) *
      (∫⁻ q in Ioo (-1 : ℝ) 1,
        if 0 < (c+d-a-b)/2 ∧
          ((d-c)/2)^2 + ((b-a)/2)^2 -
            2*((d-c)/2)*((b-a)/2)*q <
              ((c+d-a-b)/2)^2
        then (1 : ℝ≥0∞) else 0) =
      nAngularFraction a b c d := by
  classical

  have he :
      (∫⁻ q in Ioo (-1 : ℝ) 1,
        if 0 < (c+d-a-b)/2 ∧
          ((d-c)/2)^2 + ((b-a)/2)^2 -
            2*((d-c)/2)*((b-a)/2)*q <
              ((c+d-a-b)/2)^2
        then (1 : ℝ≥0∞) else 0) =
      ∫⁻ q in Ioo (-1 : ℝ) 1,
        if a < c ∧ b < d ∧
          nAngularThreshold a b c d < q
        then (1 : ℝ≥0∞) else 0 := by
    apply lintegral_congr_ae

    filter_upwards
      [ae_restrict_mem measurableSet_Ioo]
      with q hq

    have hiff :=
      n_angular_causal_iff
        a b c d q hab hcd hq

    by_cases h :
        a < c ∧ b < d ∧
          nAngularThreshold a b c d < q

    · rw [if_pos (hiff.mpr h),
        if_pos h]

    · rw [if_neg
          (fun hp => h (hiff.mp hp)),
        if_neg h]

  rw [he,
    physical_n_angular_threshold_exact
      a b c d hab hcd]

end
end ChronosFinite

#print axioms ChronosFinite.n_angular_denominator_positive
#print axioms ChronosFinite.n_angular_numerator_difference
#print axioms ChronosFinite.n_angular_causal_iff
#print axioms ChronosFinite.physical_n_angular_threshold_exact
#print axioms ChronosFinite.physical_n_angular_fraction_exact
