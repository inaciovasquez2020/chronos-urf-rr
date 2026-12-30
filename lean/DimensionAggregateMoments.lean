
import DimensionMotifExpectations
import Mathlib.Tactic

open MeasureTheory
open scoped BigOperators

namespace Chronos.DimensionAggregateMoments

open Chronos.DimensionFinite
open Chronos.DimensionBridge
open Chronos.DimensionMoments
open Chronos.PhysicalFourEvent
open Chronos.DimensionMotifExpectations

set_option maxRecDepth 30000
set_option maxHeartbeats 12000000

def edgeTotal (c : Code) : ℕ :=
    unit (edgeTest 0 1 c) +
    unit (edgeTest 0 2 c) +
    unit (edgeTest 0 3 c) +
    unit (edgeTest 1 0 c) +
    unit (edgeTest 1 2 c) +
    unit (edgeTest 1 3 c) +
    unit (edgeTest 2 0 c) +
    unit (edgeTest 2 1 c) +
    unit (edgeTest 2 3 c) +
    unit (edgeTest 3 0 c) +
    unit (edgeTest 3 1 c) +
    unit (edgeTest 3 2 c)

def disjointTotal (c : Code) : ℕ :=
    unit (bothTest 0 1 2 3 c) +
    unit (bothTest 0 1 3 2 c) +
    unit (bothTest 1 0 2 3 c) +
    unit (bothTest 1 0 3 2 c) +
    unit (bothTest 0 2 1 3 c) +
    unit (bothTest 0 2 3 1 c) +
    unit (bothTest 2 0 1 3 c) +
    unit (bothTest 2 0 3 1 c) +
    unit (bothTest 0 3 1 2 c) +
    unit (bothTest 0 3 2 1 c) +
    unit (bothTest 3 0 1 2 c) +
    unit (bothTest 3 0 2 1 c)

def forkTotal (c : Code) : ℕ :=
    unit (bothTest 0 1 0 2 c) +
    unit (bothTest 1 0 2 0 c) +
    unit (bothTest 0 1 0 3 c) +
    unit (bothTest 1 0 3 0 c) +
    unit (bothTest 0 2 0 3 c) +
    unit (bothTest 2 0 3 0 c) +
    unit (bothTest 1 0 1 2 c) +
    unit (bothTest 0 1 2 1 c) +
    unit (bothTest 1 0 1 3 c) +
    unit (bothTest 0 1 3 1 c) +
    unit (bothTest 1 2 1 3 c) +
    unit (bothTest 2 1 3 1 c) +
    unit (bothTest 2 0 2 1 c) +
    unit (bothTest 0 2 1 2 c) +
    unit (bothTest 2 0 2 3 c) +
    unit (bothTest 0 2 3 2 c) +
    unit (bothTest 2 1 2 3 c) +
    unit (bothTest 1 2 3 2 c) +
    unit (bothTest 3 0 3 1 c) +
    unit (bothTest 0 3 1 3 c) +
    unit (bothTest 3 0 3 2 c) +
    unit (bothTest 0 3 2 3 c) +
    unit (bothTest 3 1 3 2 c) +
    unit (bothTest 1 3 2 3 c)


def countCheck (k : ℕ) : Bool :=
  if hk : k < 729 then
    let c : Code := ⟨k, hk⟩
    decide (
      relationCount (decode k) = edgeTotal c ∧
      disjointCount (decode k) = disjointTotal c ∧
      forkCount (decode k) = forkTotal c)
  else false

def countCheckBlock (b : ℕ) : Bool :=
  (List.range 27).all fun j =>
    countCheck (27 * b + j)

theorem count_checked_block
    (b : ℕ) (hb : b < 27) :
    countCheckBlock b = true := by
  interval_cases b <;> decide

theorem count_exact (c : Code) :
    relationCount (decode c.val) = edgeTotal c ∧
    disjointCount (decode c.val) = disjointTotal c ∧
    forkCount (decode c.val) = forkTotal c := by

  have hb : c.val / 27 < 27 := by omega
  have hall := count_checked_block (c.val / 27) hb

  have hm : c.val % 27 ∈ List.range 27 :=
    List.mem_range.mpr (Nat.mod_lt _ (by decide))

  have hc :=
    (List.all_eq_true.mp hall) (c.val % 27) hm

  have he :
      27 * (c.val / 27) + c.val % 27 = c.val := by
    omega

  rw [he] at hc
  simp only [countCheck, dif_pos c.isLt] at hc
  exact of_decide_eq_true hc

theorem unit_score (q : Code → Bool) (c : Code) :
    ((unit (q c) : ℕ) : ℝ) = score q c := by
  cases h : q c <;> simp [unit, score, h]

noncomputable section


theorem relCount_score (c : Code) :
    relCount c =
    score (edgeTest 0 1) c +
    score (edgeTest 0 2) c +
    score (edgeTest 0 3) c +
    score (edgeTest 1 0) c +
    score (edgeTest 1 2) c +
    score (edgeTest 1 3) c +
    score (edgeTest 2 0) c +
    score (edgeTest 2 1) c +
    score (edgeTest 2 3) c +
    score (edgeTest 3 0) c +
    score (edgeTest 3 1) c +
    score (edgeTest 3 2) c := by

  have h := (count_exact c).1
  unfold edgeTotal at h

  have hr := congrArg (fun x : ℕ => (x : ℝ)) h

  push_cast at hr

  simpa only [relCount, unit_score] using hr


theorem disjoint_score (c : Code) :
    disjoint c =
    score (bothTest 0 1 2 3) c +
    score (bothTest 0 1 3 2) c +
    score (bothTest 1 0 2 3) c +
    score (bothTest 1 0 3 2) c +
    score (bothTest 0 2 1 3) c +
    score (bothTest 0 2 3 1) c +
    score (bothTest 2 0 1 3) c +
    score (bothTest 2 0 3 1) c +
    score (bothTest 0 3 1 2) c +
    score (bothTest 0 3 2 1) c +
    score (bothTest 3 0 1 2) c +
    score (bothTest 3 0 2 1) c := by

  have h := (count_exact c).2.1
  unfold disjointTotal at h

  have hr := congrArg (fun x : ℕ => (x : ℝ)) h

  push_cast at hr

  simpa only [disjoint, unit_score] using hr


theorem forks_score (c : Code) :
    forks c =
    score (bothTest 0 1 0 2) c +
    score (bothTest 1 0 2 0) c +
    score (bothTest 0 1 0 3) c +
    score (bothTest 1 0 3 0) c +
    score (bothTest 0 2 0 3) c +
    score (bothTest 2 0 3 0) c +
    score (bothTest 1 0 1 2) c +
    score (bothTest 0 1 2 1) c +
    score (bothTest 1 0 1 3) c +
    score (bothTest 0 1 3 1) c +
    score (bothTest 1 2 1 3) c +
    score (bothTest 2 1 3 1) c +
    score (bothTest 2 0 2 1) c +
    score (bothTest 0 2 1 2) c +
    score (bothTest 2 0 2 3) c +
    score (bothTest 0 2 3 2) c +
    score (bothTest 2 1 2 3) c +
    score (bothTest 1 2 3 2) c +
    score (bothTest 3 0 3 1) c +
    score (bothTest 0 3 1 3) c +
    score (bothTest 3 0 3 2) c +
    score (bothTest 0 3 2 3) c +
    score (bothTest 3 1 3 2) c +
    score (bothTest 1 3 2 3) c := by

  have h := (count_exact c).2.2
  unfold forkTotal at h

  have hr := congrArg (fun x : ℕ => (x : ℝ)) h

  push_cast at hr

  simpa only [forks, unit_score] using hr


variable {E : Type*}
variable [NormedAddCommGroup E]
variable [InnerProductSpace ℝ E]
variable [FiniteDimensional ℝ E]
variable [ProperSpace E]
variable [MeasurableSpace E]
variable [BorelSpace E]


theorem relation_identity
    (μ : Measure E) [μ.IsAddHaarMeasure]
    (n : ℕ) (hdim : Module.finrank ℝ E = n+1) :
    expectation (physicalFiniteLaw μ) relCount =
      6 * R ((n+2 : ℕ) : ℝ) := by

  rw [show relCount = (fun c : Code =>
    score (edgeTest 0 1) c +
    score (edgeTest 0 2) c +
    score (edgeTest 0 3) c +
    score (edgeTest 1 0) c +
    score (edgeTest 1 2) c +
    score (edgeTest 1 3) c +
    score (edgeTest 2 0) c +
    score (edgeTest 2 1) c +
    score (edgeTest 2 3) c +
    score (edgeTest 3 0) c +
    score (edgeTest 3 1) c +
    score (edgeTest 3 2) c) from funext relCount_score]

  simp only [expectation_add]

  rw [
    edge_expectation μ n hdim 0 1 (by decide),
    edge_expectation μ n hdim 0 2 (by decide),
    edge_expectation μ n hdim 0 3 (by decide),
    edge_expectation μ n hdim 1 0 (by decide),
    edge_expectation μ n hdim 1 2 (by decide),
    edge_expectation μ n hdim 1 3 (by decide),
    edge_expectation μ n hdim 2 0 (by decide),
    edge_expectation μ n hdim 2 1 (by decide),
    edge_expectation μ n hdim 2 3 (by decide),
    edge_expectation μ n hdim 3 0 (by decide),
    edge_expectation μ n hdim 3 1 (by decide),
    edge_expectation μ n hdim 3 2 (by decide)] <;> ring


theorem disjoint_identity
    (μ : Measure E) [μ.IsAddHaarMeasure]
    (n : ℕ) (hdim : Module.finrank ℝ E = n+1) :
    expectation (physicalFiniteLaw μ) disjoint =
      3 * (R ((n+2 : ℕ) : ℝ))^2 := by

  rw [show disjoint = (fun c : Code =>
    score (bothTest 0 1 2 3) c +
    score (bothTest 0 1 3 2) c +
    score (bothTest 1 0 2 3) c +
    score (bothTest 1 0 3 2) c +
    score (bothTest 0 2 1 3) c +
    score (bothTest 0 2 3 1) c +
    score (bothTest 2 0 1 3) c +
    score (bothTest 2 0 3 1) c +
    score (bothTest 0 3 1 2) c +
    score (bothTest 0 3 2 1) c +
    score (bothTest 3 0 1 2) c +
    score (bothTest 3 0 2 1) c) from funext disjoint_score]

  simp only [expectation_add]

  rw [
    disjoint_expectation μ n hdim 0 1 2 3 (by decide) (by decide) (by decide) (by decide) (by decide) (by decide),
    disjoint_expectation μ n hdim 0 1 3 2 (by decide) (by decide) (by decide) (by decide) (by decide) (by decide),
    disjoint_expectation μ n hdim 1 0 2 3 (by decide) (by decide) (by decide) (by decide) (by decide) (by decide),
    disjoint_expectation μ n hdim 1 0 3 2 (by decide) (by decide) (by decide) (by decide) (by decide) (by decide),
    disjoint_expectation μ n hdim 0 2 1 3 (by decide) (by decide) (by decide) (by decide) (by decide) (by decide),
    disjoint_expectation μ n hdim 0 2 3 1 (by decide) (by decide) (by decide) (by decide) (by decide) (by decide),
    disjoint_expectation μ n hdim 2 0 1 3 (by decide) (by decide) (by decide) (by decide) (by decide) (by decide),
    disjoint_expectation μ n hdim 2 0 3 1 (by decide) (by decide) (by decide) (by decide) (by decide) (by decide),
    disjoint_expectation μ n hdim 0 3 1 2 (by decide) (by decide) (by decide) (by decide) (by decide) (by decide),
    disjoint_expectation μ n hdim 0 3 2 1 (by decide) (by decide) (by decide) (by decide) (by decide) (by decide),
    disjoint_expectation μ n hdim 3 0 1 2 (by decide) (by decide) (by decide) (by decide) (by decide) (by decide),
    disjoint_expectation μ n hdim 3 0 2 1 (by decide) (by decide) (by decide) (by decide) (by decide) (by decide)] <;> ring


theorem fork_identity
    (μ : Measure E) [μ.IsAddHaarMeasure]
    (n : ℕ) (hdim : Module.finrank ℝ E = n+1) :
    expectation (physicalFiniteLaw μ) forks =
      24 * M ((n+2 : ℕ) : ℝ) := by

  rw [show forks = (fun c : Code =>
    score (bothTest 0 1 0 2) c +
    score (bothTest 1 0 2 0) c +
    score (bothTest 0 1 0 3) c +
    score (bothTest 1 0 3 0) c +
    score (bothTest 0 2 0 3) c +
    score (bothTest 2 0 3 0) c +
    score (bothTest 1 0 1 2) c +
    score (bothTest 0 1 2 1) c +
    score (bothTest 1 0 1 3) c +
    score (bothTest 0 1 3 1) c +
    score (bothTest 1 2 1 3) c +
    score (bothTest 2 1 3 1) c +
    score (bothTest 2 0 2 1) c +
    score (bothTest 0 2 1 2) c +
    score (bothTest 2 0 2 3) c +
    score (bothTest 0 2 3 2) c +
    score (bothTest 2 1 2 3) c +
    score (bothTest 1 2 3 2) c +
    score (bothTest 3 0 3 1) c +
    score (bothTest 0 3 1 3) c +
    score (bothTest 3 0 3 2) c +
    score (bothTest 0 3 2 3) c +
    score (bothTest 3 1 3 2) c +
    score (bothTest 1 3 2 3) c) from funext forks_score]

  simp only [expectation_add]

  rw [
    outfork_expectation μ n hdim 0 1 2 (by decide) (by decide) (by decide),
    infork_expectation μ n hdim 0 1 2 (by decide) (by decide) (by decide),
    outfork_expectation μ n hdim 0 1 3 (by decide) (by decide) (by decide),
    infork_expectation μ n hdim 0 1 3 (by decide) (by decide) (by decide),
    outfork_expectation μ n hdim 0 2 3 (by decide) (by decide) (by decide),
    infork_expectation μ n hdim 0 2 3 (by decide) (by decide) (by decide),
    outfork_expectation μ n hdim 1 0 2 (by decide) (by decide) (by decide),
    infork_expectation μ n hdim 1 0 2 (by decide) (by decide) (by decide),
    outfork_expectation μ n hdim 1 0 3 (by decide) (by decide) (by decide),
    infork_expectation μ n hdim 1 0 3 (by decide) (by decide) (by decide),
    outfork_expectation μ n hdim 1 2 3 (by decide) (by decide) (by decide),
    infork_expectation μ n hdim 1 2 3 (by decide) (by decide) (by decide),
    outfork_expectation μ n hdim 2 0 1 (by decide) (by decide) (by decide),
    infork_expectation μ n hdim 2 0 1 (by decide) (by decide) (by decide),
    outfork_expectation μ n hdim 2 0 3 (by decide) (by decide) (by decide),
    infork_expectation μ n hdim 2 0 3 (by decide) (by decide) (by decide),
    outfork_expectation μ n hdim 2 1 3 (by decide) (by decide) (by decide),
    infork_expectation μ n hdim 2 1 3 (by decide) (by decide) (by decide),
    outfork_expectation μ n hdim 3 0 1 (by decide) (by decide) (by decide),
    infork_expectation μ n hdim 3 0 1 (by decide) (by decide) (by decide),
    outfork_expectation μ n hdim 3 0 2 (by decide) (by decide) (by decide),
    infork_expectation μ n hdim 3 0 2 (by decide) (by decide) (by decide),
    outfork_expectation μ n hdim 3 1 2 (by decide) (by decide) (by decide),
    infork_expectation μ n hdim 3 1 2 (by decide) (by decide) (by decide)] <;> ring


end
end Chronos.DimensionAggregateMoments

#print axioms Chronos.DimensionAggregateMoments.count_checked_block

#print axioms Chronos.DimensionAggregateMoments.count_exact

#print axioms Chronos.DimensionAggregateMoments.unit_score

#print axioms Chronos.DimensionAggregateMoments.relCount_score

#print axioms Chronos.DimensionAggregateMoments.disjoint_score

#print axioms Chronos.DimensionAggregateMoments.forks_score

#print axioms Chronos.DimensionAggregateMoments.relation_identity

#print axioms Chronos.DimensionAggregateMoments.disjoint_identity

#print axioms Chronos.DimensionAggregateMoments.fork_identity
