import SingleEventMeasure

namespace Chronos.PhysicalIdentification

noncomputable section

def tupleToIndexed (x : ChronosFinite.PhysicalSample) :
    Chronos.PhysicalFourEvent.Sample Spatial3 :=
  fun i => ChronosFinite.physicalSampleLabel x i.val

def indexedToTuple
    (x : Chronos.PhysicalFourEvent.Sample Spatial3) :
    ChronosFinite.PhysicalSample :=
  (x 0, x 1, x 2, x 3)

theorem tuple_roundtrip
    (x : ChronosFinite.PhysicalSample) :
    indexedToTuple (tupleToIndexed x) = x := by
  rcases x with ⟨a, b, c, d⟩
  rfl

theorem indexed_roundtrip
    (x : Chronos.PhysicalFourEvent.Sample Spatial3) :
    tupleToIndexed (indexedToTuple x) = x := by
  funext i
  fin_cases i <;> rfl

theorem tupleToIndexed_measurable :
    Measurable tupleToIndexed := by
  apply measurable_pi_lambda
  intro i
  fin_cases i <;>
    simp only [tupleToIndexed,
      ChronosFinite.physicalSampleLabel] <;>
    fun_prop

theorem strict_chronology_agreement
    (x y : Chronos.FourEvent.Event) :
    ChronosFinite.physicalChronologicalBefore x y ↔
      Chronos.MinkowskiDiamond.precedes x y := by
  rfl

end
end Chronos.PhysicalIdentification
