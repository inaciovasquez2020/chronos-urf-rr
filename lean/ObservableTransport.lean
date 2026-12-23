import RelationTransport

open MeasureTheory

namespace Chronos.PhysicalIdentification

noncomputable section

def sampleMeasurableEquiv :
    Chronos.PhysicalFourEvent.Sample Spatial3 ≃ᵐ
      ChronosFinite.PhysicalSample where
  toFun := indexedToTuple
  invFun := tupleToIndexed
  left_inv := indexed_roundtrip
  right_inv := tuple_roundtrip
  measurable_toFun := by
    unfold indexedToTuple
    fun_prop
  measurable_invFun := tupleToIndexed_measurable

theorem observable_expectation_transport
    (g : ChronosFinite.PhysicalSample → ℝ) :
    (∫ x, g (indexedToTuple x) ∂
      (Chronos.PhysicalFourEvent.sampleLaw
        (volume : Measure Spatial3))) =
    ∫ y, g y ∂ChronosFinite.physicalFourEventMeasure := by
  exact indexedToTuple_preserving.integral_comp
    sampleMeasurableEquiv.measurableEmbedding g

theorem specialized_probability_transport :
    (∫ x,
      ChronosFinite.finitePrefixProbability
        (ChronosFinite.physicalEventEncoding
          (indexedToTuple x)) ∂
      (Chronos.PhysicalFourEvent.sampleLaw
        (volume : Measure Spatial3))) =
    ChronosFinite.physicalFourEventProbability := by
  exact observable_expectation_transport
    (fun y => ChronosFinite.finitePrefixProbability
      (ChronosFinite.physicalEventEncoding y))

end
end Chronos.PhysicalIdentification
