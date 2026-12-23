import Lean

namespace ChronosFinite

def pairIndex (i j : Nat) : Nat :=
  if i == 0 then j - 1
  else if i == 1 then j + 1
  else 5

def digit (n k : Nat) : Nat :=
  (n / 3^k) % 3

def precedes (n i j : Nat) : Bool :=
  if i < j then
    digit n (pairIndex i j) == 1
  else if j < i then
    digit n (pairIndex j i) == 2
  else false

def vertices : List Nat :=
  [0,1,2,3]

def candidates : List Nat :=
  List.range 729

def transitiveCheck (n : Nat) : Bool :=
  vertices.all fun i =>
    vertices.all fun j =>
      vertices.all fun k =>
        !(precedes n i j && precedes n j k) ||
          precedes n i k

def validPosets : List Nat :=
  candidates.filter transitiveCheck

theorem candidate_count :
    candidates.length = 729 := by
  simp [candidates]

theorem pair_indices :
    [pairIndex 0 1, pairIndex 0 2,
     pairIndex 0 3, pairIndex 1 2,
     pairIndex 1 3, pairIndex 2 3] =
      [0,1,2,3,4,5] := by
  decide

theorem relation_irreflexive
    (n i : Nat) :
    precedes n i i = false := by
  simp [precedes]

theorem relation_asymmetric
    (n i j : Nat)
    (h : precedes n i j = true) :
    precedes n j i = false := by
  unfold precedes at h ⊢
  split at h
  · rename_i hij
    have hji : ¬ j < i := by omega
    simp [hji, hij] at ⊢
    have hd :
        digit n (pairIndex i j) = 1 :=
      beq_iff_eq.mp h
    simp [hd]
  · rename_i hij
    split at h
    · rename_i hji
      simp [hji]
      have hd :
          digit n (pairIndex j i) = 2 :=
        beq_iff_eq.mp h
      simp [hd]
    · contradiction

#print axioms candidate_count
#print axioms pair_indices
#print axioms relation_irreflexive
#print axioms relation_asymmetric

end ChronosFinite
