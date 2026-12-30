import DimensionRareEvent
import DimensionPhysicalReversal
import Mathlib.Tactic

open scoped BigOperators
open MeasureTheory

namespace Chronos.DimensionTenMotifs
open Chronos.DimensionFinite
open Chronos.DimensionBridge
open Chronos.DimensionPhysicalTail
open Chronos.DimensionPhysicalReversal
open Chronos.DimensionScoreBounds
open Chronos.DimensionRareEvent

set_option maxRecDepth 30000
set_option maxHeartbeats 16000000

def label (p : Perm4) (i : Nat) : Nat := rankAt p i

def motifCount (r : Rel) (es : List (Nat × Nat)) : Nat :=
  (orders.filter fun p => es.all fun e =>
    r (label p e.1) (label p e.2)).length

def symmetricCount (r : Rel) (es : List (Nat × Nat)) : Int :=
  (motifCount r es : Int) +
  (motifCount (fun a b => r b a) es : Int)

def tenNumerator (r : Rel) : Int :=
  240 * symmetricCount r [(0,1)] -
  240 * symmetricCount r [(0,1),(0,2)] +
  480 * symmetricCount r [(0,1),(0,2),(1,2)] -
  384 * symmetricCount r [(0,2),(0,3),(1,2)] +
  240 * symmetricCount r [(0,3),(1,3),(2,3)] +
  288 * symmetricCount r [(0,1),(0,2),(0,3),(1,2)] +
  144 * symmetricCount r [(0,2),(0,3),(1,2),(1,3)] -
  528 * symmetricCount r [(0,1),(0,2),(0,3),(1,2),(1,3)] -
  144 * symmetricCount r [(0,1),(0,2),(0,3),(1,3),(2,3)] +
  384 * symmetricCount r [(0,1),(0,2),(0,3),(1,2),(1,3),(2,3)]

def Certificate (r : Rel) : Prop :=
  0 < extensionCount r ∧
  (2880 : Int) * ((prefixCount r : Int) + (suffixCount r : Int)) =
    (extensionCount r : Int) * tenNumerator r ∧
  (prefixCount r = 0 ∨ extensionCount r ≤ 6 * prefixCount r)

instance (r : Rel) : Decidable (Certificate r) := by
  unfold Certificate
  infer_instance

def certificateCheck (k : Nat) : Bool :=
  !(valid (decode k)) || decide (Certificate (decode k))

def certificateBlock (b : Nat) : Bool :=
  (List.range 27).all fun j => certificateCheck (27*b+j)

theorem checked_block (b : Nat) (hb : b < 27) :
    certificateBlock b = true := by
  interval_cases b <;> decide

theorem certificate (k : Code)
    (hv : valid (decode k.val) = true) : Certificate (decode k.val) := by
  have hb : k.val / 27 < 27 := by omega
  have hall := checked_block (k.val / 27) hb
  have hm : k.val % 27 ∈ List.range 27 :=
    List.mem_range.mpr (Nat.mod_lt _ (by decide))
  have hc := (List.all_eq_true.mp hall) (k.val % 27) hm
  have he : 27 * (k.val / 27) + k.val % 27 = k.val := by omega
  rw [he] at hc
  have hd : decide (Certificate (decode k.val)) = true := by
    simpa [certificateCheck, hv] using hc
  exact of_decide_eq_true hd

noncomputable section

def tenScore (k : Code) : ℝ := (tenNumerator (decode k.val) : ℝ) / 5760

theorem pointwise_ten (k : Code)
    (hv : valid (decode k.val) = true) :
    symScore k = tenScore k := by
  have hc := certificate k hv
  have he : (0 : ℝ) < (extensionCount (decode k.val) : ℝ) := by
    exact_mod_cast hc.1
  have hr :
      (2880 : ℝ) * ((prefixCount (decode k.val) : ℝ) +
        (suffixCount (decode k.val) : ℝ)) =
      (extensionCount (decode k.val) : ℝ) *
        (tenNumerator (decode k.val) : ℝ) := by
    exact_mod_cast hc.2.1
  unfold symScore front back tenScore
  rw [← add_div, div_div]
  apply (div_eq_div_iff (ne_of_gt (show 0 < (extensionCount (decode k.val) : ℝ) * 2 by positivity))
    (by norm_num : (5760 : ℝ) ≠ 0)).2
  nlinarith only [hr]

theorem expected_ten (L : Law)
    (ht : expectation L front = expectation L back) :
    expectation L front = expectation L tenScore := by
  have he : expectation L symScore = expectation L front := by
    change expectation L (fun k => (front k + back k) / 2) = _
    rw [expectation_div, expectation_add, ← ht]
    ring
  have h₁ := expectation_mono_valid L symScore tenScore
    (fun k hk => le_of_eq (pointwise_ten k hk))
  have h₂ := expectation_mono_valid L tenScore symScore
    (fun k hk => le_of_eq (pointwise_ten k hk).symm)
  exact he.symm.trans (le_antisymm h₁ h₂)

theorem physical_ten (d : Nat) :
    p d = expectation (law d) tenScore := by
  change expectation (law d) front = _
  apply expected_ten
  exact physical_finite_time_symmetric (volume : Measure (Spatial d))

theorem valid_positive_floor (k : Code)
    (hv : valid (decode k.val) = true)
    (hf : 0 < front k) : (1 / 6 : ℝ) ≤ front k := by
  have hc := certificate k hv
  have he : (0 : ℝ) < (extensionCount (decode k.val) : ℝ) := by
    exact_mod_cast hc.1
  rcases hc.2.2 with hz | h
  · simp [front, hz] at hf
  · have hR : (extensionCount (decode k.val) : ℝ) ≤
        6 * (prefixCount (decode k.val) : ℝ) := by exact_mod_cast h
    unfold front
    apply (le_div_iff₀ he).2
    linarith

theorem positive_mass_six (L : Law) :
    positiveMass L ≤ 6 * expectation L front := by
  have h := expectation_mono_valid L positiveIndicator (fun k => 6 * front k)
    (fun k hv => by
      unfold positiveIndicator
      split_ifs with hp
      · linarith [valid_positive_floor k hv hp]
      · linarith [front_nonnegative k])
  unfold positiveMass at *
  calc
    _ ≤ expectation L (fun k => 6 * front k) := h
    _ = 6 * expectation L front := by
      unfold expectation
      rw [Finset.mul_sum]
      apply Finset.sum_congr rfl
      intro k _
      ring

end

end Chronos.DimensionTenMotifs

#print axioms Chronos.DimensionTenMotifs.checked_block
#print axioms Chronos.DimensionTenMotifs.certificate
#print axioms Chronos.DimensionTenMotifs.pointwise_ten
#print axioms Chronos.DimensionTenMotifs.expected_ten
#print axioms Chronos.DimensionTenMotifs.physical_ten
#print axioms Chronos.DimensionTenMotifs.valid_positive_floor
#print axioms Chronos.DimensionTenMotifs.positive_mass_six
