import DimensionPhysicalTail
import DimensionMarginals
import DimensionMotifExpectations
import Mathlib.Tactic

open MeasureTheory Set Filter
open scoped ENNReal BigOperators

namespace Chronos.DimensionPhysicalOne

open Chronos.DimensionFinite
open Chronos.DimensionBridge
open Chronos.DimensionMoments
open Chronos.PhysicalFourEvent
open Chronos.PhysicalExpectation
open Chronos.GeneralDirectedMotifs
open Chronos.DimensionMarginals
open Chronos.DimensionMotifExpectations
open Chronos.DimensionPhysicalTail
open Chronos.MinkowskiDiamond

set_option maxRecDepth 20000
set_option maxHeartbeats 10000000

noncomputable section

def totalCheck (k : ℕ) : Bool :=
  !(valid (decode k)) ||
  !(relationCount (decode k) == 6) ||
  decide (
    prefixCount (decode k) =
      extensionCount (decode k) ∧
    0 < extensionCount (decode k))

def totalCheckBlock (b : ℕ) : Bool :=
  (List.range 27).all fun j =>
    totalCheck (27*b+j)

theorem total_checked_block
    (b : ℕ) (hb : b < 27) :
    totalCheckBlock b = true := by
  interval_cases b <;> decide

theorem total_front_one
    (c : Code)
    (hv : valid (decode c.val) = true)
    (hr : relationCount (decode c.val) = 6) :
    front c = 1 := by

  have hb : c.val / 27 < 27 := by omega
  have hall := total_checked_block (c.val / 27) hb

  have hm : c.val % 27 ∈ List.range 27 :=
    List.mem_range.mpr (Nat.mod_lt _ (by decide))

  have hc :=
    (List.all_eq_true.mp hall) (c.val % 27) hm

  have he :
      27 * (c.val / 27) + c.val % 27 = c.val := by
    omega

  rw [he] at hc
  have h :
      prefixCount (decode c.val) =
        extensionCount (decode c.val) ∧
      0 < extensionCount (decode c.val) := by
    simpa [totalCheck, hv, hr] using hc

  unfold front
  rw [h.1]
  exact div_self (by exact_mod_cast
    (Nat.ne_of_gt h.2))

theorem spatial_one_eq
    (a b : Spatial 1) : a = b := by
  ext i <;> exact Fin.elim0 i

theorem one_precedes_iff
    (a b : ℝ × Spatial 1) :
    precedes a b ↔ a.1 < b.1 := by

  unfold precedes
  rw [spatial_one_eq b.2 a.2, sub_self, norm_zero]
  exact sub_pos

theorem one_sample_distinct :
    ∀ᵐ x ∂sampleLaw (volume : Measure (Spatial 1)),
      ∀ i j : Fin 4, i ≠ j → x i ≠ x j := by

  let μ := (volume : Measure (Spatial 1))
  let ν := eventLaw μ

  letI : IsProbabilityMeasure ν :=
    eventLaw_probability μ

  letI : NoAtoms ν := by
    constructor
    intro x

    have hz :
        ((volume : Measure ℝ).prod μ) {x} = 0 :=
      measure_singleton x

    have hn :
        ((volume : Measure ℝ).prod μ)
          ({x} ∩ diamond (0 : ℝ × Spatial 1)
            Chronos.GeneralPhysicalVolume.unitTip) = 0 :=
      measure_mono_null Set.inter_subset_left hz

    unfold ν eventLaw
      Chronos.MinkowskiProbability.uniform
      Chronos.GeometricTransport.normalized

    rw [Measure.smul_apply, smul_eq_mul,
        Measure.restrict_apply (measurableSet_singleton x),
        hn, mul_zero]

  have hmeas :
      MeasurableSet
        {z : (ℝ × Spatial 1) × (ℝ × Spatial 1) |
          z.1 ≠ z.2} :=
    (isClosed_eq continuous_fst continuous_snd).measurableSet.compl

  have hpair :
      ∀ᵐ z ∂ν.prod ν, z.1 ≠ z.2 := by

    apply (Measure.ae_prod_iff_ae_ae hmeas).2

    filter_upwards [] with x

    have h : ∀ᵐ y ∂ν, y ≠ x :=
      compl_mem_ae_iff.2 (measure_singleton x)

    filter_upwards [h] with y hy
    exact Ne.symm hy

  apply ae_all_iff.2
  intro i
  apply ae_all_iff.2
  intro j

  by_cases hij : i = j
  · filter_upwards [] with x hx
    exact False.elim (hx hij)

  · have hp := pair_marginal ν i j hij

    have h :=
      hp.quasiMeasurePreserving.tendsto_ae.eventually hpair

    filter_upwards [h] with x hx _
    exact hx

theorem one_all_comparable
    (x : Sample (Spatial 1))
    (hx : ∀ i j : Fin 4, i ≠ j → x i ≠ x j)
    (i j : Fin 4) (hij : i ≠ j) :
    comparable (decode (physicalCode x).val)
      i.val j.val = true := by

  classical

  have ht : (x i).1 ≠ (x j).1 := by
    intro he
    apply hx i j hij
    exact Prod.ext he (spatial_one_eq (x i).2 (x j).2)

  unfold comparable

  rw [physicalCode_decode x i.val j.val i.isLt j.isLt,
      physicalCode_decode x j.val i.val j.isLt i.isLt]

  rcases lt_or_gt_of_ne ht with h | h

  · simp [physicalRel, slot_coe, one_precedes_iff, h]

  · simp [physicalRel, slot_coe, one_precedes_iff, h]

theorem one_relation_count
    (x : Sample (Spatial 1))
    (hx : ∀ i j : Fin 4, i ≠ j → x i ≠ x j) :
    relationCount (decode (physicalCode x).val) = 6 := by

  have h01 := one_all_comparable x hx 0 1 (by decide)
  have h02 := one_all_comparable x hx 0 2 (by decide)
  have h03 := one_all_comparable x hx 0 3 (by decide)
  have h12 := one_all_comparable x hx 1 2 (by decide)
  have h13 := one_all_comparable x hx 1 3 (by decide)
  have h23 := one_all_comparable x hx 2 3 (by decide)

  change comparable (decode (physicalCode x).val) 0 1 = true at h01
  change comparable (decode (physicalCode x).val) 0 2 = true at h02
  change comparable (decode (physicalCode x).val) 0 3 = true at h03
  change comparable (decode (physicalCode x).val) 1 2 = true at h12
  change comparable (decode (physicalCode x).val) 1 3 = true at h13
  change comparable (decode (physicalCode x).val) 2 3 = true at h23

  simp [relationCount, pairs, h01, h02, h03, h12, h13, h23]

theorem physical_one_exact : p 1 = 1 := by

  let μ := (volume : Measure (Spatial 1))

  letI : IsProbabilityMeasure (sampleLaw μ) :=
    sampleLaw_probability μ

  change expectation (physicalFiniteLaw μ) front = 1

  change
    (∑ k : Code,
      (physicalFiniteLaw μ).weight k * front k) = 1

  rw [← physical_expectation μ front]

  calc
    _ = ∫ _ : Sample (Spatial 1),
        (1 : ℝ) ∂sampleLaw μ := by

      apply integral_congr_ae

      filter_upwards [one_sample_distinct] with x hx

      exact total_front_one
        (physicalCode x)
        (physicalCode_valid x)
        (one_relation_count x hx)

    _ = 1 := by simp

theorem physical_two_upper :
    p 2 ≤ (9 : ℝ) / 16 := by

  have h := (physical_envelope 2 (by decide)).2
  norm_num [r_two] at h
  exact h

theorem physical_one_contraction :
    p 2 < (4 / 5 : ℝ) * p 1 := by

  rw [physical_one_exact]
  linarith [physical_two_upper]

end
end Chronos.DimensionPhysicalOne

#print axioms Chronos.DimensionPhysicalOne.total_checked_block
#print axioms Chronos.DimensionPhysicalOne.total_front_one
#print axioms Chronos.DimensionPhysicalOne.spatial_one_eq
#print axioms Chronos.DimensionPhysicalOne.one_precedes_iff
#print axioms Chronos.DimensionPhysicalOne.one_sample_distinct
#print axioms Chronos.DimensionPhysicalOne.one_all_comparable
#print axioms Chronos.DimensionPhysicalOne.one_relation_count
#print axioms Chronos.DimensionPhysicalOne.physical_one_exact
#print axioms Chronos.DimensionPhysicalOne.physical_two_upper
#print axioms Chronos.DimensionPhysicalOne.physical_one_contraction
