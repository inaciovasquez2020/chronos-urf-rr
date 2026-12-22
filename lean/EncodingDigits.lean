import FourEventCount

namespace ChronosFinite

def encodeSix (a b c d e f : Nat) : Nat :=
  a + 3*b + 9*c + 27*d + 81*e + 243*f

theorem encodeSix_bound
    (a b c d e f : Nat)
    (ha : a < 3) (hb : b < 3)
    (hc : c < 3) (hd : d < 3)
    (he : e < 3) (hf : f < 3) :
    encodeSix a b c d e f < 729 := by
  unfold encodeSix
  omega

theorem encodeSix_roundtrip
    (a b c d e f : Nat)
    (ha : a < 3) (hb : b < 3)
    (hc : c < 3) (hd : d < 3)
    (he : e < 3) (hf : f < 3) :
    let n := encodeSix a b c d e f
    digit n 0 = a ∧
    digit n 1 = b ∧
    digit n 2 = c ∧
    digit n 3 = d ∧
    digit n 4 = e ∧
    digit n 5 = f := by
  dsimp [digit, encodeSix]
  constructor
  · omega
  constructor
  · omega
  constructor
  · omega
  constructor
  · omega
  constructor
  · omega
  · omega

#print axioms encodeSix_bound
#print axioms encodeSix_roundtrip

end ChronosFinite
