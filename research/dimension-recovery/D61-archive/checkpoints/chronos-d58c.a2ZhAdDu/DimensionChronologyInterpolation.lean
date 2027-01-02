import DimensionIntrinsicOpenChronology

open Set MeasureTheory
open Chronos.DimensionIntrinsicTransport
open Chronos.DimensionIntrinsicOpenChronology

set_option autoImplicit false

namespace Chronos.DimensionChronologyInterpolation

theorem chronology_rectangle_union
    {M : Type*}
    (R : M → M → Prop)
    (htrans : ∀ x y z, R x y → R y z → R x z)
    (hinterp : ∀ x y, R x y →
      ∃ z, R x z ∧ R z y) :
    {p : M × M | R p.1 p.2} =
      ⋃ z : M,
        ({x : M | R x z} ×ˢ {y : M | R z y}) := by
  ext p
  constructor
  · intro hp
    change R p.1 p.2 at hp
    obtain ⟨z, hx, hy⟩ := hinterp p.1 p.2 hp
    exact Set.mem_iUnion.mpr ⟨z, hx, hy⟩
  · intro hp
    obtain ⟨z, hz⟩ := Set.mem_iUnion.mp hp
    exact htrans p.1 z p.2 hz.1 hz.2

theorem chronology_open_of_interpolation
    {M : Type*}
    [TopologicalSpace M]
    (R : M → M → Prop)
    (htrans : ∀ x y z, R x y → R y z → R x z)
    (hinterp : ∀ x y, R x y →
      ∃ z, R x z ∧ R z y)
    (hpast : ∀ z, IsOpen {x : M | R x z})
    (hfuture : ∀ z, IsOpen {y : M | R z y}) :
    IsOpen {p : M × M | R p.1 p.2} := by
  rw [chronology_rectangle_union R htrans hinterp]
  apply isOpen_iUnion
  intro z
  exact (hpast z).prod (hfuture z)

theorem intrinsic_score_measurable_of_interpolation
    {M : Type*}
    [TopologicalSpace M]
    [SecondCountableTopology M]
    [MeasurableSpace M]
    [BorelSpace M]
    (R : M → M → Prop)
    (htrans : ∀ x y z, R x y → R y z → R x z)
    (hinterp : ∀ x y, R x y →
      ∃ z, R x z ∧ R z y)
    (hpast : ∀ z, IsOpen {x : M | R x z})
    (hfuture : ∀ z, IsOpen {y : M | R z y}) :
    Measurable (intrinsicBlockScore R) := by
  exact intrinsic_score_measurable_of_open_chronology R
    (chronology_open_of_interpolation
      R htrans hinterp hpast hfuture)

end Chronos.DimensionChronologyInterpolation

#print axioms Chronos.DimensionChronologyInterpolation.chronology_rectangle_union
#print axioms Chronos.DimensionChronologyInterpolation.chronology_open_of_interpolation
#print axioms Chronos.DimensionChronologyInterpolation.intrinsic_score_measurable_of_interpolation
