import CoordinateBridge

open MeasureTheory

namespace Chronos.PhysicalIdentification

noncomputable section

abbrev X := Chronos.FourEvent.Event

def eventMeasure : Measure X :=
  Chronos.FourEvent.uniform

local instance : IsProbabilityMeasure eventMeasure :=
  ChronosFinite.physicalUniformProbability

def splitFour :=
  MeasurableEquiv.piFinSuccAbove
    (fun _ : Fin 4 => X) 0

def splitThree :=
  MeasurableEquiv.piFinSuccAbove
    (fun _ : Fin 3 => X) 0

def splitTwo :=
  MeasurableEquiv.piFinTwo
    (fun _ : Fin 2 => X)

theorem split_four_preserving :
    MeasurePreserving splitFour
      (Measure.pi (fun _ : Fin 4 => eventMeasure))
      (eventMeasure.prod
        (Measure.pi (fun _ : Fin 3 => eventMeasure))) := by
  exact measurePreserving_piFinSuccAbove
    (fun _ : Fin 4 => eventMeasure) 0

theorem split_three_preserving :
    MeasurePreserving splitThree
      (Measure.pi (fun _ : Fin 3 => eventMeasure))
      (eventMeasure.prod
        (Measure.pi (fun _ : Fin 2 => eventMeasure))) := by
  exact measurePreserving_piFinSuccAbove
    (fun _ : Fin 3 => eventMeasure) 0

theorem split_two_preserving :
    MeasurePreserving splitTwo
      (Measure.pi (fun _ : Fin 2 => eventMeasure))
      (eventMeasure.prod eventMeasure) := by
  exact measurePreserving_piFinTwo
    (fun _ : Fin 2 => eventMeasure)

theorem indexedToTuple_preserving_uniform :
    MeasurePreserving indexedToTuple
      (Measure.pi (fun _ : Fin 4 => eventMeasure))
      ChronosFinite.physicalFourEventMeasure := by
  have h1 : MeasurePreserving
      (fun x : Fin 3 → X => (x 0, x 1, x 2))
      (Measure.pi (fun _ : Fin 3 => eventMeasure))
      (eventMeasure.prod
        (eventMeasure.prod eventMeasure)) := by
    have h :=
      ((MeasurePreserving.id eventMeasure).prod
        split_two_preserving).comp split_three_preserving
    convert h using 1
  have h :=
    ((MeasurePreserving.id eventMeasure).prod h1).comp
      split_four_preserving
  convert h using 1

theorem indexedToTuple_preserving :
    MeasurePreserving indexedToTuple
      (Chronos.PhysicalFourEvent.sampleLaw
        (volume : Measure Spatial3))
      ChronosFinite.physicalFourEventMeasure := by
  unfold Chronos.PhysicalFourEvent.sampleLaw
  rw [← single_event_measure_agreement]
  exact indexedToTuple_preserving_uniform

end
end Chronos.PhysicalIdentification
