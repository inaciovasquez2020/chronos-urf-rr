import RelationEncoding

namespace ChronosFinite

theorem encoding_digits
    (R : Nat → Nat → Bool) :
    digit (encodeRelation R) 0 = relationDigit R 0 1 ∧
    digit (encodeRelation R) 1 = relationDigit R 0 2 ∧
    digit (encodeRelation R) 2 = relationDigit R 0 3 ∧
    digit (encodeRelation R) 3 = relationDigit R 1 2 ∧
    digit (encodeRelation R) 4 = relationDigit R 1 3 ∧
    digit (encodeRelation R) 5 = relationDigit R 2 3 := by
  unfold encodeRelation
  exact encodeSix_roundtrip (relationDigit R 0 1) (relationDigit R 0 2) (relationDigit R 0 3) (relationDigit R 1 2) (relationDigit R 1 3) (relationDigit R 2 3)
    (relationDigit_bound R 0 1) (relationDigit_bound R 0 2) (relationDigit_bound R 0 3) (relationDigit_bound R 1 2) (relationDigit_bound R 1 3) (relationDigit_bound R 2 3)

theorem four_event_relation_encoding_complete
    (R : Nat → Nat → Bool)
    (hirr : ∀ i, R i i = false)
    (hasym : ∀ i j, R i j = true → R j i = false)
    (i j : Nat) (hi : i < 4) (hj : j < 4) :
    precedes (encodeRelation R) i j = R i j := by
  obtain ⟨h0,h1,h2,h3,h4,h5⟩ := encoding_digits R
  have hI : i = 0 ∨ i = 1 ∨ i = 2 ∨ i = 3 := by omega
  have hJ : j = 0 ∨ j = 1 ∨ j = 2 ∨ j = 3 := by omega
  rcases hI with rfl | rfl | rfl | rfl <;>
    rcases hJ with rfl | rfl | rfl | rfl <;>
    simp [precedes, pairIndex, hirr,
      h0,h1,h2,h3,h4,h5,
      relationDigit_forward,
      relationDigit_backward, hasym]
  all_goals
    apply relationDigit_backward
    exact hasym _ _

theorem encoded_transitivity
    (R : Nat → Nat → Bool)
    (hirr : ∀ i, R i i = false)
    (hasym : ∀ i j, R i j = true → R j i = false)
    (htrans : ∀ i j k,
      R i j = true → R j k = true → R i k = true) :
    transitiveCheck (encodeRelation R) = true := by
  unfold transitiveCheck
  simp only [List.all_eq_true]
  intro i hi j hj k hk
  have hi' : i < 4 := by
    simp [vertices] at hi
    omega
  have hj' : j < 4 := by
    simp [vertices] at hj
    omega
  have hk' : k < 4 := by
    simp [vertices] at hk
    omega
  rw [four_event_relation_encoding_complete R hirr hasym i j hi' hj',
      four_event_relation_encoding_complete R hirr hasym j k hj' hk',
      four_event_relation_encoding_complete R hirr hasym i k hi' hk']
  cases h1 : R i j <;> cases h2 : R j k <;> simp [h1,h2]
  exact htrans i j k h1 h2

#print axioms encoding_digits
#print axioms four_event_relation_encoding_complete
#print axioms encoded_transitivity

end ChronosFinite
