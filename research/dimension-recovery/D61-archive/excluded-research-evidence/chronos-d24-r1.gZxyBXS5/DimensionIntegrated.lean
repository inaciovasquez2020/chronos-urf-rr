import Mathlib.Algebra.Order.BigOperators.Group.Finset
import Mathlib.Algebra.BigOperators.Field
import Mathlib.Data.Fintype.Fin
import Mathlib.Data.Rat.Defs
import Mathlib.Tactic.IntervalCases
import Lean.Elab.Tactic.Omega
import Mathlib.Data.Real.Basic
import Mathlib.Tactic.Linarith
import Mathlib.Tactic.NormNum


namespace Chronos.DimensionFinite

set_option maxRecDepth 20000
set_option maxHeartbeats 5000000

abbrev Rel := Nat → Nat → Bool

structure Perm4 where
  a : Nat
  b : Nat
  c : Nat
  d : Nat
  deriving DecidableEq

def vertices : List Nat := [0, 1, 2, 3]

def pairs : List (Nat × Nat) :=
  [(0,1), (0,2), (0,3), (1,2), (1,3), (2,3)]

def orders : List Perm4 :=
  [⟨0,1,2,3⟩, ⟨0,1,3,2⟩,
   ⟨0,2,1,3⟩, ⟨0,2,3,1⟩,
   ⟨0,3,1,2⟩, ⟨0,3,2,1⟩,
   ⟨1,0,2,3⟩, ⟨1,0,3,2⟩,
   ⟨1,2,0,3⟩, ⟨1,2,3,0⟩,
   ⟨1,3,0,2⟩, ⟨1,3,2,0⟩,
   ⟨2,0,1,3⟩, ⟨2,0,3,1⟩,
   ⟨2,1,0,3⟩, ⟨2,1,3,0⟩,
   ⟨2,3,0,1⟩, ⟨2,3,1,0⟩,
   ⟨3,0,1,2⟩, ⟨3,0,2,1⟩,
   ⟨3,1,0,2⟩, ⟨3,1,2,0⟩,
   ⟨3,2,0,1⟩, ⟨3,2,1,0⟩]

def generatedOrders : List Perm4 :=
  (vertices.flatMap fun a =>
    vertices.flatMap fun b =>
      vertices.flatMap fun c =>
        vertices.map fun d => Perm4.mk a b c d).filter
    (fun p => decide
      (p.a ≠ p.b ∧ p.a ≠ p.c ∧ p.a ≠ p.d ∧
       p.b ≠ p.c ∧ p.b ≠ p.d ∧ p.c ≠ p.d))

theorem permutations_complete :
    orders = generatedOrders := by decide

def compatible (r : Rel) (p : Perm4) : Bool :=
  !(r p.b p.a || r p.c p.a || r p.d p.a ||
    r p.c p.b || r p.d p.b || r p.d p.c)

def extensionCount (r : Rel) : Nat :=
  (orders.filter (compatible r)).length

def prefixCount (r : Rel) : Nat :=
  (orders.filter fun p =>
    compatible r p && r p.a p.b).length

def suffixCount (r : Rel) : Nat :=
  (orders.filter fun p =>
    compatible r p && r p.c p.d).length

def rankAt (p : Perm4) (i : Nat) : Nat :=
  match i with
  | 0 => p.a
  | 1 => p.b
  | 2 => p.c
  | _ => p.d

def rankRelation (p : Perm4) : Rel :=
  fun i j => decide (i < j ∧ rankAt p i < rankAt p j)

def prefixProbability (r : Rel) : ℚ :=
  (prefixCount r : ℚ) / (extensionCount r : ℚ)

theorem dimension_two_exact :
    ((orders.map fun p =>
      prefixProbability (rankRelation p)).foldl
      (fun x y => x + y) 0) / 24 = (33 : ℚ) / 80 := by
  have htable :
      orders.map (fun p =>
        (prefixCount (rankRelation p),
         extensionCount (rankRelation p))) =
      [(1,1), (2,2), (2,2), (3,3), (3,3), (6,6),
       (0,2), (0,4), (1,3), (2,4), (1,5), (4,8),
       (1,3), (1,5), (0,6), (0,8), (2,6), (2,12),
       (2,4), (4,8), (0,8), (2,12), (2,12), (0,24)] := by
    decide
  have hmap :
      orders.map (fun p => prefixProbability (rankRelation p)) =
        (orders.map (fun p =>
          (prefixCount (rankRelation p),
           extensionCount (rankRelation p)))).map
          (fun q => (q.1 : ℚ) / (q.2 : ℚ)) := by
    simp only [List.map_map, Function.comp_def, prefixProbability]
  rw [hmap, htable]
  norm_num [List.map, List.foldl]

def pairIndex (i j : Nat) : Nat :=
  if i = 0 then j - 1
  else if i = 1 then j + 1
  else 5

def digit (k i j : Nat) : Nat :=
  k / (3 ^ pairIndex i j) % 3

def decode (k : Nat) : Rel :=
  fun i j =>
    if i < j then digit k i j == 1
    else if j < i then digit k j i == 2
    else false

def valid (r : Rel) : Bool :=
  vertices.all fun a =>
    vertices.all fun b =>
      vertices.all fun c =>
        !(r a b && r b c) || r a c

def comparable (r : Rel) (i j : Nat) : Bool :=
  r i j || r j i

def relationCount (r : Rel) : Nat :=
  (pairs.filter fun p =>
    comparable r p.1 p.2).length

def unit (b : Bool) : Nat :=
  if b then 1 else 0

def disjointCount (r : Rel) : Nat :=
  unit (comparable r 0 1 && comparable r 2 3) +
  unit (comparable r 0 2 && comparable r 1 3) +
  unit (comparable r 0 3 && comparable r 1 2)

def sumNat (xs : List Nat) : Nat :=
  xs.foldl (fun a b => a + b) 0

def forkCount (r : Rel) : Nat :=
  sumNat (vertices.map fun x =>
    sumNat (pairs.map fun p =>
      unit (r x p.1 && r x p.2) +
      unit (r p.1 x && r p.2 x)))

abbrev Bounds (r : Rel) : Prop :=
  0 < extensionCount r ∧
  extensionCount r * (2 * relationCount r) ≤
    6 * (prefixCount r + suffixCount r) +
    extensionCount r * (4 * disjointCount r + forkCount r) ∧
  6 * (prefixCount r + suffixCount r) ≤
    extensionCount r * (2 * relationCount r + disjointCount r)

def check (k : Nat) : Bool :=
  !(valid (decode k)) || decide (Bounds (decode k))

def checkBlock (b : Nat) : Bool :=
  (List.range 27).all fun j =>
    check (27 * b + j)

theorem checked_block (b : Nat) (hb : b < 27) :
    checkBlock b = true := by
  interval_cases b <;> decide

theorem universal_encoded_bounds
    (k : Nat) (hk : k < 729)
    (hv : valid (decode k) = true) :
    Bounds (decode k) := by
  have hb : k / 27 < 27 := by omega
  have hall :
      (List.range 27).all
        (fun j => check (27 * (k / 27) + j)) = true :=
    checked_block (k / 27) hb
  have hmem : k % 27 ∈ List.range 27 :=
    List.mem_range.mpr (Nat.mod_lt _ (by decide))
  have hcheck :=
    (List.all_eq_true.mp hall) (k % 27) hmem
  have he : 27 * (k / 27) + k % 27 = k := by omega
  rw [he] at hcheck
  have hd : decide (Bounds (decode k)) = true := by
    simpa [check, hv] using hcheck
  exact of_decide_eq_true hd

theorem valid_posets_count :
    ((List.range 729).filter
      (fun k => valid (decode k))).length = 219 := by
  decide

#print axioms permutations_complete
#print axioms dimension_two_exact
#print axioms checked_block
#print axioms universal_encoded_bounds
#print axioms valid_posets_count

end Chronos.DimensionFinite


namespace Chronos.DimensionComparison

structure Model where
  p : ℕ → ℝ
  r : ℕ → ℝ
  m : ℕ → ℝ
  one_exact : p 1 = 1
  two_exact : p 2 = 33 / 80
  r_three : r 3 = 8 / 35
  m_three : m 3 = 1 / 30
  r_four : r 4 = 1 / 10
  positive : ∀ d, 4 ≤ d → 0 < r d
  half_ratio :
    ∀ d, 4 ≤ d → r (d + 1) ≤ r d / 2
  moment_ratio :
    ∀ d, 4 ≤ d → m d ≤ (2 / 21 : ℝ) * r d
  envelope :
    ∀ d, 2 ≤ d →
      r d - r d ^ 2 - 2 * m d ≤ p d ∧
      p d ≤ r d + r d ^ 2 / 4

theorem ordering_fraction_tail
    (M : Model) (d : ℕ) (hd : 4 ≤ d) :
    M.r d ≤ (1 : ℝ) / 10 := by
  have h : ∀ n : ℕ, M.r (n + 4) ≤ (1 : ℝ) / 10 := by
    intro n
    induction n with
    | zero =>
      simpa using le_of_eq M.r_four
    | succ n ih =>
      have hr := M.half_ratio (n + 4) (by omega)
      have he : n.succ + 4 = n + 4 + 1 := by omega
      rw [he]
      linarith
  have he : d - 4 + 4 = d := by omega
  simpa only [he] using h (d - 4)

theorem three_dimensional_bounds (M : Model) :
    (403 : ℝ) / 3675 ≤ M.p 3 ∧
    M.p 3 ≤ (296 : ℝ) / 1225 := by
  have h := M.envelope 3 (by decide)
  rw [M.r_three, M.m_three] at h
  constructor <;> norm_num at h ⊢ <;> linarith [h.1, h.2]

theorem four_dimensional_upper (M : Model) :
    M.p 4 ≤ (41 : ℝ) / 400 := by
  have h := (M.envelope 4 (by decide)).2
  rw [M.r_four] at h
  norm_num at h ⊢
  linarith

theorem tail_separation
    (M : Model) (d : ℕ) (hd : 4 ≤ d) :
    M.p (d + 1) ≤ (41 / 80 : ℝ) * M.r d ∧
    (149 / 210 : ℝ) * M.r d ≤ M.p d := by
  have hn : 4 ≤ d + 1 := by omega
  have hp := M.positive d hd
  have hp' := M.positive (d + 1) hn
  have hr := ordering_fraction_tail M d hd
  have hr' := ordering_fraction_tail M (d + 1) hn
  have hs : M.r d ^ 2 ≤ (1 / 10 : ℝ) * M.r d := by
    nlinarith [mul_nonneg (le_of_lt hp) (sub_nonneg.mpr hr)]
  have hs' :
      M.r (d + 1) ^ 2 ≤ (1 / 10 : ℝ) * M.r (d + 1) := by
    nlinarith [mul_nonneg (le_of_lt hp') (sub_nonneg.mpr hr')]
  have hb := M.envelope d (by omega)
  have hb' := M.envelope (d + 1) (by omega)
  have hm := M.moment_ratio d hd
  have hh := M.half_ratio d hd
  constructor
  · linarith [hb'.2, hs', hh]
  · linarith [hb.1, hs, hm]

theorem dimension_strict
    (M : Model) (d : ℕ) (hd : 1 ≤ d) :
    M.p (d + 1) < M.p d := by
  by_cases ht : 4 ≤ d
  · have h := tail_separation M d ht
    have hp := M.positive d ht
    linarith [h.1, h.2]
  · have hc : d = 1 ∨ d = 2 ∨ d = 3 := by omega
    rcases hc with h | h | h
    · subst d
      norm_num [M.one_exact, M.two_exact]
    · subst d
      have hu := (three_dimensional_bounds M).2
      change M.p 3 < M.p 2
      rw [M.two_exact]
      linarith
    · subst d
      have hl := (three_dimensional_bounds M).1
      have hu := four_dimensional_upper M
      change M.p 4 < M.p 3
      linarith

theorem strictly_decreasing_on_positive
    (M : Model) {d e : ℕ}
    (hd : 1 ≤ d) (hde : d < e) :
    M.p e < M.p d := by
  have h : ∀ n : ℕ, M.p (d + n + 1) < M.p d := by
    intro n
    induction n with
    | zero =>
      simpa using dimension_strict M d hd
    | succ n ih =>
      have hn := dimension_strict M (d + n + 1) (by omega)
      have he : d + n.succ + 1 = d + n + 1 + 1 := by omega
      rw [he]
      exact lt_trans hn ih
  have he : d + (e - d - 1) + 1 = e := by omega
  simpa only [he] using h (e - d - 1)

theorem positive_dimension_identification
    (M : Model) {d e : ℕ}
    (hd : 1 ≤ d) (he : 1 ≤ e)
    (hp : M.p d = M.p e) :
    d = e := by
  by_contra hne
  have hc : d < e ∨ e < d := by omega
  rcases hc with h | h
  · have hlt := strictly_decreasing_on_positive M hd h
    linarith
  · have hlt := strictly_decreasing_on_positive M he h
    linarith

#print axioms ordering_fraction_tail
#print axioms three_dimensional_bounds
#print axioms four_dimensional_upper
#print axioms tail_separation
#print axioms dimension_strict
#print axioms strictly_decreasing_on_positive
#print axioms positive_dimension_identification

end Chronos.DimensionComparison

namespace Chronos.DimensionBridge

noncomputable section

open Chronos.DimensionFinite
open scoped BigOperators

set_option maxRecDepth 20000
set_option maxHeartbeats 5000000

abbrev Code := Fin 729

def front (k : Code) : ℝ :=
  (prefixCount (decode k.val) : ℝ) /
    (extensionCount (decode k.val) : ℝ)

def back (k : Code) : ℝ :=
  (suffixCount (decode k.val) : ℝ) /
    (extensionCount (decode k.val) : ℝ)

def symScore (k : Code) : ℝ :=
  (front k + back k) / 2

def relCount (k : Code) : ℝ :=
  relationCount (decode k.val)

def disjoint (k : Code) : ℝ :=
  disjointCount (decode k.val)

def forks (k : Code) : ℝ :=
  forkCount (decode k.val)

def localLower (k : Code) : ℝ :=
  relCount k / 6 - disjoint k / 3 - forks k / 12

def localUpper (k : Code) : ℝ :=
  relCount k / 6 + disjoint k / 12

def rankMean : ℝ :=
  ((orders.map fun p =>
    (prefixCount (rankRelation p) : ℝ) /
      (extensionCount (rankRelation p) : ℝ)).foldl
      (fun x y => x + y) 0) / 24

theorem rank_mean_exact :
    rankMean = (33 : ℝ) / 80 := by
  unfold rankMean
  have ht :
      orders.map (fun p =>
        (prefixCount (rankRelation p),
         extensionCount (rankRelation p))) =
      [(1,1), (2,2), (2,2), (3,3), (3,3), (6,6),
       (0,2), (0,4), (1,3), (2,4), (1,5), (4,8),
       (1,3), (1,5), (0,6), (0,8), (2,6), (2,12),
       (2,4), (4,8), (0,8), (2,12), (2,12), (0,24)] := by
    decide
  have hm :
      orders.map (fun p =>
        (prefixCount (rankRelation p) : ℝ) /
          (extensionCount (rankRelation p) : ℝ)) =
      (orders.map (fun p =>
        (prefixCount (rankRelation p),
         extensionCount (rankRelation p)))).map
         (fun q => (q.1 : ℝ) / (q.2 : ℝ)) := by
    simp only [List.map_map, Function.comp_def]
  rw [hm, ht]
  norm_num [List.map, List.foldl]

theorem pointwise_envelope
    (k : Code) (hv : valid (decode k.val) = true) :
    localLower k ≤ symScore k ∧
    symScore k ≤ localUpper k := by
  let rr := decode k.val
  have h : Bounds rr :=
    universal_encoded_bounds k.val k.isLt hv
  let e : ℝ := extensionCount rr
  let a : ℝ := prefixCount rr
  let b : ℝ := suffixCount rr
  let r : ℝ := relationCount rr
  let d : ℝ := disjointCount rr
  let f : ℝ := forkCount rr
  have he : 0 < e := by
    dsimp [e]
    exact_mod_cast h.1
  have hl :
      e * (2 * r) ≤ 6 * (a + b) + e * (4 * d + f) := by
    dsimp [e, r, a, b, d, f]
    exact_mod_cast h.2.1
  have hu :
      6 * (a + b) ≤ e * (2 * r + d) := by
    dsimp [e, r, a, b, d]
    exact_mod_cast h.2.2
  change
    r / 6 - d / 3 - f / 12 ≤ (a / e + b / e) / 2 ∧
    (a / e + b / e) / 2 ≤ r / 6 + d / 12
  rw [← add_div, div_div]
  have he' : 0 < e * 2 := by linarith
  constructor
  · apply (le_div_iff₀ he').2
    nlinarith only [hl]
  · apply (div_le_iff₀ he').2
    nlinarith only [hu]

structure Law where
  weight : Code → ℝ
  nonnegative : ∀ k, 0 ≤ weight k
  normalized : ∑ k, weight k = 1
  supported :
    ∀ k, weight k ≠ 0 → valid (decode k.val) = true

def expectation (L : Law) (g : Code → ℝ) : ℝ :=
  ∑ k, L.weight k * g k

theorem expectation_add
    (L : Law) (f g : Code → ℝ) :
    expectation L (fun k => f k + g k) =
      expectation L f + expectation L g := by
  simp only [expectation, mul_add, Finset.sum_add_distrib]

theorem expectation_sub
    (L : Law) (f g : Code → ℝ) :
    expectation L (fun k => f k - g k) =
      expectation L f - expectation L g := by
  simp only [expectation, mul_sub, Finset.sum_sub_distrib]

theorem expectation_div
    (L : Law) (f : Code → ℝ) (c : ℝ) :
    expectation L (fun k => f k / c) =
      expectation L f / c := by
  simp only [expectation, mul_div_assoc, Finset.sum_div]

theorem expectation_mono_valid
    (L : Law) (f g : Code → ℝ)
    (h : ∀ k, valid (decode k.val) = true → f k ≤ g k) :
    expectation L f ≤ expectation L g := by
  unfold expectation
  apply Finset.sum_le_sum
  intro k _
  by_cases hz : L.weight k = 0
  · simp [hz]
  · exact mul_le_mul_of_nonneg_left
      (h k (L.supported k hz)) (L.nonnegative k)

theorem expected_envelope
    (L : Law) (p r m : ℝ)
    (htime : expectation L front = expectation L back)
    (hp : expectation L front = p)
    (hr : expectation L relCount = 6 * r)
    (hd : expectation L disjoint = 3 * r ^ 2)
    (hf : expectation L forks = 24 * m) :
    r - r ^ 2 - 2 * m ≤ p ∧
      p ≤ r + r ^ 2 / 4 := by
  have hs : expectation L symScore = p := by
    change expectation L (fun k => (front k + back k) / 2) = p
    rw [expectation_div, expectation_add]
    linarith [htime, hp]
  have hlo := expectation_mono_valid L localLower symScore
    (fun k hk => (pointwise_envelope k hk).1)
  have hhi := expectation_mono_valid L symScore localUpper
    (fun k hk => (pointwise_envelope k hk).2)
  have hLower :
      expectation L localLower =
        expectation L relCount / 6 -
        expectation L disjoint / 3 -
        expectation L forks / 12 := by
    change expectation L
      (fun k => relCount k / 6 - disjoint k / 3 - forks k / 12) = _
    rw [expectation_sub L
      (fun k => relCount k / 6 - disjoint k / 3)
      (fun k => forks k / 12)]
    rw [expectation_sub L
      (fun k => relCount k / 6)
      (fun k => disjoint k / 3)]
    rw [expectation_div L relCount 6,
        expectation_div L disjoint 3,
        expectation_div L forks 12]
  have hUpper :
      expectation L localUpper =
        expectation L relCount / 6 +
        expectation L disjoint / 12 := by
    change expectation L
      (fun k => relCount k / 6 + disjoint k / 12) = _
    rw [expectation_add L
      (fun k => relCount k / 6)
      (fun k => disjoint k / 12)]
    rw [expectation_div L relCount 6,
        expectation_div L disjoint 12]
  rw [hLower, hs, hr, hd, hf] at hlo
  rw [hUpper, hs, hr, hd] at hhi
  constructor <;> nlinarith [hlo, hhi]

structure GeometryData where
  p : ℕ → ℝ
  r : ℕ → ℝ
  m : ℕ → ℝ
  distribution : ℕ → Law
  one_exact : p 1 = 1
  two_rank_bridge : p 2 = rankMean
  r_three : r 3 = 8 / 35
  m_three : m 3 = 1 / 30
  r_four : r 4 = 1 / 10
  positive : ∀ d, 4 ≤ d → 0 < r d
  half_ratio : ∀ d, 4 ≤ d → r (d+1) ≤ r d / 2
  moment_ratio : ∀ d, 4 ≤ d → m d ≤ (2/21 : ℝ) * r d
  time_symmetric : ∀ d, 2 ≤ d →
    expectation (distribution d) front =
      expectation (distribution d) back
  prefix_identity : ∀ d, 2 ≤ d →
    expectation (distribution d) front = p d
  relation_identity : ∀ d, 2 ≤ d →
    expectation (distribution d) relCount = 6 * r d
  disjoint_identity : ∀ d, 2 ≤ d →
    expectation (distribution d) disjoint = 3 * (r d)^2
  fork_identity : ∀ d, 2 ≤ d →
    expectation (distribution d) forks = 24 * m d

theorem geometric_envelope
    (G : GeometryData) (d : ℕ) (hd : 2 ≤ d) :
    G.r d - (G.r d)^2 - 2 * G.m d ≤ G.p d ∧
      G.p d ≤ G.r d + (G.r d)^2 / 4 :=
  expected_envelope
    (G.distribution d) (G.p d) (G.r d) (G.m d)
    (G.time_symmetric d hd)
    (G.prefix_identity d hd)
    (G.relation_identity d hd)
    (G.disjoint_identity d hd)
    (G.fork_identity d hd)

def toModel (G : GeometryData) : Chronos.DimensionComparison.Model where
  p := G.p
  r := G.r
  m := G.m
  one_exact := G.one_exact
  two_exact := G.two_rank_bridge.trans rank_mean_exact
  r_three := G.r_three
  m_three := G.m_three
  r_four := G.r_four
  positive := G.positive
  half_ratio := G.half_ratio
  moment_ratio := G.moment_ratio
  envelope := geometric_envelope G

theorem strict_for_geometry
    (G : GeometryData) (d : ℕ) (hd : 1 ≤ d) :
    G.p (d+1) < G.p d :=
  Chronos.DimensionComparison.dimension_strict (toModel G) d hd

theorem identification_for_geometry
    (G : GeometryData) {d e : ℕ}
    (hd : 1 ≤ d) (he : 1 ≤ e)
    (hp : G.p d = G.p e) :
    d = e :=
  Chronos.DimensionComparison.positive_dimension_identification
    (toModel G) hd he hp

#print axioms rank_mean_exact
#print axioms pointwise_envelope
#print axioms expectation_mono_valid
#print axioms expected_envelope
#print axioms geometric_envelope
#print axioms strict_for_geometry
#print axioms identification_for_geometry

end
end Chronos.DimensionBridge
