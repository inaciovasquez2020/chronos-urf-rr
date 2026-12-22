import ObjectiveStatistics
import Mathlib.Tactic

namespace ChronosFinite

set_option maxRecDepth 100000
set_option maxHeartbeats 8000000

def probabilityVertices : List Nat :=
  [0, 1, 2, 3]

def probabilityLabel (p : Perm4) (i : Nat) : Nat :=
  match i with
  | 0 => p.1
  | 1 => p.2.1
  | 2 => p.2.2.1
  | _ => p.2.2.2

def positiveMotifCount
    (n : Nat) (edges : List (Nat × Nat)) : Nat :=
  (permutations4.filter fun p =>
    edges.all fun e =>
      precedes n
        (probabilityLabel p e.1)
        (probabilityLabel p e.2)).length

def probabilityStrictOrder (n : Nat) : Bool :=
  (probabilityVertices.all fun a =>
    !(precedes n a a)) &&
  (probabilityVertices.all fun a =>
    probabilityVertices.all fun b =>
      probabilityVertices.all fun c =>
        !(precedes n a b && precedes n b c) ||
          precedes n a c)

def probabilityMotifNumerator (n : Nat) : Int :=
  let f := fun e : List (Nat × Nat) =>
    (positiveMotifCount n e : Int)

  240 * f [(0,1)]
  + 240 * f [(0,1),(0,2)]
  - 480 * f [(0,2),(1,2)]
  + 480 * f [(0,1),(0,2),(1,2)]
  - 384 * f [(0,2),(0,3),(1,2)]
  + 240 * f [(0,3),(1,3),(2,3)]
  + 384 * f [(0,1),(0,2),(0,3),(1,2)]
  + 144 * f [(0,2),(0,3),(1,2),(1,3)]
  - 96 * f [(0,1),(0,3),(1,3),(2,3)]
  - 144 * f [(0,1),(0,2),(0,3),(1,2),(1,3)]
  - 144 * f [(0,1),(0,2),(0,3),(1,3),(2,3)]
  - 384 * f [(0,2),(0,3),(1,2),(1,3),(2,3)]
  + 384 * f [(0,1),(0,2),(0,3),(1,2),(1,3),(2,3)]

def probabilityIdentityCheck (n : Nat) : Bool :=
  if probabilityStrictOrder n then
    decide
      (2880 * (prefixCount n : Int) =
        (extensionCount n : Int) *
          probabilityMotifNumerator n)
  else true


theorem probability_identity_block_0 :
    (List.range 81).all
      (fun i => probabilityIdentityCheck (81 * 0 + i)) =
        true := by
  decide

#print axioms probability_identity_block_0

theorem probability_identity_block_1 :
    (List.range 81).all
      (fun i => probabilityIdentityCheck (81 * 1 + i)) =
        true := by
  decide

#print axioms probability_identity_block_1

theorem probability_identity_block_2 :
    (List.range 81).all
      (fun i => probabilityIdentityCheck (81 * 2 + i)) =
        true := by
  decide

#print axioms probability_identity_block_2

theorem probability_identity_block_3 :
    (List.range 81).all
      (fun i => probabilityIdentityCheck (81 * 3 + i)) =
        true := by
  decide

#print axioms probability_identity_block_3

theorem probability_identity_block_4 :
    (List.range 81).all
      (fun i => probabilityIdentityCheck (81 * 4 + i)) =
        true := by
  decide

#print axioms probability_identity_block_4

theorem probability_identity_block_5 :
    (List.range 81).all
      (fun i => probabilityIdentityCheck (81 * 5 + i)) =
        true := by
  decide

#print axioms probability_identity_block_5

theorem probability_identity_block_6 :
    (List.range 81).all
      (fun i => probabilityIdentityCheck (81 * 6 + i)) =
        true := by
  decide

#print axioms probability_identity_block_6

theorem probability_identity_block_7 :
    (List.range 81).all
      (fun i => probabilityIdentityCheck (81 * 7 + i)) =
        true := by
  decide

#print axioms probability_identity_block_7

theorem probability_identity_block_8 :
    (List.range 81).all
      (fun i => probabilityIdentityCheck (81 * 8 + i)) =
        true := by
  decide

#print axioms probability_identity_block_8

theorem finite_probability_identity
    (n : Nat)
    (hn : n < 729)
    (hv : probabilityStrictOrder n = true) :
    2880 * (prefixCount n : Int) =
      (extensionCount n : Int) *
        probabilityMotifNumerator n := by

  have hk :
      n / 81 = 0 ∨ n / 81 = 1 ∨
      n / 81 = 2 ∨ n / 81 = 3 ∨
      n / 81 = 4 ∨ n / 81 = 5 ∨
      n / 81 = 6 ∨ n / 81 = 7 ∨
      n / 81 = 8 := by
    omega

  have hb :
      (List.range 81).all
        (fun i =>
          probabilityIdentityCheck
            (81 * (n / 81) + i)) = true := by

    rcases hk with h | h | h | h | h | h | h | h | h
    · simpa only [h] using probability_identity_block_0
    · simpa only [h] using probability_identity_block_1
    · simpa only [h] using probability_identity_block_2
    · simpa only [h] using probability_identity_block_3
    · simpa only [h] using probability_identity_block_4
    · simpa only [h] using probability_identity_block_5
    · simpa only [h] using probability_identity_block_6
    · simpa only [h] using probability_identity_block_7
    · simpa only [h] using probability_identity_block_8

  have hi : n % 81 < 81 :=
    Nat.mod_lt _ (by decide)

  have hm : n % 81 ∈ List.range 81 :=
    List.mem_range.mpr hi

  have hc :=
    (List.all_eq_true.mp hb) (n % 81) hm

  have he : 81 * (n / 81) + n % 81 = n := by
    omega

  rw [he] at hc

  simpa [probabilityIdentityCheck, hv] using hc

end ChronosFinite

#print axioms ChronosFinite.finite_probability_identity
