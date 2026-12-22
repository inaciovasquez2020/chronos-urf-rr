import Mathlib.Data.Rat.Defs
import Mathlib.Tactic.NormNum
import Mathlib.Tactic.Linarith

namespace Chronos.SharpObstruction

def qChain : ℚ := 1 / 350
def qFork : ℚ := 9 / 350
def qVee : ℚ := 9 / 350
def qEdge : ℚ := 33 / 175
def qAnti : ℚ := 53 / 70

def qTwo : ℚ := 1 / 10
def delta : ℚ := 3 / 700

def reduced : ℚ :=
  qChain + qFork + qEdge / 3

theorem target_normalized :
    qChain + qFork + qVee + qEdge + qAnti = 1 := by
  norm_num [qChain, qFork, qVee, qEdge, qAnti]

theorem target_nonnegative :
    0 ≤ qChain ∧ 0 ≤ qFork ∧ 0 ≤ qVee ∧
    0 ≤ qEdge ∧ 0 ≤ qAnti := by
  norm_num [qChain, qFork, qVee, qEdge, qAnti]

theorem exact_reduction :
    reduced = 16 / 175 := by
  norm_num [reduced, qChain, qFork, qEdge]

theorem exact_gap :
    qTwo - reduced = 3 / 350 := by
  norm_num [qTwo, reduced, qChain, qFork, qEdge]

theorem sum_error_bound
    (x e₂ e₃ : ℚ)
    (h₂ : |qTwo - x| ≤ e₂)
    (h₃ : |x - reduced| ≤ e₃) :
    3 / 350 ≤ e₂ + e₃ := by
  have a := le_abs_self (qTwo - x)
  have b := le_abs_self (x - reduced)
  have g := exact_gap
  linarith

theorem minimax_lower_bound
    (x e₂ e₃ : ℚ)
    (h₂ : |qTwo - x| ≤ e₂)
    (h₃ : |x - reduced| ≤ e₃) :
    3 / 700 ≤ max e₂ e₃ := by
  have h := sum_error_bound x e₂ e₃ h₂ h₃
  have a := le_max_left e₂ e₃
  have b := le_max_right e₂ e₃
  linarith

def pChain : ℚ := qChain + delta
def pAnti : ℚ := qAnti - delta

def pReduced : ℚ :=
  pChain + qFork + qEdge / 3

theorem witness_normalized :
    pChain + qFork + qVee + qEdge + pAnti = 1 := by
  norm_num [pChain, pAnti, qChain, qFork,
    qVee, qEdge, qAnti, delta]

theorem witness_nonnegative :
    0 ≤ pChain ∧ 0 ≤ qFork ∧ 0 ≤ qVee ∧
    0 ≤ qEdge ∧ 0 ≤ pAnti := by
  norm_num [pChain, pAnti, qChain, qFork,
    qVee, qEdge, qAnti, delta]

theorem witness_reduction :
    pReduced = 67 / 700 := by
  norm_num [pReduced, pChain, qChain,
    qFork, qEdge, delta]

theorem witness_two_error :
    |qTwo - pReduced| = 3 / 700 := by
  norm_num [qTwo, pReduced, pChain,
    qChain, qFork, qEdge, delta]

theorem witness_three_error :
    (|pChain - qChain| + |pAnti - qAnti|) / 2
      = 3 / 700 := by
  norm_num [pChain, pAnti, qChain, qAnti, delta]

theorem witness_minimax :
    max |qTwo - pReduced|
      ((|pChain - qChain| + |pAnti - qAnti|) / 2)
        = 3 / 700 := by
  rw [witness_two_error, witness_three_error, max_self]

#print axioms target_normalized
#print axioms target_nonnegative
#print axioms exact_reduction
#print axioms exact_gap
#print axioms sum_error_bound
#print axioms minimax_lower_bound
#print axioms witness_normalized
#print axioms witness_nonnegative
#print axioms witness_reduction
#print axioms witness_two_error
#print axioms witness_three_error
#print axioms witness_minimax

end Chronos.SharpObstruction

namespace Chronos.SharpObstruction

structure Law5 where
  a : ℚ
  b : ℚ
  c : ℚ
  d : ℚ
  e : ℚ
  ha : 0 ≤ a
  hb : 0 ≤ b
  hc : 0 ≤ c
  hd : 0 ≤ d
  he : 0 ≤ e
  total : a + b + c + d + e = 1

def reduce5 (p : Law5) : ℚ :=
  p.a + p.b + p.d / 3

def tv5 (p q : Law5) : ℚ :=
  (|p.a - q.a| + |p.b - q.b| +
   |p.c - q.c| + |p.d - q.d| +
   |p.e - q.e|) / 2

theorem reduce5_nonnegative (p : Law5) :
    0 ≤ reduce5 p := by
  unfold reduce5
  linarith [p.ha, p.hb, p.hd]

theorem reduce5_le_one (p : Law5) :
    reduce5 p ≤ 1 := by
  unfold reduce5
  linarith [p.total, p.hc, p.hd, p.he]

theorem reduce5_tv_contraction (p q : Law5) :
    |reduce5 p - reduce5 q| ≤ tv5 p q := by
  unfold reduce5 tv5
  apply abs_le.mpr
  constructor
  · linarith [
      p.total, q.total,
      le_abs_self (p.a - q.a),
      neg_le_abs (p.a - q.a),
      le_abs_self (p.b - q.b),
      neg_le_abs (p.b - q.b),
      le_abs_self (p.c - q.c),
      neg_le_abs (p.c - q.c),
      le_abs_self (p.d - q.d),
      neg_le_abs (p.d - q.d),
      le_abs_self (p.e - q.e),
      neg_le_abs (p.e - q.e)]
  · linarith [
      p.total, q.total,
      le_abs_self (p.a - q.a),
      neg_le_abs (p.a - q.a),
      le_abs_self (p.b - q.b),
      neg_le_abs (p.b - q.b),
      le_abs_self (p.c - q.c),
      neg_le_abs (p.c - q.c),
      le_abs_self (p.d - q.d),
      neg_le_abs (p.d - q.d),
      le_abs_self (p.e - q.e),
      neg_le_abs (p.e - q.e)]

def target5 : Law5 where
  a := qChain
  b := qFork
  c := qVee
  d := qEdge
  e := qAnti
  ha := by norm_num [qChain]
  hb := by norm_num [qFork]
  hc := by norm_num [qVee]
  hd := by norm_num [qEdge]
  he := by norm_num [qAnti]
  total := target_normalized

def witness5 : Law5 where
  a := pChain
  b := qFork
  c := qVee
  d := qEdge
  e := pAnti
  ha := by norm_num [pChain, qChain, delta]
  hb := by norm_num [qFork]
  hc := by norm_num [qVee]
  hd := by norm_num [qEdge]
  he := by norm_num [pAnti, qAnti, delta]
  total := witness_normalized

theorem target5_reduction :
    reduce5 target5 = reduced := by
  rfl

theorem witness5_reduction :
    reduce5 witness5 = pReduced := by
  rfl

theorem finite_sum_obstruction (p : Law5) :
    3 / 350 ≤
      |qTwo - reduce5 p| + tv5 p target5 := by
  apply sum_error_bound (reduce5 p)
  · exact le_rfl
  · rw [← target5_reduction]
    exact reduce5_tv_contraction p target5

theorem finite_minimax_obstruction (p : Law5) :
    3 / 700 ≤
      max |qTwo - reduce5 p| (tv5 p target5) := by
  apply minimax_lower_bound (reduce5 p)
  · exact le_rfl
  · rw [← target5_reduction]
    exact reduce5_tv_contraction p target5

theorem witness5_tv :
    tv5 witness5 target5 = 3 / 700 := by
  norm_num [tv5, witness5, target5, pChain,
    pAnti, qChain, qFork, qVee, qEdge, qAnti, delta]

theorem finite_sharp_minimax :
    max |qTwo - reduce5 witness5|
      (tv5 witness5 target5) = 3 / 700 := by
  rw [witness5_reduction, witness_two_error,
    witness5_tv, max_self]

theorem finite_sharp_sum :
    |qTwo - reduce5 witness5| +
      tv5 witness5 target5 = 3 / 350 := by
  rw [witness5_reduction, witness_two_error, witness5_tv]
  norm_num

theorem finite_minimax_attained :
    ∃ p : Law5,
      (max |qTwo - reduce5 p| (tv5 p target5) = 3 / 700) ∧
      (∀ r : Law5,
        max |qTwo - reduce5 p| (tv5 p target5) ≤
        max |qTwo - reduce5 r| (tv5 r target5)) := by
  refine ⟨witness5, finite_sharp_minimax, ?_⟩
  intro r
  rw [finite_sharp_minimax]
  exact finite_minimax_obstruction r

#print axioms reduce5_nonnegative
#print axioms reduce5_le_one
#print axioms reduce5_tv_contraction
#print axioms target5_reduction
#print axioms witness5_reduction
#print axioms finite_sum_obstruction
#print axioms finite_minimax_obstruction
#print axioms witness5_tv
#print axioms finite_sharp_minimax
#print axioms finite_sharp_sum
#print axioms finite_minimax_attained

end Chronos.SharpObstruction
