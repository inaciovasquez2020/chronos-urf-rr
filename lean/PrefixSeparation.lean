import ObjectiveStatistics

namespace ChronosFinite

set_option maxHeartbeats 2000000

def separationPastStar : Nat :=
  encodeRelation (fun i j =>
    decide (i = 0 ∧ 0 < j ∧ j < 4))

def separationFutureStar : Nat :=
  encodeRelation (fun i j =>
    decide (j = 0 ∧ 0 < i ∧ i < 4))

def separationComparableCount (n : Nat) : Nat :=
  ([(0,1), (0,2), (0,3),
    (1,2), (1,3), (2,3)] :
    List (Nat × Nat)).filter
      (fun e =>
        precedes n e.1 e.2 ||
        precedes n e.2 e.1)
    |>.length

theorem separation_past_valid :
    transitiveCheck separationPastStar = true := by
  decide

theorem separation_future_valid :
    transitiveCheck separationFutureStar = true := by
  decide

theorem separation_past_comparable :
    separationComparableCount separationPastStar = 3 := by
  decide

theorem separation_future_comparable :
    separationComparableCount separationFutureStar = 3 := by
  decide

theorem separation_past_extensions :
    extensionCount separationPastStar = 6 := by
  decide

theorem separation_future_extensions :
    extensionCount separationFutureStar = 6 := by
  decide

theorem separation_past_prefix :
    prefixCount separationPastStar = 6 := by
  decide

theorem separation_future_prefix :
    prefixCount separationFutureStar = 0 := by
  decide

theorem separation_equal_comparability :
    separationComparableCount separationPastStar =
      separationComparableCount separationFutureStar := by
  decide

theorem separation_distinct_prefix_rates :
    prefixCount separationPastStar *
      extensionCount separationFutureStar ≠
    prefixCount separationFutureStar *
      extensionCount separationPastStar := by
  decide

theorem prefix_not_determined_by_comparability :
    ¬ ∃ F : Nat → Nat → Nat,
      ∀ n : Nat,
        prefixCount n =
          F (separationComparableCount n)
            (extensionCount n) := by
  intro h
  obtain ⟨F, hF⟩ := h
  have hp := hF separationPastStar
  have hf := hF separationFutureStar
  rw [separation_past_prefix,
      separation_past_comparable,
      separation_past_extensions] at hp
  rw [separation_future_prefix,
      separation_future_comparable,
      separation_future_extensions] at hf
  omega

end ChronosFinite
