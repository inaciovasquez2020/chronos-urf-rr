import DimensionScoreBounds

namespace Chronos.DimensionRareEvent

open Chronos.DimensionBridge
open Chronos.DimensionScoreBounds

noncomputable section

def positiveIndicator (k : Code) : ℝ :=
  if 0 < front k then 1 else 0

def positiveMass (L : Law) : ℝ :=
  expectation L positiveIndicator

theorem front_le_indicator (k : Code) :
    front k ≤ positiveIndicator k := by
  classical
  unfold positiveIndicator
  split_ifs with h
  · exact front_upper k
  · exact le_of_not_gt h

theorem indicator_le_scaled_front (k : Code) :
    positiveIndicator k ≤ 24 * front k := by
  classical
  unfold positiveIndicator
  split_ifs with h
  · have hf := front_positive_floor k h
    linarith
  · have hf := front_nonnegative k
    linarith

theorem expectation_le_positiveMass (L : Law) :
    expectation L front ≤ positiveMass L := by
  unfold positiveMass expectation
  apply Finset.sum_le_sum
  intro k _
  exact mul_le_mul_of_nonneg_left
    (front_le_indicator k) (L.nonnegative k)

theorem positiveMass_le_scaled_expectation (L : Law) :
    positiveMass L ≤ 24 * expectation L front := by
  unfold positiveMass expectation
  calc
    (∑ k, L.weight k * positiveIndicator k) ≤
        ∑ k, L.weight k * (24 * front k) := by
      apply Finset.sum_le_sum
      intro k _
      exact mul_le_mul_of_nonneg_left
        (indicator_le_scaled_front k)
        (L.nonnegative k)
    _ = 24 * ∑ k, L.weight k * front k := by
      rw [Finset.mul_sum]
      apply Finset.sum_congr rfl
      intro k _
      ring

theorem positiveMass_bounds (L : Law) :
    expectation L front ≤ positiveMass L ∧
      positiveMass L ≤ 24 * expectation L front :=
  ⟨expectation_le_positiveMass L,
    positiveMass_le_scaled_expectation L⟩

def physicalPositiveMass (d : ℕ) : ℝ :=
  positiveMass (Chronos.DimensionPhysicalTail.law d)

theorem physical_positiveMass_bounds (d : ℕ) :
    Chronos.DimensionPhysicalTail.p d ≤
        physicalPositiveMass d ∧
      physicalPositiveMass d ≤
        24 * Chronos.DimensionPhysicalTail.p d := by
  exact positiveMass_bounds
    (Chronos.DimensionPhysicalTail.law d)

theorem physical_positiveMass_exponential (n : ℕ) :
    physicalPositiveMass (n + 1) ≤
      24 * (4 / 5 : ℝ) ^ n := by
  calc
    physicalPositiveMass (n + 1) ≤
        24 * Chronos.DimensionPhysicalTail.p (n + 1) :=
      (physical_positiveMass_bounds (n + 1)).2
    _ ≤ 24 * (4 / 5 : ℝ) ^ n :=
      mul_le_mul_of_nonneg_left
        (Chronos.DimensionAbsoluteRecovery.physical_exponential_upper n)
        (by norm_num)

end

end Chronos.DimensionRareEvent
