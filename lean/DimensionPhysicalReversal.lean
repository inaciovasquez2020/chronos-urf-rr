import PhysicalExpectation
import Mathlib.Tactic

open MeasureTheory
open scoped BigOperators

namespace Chronos.DimensionPhysicalReversal

open Chronos.DimensionFinite
open Chronos.DimensionBridge
open Chronos.DimensionEncoding
open Chronos.PhysicalFourEvent
open Chronos.PhysicalExpectation
open Chronos.GeneralDirectedMotifs
open Chronos.GeneralTimeReversal

set_option maxRecDepth 20000
set_option maxHeartbeats 8000000

def dualCode (k : ℕ) : Code :=
  encode (fun i j => decode k j i)

def dualCheck (k : ℕ) : Bool :=
  decide (
    extensionCount (decode (dualCode k).val) =
      extensionCount (decode k) ∧
    prefixCount (decode (dualCode k).val) =
      suffixCount (decode k))

def dualCheckBlock (b : ℕ) : Bool :=
  (List.range 27).all fun j =>
    dualCheck (27 * b + j)

theorem dual_checked_block
    (b : ℕ) (hb : b < 27) :
    dualCheckBlock b = true := by
  interval_cases b <;> decide

theorem dual_counts (k : Code) :
    extensionCount (decode (dualCode k.val).val) =
      extensionCount (decode k.val) ∧
    prefixCount (decode (dualCode k.val).val) =
      suffixCount (decode k.val) := by
  have hb : k.val / 27 < 27 := by omega
  have hall := dual_checked_block (k.val / 27) hb
  have hm : k.val % 27 ∈ List.range 27 :=
    List.mem_range.mpr (Nat.mod_lt _ (by decide))
  have hc :=
    (List.all_eq_true.mp hall) (k.val % 27) hm
  have he :
      27 * (k.val / 27) + k.val % 27 = k.val := by
    omega
  rw [he] at hc
  exact of_decide_eq_true hc

theorem front_dual (k : Code) :
    front (dualCode k.val) = back k := by
  unfold front back
  rw [(dual_counts k).1, (dual_counts k).2]

noncomputable section

variable {E : Type*}
variable [NormedAddCommGroup E]
variable [InnerProductSpace ℝ E]
variable [FiniteDimensional ℝ E]
variable [ProperSpace E]
variable [MeasurableSpace E]
variable [BorelSpace E]

def reverseSample (x : Sample E) : Sample E :=
  fun i => reverseEvent (x i)

theorem reverse_sample_preserving
    (μ : Measure E) [μ.IsAddHaarMeasure] :
    MeasurePreserving
      (reverseSample (E := E))
      (sampleLaw μ) (sampleLaw μ) := by
  letI : IsProbabilityMeasure (eventLaw μ) :=
    eventLaw_probability μ
  exact measurePreserving_pi
    (fun _ : Fin 4 => eventLaw μ)
    (fun _ : Fin 4 => eventLaw μ)
    (fun _ => reverse_preserving μ)

theorem physical_rel_reverse
    (x : Sample E) (i j : ℕ) :
    physicalRel (reverseSample x) i j =
      physicalRel x j i := by
  classical
  simp [physicalRel, reverseSample, reverse_precedes]

theorem physical_code_reverse (x : Sample E) :
    physicalCode (reverseSample x) =
      dualCode (physicalCode x).val := by
  have he (i j : ℕ) (hi : i < 4) (hj : j < 4) :
      physicalRel (reverseSample x) i j =
        decode (physicalCode x).val j i := by
    rw [physical_rel_reverse,
      physicalCode_decode x j i hj hi]

  apply Fin.ext
  change
    (encode (physicalRel (reverseSample x))).val =
      (encode (fun i j =>
        decode (physicalCode x).val j i)).val

  simp only [encode, directedDigit]

  rw [he 0 1 (by decide) (by decide),
      he 1 0 (by decide) (by decide),
      he 0 2 (by decide) (by decide),
      he 2 0 (by decide) (by decide),
      he 0 3 (by decide) (by decide),
      he 3 0 (by decide) (by decide),
      he 1 2 (by decide) (by decide),
      he 2 1 (by decide) (by decide),
      he 1 3 (by decide) (by decide),
      he 3 1 (by decide) (by decide),
      he 2 3 (by decide) (by decide),
      he 3 2 (by decide) (by decide)]

theorem physical_finite_time_symmetric
    (μ : Measure E) [μ.IsAddHaarMeasure] :
    expectation (physicalFiniteLaw μ) front =
      expectation (physicalFiniteLaw μ) back := by

  change
    (∑ k : Code, (physicalFiniteLaw μ).weight k *
      front k) =
    (∑ k : Code, (physicalFiniteLaw μ).weight k *
      back k)

  rw [← physical_expectation μ front,
      ← physical_expectation μ back]

  have hp := reverse_sample_preserving μ

  have hf : Measurable
      (fun x : Sample E => front (physicalCode x)) :=
    (measurable_of_countable front).comp
      physicalCode_measurable

  have hm :=
    integral_map_of_stronglyMeasurable
      (μ := sampleLaw μ)
      hp.measurable hf.stronglyMeasurable

  rw [hp.map_eq] at hm

  calc
    _ = ∫ x : Sample E,
        front (physicalCode (reverseSample x))
          ∂sampleLaw μ := hm
    _ = _ := by
      apply integral_congr_ae
      filter_upwards [] with x
      rw [physical_code_reverse, front_dual]

end
end Chronos.DimensionPhysicalReversal

#print axioms Chronos.DimensionPhysicalReversal.dual_checked_block
#print axioms Chronos.DimensionPhysicalReversal.dual_counts
#print axioms Chronos.DimensionPhysicalReversal.front_dual
#print axioms Chronos.DimensionPhysicalReversal.reverse_sample_preserving
#print axioms Chronos.DimensionPhysicalReversal.physical_rel_reverse
#print axioms Chronos.DimensionPhysicalReversal.physical_code_reverse
#print axioms Chronos.DimensionPhysicalReversal.physical_finite_time_symmetric
