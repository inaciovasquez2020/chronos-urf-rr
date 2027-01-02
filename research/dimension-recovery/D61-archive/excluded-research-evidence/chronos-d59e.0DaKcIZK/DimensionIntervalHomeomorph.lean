import DimensionIntervalInverse
import Mathlib.Tactic

open Set
open Chronos.DimensionIntervalInverse

set_option autoImplicit false

namespace Chronos.DimensionIntervalHomeomorph

abbrev UnitInterval := Set.Icc (0 : ℝ) 1

def intervalMap
    (T : ℝ → ℝ)
    (hm : StrictMonoOn T (Icc 0 1))
    (h0 : T 0 = 0)
    (h1 : T 1 = 1) :
    UnitInterval → UnitInterval :=
  fun u =>
    ⟨T u.1, interval_time_maps_to T hm h0 h1 u.2⟩

theorem interval_map_continuous
    (T : ℝ → ℝ)
    (hc : ContinuousOn T (Icc 0 1))
    (hm : StrictMonoOn T (Icc 0 1))
    (h0 : T 0 = 0)
    (h1 : T 1 = 1) :
    Continuous (intervalMap T hm h0 h1) := by
  apply Continuous.subtype_mk
  exact continuousOn_iff_continuous_restrict.mp hc

theorem interval_map_bijective
    (T : ℝ → ℝ)
    (hc : ContinuousOn T (Icc 0 1))
    (hm : StrictMonoOn T (Icc 0 1))
    (h0 : T 0 = 0)
    (h1 : T 1 = 1) :
    Function.Bijective (intervalMap T hm h0 h1) := by
  constructor
  · intro x y hxy
    apply Subtype.ext
    exact interval_time_injective T hm x.2 y.2
      (congrArg Subtype.val hxy)
  · intro y
    obtain ⟨x, hx, he⟩ :=
      interval_time_surjective T hc h0 h1 y.2
    refine ⟨⟨x, hx⟩, ?_⟩
    apply Subtype.ext
    exact he

noncomputable def intervalTimeHomeomorph
    (T : ℝ → ℝ)
    (hc : ContinuousOn T (Icc 0 1))
    (hm : StrictMonoOn T (Icc 0 1))
    (h0 : T 0 = 0)
    (h1 : T 1 = 1) :
    UnitInterval ≃ₜ UnitInterval := by
  letI : CompactSpace UnitInterval :=
    isCompact_Icc.compactSpace
  exact
    (Equiv.ofBijective
      (intervalMap T hm h0 h1)
      (interval_map_bijective T hc hm h0 h1)
    ).toHomeomorphOfContinuous
      (interval_map_continuous T hc hm h0 h1)

theorem interval_inverse_continuous
    (T : ℝ → ℝ)
    (hc : ContinuousOn T (Icc 0 1))
    (hm : StrictMonoOn T (Icc 0 1))
    (h0 : T 0 = 0)
    (h1 : T 1 = 1) :
    Continuous
      (intervalTimeHomeomorph T hc hm h0 h1).symm := by
  exact
    (intervalTimeHomeomorph T hc hm h0 h1).symm.continuous

end Chronos.DimensionIntervalHomeomorph

#print axioms Chronos.DimensionIntervalHomeomorph.intervalMap
#print axioms Chronos.DimensionIntervalHomeomorph.interval_map_continuous
#print axioms Chronos.DimensionIntervalHomeomorph.interval_map_bijective
#print axioms Chronos.DimensionIntervalHomeomorph.intervalTimeHomeomorph
#print axioms Chronos.DimensionIntervalHomeomorph.interval_inverse_continuous
