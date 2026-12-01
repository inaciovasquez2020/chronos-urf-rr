import Mathlib.Algebra.Order.BigOperators.Group.Finset
import Mathlib.Data.Real.Basic
import Mathlib.Tactic.Linarith
import Mathlib.Tactic.NormNum

open scoped BigOperators

namespace Chronos.ReverseSelection

/-- Exclusive contributions consume a bounded total
trace budget. -/
theorem exclusive_record_budget
    (m : ℕ)
    (r : ℝ)
    (w : Fin m → ℝ)
    (hm : 0 < m)
    (hw : ∀ i, (1 / 2 : ℝ) < w i)
    (hs : ∑ i, w i = r) :
    (m : ℝ) < 2 * r := by
  have hn : (Finset.univ : Finset (Fin m)).Nonempty :=
    ⟨⟨0, hm⟩, Finset.mem_univ _⟩
  have hsum :
      (∑ i : Fin m, (1 / 2 : ℝ)) < ∑ i, w i :=
    Finset.sum_lt_sum_of_nonempty hn
      (fun i _ => hw i)
  rw [hs] at hsum
  simp at hsum
  linarith

theorem qubit_standard_example_exclusion
    (w : Fin 4 → ℝ)
    (hw : ∀ i, (1 / 2 : ℝ) < w i)
    (hs : ∑ i, w i = 2) :
    False := by
  have h := exclusive_record_budget
    4 2 w (by decide) hw hs
  norm_num at h

/-- The obstruction survives transport into a smaller
support space. -/
theorem common_future_support_budget
    (m : ℕ)
    (s r : ℝ)
    (w : Fin m → ℝ)
    (hm : 0 < m)
    (hw : ∀ i, (1 / 2 : ℝ) < w i)
    (hs : ∑ i, w i = s)
    (hsr : s ≤ r) :
    (m : ℝ) < 2 * r := by
  have h := exclusive_record_budget m s w hm hw hs
  linarith

#print axioms exclusive_record_budget
#print axioms qubit_standard_example_exclusion
#print axioms common_future_support_budget

end Chronos.ReverseSelection
