import ObservableTransport
import FourEventEncoding

open MeasureTheory

namespace Chronos.PhysicalIdentification

noncomputable section

theorem encoding_digit_agreement
    (r : Chronos.DimensionFinite.Rel)
    (i j : ℕ) :
    (Chronos.DimensionEncoding.directedDigit r i j).val =
      ChronosFinite.relationDigit r i j := by
  cases h₁ : r i j <;>
    cases h₂ : r j i <;>
    simp [Chronos.DimensionEncoding.directedDigit,
      ChronosFinite.relationDigit, h₁, h₂]

theorem generic_encoding_agreement
    (r : Chronos.DimensionFinite.Rel) :
    (Chronos.DimensionEncoding.encode r).val =
      ChronosFinite.encodeRelation r := by
  unfold Chronos.DimensionEncoding.encode
    Chronos.DimensionEncoding.pack
    ChronosFinite.encodeRelation
    ChronosFinite.encodeSix
  simp only [encoding_digit_agreement]

theorem restricted_encoding_congruence
    (r s : Chronos.DimensionFinite.Rel)
    (h : ∀ i j : ℕ, i < 4 → j < 4 →
      r i j = s i j) :
    ChronosFinite.encodeRelation r =
      ChronosFinite.encodeRelation s := by
  unfold ChronosFinite.encodeRelation
    ChronosFinite.relationDigit
  simp only [
    h 0 1 (by decide) (by decide),
    h 1 0 (by decide) (by decide),
    h 0 2 (by decide) (by decide),
    h 2 0 (by decide) (by decide),
    h 0 3 (by decide) (by decide),
    h 3 0 (by decide) (by decide),
    h 1 2 (by decide) (by decide),
    h 2 1 (by decide) (by decide),
    h 1 3 (by decide) (by decide),
    h 3 1 (by decide) (by decide),
    h 2 3 (by decide) (by decide),
    h 3 2 (by decide) (by decide)]

theorem physical_encoding_agreement
    (x : Chronos.PhysicalFourEvent.Sample Spatial3) :
    ChronosFinite.physicalEventEncoding
        (indexedToTuple x) =
      (Chronos.PhysicalFourEvent.physicalCode x).val := by
  unfold ChronosFinite.physicalEventEncoding
    Chronos.PhysicalFourEvent.physicalCode
  rw [generic_encoding_agreement]
  exact restricted_encoding_congruence _ _
    (fun i j hi hj =>
      boolean_relation_agreement x i j hi hj)

theorem unified_physical_expectation :
    (∫ x,
      ChronosFinite.finitePrefixProbability
        (Chronos.PhysicalFourEvent.physicalCode x).val ∂
      (Chronos.PhysicalFourEvent.sampleLaw
        (volume : Measure Spatial3))) =
    ChronosFinite.physicalFourEventProbability := by
  simpa only [physical_encoding_agreement] using
    specialized_probability_transport

end
end Chronos.PhysicalIdentification
