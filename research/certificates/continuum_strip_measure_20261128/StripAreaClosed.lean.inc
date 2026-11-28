/-! Append after the two verified continuum modules in the combined replay.
The target is the actual product Lebesgue measure of the original stripRegion. -/

open MeasureTheory Set
open scoped ENNReal Interval

namespace Chronos.CosmologyBridge.Continuum

def stripLength (b d x : ℝ) : ℝ :=
  max (min b (x+d) - max (-b) (x-d)) 0

def stripTail (b d x : ℝ) : ℝ :=
  max (x+(b-d)) 0 - max (x+(-b-d)) 0

theorem stripLength_eq_tails (b d x : ℝ) (hb : 0 ≤ b) (hd : 0 ≤ d) :
    stripLength b d x = 2*b - stripTail b d x - stripTail b d (-x) := by
  unfold stripLength stripTail
  by_cases hl : x+d ≤ -b
  · rw [min_eq_right (show x+d ≤ b by linarith),
        max_eq_left (show x-d ≤ -b by linarith),
        max_eq_right (show x+d - -b ≤ 0 by linarith),
        max_eq_right (show x+(b-d) ≤ 0 by linarith),
        max_eq_right (show x+(-b-d) ≤ 0 by linarith),
        max_eq_left (show 0 ≤ -x+(b-d) by linarith),
        max_eq_left (show 0 ≤ -x+(-b-d) by linarith)] <;> ring
  · by_cases hr : b ≤ x-d
    · rw [min_eq_left (show b ≤ x+d by linarith),
          max_eq_right (show -b ≤ x-d by linarith),
          max_eq_right (show b-(x-d) ≤ 0 by linarith),
          max_eq_left (show 0 ≤ x+(b-d) by linarith),
          max_eq_left (show 0 ≤ x+(-b-d) by linarith),
          max_eq_right (show -x+(b-d) ≤ 0 by linarith),
          max_eq_right (show -x+(-b-d) ≤ 0 by linarith)] <;> ring
    · have hlen : max (-b) (x-d) ≤ min b (x+d) :=
        le_min (max_le (by linarith) (by linarith))
          (max_le (by linarith) (by linarith))
      rw [max_eq_left (sub_nonneg.mpr hlen),
          max_eq_right (show x+(-b-d) ≤ 0 by linarith),
          max_eq_right (show -x+(-b-d) ≤ 0 by linarith)]
      by_cases h1 : x-d ≤ -b
      · rw [max_eq_left h1, max_eq_right (show x+(b-d) ≤ 0 by linarith)]
        by_cases h2 : x+d ≤ b
        · rw [min_eq_right h2, max_eq_left (show 0 ≤ -x+(b-d) by linarith)] <;> ring
        · rw [min_eq_left (show b ≤ x+d by linarith),
              max_eq_right (show -x+(b-d) ≤ 0 by linarith)] <;> ring
      · rw [max_eq_right (show -b ≤ x-d by linarith),
            max_eq_left (show 0 ≤ x+(b-d) by linarith)]
        by_cases h2 : x+d ≤ b
        · rw [min_eq_right h2, max_eq_left (show 0 ≤ -x+(b-d) by linarith)] <;> ring
        · rw [min_eq_left (show b ≤ x+d by linarith),
              max_eq_right (show -x+(b-d) ≤ 0 by linarith)] <;> ring

private theorem continuous_shiftRamp (c : ℝ) :
    Continuous (fun x : ℝ => max (x+c) 0) :=
  (continuous_id.add continuous_const).max continuous_const

private theorem continuous_stripTail (b d : ℝ) : Continuous (stripTail b d) :=
  (continuous_shiftRamp (b-d)).sub (continuous_shiftRamp (-b-d))

private theorem continuous_stripLength (b d : ℝ) : Continuous (stripLength b d) := by
  unfold stripLength
  exact ((continuous_const.min (continuous_id.add continuous_const)).sub
    (continuous_const.max (continuous_id.sub continuous_const))).max continuous_const

theorem integral_shiftRamp (u v c : ℝ) (h : u ≤ v) :
    (∫ x in u..v, max (x+c) 0) =
      ((max (v+c) 0)^2 - (max (u+c) 0)^2)/2 := by
  rw [intervalIntegral.integral_comp_add_right (fun t : ℝ => max t 0) c]
  exact integral_positivePart (u+c) (v+c) (by linarith)

theorem integral_stripTail (a b d : ℝ) (ha : 0 ≤ a) (hb : 0 ≤ b) (hd : 0 ≤ d) :
    (∫ x in -a..a, stripTail b d x) =
      ((max (a+b-d) 0)^2 - (max (b-a-d) 0)^2 -
        (max (a-b-d) 0)^2)/2 := by
  unfold stripTail
  rw [intervalIntegral.integral_sub
    ((continuous_shiftRamp (b-d)).intervalIntegrable (-a) a)
    ((continuous_shiftRamp (-b-d)).intervalIntegrable (-a) a),
    integral_shiftRamp (-a) a (b-d) (by linarith),
    integral_shiftRamp (-a) a (-b-d) (by linarith),
    max_eq_right (show -a+(-b-d) ≤ 0 by linarith)]
  rw [show a+(b-d)=a+b-d by ring,
      show -a+(b-d)=b-a-d by ring,
      show a+(-b-d)=a-b-d by ring] <;> ring

theorem integral_stripLength_closed (a b d : ℝ)
    (ha : 0 ≤ a) (hb : 0 ≤ b) (hd : 0 ≤ d) :
    (∫ x in -a..a, stripLength b d x) =
      4*a*b - (max (a+b-d) 0)^2 + (max (|a-b|-d) 0)^2 := by
  have ht : Continuous (stripTail b d) := continuous_stripTail b d
  have htr : Continuous (fun x : ℝ => stripTail b d (-x)) := ht.comp continuous_neg
  have hc : Continuous (fun _ : ℝ => 2*b) := continuous_const
  have hr : (∫ x in -a..a, stripTail b d (-x)) =
      ∫ x in -a..a, stripTail b d x := by
    simpa only [neg_neg] using
      (intervalIntegral.integral_comp_neg (a := -a) (b := a) (stripTail b d))
  calc
    (∫ x in -a..a, stripLength b d x) =
        ∫ x in -a..a, (2*b - stripTail b d x - stripTail b d (-x)) := by
      apply intervalIntegral.integral_congr
      intro x _
      exact stripLength_eq_tails b d x hb hd
    _ = _ := by
      rw [intervalIntegral.integral_sub
        ((hc.sub ht).intervalIntegrable (-a) a) (htr.intervalIntegrable (-a) a),
        intervalIntegral.integral_sub (hc.intervalIntegrable (-a) a)
          (ht.intervalIntegrable (-a) a),
        hr, integral_stripTail a b d ha hb hd, intervalIntegral.integral_const,
        smul_eq_mul]
      rcases le_total b a with h | h
      · rw [abs_of_nonneg (sub_nonneg.mpr h),
            max_eq_right (show b-a-d ≤ 0 by linarith)] <;> ring
      · rw [abs_of_nonpos (sub_nonpos.mpr h),
            max_eq_right (show a-b-d ≤ 0 by linarith),
            show -(a-b)-d=b-a-d by ring] <;> ring

/-- Actual product Lebesgue measure, with no assumed evaluation of the slice integral. -/
theorem stripRegion_prod_volume_closed (a b d : ℝ)
    (ha : 0 ≤ a) (hb : 0 ≤ b) (hd : 0 ≤ d) :
    ((volume : Measure ℝ).prod volume) (stripRegion a b d) =
      ENNReal.ofReal (4*a*b - (max (a+b-d) 0)^2 + (max (|a-b|-d) 0)^2) := by
  classical
  have haa : -a ≤ a := by linarith
  have hi : IntegrableOn (stripLength b d) (Icc (-a) a) volume :=
    (intervalIntegrable_iff_integrableOn_Icc_of_le haa).mp
      ((continuous_stripLength b d).intervalIntegrable (-a) a)
  have hn : 0 ≤ᵐ[(volume : Measure ℝ).restrict (Icc (-a) a)] stripLength b d :=
    Filter.Eventually.of_forall (fun x => le_max_right _ _)
  rw [stripRegion_prod_volume_eq_lintegral]
  calc
    (∫⁻ x : ℝ, (if x ∈ Icc (-a) a then
        ENNReal.ofReal (min b (x+d)-max (-b) (x-d)) else 0) ∂volume) =
        ∫⁻ x : ℝ, (Icc (-a) a).indicator
          (fun t => ENNReal.ofReal (stripLength b d t)) x ∂volume := by
      apply lintegral_congr
      intro x
      by_cases hx : x ∈ Icc (-a) a
      · rw [if_pos hx, indicator_of_mem hx, stripLength]
        by_cases h : 0 ≤ min b (x+d)-max (-b) (x-d)
        · rw [max_eq_left h]
        · have h' : min b (x+d)-max (-b) (x-d) ≤ 0 := by linarith
          rw [max_eq_right h', ENNReal.ofReal_eq_zero.mpr h', ENNReal.ofReal_zero]
      · rw [if_neg hx, indicator_of_notMem hx]
    _ = _ := by
      rw [lintegral_indicator measurableSet_Icc,
          ← ofReal_integral_eq_lintegral_ofReal hi hn,
          integral_Icc_eq_integral_Ioc, ← intervalIntegral.integral_of_le haa,
          integral_stripLength_closed a b d ha hb hd]

#print axioms stripLength_eq_tails
#print axioms integral_shiftRamp
#print axioms integral_stripTail
#print axioms integral_stripLength_closed
#print axioms stripRegion_prod_volume_closed

end Chronos.CosmologyBridge.Continuum
