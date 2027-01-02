import Mathlib.Tactic

namespace Chronos.DimensionReflection

def reflect (a b x : ℝ) : ℝ :=
  a + b - x

def distanceSq (c x z : ℝ) : ℝ :=
  (x-c)^2 + z

theorem reflection_involutive
    (a b x : ℝ) :
    reflect a b (reflect a b x) = x := by
  unfold reflect
  ring

theorem reflection_exchange_left
    (a b x z : ℝ) :
    distanceSq a (reflect a b x) z =
      distanceSq b x z := by
  unfold distanceSq reflect
  ring

theorem reflection_exchange_right
    (a b x z : ℝ) :
    distanceSq b (reflect a b x) z =
      distanceSq a x z := by
  unfold distanceSq reflect
  ring

theorem far_only_halfspace
    (a b x z s : ℝ)
    (hab : a ≤ b)
    (hb : distanceSq b x z ≤ s)
    (ha : s < distanceSq a x z) :
    a+b < 2*x := by
  by_contra hn
  have hx : 2*x ≤ a+b := le_of_not_gt hn
  have hm := mul_nonneg
    (sub_nonneg.mpr hab)
    (sub_nonneg.mpr hx)
  unfold distanceSq at hb ha
  nlinarith only [hm, hb, ha]

theorem reflection_radial_contraction
    (a b x z : ℝ)
    (ha : 0 ≤ a)
    (hab : a ≤ b)
    (hx : a+b ≤ 2*x) :
    distanceSq 0 (reflect a b x) z ≤
      distanceSq 0 x z := by
  have hs : 0 ≤ a+b := by linarith
  have hm := mul_nonneg hs
    (sub_nonneg.mpr hx)
  unfold distanceSq reflect
  nlinarith only [hm]

theorem reflection_far_to_near
    (a b x z r s : ℝ)
    (ha : 0 ≤ a)
    (hab : a ≤ b)
    (hcentral : distanceSq 0 x z ≤ r)
    (hfar : distanceSq b x z ≤ s)
    (hnotnear : s < distanceSq a x z) :
    distanceSq 0 (reflect a b x) z ≤ r ∧
    distanceSq a (reflect a b x) z ≤ s ∧
    s < distanceSq b (reflect a b x) z := by
  have hx := far_only_halfspace
    a b x z s hab hfar hnotnear
  have hc := reflection_radial_contraction
    a b x z ha hab hx.le
  constructor
  · exact le_trans hc hcentral
  constructor
  · rw [reflection_exchange_left]
    exact hfar
  · rw [reflection_exchange_right]
    exact hnotnear

end Chronos.DimensionReflection

#print axioms Chronos.DimensionReflection.reflection_involutive
#print axioms Chronos.DimensionReflection.reflection_exchange_left
#print axioms Chronos.DimensionReflection.reflection_exchange_right
#print axioms Chronos.DimensionReflection.far_only_halfspace
#print axioms Chronos.DimensionReflection.reflection_radial_contraction
#print axioms Chronos.DimensionReflection.reflection_far_to_near
