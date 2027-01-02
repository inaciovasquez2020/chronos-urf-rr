import DimensionIntegrated
import Mathlib.Tactic

namespace Chronos.DimensionEncoding

open Chronos.DimensionFinite

set_option maxRecDepth 20000
set_option maxHeartbeats 8000000

def directedDigit (r : Rel) (i j : ℕ) : Fin 3 :=
  if r i j then 1 else
    if r j i then 2 else 0

def pack (a b c d e f : Fin 3) : ℕ :=
  a.val + 3*b.val + 9*c.val +
    27*d.val + 81*e.val + 243*f.val

theorem pack_spec :
    ∀ a b c d e f : Fin 3,
      pack a b c d e f < 729 ∧
      digit (pack a b c d e f) 0 1 = a.val ∧
      digit (pack a b c d e f) 0 2 = b.val ∧
      digit (pack a b c d e f) 0 3 = c.val ∧
      digit (pack a b c d e f) 1 2 = d.val ∧
      digit (pack a b c d e f) 1 3 = e.val ∧
      digit (pack a b c d e f) 2 3 = f.val := by
  decide

def encode (r : Rel) : Fin 729 :=
  ⟨pack
      (directedDigit r 0 1)
      (directedDigit r 0 2)
      (directedDigit r 0 3)
      (directedDigit r 1 2)
      (directedDigit r 1 3)
      (directedDigit r 2 3),
    (pack_spec
      (directedDigit r 0 1)
      (directedDigit r 0 2)
      (directedDigit r 0 3)
      (directedDigit r 1 2)
      (directedDigit r 1 3)
      (directedDigit r 2 3)).1⟩

theorem directedDigit_forward
    (r : Rel) (i j : ℕ) :
    ((directedDigit r i j).val == 1) = r i j := by
  cases h₁ : r i j <;>
    cases h₂ : r j i <;>
    simp [directedDigit, h₁, h₂]

theorem directedDigit_reverse
    (r : Rel) (i j : ℕ)
    (h : r i j = true → r j i = false) :
    ((directedDigit r i j).val == 2) = r j i := by
  cases h₁ : r i j <;>
    cases h₂ : r j i <;>
    simp_all [directedDigit]

theorem encoded_digit
    (r : Rel) (i j : ℕ)
    (hij : i < j) (hj : j < 4) :
    digit (encode r).val i j =
      (directedDigit r i j).val := by
  have hi : i < 4 := by omega
  have h := (pack_spec
    (directedDigit r 0 1)
    (directedDigit r 0 2)
    (directedDigit r 0 3)
    (directedDigit r 1 2)
    (directedDigit r 1 3)
    (directedDigit r 2 3)).2
  interval_cases i <;> interval_cases j <;>
    first
    | exact h.1
    | exact h.2.1
    | exact h.2.2.1
    | exact h.2.2.2.1
    | exact h.2.2.2.2.1
    | exact h.2.2.2.2.2
    | omega

theorem decode_encode
    (r : Rel)
    (hdiag : ∀ i, i < 4 → r i i = false)
    (hasym : ∀ i j, i < 4 → j < 4 →
      r i j = true → r j i = false)
    (i j : ℕ) (hi : i < 4) (hj : j < 4) :
    decode (encode r).val i j = r i j := by
  rcases lt_trichotomy i j with h | h | h
  · rw [decode, if_pos h,
        encoded_digit r i j h hj,
        directedDigit_forward]
  · subst j
    simp [decode, hdiag i hi]
  · rw [decode,
        if_neg (not_lt_of_ge h.le),
        if_pos h,
        encoded_digit r j i h hi]
    exact directedDigit_reverse r j i
      (hasym j i hj hi)

theorem encode_valid
    (r : Rel)
    (hdiag : ∀ i, i < 4 → r i i = false)
    (hasym : ∀ i j, i < 4 → j < 4 →
      r i j = true → r j i = false)
    (htrans : ∀ i j k,
      i < 4 → j < 4 → k < 4 →
      r i j = true → r j k = true →
      r i k = true) :
    valid (decode (encode r).val) = true := by
  have hvertex (i : ℕ)
      (hi : i ∈ vertices) : i < 4 := by
    simp [vertices] at hi
    omega
  unfold valid
  apply List.all_eq_true.mpr
  intro i hi
  apply List.all_eq_true.mpr
  intro j hj
  apply List.all_eq_true.mpr
  intro k hk
  have hi' := hvertex i hi
  have hj' := hvertex j hj
  have hk' := hvertex k hk
  rw [decode_encode r hdiag hasym i j hi' hj',
      decode_encode r hdiag hasym j k hj' hk',
      decode_encode r hdiag hasym i k hi' hk']
  cases hij : r i j <;>
    cases hjk : r j k <;>
    simp [hij, hjk]
  exact htrans i j k hi' hj' hk' hij hjk

#print axioms pack_spec
#print axioms directedDigit_forward
#print axioms directedDigit_reverse
#print axioms encoded_digit
#print axioms decode_encode
#print axioms encode_valid

end Chronos.DimensionEncoding
