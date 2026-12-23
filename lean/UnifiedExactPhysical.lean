import EncodingClosure
import PhysicalFinalProbability

open MeasureTheory

namespace Chronos.PhysicalIdentification

noncomputable section

theorem unified_exact_physical_probability :
    (∫ x,
      ChronosFinite.finitePrefixProbability
        (Chronos.PhysicalFourEvent.physicalCode x).val ∂
      (Chronos.PhysicalFourEvent.sampleLaw
        (volume : Measure Spatial3))) =
      32 * Real.pi^2 / 7 - 13239637 / 294000 := by
  exact unified_physical_expectation.trans
    ChronosFinite.physical_four_event_probability_exact

end
end Chronos.PhysicalIdentification
