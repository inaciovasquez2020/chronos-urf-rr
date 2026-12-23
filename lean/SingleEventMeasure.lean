import WeightedObservableTransport
import PhysicalEventExpectation
import PhysicalFinalProbability

open MeasureTheory

namespace Chronos.PhysicalIdentification

noncomputable section

abbrev Spatial3 := EuclideanSpace ℝ (Fin 3)

theorem single_event_measure_agreement :
    Chronos.FourEvent.uniform =
      Chronos.GeneralDirectedMotifs.eventLaw
        (volume : Measure Spatial3) := by
  unfold Chronos.FourEvent.uniform
    Chronos.GeneralDirectedMotifs.eventLaw
    Chronos.MinkowskiProbability.uniform
    Chronos.GeometricTransport.normalized
  congr 1 <;>
    simp [Chronos.FourEvent.diamond,
      Chronos.MinkowskiDiamond.diamond,
      Chronos.MinkowskiDiamond.precedes,
      Chronos.GeneralPhysicalVolume.unitTip,
      MeasureTheory.Measure.volume_eq_prod]

#print axioms single_event_measure_agreement

end
end Chronos.PhysicalIdentification
