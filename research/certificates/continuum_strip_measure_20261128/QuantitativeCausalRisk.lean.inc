/-! Quantitative completion candidate for the existing dimensionless pair law.
    Compile only after IntegratedCausalRisk passes its separate gate. -/

open MeasureTheory Set
open scoped ENNReal

namespace Chronos.CosmologyBridge.Continuum

def eventBox (l u r : ℝ) : Set VisibleEvent :=
  Icc l u ×ˢ (Icc (-r) r ×ˢ (Icc (-r) r ×ˢ Icc (-r) r))

def largeVisibleBox : Set VisibleEventPair :=
  eventBox (-1) 1 1 ×ˢ eventBox (-1) 1 1

def smallVisibleBox : Set VisibleEventPair :=
  eventBox (-3/8) (-1/8) (1/32) ×ˢ eventBox (1/8) (3/8) (1/32)

def largeHiddenBox : Set HiddenEventPair := Icc (-1) 1 ×ˢ Icc (-1) 1
def nearHiddenBox : Set HiddenEventPair := Icc (-1/32) (1/32) ×ˢ Icc (-1/32) (1/32)
def farHiddenBox : Set HiddenEventPair := Icc (-1/2) (-7/16) ×ˢ Icc (7/16) (1/2)

private theorem sq_upper (x r : ℝ) (hl : -r ≤ x) (hu : x ≤ r) :
    x^2 ≤ r^2 := by nlinarith [mul_nonneg (sub_nonneg.mpr hu) (by linarith : 0 ≤ r+x)]

private theorem unit_of_sq (x : ℝ) (h : x^2 ≤ 1) : x ∈ Icc (-1) 1 := by
  constructor <;> nlinarith [sq_nonneg (x-1), sq_nonneg (x+1)]

private theorem event_unit_bounds (s x y z h : ℝ) (hs : |s| ≤ 1)
    (hh : x^2+y^2+z^2+h^2 ≤ (1-|s|)^2) :
    (s,x,y,z) ∈ eventBox (-1) 1 1 ∧ h ∈ Icc (-1) 1 := by
  have hs' : (1-|s|)^2 ≤ 1 := by
    have hn := abs_nonneg s
    nlinarith [mul_nonneg (sub_nonneg.mpr hs) hn]
  have hsum := hh.trans hs'
  exact ⟨⟨abs_le.mp hs, unit_of_sq x (by nlinarith [sq_nonneg y,sq_nonneg z,sq_nonneg h]),
    unit_of_sq y (by nlinarith [sq_nonneg x,sq_nonneg z,sq_nonneg h]),
    unit_of_sq z (by nlinarith [sq_nonneg x,sq_nonneg y,sq_nonneg h])⟩,
    unit_of_sq h (by nlinarith [sq_nonneg x,sq_nonneg y,sq_nonneg z])⟩

theorem pairSupport_subset_largeBox :
    pairSupport ⊆ largeVisibleBox ×ˢ largeHiddenBox := by
  rintro ⟨⟨⟨s,x,y,z⟩,⟨t,X,Y,Z⟩⟩,⟨h,k⟩⟩ hp
  change ((|s| ≤ 1 ∧ x^2+y^2+z^2+h^2 ≤ (1-|s|)^2) ∧ |t| ≤ 1) ∧
    X^2+Y^2+Z^2+k^2 ≤ (1-|t|)^2 at hp
  obtain ⟨⟨⟨hs,hh⟩,ht⟩,hk⟩ := hp
  obtain ⟨hv,hu⟩ := event_unit_bounds s x y z h hs hh
  obtain ⟨hw,hv'⟩ := event_unit_bounds t X Y Z k ht hk
  exact ⟨⟨hv,hw⟩,⟨hu,hv'⟩⟩

private theorem small_event_support (s x y z h : ℝ)
    (hs : s ∈ Icc (-3/8 : ℝ) (3/8))
    (hx : x ∈ Icc (-1/32 : ℝ) (1/32))
    (hy : y ∈ Icc (-1/32 : ℝ) (1/32))
    (hz : z ∈ Icc (-1/32 : ℝ) (1/32))
    (hh : h ∈ Icc (-1/2 : ℝ) (1/2)) :
    |s| ≤ 1 ∧ x^2+y^2+z^2+h^2 ≤ (1-|s|)^2 := by
  have hs' : |s| ≤ 3/8 := abs_le.mpr ⟨by linarith [hs.1], hs.2⟩
  have hlow : (5/8 : ℝ)^2 ≤ (1-|s|)^2 := by
    nlinarith [mul_nonneg (show 0 ≤ 3/8-|s| by linarith)
      (show 0 ≤ 1-|s|+5/8 by linarith)]
  exact ⟨by linarith, by
    nlinarith [sq_upper x (1/32) (by linarith [hx.1]) hx.2, sq_upper y (1/32) (by linarith [hy.1]) hy.2,
      sq_upper z (1/32) (by linarith [hz.1]) hz.2, sq_upper h (1/2) (by linarith [hh.1]) hh.2]⟩

theorem small_near_subset_causal :
    smallVisibleBox ×ˢ nearHiddenBox ⊆ pairSupport ∩ pairCausal := by
  rintro ⟨⟨⟨s,x,y,z⟩,⟨t,X,Y,Z⟩⟩,⟨h,k⟩⟩ hm
  change ((s ∈ Icc (-3/8 : ℝ) (-1/8) ∧ x ∈ Icc (-(1/32) : ℝ) (1/32) ∧
    y ∈ Icc (-(1/32) : ℝ) (1/32) ∧ z ∈ Icc (-(1/32) : ℝ) (1/32)) ∧
    (t ∈ Icc (1/8 : ℝ) (3/8) ∧ X ∈ Icc (-(1/32) : ℝ) (1/32) ∧
    Y ∈ Icc (-(1/32) : ℝ) (1/32) ∧ Z ∈ Icc (-(1/32) : ℝ) (1/32))) ∧
    (h ∈ Icc (-1/32 : ℝ) (1/32) ∧ k ∈ Icc (-1/32 : ℝ) (1/32)) at hm
  obtain ⟨⟨⟨hs,hx,hy,hz⟩,⟨ht,hX,hY,hZ⟩⟩,hh,hk⟩ := hm
  have hp := small_event_support s x y z h
    ⟨hs.1,by linarith [hs.2]⟩ ⟨by linarith [hx.1], hx.2⟩ ⟨by linarith [hy.1], hy.2⟩ ⟨by linarith [hz.1], hz.2⟩
    ⟨by linarith [hh.1],by linarith [hh.2]⟩
  have hq := small_event_support t X Y Z k
    ⟨by linarith [ht.1],ht.2⟩ ⟨by linarith [hX.1], hX.2⟩ ⟨by linarith [hY.1], hY.2⟩ ⟨by linarith [hZ.1], hZ.2⟩
    ⟨by linarith [hk.1],by linarith [hk.2]⟩
  refine ⟨⟨⟨hp,hq.1⟩,hq.2⟩,?_⟩
  change (x-X)^2+(y-Y)^2+(z-Z)^2+(h-k)^2 ≤ (s-t)^2
  have hd : (1/4 : ℝ)^2 ≤ (s-t)^2 := by
    have hgap : 1/4 ≤ t-s := by linarith [hs.2,ht.1]
    nlinarith [mul_nonneg (sub_nonneg.mpr hgap) (show 0 ≤ t-s+1/4 by linarith)]
  nlinarith [sq_upper (x-X) (1/16) (by linarith [hx.1,hX.2]) (by linarith [hx.2,hX.1]),
    sq_upper (y-Y) (1/16) (by linarith [hy.1,hY.2]) (by linarith [hy.2,hY.1]),
    sq_upper (z-Z) (1/16) (by linarith [hz.1,hZ.2]) (by linarith [hz.2,hZ.1]),
    sq_upper (h-k) (1/16) (by linarith [hh.1,hk.2]) (by linarith [hh.2,hk.1])]

theorem small_far_subset_noncausal :
    smallVisibleBox ×ˢ farHiddenBox ⊆ pairSupport \ pairCausal := by
  rintro ⟨⟨⟨s,x,y,z⟩,⟨t,X,Y,Z⟩⟩,⟨h,k⟩⟩ hm
  change ((s ∈ Icc (-3/8 : ℝ) (-1/8) ∧ x ∈ Icc (-(1/32) : ℝ) (1/32) ∧
    y ∈ Icc (-(1/32) : ℝ) (1/32) ∧ z ∈ Icc (-(1/32) : ℝ) (1/32)) ∧
    (t ∈ Icc (1/8 : ℝ) (3/8) ∧ X ∈ Icc (-(1/32) : ℝ) (1/32) ∧
    Y ∈ Icc (-(1/32) : ℝ) (1/32) ∧ Z ∈ Icc (-(1/32) : ℝ) (1/32))) ∧
    (h ∈ Icc (-1/2 : ℝ) (-7/16) ∧ k ∈ Icc (7/16 : ℝ) (1/2)) at hm
  obtain ⟨⟨⟨hs,hx,hy,hz⟩,⟨ht,hX,hY,hZ⟩⟩,hh,hk⟩ := hm
  have hp := small_event_support s x y z h
    ⟨hs.1,by linarith [hs.2]⟩ ⟨by linarith [hx.1], hx.2⟩ ⟨by linarith [hy.1], hy.2⟩ ⟨by linarith [hz.1], hz.2⟩
    ⟨hh.1,by linarith [hh.2]⟩
  have hq := small_event_support t X Y Z k
    ⟨by linarith [ht.1],ht.2⟩ ⟨by linarith [hX.1], hX.2⟩ ⟨by linarith [hY.1], hY.2⟩ ⟨by linarith [hZ.1], hZ.2⟩
    ⟨by linarith [hk.1],hk.2⟩
  refine ⟨⟨⟨hp,hq.1⟩,hq.2⟩,?_⟩
  change ¬ ((x-X)^2+(y-Y)^2+(z-Z)^2+(h-k)^2 ≤ (s-t)^2)
  have hd := sq_upper (s-t) (3/4) (by linarith [hs.1,ht.2]) (by linarith [hs.2,ht.1])
  have hgap : (7/8 : ℝ) ≤ k-h := by linarith [hh.2,hk.1]
  have hhgap : (7/8 : ℝ)^2 ≤ (h-k)^2 := by
    nlinarith [mul_nonneg (sub_nonneg.mpr hgap) (show 0 ≤ k-h+7/8 by linarith)]
  nlinarith [sq_nonneg (x-X),sq_nonneg (y-Y),sq_nonneg (z-Z)]

private theorem measurable_eventBox (l u r : ℝ) : MeasurableSet (eventBox l u r) :=
  measurableSet_Icc.prod (measurableSet_Icc.prod (measurableSet_Icc.prod measurableSet_Icc))

private theorem measurable_smallVisibleBox : MeasurableSet smallVisibleBox :=
  (measurable_eventBox _ _ _).prod (measurable_eventBox _ _ _)

private theorem measurable_largeVisibleBox : MeasurableSet largeVisibleBox :=
  (measurable_eventBox _ _ _).prod (measurable_eventBox _ _ _)

private theorem eventBox_volume (l u r : ℝ) (hlu : l ≤ u) (hr : 0 ≤ r) :
    (volume : Measure VisibleEvent) (eventBox l u r) =
      ENNReal.ofReal ((u-l)*(2*r)^3) := by
  unfold eventBox
  simp only [Measure.volume_eq_prod, Measure.prod_prod, Real.volume_Icc]
  simp only [← ENNReal.ofReal_mul (show 0 ≤ r - -r by linarith),
    ← ENNReal.ofReal_mul (sub_nonneg.mpr hlu)]
  congr 1
  ring

private theorem smallVisibleBox_volume :
    (volume : Measure VisibleEventPair) smallVisibleBox = ENNReal.ofReal (1/2^28) := by
  rw [smallVisibleBox, Measure.volume_eq_prod VisibleEvent VisibleEvent, Measure.prod_prod,
    eventBox_volume _ _ _ (by norm_num) (by norm_num),
    eventBox_volume _ _ _ (by norm_num) (by norm_num), ← ENNReal.ofReal_mul (by norm_num)]
  congr 1 <;> norm_num

private theorem largeVisibleBox_volume :
    (volume : Measure VisibleEventPair) largeVisibleBox = ENNReal.ofReal (2^8) := by
  rw [largeVisibleBox, Measure.volume_eq_prod VisibleEvent VisibleEvent, Measure.prod_prod]
  simp only [eventBox_volume (-1) 1 1 (by norm_num) (by norm_num),
    ← ENNReal.ofReal_mul (by norm_num : 0 ≤ (1-(-1):ℝ)*(2*1)^3)]
  congr 1 <;> norm_num

private theorem hiddenBox_volume (a b c d : ℝ) (h : a ≤ b) :
    hiddenVolume (Icc a b ×ˢ Icc c d) = ENNReal.ofReal ((b-a)*(d-c)) := by
  rw [hiddenVolume, Measure.prod_prod, Real.volume_Icc, Real.volume_Icc,
    ENNReal.ofReal_mul (sub_nonneg.mpr h)]

private theorem nearHiddenBox_volume : hiddenVolume nearHiddenBox = ENNReal.ofReal (1/2^8) := by
  rw [nearHiddenBox, hiddenBox_volume _ _ _ _ (by norm_num)]
  congr 1 <;> norm_num

private theorem farHiddenBox_volume : hiddenVolume farHiddenBox = ENNReal.ofReal (1/2^8) := by
  rw [farHiddenBox, hiddenBox_volume _ _ _ _ (by norm_num)]
  congr 1 <;> norm_num

private theorem largeHiddenBox_volume : hiddenVolume largeHiddenBox = ENNReal.ofReal 4 := by
  rw [largeHiddenBox, hiddenBox_volume _ _ _ _ (by norm_num)]
  congr 1 <;> norm_num

noncomputable def weightLower (e : ℝ) : ℝ := ((1+e)^5)⁻¹ * ((1+e)^5)⁻¹
noncomputable def weightUpper (e : ℝ) : ℝ := ((1-e)^5)⁻¹ * ((1-e)^5)⁻¹

private theorem weightFactor_bounds (e s : ℝ) (he : 0 ≤ e) (he1 : e < 1)
    (hs : s ∈ Icc (-1) 1) :
    ((1+e)^5)⁻¹ ≤ ((1-e*s)^5)⁻¹ ∧
    ((1-e*s)^5)⁻¹ ≤ ((1-e)^5)⁻¹ := by
  have hlo : 1-e ≤ 1-e*s := by linarith [mul_le_mul_of_nonneg_left hs.2 he]
  have hhi : 1-e*s ≤ 1+e := by linarith [mul_le_mul_of_nonneg_left hs.1 he]
  have hp : 0 < 1-e := by linarith
  have hm : 0 < 1-e*s := hp.trans_le hlo
  have h1 : (1-e)^5 ≤ (1-e*s)^5 := by gcongr
  have h2 : (1-e*s)^5 ≤ (1+e)^5 := by gcongr
  exact ⟨by simpa only [one_div] using one_div_le_one_div_of_le (pow_pos hm 5) h2,
    by simpa only [one_div] using one_div_le_one_div_of_le (pow_pos hp 5) h1⟩

theorem visibleWeight_bounds (e : ℝ) (he : 0 ≤ e) (he1 : e < 1)
    (v : VisibleEventPair) (hs : v.1.1 ∈ Icc (-1) 1) (ht : v.2.1 ∈ Icc (-1) 1) :
    ENNReal.ofReal (weightLower e) ≤ visibleWeight e v ∧
      visibleWeight e v ≤ ENNReal.ofReal (weightUpper e) := by
  obtain ⟨hl,hu⟩ := weightFactor_bounds e v.1.1 he he1 hs
  obtain ⟨hl',hu'⟩ := weightFactor_bounds e v.2.1 he he1 ht
  have hp : 0 ≤ ((1+e)^5)⁻¹ := by positivity
  have hm : 0 ≤ ((1-e*v.1.1)^5)⁻¹ := hp.trans hl
  have hm' : 0 ≤ ((1-e*v.2.1)^5)⁻¹ := hp.trans hl'
  constructor
  · apply ENNReal.ofReal_le_ofReal
    exact mul_le_mul hl hl' hp hm
  · apply ENNReal.ofReal_le_ofReal
    exact mul_le_mul hu hu' hm' (hm.trans hu)

private theorem weighted_box_bounds (e : ℝ) (he : 0 ≤ e) (he1 : e < 1)
    (S : Set VisibleEventPair) (hS : MeasurableSet S)
    (ht : ∀ v ∈ S, v.1.1 ∈ Icc (-1) 1 ∧ v.2.1 ∈ Icc (-1) 1) :
    ENNReal.ofReal (weightLower e) * (volume : Measure VisibleEventPair) S ≤
      weightedVisibleVolume e S ∧
    weightedVisibleVolume e S ≤ ENNReal.ofReal (weightUpper e) * (volume : Measure VisibleEventPair) S := by
  rw [weightedVisibleVolume, withDensity_apply _ hS, ← setLIntegral_const, ← setLIntegral_const]
  constructor <;> apply lintegral_mono_ae
  · filter_upwards [ae_restrict_mem hS] with v hv
    exact (visibleWeight_bounds e he he1 v (ht v hv).1 (ht v hv).2).1
  · filter_upwards [ae_restrict_mem hS] with v hv
    exact (visibleWeight_bounds e he he1 v (ht v hv).1 (ht v hv).2).2

private theorem small_times (v : VisibleEventPair) (hv : v ∈ smallVisibleBox) :
    v.1.1 ∈ Icc (-1) 1 ∧ v.2.1 ∈ Icc (-1) 1 := by
  change v.1 ∈ eventBox (-3/8) (-1/8) (1/32) ∧
    v.2 ∈ eventBox (1/8) (3/8) (1/32) at hv
  have hs : v.1.1 ∈ Icc (-3/8 : ℝ) (-1/8) := hv.1.1
  have ht : v.2.1 ∈ Icc (1/8 : ℝ) (3/8) := hv.2.1
  exact ⟨⟨by linarith [hs.1],by linarith [hs.2]⟩,⟨by linarith [ht.1],by linarith [ht.2]⟩⟩

private theorem large_times (v : VisibleEventPair) (hv : v ∈ largeVisibleBox) :
    v.1.1 ∈ Icc (-1) 1 ∧ v.2.1 ∈ Icc (-1) 1 := ⟨hv.1.1,hv.2.1⟩

private theorem small_weighted_lower (e : ℝ) (he : 0 ≤ e) (he1 : e < 1) :
    ENNReal.ofReal (weightLower e * (1/2^28)) ≤ weightedVisibleVolume e smallVisibleBox := by
  have h := (weighted_box_bounds e he he1 smallVisibleBox measurable_smallVisibleBox small_times).1
  rw [smallVisibleBox_volume, ← ENNReal.ofReal_mul (by unfold weightLower; positivity)] at h
  exact h

private theorem large_weighted_upper (e : ℝ) (he : 0 ≤ e) (he1 : e < 1) :
    weightedVisibleVolume e largeVisibleBox ≤ ENNReal.ofReal (weightUpper e * 2^8) := by
  have h := (weighted_box_bounds e he he1 largeVisibleBox measurable_largeVisibleBox large_times).2
  have hp : 0 < 1-e := sub_pos.mpr he1
  rw [largeVisibleBox_volume, ← ENNReal.ofReal_mul (by unfold weightUpper; positivity)] at h
  exact h

theorem fullPairBase_normalization_bounds (e : ℝ) (he : 0 ≤ e) (he1 : e < 1) :
    ENNReal.ofReal (weightLower e * (1/2^36)) ≤ fullPairBase e pairSupport ∧
      fullPairBase e pairSupport ≤ ENNReal.ofReal (weightUpper e * 2^10) := by
  letI : SFinite hiddenVolume := by unfold hiddenVolume; infer_instance
  constructor
  · calc
      ENNReal.ofReal (weightLower e * (1/2^36)) =
          ENNReal.ofReal (weightLower e * (1/2^28)) * ENNReal.ofReal (1/2^8) := by
            rw [← ENNReal.ofReal_mul (by unfold weightLower; positivity)]
            congr 1 <;> ring
      _ ≤ weightedVisibleVolume e smallVisibleBox * hiddenVolume nearHiddenBox := by
        rw [nearHiddenBox_volume]
        exact mul_le_mul_right' (small_weighted_lower e he he1) _
      _ = fullPairBase e (smallVisibleBox ×ˢ nearHiddenBox) := by rw [fullPairBase, Measure.prod_prod]
      _ ≤ fullPairBase e pairSupport := measure_mono (small_near_subset_causal.trans inter_subset_left)
  · calc
      fullPairBase e pairSupport ≤ fullPairBase e (largeVisibleBox ×ˢ largeHiddenBox) :=
        measure_mono pairSupport_subset_largeBox
      _ = weightedVisibleVolume e largeVisibleBox * hiddenVolume largeHiddenBox := by
        rw [fullPairBase, Measure.prod_prod]
      _ ≤ ENNReal.ofReal (weightUpper e * 2^8) * ENNReal.ofReal 4 := by
        rw [largeHiddenBox_volume]
        exact mul_le_mul_right' (large_weighted_upper e he he1) _
      _ = ENNReal.ofReal (weightUpper e * 2^10) := by
        have hp : 0 < 1-e := sub_pos.mpr he1
        rw [← ENNReal.ofReal_mul (by unfold weightUpper; positivity)]
        congr 1 <;> ring

theorem fullPairBase_normalization_nondegenerate (e : ℝ) (he : 0 ≤ e) (he1 : e < 1) :
    fullPairBase e pairSupport ≠ 0 ∧ fullPairBase e pairSupport ≠ ∞ := by
  obtain ⟨hl,hu⟩ := fullPairBase_normalization_bounds e he he1
  have hp : 0 < weightLower e * (1/2^36) := by unfold weightLower; positivity
  exact ⟨ne_of_gt (lt_of_lt_of_le (ENNReal.ofReal_pos.mpr hp) hl),
    ne_of_lt (lt_of_le_of_lt hu ENNReal.ofReal_lt_top)⟩

theorem fullPairLaw_probability (e : ℝ) (he : 0 ≤ e) (he1 : e < 1) :
    fullPairLaw e univ = 1 :=
  fullPairLaw_univ e (fullPairBase_normalization_nondegenerate e he he1).1
    (fullPairBase_normalization_nondegenerate e he he1).2

noncomputable def riskNumerator (e : ℝ) : ℝ≥0∞ :=
  ∫⁻ v, min (hiddenVolume (Prod.mk v ⁻¹' (pairSupport ∩ pairCausal)))
    (hiddenVolume (Prod.mk v ⁻¹' (pairSupport \ pairCausal))) ∂weightedVisibleVolume e

theorem riskNumerator_lower (e : ℝ) (he : 0 ≤ e) (he1 : e < 1) :
    ENNReal.ofReal (weightLower e * (1/2^36)) ≤ riskNumerator e := by
  let f : VisibleEventPair → ℝ≥0∞ := fun v =>
    min (hiddenVolume (Prod.mk v ⁻¹' (pairSupport ∩ pairCausal)))
      (hiddenVolume (Prod.mk v ⁻¹' (pairSupport \ pairCausal)))
  have hsection (v : VisibleEventPair) (hv : v ∈ smallVisibleBox) :
      ENNReal.ofReal (1/2^8) ≤ f v := by
    apply le_min
    · rw [← nearHiddenBox_volume]
      exact measure_mono (fun h hh => small_near_subset_causal ⟨hv,hh⟩)
    · rw [← farHiddenBox_volume]
      exact measure_mono (fun h hh => small_far_subset_noncausal ⟨hv,hh⟩)
  change ENNReal.ofReal (weightLower e * (1/2^36)) ≤ ∫⁻ v, f v ∂weightedVisibleVolume e
  calc
    ENNReal.ofReal (weightLower e * (1/2^36)) =
        ENNReal.ofReal (1/2^8) * ENNReal.ofReal (weightLower e * (1/2^28)) := by
          rw [← ENNReal.ofReal_mul (by norm_num)]
          congr 1 <;> ring
    _ ≤ ENNReal.ofReal (1/2^8) * weightedVisibleVolume e smallVisibleBox :=
      mul_le_mul_left' (small_weighted_lower e he he1) _
    _ = ∫⁻ _ in smallVisibleBox, ENNReal.ofReal (1/2^8) ∂weightedVisibleVolume e :=
      (setLIntegral_const _ _).symm
    _ ≤ ∫⁻ v in smallVisibleBox, f v ∂weightedVisibleVolume e := by
      apply lintegral_mono_ae
      filter_upwards [ae_restrict_mem measurable_smallVisibleBox] with v hv
      exact hsection v hv
    _ ≤ ∫⁻ v, f v ∂weightedVisibleVolume e :=
      lintegral_mono' Measure.restrict_le_self le_rfl

noncomputable def quantitativeRiskBound (e : ℝ) : ℝ :=
  (1/2^46) * ((1-e)/(1+e))^10

theorem optimal_risk_quantitative (e : ℝ) (he : 0 ≤ e) (he1 : e < 1) :
    ENNReal.ofReal (quantitativeRiskBound e) ≤
      (fullPairBase e pairSupport)⁻¹ * riskNumerator e := by
  have hden : 0 < weightUpper e * 2^10 := by
    have : 0 < 1-e := by linarith
    unfold weightUpper
    positivity
  have hplus : (1+e : ℝ) ≠ 0 := by linarith
  have hminus : (1-e : ℝ) ≠ 0 := by linarith
  calc
    ENNReal.ofReal (quantitativeRiskBound e) =
      (ENNReal.ofReal (weightUpper e * 2^10))⁻¹ *
        ENNReal.ofReal (weightLower e * (1/2^36)) := by
          rw [← ENNReal.ofReal_inv_of_pos hden, ← ENNReal.ofReal_mul (inv_nonneg.mpr hden.le)]
          congr 1
          unfold quantitativeRiskBound weightUpper weightLower
          field_simp [hplus,hminus] <;> ring
    _ ≤ (fullPairBase e pairSupport)⁻¹ * riskNumerator e :=
      mul_le_mul' (ENNReal.inv_le_inv.mpr (fullPairBase_normalization_bounds e he he1).2)
        (riskNumerator_lower e he he1)

theorem fullPairLaw_every_decoder_lower (e : ℝ) (he : 0 ≤ e) (he1 : e < 1)
    (D : Set VisibleEventPair) (hD : MeasurableSet D) :
    ENNReal.ofReal (quantitativeRiskBound e) ≤
      fullPairLaw e (decoderError (pairSupport ∩ pairCausal) (pairSupport \ pairCausal) D) :=
  (optimal_risk_quantitative e he he1).trans
    ((fullPairLaw_integrated_bayes e).2 ⟨D,hD,rfl⟩)

theorem fullPairLaw_every_decoder_positive (e : ℝ) (he : 0 ≤ e) (he1 : e < 1)
    (D : Set VisibleEventPair) (hD : MeasurableSet D) :
    0 < fullPairLaw e (decoderError (pairSupport ∩ pairCausal) (pairSupport \ pairCausal) D) := by
  apply lt_of_lt_of_le _ (fullPairLaw_every_decoder_lower e he he1 D hD)
  apply ENNReal.ofReal_pos.mpr
  have : 0 < 1-e := by linarith
  unfold quantitativeRiskBound
  positivity

#print axioms pairSupport_subset_largeBox
#print axioms small_near_subset_causal
#print axioms small_far_subset_noncausal
#print axioms visibleWeight_bounds
#print axioms fullPairBase_normalization_bounds
#print axioms fullPairBase_normalization_nondegenerate
#print axioms fullPairLaw_probability
#print axioms riskNumerator_lower
#print axioms optimal_risk_quantitative
#print axioms fullPairLaw_every_decoder_lower
#print axioms fullPairLaw_every_decoder_positive

end Chronos.CosmologyBridge.Continuum
