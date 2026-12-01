import Mathlib.Data.Fintype.Card
import Mathlib.Data.Finset.Card
import Mathlib.Data.Fintype.Sum
import Mathlib.Data.Real.Basic
import Mathlib.Tactic.Linarith
import Lean.Elab.Tactic.Omega
import Mathlib.Tactic.NormNum

namespace Chronos.ReverseSelection

/-- Counting a disjoint classification. -/
theorem transverse_partition_count
    (L U : Type)
    [Fintype L] [Fintype U] :
    Fintype.card (L ⊕ U) =
      Fintype.card L + Fintype.card U := by
  exact Fintype.card_sum (α := L) (β := U)

/-- Configurations with one extension contribute once;
configurations with two extensions contribute twice. -/
theorem pivotal_extension_count
    (Single Double : Type)
    [Fintype Single] [Fintype Double] :
    Fintype.card (Single ⊕ (Double ⊕ Double)) =
      Fintype.card (Single ⊕ Double) +
      Fintype.card Double := by
  simp only [Fintype.card_sum]
  omega

/-- The extra extensions are counted by the transverse
configuration space, whenever the required equivalence
has been constructed. -/
theorem pivotal_transverse_count
    (Single Double Transverse : Type)
    [Fintype Single]
    [Fintype Double]
    [Fintype Transverse]
    (e : Double ≃ Transverse) :
    Fintype.card (Single ⊕ (Double ⊕ Double)) =
      Fintype.card (Single ⊕ Double) +
      Fintype.card Transverse := by
  rw [pivotal_extension_count]
  rw [Fintype.card_congr e]

/-- Numerical lower and upper bounds on the total
configuration count. -/
theorem transverse_count_bounds
    (A B D X Y J : ℕ)
    (hXA : A ≤ X)
    (hXD : D ≤ X)
    (hYB : B ≤ Y)
    (hYD : D ≤ Y)
    (hX : X ≤ A * D)
    (hY : Y ≤ B * D)
    (hJ : J = X + Y) :
    max A D + max B D ≤ J ∧
      J ≤ (A + B) * D := by
  constructor
  · have hx : max A D ≤ X := max_le hXA hXD
    have hy : max B D ≤ Y := max_le hYB hYD
    omega
  · rw [Nat.add_mul]
    omega

/-- A pivotal distinction increases configuration count
strictly, by at most a factor of two. -/
theorem pivotal_growth_bounds
    (J J0 D : ℕ)
    (hD : 0 < D)
    (hDJ : D ≤ J0)
    (hJ : J = J0 + D) :
    J0 < J ∧ J ≤ 2 * J0 := by
  omega

/-- Doubling occurs exactly when every deleted
configuration has two extensions. -/
theorem pivotal_doubling_iff
    (J J0 D : ℕ)
    (hJ : J = J0 + D) :
    J = 2 * J0 ↔ D = J0 := by
  omega

/-- The population decomposition into lower, upper,
pivotal and transverse distinctions. -/
theorem transverse_population_identity
    (L U T N : ℕ)
    (h : N = L + 1 + U + T) :
    N ≥ L + U + 1 ∧
    N - (L + U + 1) = T := by
  omega

#print axioms transverse_partition_count
#print axioms pivotal_extension_count
#print axioms pivotal_transverse_count
#print axioms transverse_count_bounds
#print axioms pivotal_growth_bounds
#print axioms pivotal_doubling_iff
#print axioms transverse_population_identity

end Chronos.ReverseSelection
