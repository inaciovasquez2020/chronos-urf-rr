import Mathlib.Algebra.Order.BigOperators.Group.Finset
import Mathlib.Data.Real.Basic
import Mathlib.Tactic.Linarith
import Mathlib.Tactic.FieldSimp
import Mathlib.Tactic.Ring

open scoped BigOperators
namespace Chronos.EventGrowthAudit

variable {V : Type*} [DecidableEq V]

/-- Count the middle events in the specified open order interval. -/
def intervalCount (vertices : Finset V) (r : V → V → Prop)
    [DecidableRel r] (x z : V) : ℕ :=
  (vertices.filter fun y => r x y ∧ r y z).card

/-- Count ordered comparable endpoint pairs within the finite vertex set. -/
def endpointPairs (vertices : Finset V) (r : V → V → Prop)
    [DecidableRel r] : Finset (V × V) :=
  (vertices.product vertices).filter fun xz => r xz.1 xz.2

/-- For a strict partial order, each three-chain is counted once by its endpoints. -/
def chainCountByEndpoints (vertices : Finset V) (r : V → V → Prop)
    [DecidableRel r] : ℕ :=
  ∑ xz ∈ endpointPairs vertices r, intervalCount vertices r xz.1 xz.2

theorem interval_population_bound (vertices : Finset V) (r : V → V → Prop)
    [DecidableRel r] (B : ℕ)
    (hB : ∀ xz ∈ endpointPairs vertices r,
      intervalCount vertices r xz.1 xz.2 ≤ B) :
    chainCountByEndpoints vertices r ≤ B * (endpointPairs vertices r).card := by
  unfold chainCountByEndpoints
  calc
    _ ≤ ∑ _xz ∈ endpointPairs vertices r, B :=
      Finset.sum_le_sum (fun xz hxz => hB xz hxz)
    _ = _ := by simp [Nat.mul_comm]

/-- Real normalization with explicit positive denominators and their ratio. -/
theorem normalized_interval_population_bound
    (T E B n pairs triples : ℝ)
    (h : T ≤ B * E) (hp : 0 < pairs) (ht : 0 < triples)
    (hn : 0 < n - 2) (hr : 3 * triples = (n - 2) * pairs) :
    T / triples ≤ (3 * B / (n - 2)) * (E / pairs) := by
  calc
    T / triples ≤ (B * E) / triples := div_le_div_of_nonneg_right h (le_of_lt ht)
    _ = _ := by
      have heq : triples = (n - 2) * pairs / 3 := by linarith
      rw [heq]
      field_simp [ne_of_gt hp, ne_of_gt hn] <;> ring

#print axioms interval_population_bound
#print axioms normalized_interval_population_bound
end Chronos.EventGrowthAudit
