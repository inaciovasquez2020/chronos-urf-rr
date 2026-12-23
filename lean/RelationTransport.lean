import ProductTransport

namespace Chronos.PhysicalIdentification

noncomputable section

theorem sample_label_agreement
    (x : Chronos.PhysicalFourEvent.Sample Spatial3)
    (i : ℕ) (hi : i < 4) :
    ChronosFinite.physicalSampleLabel
        (indexedToTuple x) i =
      x (Chronos.PhysicalFourEvent.slot i) := by
  interval_cases i <;> rfl

theorem boolean_relation_agreement
    (x : Chronos.PhysicalFourEvent.Sample Spatial3)
    (i j : ℕ) (hi : i < 4) (hj : j < 4) :
    ChronosFinite.physicalBoolRelation
        (indexedToTuple x) i j =
      Chronos.PhysicalFourEvent.physicalRel x i j := by
  unfold ChronosFinite.physicalBoolRelation
    Chronos.PhysicalFourEvent.physicalRel
  rw [sample_label_agreement x i hi,
      sample_label_agreement x j hj]
  rw [strict_chronology_agreement]
  split <;> simp_all

end
end Chronos.PhysicalIdentification
