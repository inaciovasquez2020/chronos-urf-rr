import ProbabilityExpectation
import DimensionIntegrated
import Mathlib.Tactic

namespace Chronos.FiniteObservableEquivalence

noncomputable section

set_option maxRecDepth 100000
set_option maxHeartbeats 8000000

def countCheck (n : Nat) : Bool :=
  decide (
    ChronosFinite.prefixCount n =
      Chronos.DimensionFinite.prefixCount
        (Chronos.DimensionFinite.decode n) ∧
    ChronosFinite.extensionCount n =
      Chronos.DimensionFinite.extensionCount
        (Chronos.DimensionFinite.decode n))

theorem count_check_block
    (b : Nat) (hb : b < 27) :
    (List.range 27).all
      (fun j => countCheck (27 * b + j)) = true := by
  interval_cases b <;> decide

theorem finite_count_agreement
    (n : Nat) (hn : n < 729) :
    ChronosFinite.prefixCount n =
      Chronos.DimensionFinite.prefixCount
        (Chronos.DimensionFinite.decode n) ∧
    ChronosFinite.extensionCount n =
      Chronos.DimensionFinite.extensionCount
        (Chronos.DimensionFinite.decode n) := by
  have hb : n / 27 < 27 := by omega
  have hall := count_check_block (n / 27) hb
  have hm : n % 27 ∈ List.range 27 :=
    List.mem_range.mpr (Nat.mod_lt _ (by decide))
  have hc := (List.all_eq_true.mp hall) (n % 27) hm
  have he : 27 * (n / 27) + n % 27 = n := by omega
  rw [he] at hc
  exact of_decide_eq_true hc

theorem finite_prefix_observable_agreement
    (k : Chronos.DimensionBridge.Code) :
    ChronosFinite.finitePrefixProbability k.val =
      Chronos.DimensionBridge.front k := by
  have h := finite_count_agreement k.val k.isLt
  simp only [
    ChronosFinite.finitePrefixProbability,
    Chronos.DimensionBridge.front,
    h.1, h.2]

#print axioms count_check_block
#print axioms finite_count_agreement
#print axioms finite_prefix_observable_agreement

end
end Chronos.FiniteObservableEquivalence
