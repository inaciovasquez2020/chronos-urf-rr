import EncodingDigits

namespace ChronosFinite

def relationDigit
    (R : Nat → Nat → Bool) (i j : Nat) : Nat :=
  if R i j then 1
  else if R j i then 2
  else 0

def encodeRelation (R : Nat → Nat → Bool) : Nat :=
  encodeSix
    (relationDigit R 0 1)
    (relationDigit R 0 2)
    (relationDigit R 0 3)
    (relationDigit R 1 2)
    (relationDigit R 1 3)
    (relationDigit R 2 3)

theorem relationDigit_bound
    (R : Nat → Nat → Bool) (i j : Nat) :
    relationDigit R i j < 3 := by
  unfold relationDigit
  split
  · decide
  · split <;> decide

theorem encodeRelation_bound
    (R : Nat → Nat → Bool) :
    encodeRelation R < 729 := by
  unfold encodeRelation
  apply encodeSix_bound <;> apply relationDigit_bound

theorem relationDigit_forward
    (R : Nat → Nat → Bool) (i j : Nat) :
    (relationDigit R i j == 1) = R i j := by
  cases h : R i j <;>
    cases h' : R j i <;>
    simp [relationDigit, h, h']

theorem relationDigit_backward
    (R : Nat → Nat → Bool) (i j : Nat)
    (h : R i j = true → R j i = false) :
    (relationDigit R i j == 2) = R j i := by
  cases hf : R i j <;>
    cases hb : R j i
  · simp [relationDigit, hf, hb]
  · simp [relationDigit, hf, hb]
  · simp [relationDigit, hf, hb]
  · have bad := h hf
    simp [hb] at bad

#print axioms relationDigit_bound
#print axioms encodeRelation_bound
#print axioms relationDigit_forward
#print axioms relationDigit_backward

end ChronosFinite
