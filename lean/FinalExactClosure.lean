import EncodingClosure
import PhysicalFinalProbability
import FiniteObservableEquivalence
import PhysicalExpectation

open MeasureTheory
open scoped BigOperators

namespace Chronos.PhysicalIdentification

noncomputable section

theorem unified_physical_expectation_exact :
    (∫ x,
      ChronosFinite.finitePrefixProbability
        (Chronos.PhysicalFourEvent.physicalCode x).val ∂
      (Chronos.PhysicalFourEvent.sampleLaw
        (volume : Measure Spatial3))) =
      32 * Real.pi^2 / 7 - 13239637 / 294000 := by
  exact unified_physical_expectation.trans
    ChronosFinite.physical_four_event_probability_exact

theorem unified_physical_front_exact :
    (∫ x,
      Chronos.DimensionBridge.front
        (Chronos.PhysicalFourEvent.physicalCode x) ∂
      (Chronos.PhysicalFourEvent.sampleLaw
        (volume : Measure Spatial3))) =
      32 * Real.pi^2 / 7 - 13239637 / 294000 := by
  calc
    _ = ∫ x,
        ChronosFinite.finitePrefixProbability
          (Chronos.PhysicalFourEvent.physicalCode x).val ∂
        (Chronos.PhysicalFourEvent.sampleLaw
          (volume : Measure Spatial3)) := by
      apply integral_congr_ae
      filter_upwards [] with x
      exact
        (Chronos.FiniteObservableEquivalence.finite_prefix_observable_agreement
          (Chronos.PhysicalFourEvent.physicalCode x)).symm
    _ = _ := unified_physical_expectation_exact

theorem unified_physical_finite_law_exact :
    (∑ k : Chronos.DimensionBridge.Code,
      (Chronos.PhysicalFourEvent.physicalFiniteLaw
        (volume : Measure Spatial3)).weight k *
      Chronos.DimensionBridge.front k) =
      32 * Real.pi^2 / 7 - 13239637 / 294000 := by
  calc
    _ = ∫ x,
        Chronos.DimensionBridge.front
          (Chronos.PhysicalFourEvent.physicalCode x) ∂
        (Chronos.PhysicalFourEvent.sampleLaw
          (volume : Measure Spatial3)) :=
      (Chronos.PhysicalExpectation.physical_expectation
        (volume : Measure Spatial3)
        Chronos.DimensionBridge.front).symm
    _ = _ := unified_physical_front_exact

end
end Chronos.PhysicalIdentification
