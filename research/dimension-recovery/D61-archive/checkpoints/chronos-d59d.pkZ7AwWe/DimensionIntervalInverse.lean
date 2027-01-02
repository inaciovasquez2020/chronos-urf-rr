import DimensionInverseTime
import Mathlib.Tactic

open Set
set_option autoImplicit false

namespace Chronos.DimensionIntervalInverse

theorem interval_time_strict_mono
    (T : ℝ → ℝ)
    (hc : ContinuousOn T (Icc 0 1))
    (hd : ∀ u ∈ interior (Icc (0 : ℝ) 1),
      0 < deriv T u) :
    StrictMonoOn T (Icc 0 1) := by
  exact strictMonoOn_of_deriv_pos
    (convex_Icc 0 1) hc hd

theorem interval_time_maps_to
    (T : ℝ → ℝ)
    (hm : StrictMonoOn T (Icc 0 1))
    (h0 : T 0 = 0)
    (h1 : T 1 = 1) :
    MapsTo T (Icc 0 1) (Icc 0 1) := by
  intro u hu
  have hz : (0 : ℝ) ∈ Icc 0 1 := by
    constructor <;> norm_num
  have ho : (1 : ℝ) ∈ Icc 0 1 := by
    constructor <;> norm_num
  have hl := hm.monotoneOn hz hu hu.1
  have hr := hm.monotoneOn hu ho hu.2
  rw [h0] at hl
  rw [h1] at hr
  exact ⟨hl, hr⟩

theorem interval_time_injective
    (T : ℝ → ℝ)
    (hm : StrictMonoOn T (Icc 0 1)) :
    InjOn T (Icc 0 1) := by
  exact hm.injOn

theorem interval_time_surjective
    (T : ℝ → ℝ)
    (hc : ContinuousOn T (Icc 0 1))
    (h0 : T 0 = 0)
    (h1 : T 1 = 1) :
    SurjOn T (Icc 0 1) (Icc 0 1) := by
  have hab : (0 : ℝ) ≤ 1 := by norm_num
  have hi :
      Icc (T 0) (T 1) ⊆ T '' Icc 0 1 := by
    exact intermediate_value_Icc hab hc
  rw [h0, h1] at hi
  exact hi

theorem interval_time_unique_inverse
    (T : ℝ → ℝ)
    (hc : ContinuousOn T (Icc 0 1))
    (hm : StrictMonoOn T (Icc 0 1))
    (h0 : T 0 = 0)
    (h1 : T 1 = 1)
    (s : ℝ)
    (hs : s ∈ Icc 0 1) :
    ∃! u : ℝ, u ∈ Icc 0 1 ∧ T u = s := by
  obtain ⟨u, hu, he⟩ :=
    interval_time_surjective T hc h0 h1 hs
  refine ⟨u, ⟨hu, he⟩, ?_⟩
  intro v hv
  exact interval_time_injective T hm
    hv.1 hu (hv.2.trans he.symm)

end Chronos.DimensionIntervalInverse

#print axioms Chronos.DimensionIntervalInverse.interval_time_strict_mono
#print axioms Chronos.DimensionIntervalInverse.interval_time_maps_to
#print axioms Chronos.DimensionIntervalInverse.interval_time_injective
#print axioms Chronos.DimensionIntervalInverse.interval_time_surjective
#print axioms Chronos.DimensionIntervalInverse.interval_time_unique_inverse
