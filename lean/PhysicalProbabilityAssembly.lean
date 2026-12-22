import ProbabilityExpectation
import SpacelikeMomentReduction

open MeasureTheory Filter

namespace ChronosFinite

noncomputable section

abbrev PhysicalSample :=
  Chronos.FourEvent.Event ×
  Chronos.FourEvent.Event ×
  Chronos.FourEvent.Event ×
  Chronos.FourEvent.Event

def physicalSampleLabel
    (x : PhysicalSample) (i : Nat) :
    Chronos.FourEvent.Event :=
  match i with
  | 0 => x.1
  | 1 => x.2.1
  | 2 => x.2.2.1
  | _ => x.2.2.2

def physicalChronologicalBefore
    (x y : Chronos.FourEvent.Event) : Prop :=
  ‖y.2 - x.2‖ < y.1 - x.1

theorem physical_chronology_irreflexive
    (x : Chronos.FourEvent.Event) :
    ¬ physicalChronologicalBefore x x := by
  simp [physicalChronologicalBefore]

theorem physical_chronology_asymmetric
    (x y : Chronos.FourEvent.Event)
    (h : physicalChronologicalBefore x y) :
    ¬ physicalChronologicalBefore y x := by
  intro hy
  unfold physicalChronologicalBefore at h hy
  have hx0 := norm_nonneg (y.2 - x.2)
  have hy0 := norm_nonneg (x.2 - y.2)
  linarith

theorem physical_chronology_transitive
    (x y z : Chronos.FourEvent.Event)
    (hxy : physicalChronologicalBefore x y)
    (hyz : physicalChronologicalBefore y z) :
    physicalChronologicalBefore x z := by

  unfold physicalChronologicalBefore at *

  have he :
      z.2 - x.2 =
        (z.2 - y.2) + (y.2 - x.2) := by
    abel

  calc
    ‖z.2 - x.2‖ =
        ‖(z.2 - y.2) + (y.2 - x.2)‖ := by
      rw [he]
    _ ≤ ‖z.2 - y.2‖ + ‖y.2 - x.2‖ :=
      norm_add_le _ _
    _ < (z.1 - y.1) + (y.1 - x.1) :=
      add_lt_add hyz hxy
    _ = z.1 - x.1 := by ring

def physicalBoolRelation
    (x : PhysicalSample) (i j : Nat) : Bool := by
  classical
  exact
    if physicalChronologicalBefore
        (physicalSampleLabel x i)
        (physicalSampleLabel x j)
    then true else false

theorem physical_bool_irreflexive
    (x : PhysicalSample) (i : Nat) :
    physicalBoolRelation x i i = false := by
  simp [physicalBoolRelation,
    physical_chronology_irreflexive]

theorem physical_bool_asymmetric
    (x : PhysicalSample) (i j : Nat)
    (h : physicalBoolRelation x i j = true) :
    physicalBoolRelation x j i = false := by
  classical
  have hxy :
      physicalChronologicalBefore
        (physicalSampleLabel x i)
        (physicalSampleLabel x j) := by
    simpa [physicalBoolRelation] using h
  simp [physicalBoolRelation,
    physical_chronology_asymmetric _ _ hxy]

theorem physical_bool_transitive
    (x : PhysicalSample) (i j k : Nat)
    (hij : physicalBoolRelation x i j = true)
    (hjk : physicalBoolRelation x j k = true) :
    physicalBoolRelation x i k = true := by
  classical
  have hxy :
      physicalChronologicalBefore
        (physicalSampleLabel x i)
        (physicalSampleLabel x j) := by
    simpa [physicalBoolRelation] using hij
  have hyz :
      physicalChronologicalBefore
        (physicalSampleLabel x j)
        (physicalSampleLabel x k) := by
    simpa [physicalBoolRelation] using hjk
  have hxz :=
    physical_chronology_transitive _ _ _ hxy hyz
  simp [physicalBoolRelation, hxz]

def physicalEventEncoding (x : PhysicalSample) : Nat :=
  encodeRelation (physicalBoolRelation x)

theorem physical_encoding_bound
    (x : PhysicalSample) :
    physicalEventEncoding x < 729 := by

  let R := physicalBoolRelation x

  have h0 := relationDigit_bound R 0 1
  have h1 := relationDigit_bound R 0 2
  have h2 := relationDigit_bound R 0 3
  have h3 := relationDigit_bound R 1 2
  have h4 := relationDigit_bound R 1 3
  have h5 := relationDigit_bound R 2 3

  change encodeRelation R < 729
  unfold encodeRelation encodeSix
  omega

theorem physical_encoding_strict
    (x : PhysicalSample) :
    probabilityStrictOrder (physicalEventEncoding x) =
      true := by

  let R := physicalBoolRelation x

  have hi : ∀ i, R i i = false :=
    physical_bool_irreflexive x

  have ha : ∀ i j, R i j = true → R j i = false :=
    physical_bool_asymmetric x

  have ht :
      ∀ i j k,
        R i j = true → R j k = true →
        R i k = true :=
    physical_bool_transitive x

  have htrans :=
    encoded_transitivity R hi ha ht

  have hirr :
      probabilityVertices.all
        (fun a =>
          !(precedes (encodeRelation R) a a)) =
        true := by

    apply List.all_eq_true.mpr
    intro a hmem

    have hab : a < 4 := by
      simp [probabilityVertices] at hmem
      omega

    rw [four_event_relation_encoding_complete
      R hi ha a a hab hab]

    simp [hi]

  change
    (probabilityVertices.all
      (fun a => !(precedes (encodeRelation R) a a)) &&
      transitiveCheck (encodeRelation R)) = true

  rw [hirr, htrans]
  rfl

theorem physical_encoding_valid
    (x : PhysicalSample) :
    physicalEventEncoding x < 729 ∧
      probabilityStrictOrder (physicalEventEncoding x) =
        true :=
  ⟨physical_encoding_bound x,
    physical_encoding_strict x⟩

def physicalFourEventMeasure : Measure PhysicalSample :=
  Chronos.FourEvent.uniform.prod
    (Chronos.FourEvent.uniform.prod
      (Chronos.FourEvent.uniform.prod
        Chronos.FourEvent.uniform))

def physicalFourEventProbability : ℝ :=
  ∫ x,
    finitePrefixProbability (physicalEventEncoding x)
    ∂physicalFourEventMeasure

theorem physical_four_event_expectation :
    physicalFourEventProbability =
      ∫ x,
        (probabilityMotifNumerator
          (physicalEventEncoding x) : ℝ) / 2880
        ∂physicalFourEventMeasure := by

  unfold physicalFourEventProbability

  apply probability_expectation_identity

  exact Filter.Eventually.of_forall
    physical_encoding_valid

end

end ChronosFinite

#print axioms ChronosFinite.physical_chronology_irreflexive
#print axioms ChronosFinite.physical_chronology_asymmetric
#print axioms ChronosFinite.physical_chronology_transitive
#print axioms ChronosFinite.physical_bool_irreflexive
#print axioms ChronosFinite.physical_bool_asymmetric
#print axioms ChronosFinite.physical_bool_transitive
#print axioms ChronosFinite.physical_encoding_bound
#print axioms ChronosFinite.physical_encoding_strict
#print axioms ChronosFinite.physical_encoding_valid
#print axioms ChronosFinite.physical_four_event_expectation

