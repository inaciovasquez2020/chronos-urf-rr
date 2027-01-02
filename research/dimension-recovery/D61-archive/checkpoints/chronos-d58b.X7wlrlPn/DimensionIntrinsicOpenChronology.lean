import DimensionIntrinsicMeasurability

open Set MeasureTheory
open Chronos.DimensionIntrinsicTransport
open Chronos.DimensionIntrinsicMeasurability

set_option autoImplicit false

namespace Chronos.DimensionIntrinsicOpenChronology

theorem open_chronology_measurable
    {M : Type*}
    [TopologicalSpace M]
    [SecondCountableTopology M]
    [MeasurableSpace M]
    [BorelSpace M]
    (R : M → M → Prop)
    (hR : IsOpen {z : M × M | R z.1 z.2}) :
    MeasurableSet {z : M × M | R z.1 z.2} := by
  exact hR.measurableSet

theorem intrinsic_score_measurable_of_open_chronology
    {M : Type*}
    [TopologicalSpace M]
    [SecondCountableTopology M]
    [MeasurableSpace M]
    [BorelSpace M]
    (R : M → M → Prop)
    (hR : IsOpen {z : M × M | R z.1 z.2}) :
    Measurable (intrinsicBlockScore R) := by
  exact intrinsic_score_measurable_of_relation R
    (open_chronology_measurable R hR)

end Chronos.DimensionIntrinsicOpenChronology

#print axioms Chronos.DimensionIntrinsicOpenChronology.open_chronology_measurable
#print axioms Chronos.DimensionIntrinsicOpenChronology.intrinsic_score_measurable_of_open_chronology
