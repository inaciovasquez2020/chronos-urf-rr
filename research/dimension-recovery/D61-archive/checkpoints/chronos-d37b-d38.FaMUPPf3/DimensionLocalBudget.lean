import DimensionRelativeTransfer
import Mathlib.Tactic

noncomputable section

namespace Chronos.DimensionLocalBudget

open Chronos.DimensionPhysicalTail
open Chronos.DimensionRelativeTransfer
open Chronos.DimensionMoments
open Chronos.DimensionPhysicalTail
open Chronos.DimensionIdentification
open Chronos.DimensionStability

theorem power_upper
    (ρ : ℝ) (h₀ : 0 ≤ ρ) (h₁ : ρ ≤ 1) (n : ℕ) :
    ρ ^ n ≤ 1 := by
  induction n with
  | zero => simp
  | succ n ih =>
      rw [pow_succ]
      calc
        ρ ^ n * ρ ≤ 1 * ρ :=
          mul_le_mul_of_nonneg_right ih h₀
        _ ≤ 1 := by simpa using h₁

theorem bernoulli_deficit
    (ρ : ℝ) (h₀ : 0 ≤ ρ) (h₁ : ρ ≤ 1) (n : ℕ) :
    1 - ρ ^ n ≤ (n : ℝ) * (1 - ρ) := by
  induction n with
  | zero => simp
  | succ n ih =>
      have hp := power_upper ρ h₀ h₁ n
      have hm := mul_le_mul_of_nonneg_right
        hp (sub_nonneg.mpr h₁)
      rw [pow_succ, Nat.cast_succ]
      nlinarith only [ih, hm]

theorem distortion_parameter
    (d : ℕ) (a : ℝ)
    (ha : 0 ≤ a) (ha₁ : a < 1)
    (hsmall : 400 * (d : ℝ) * a ≤ 1) :
    let ρ := (1 - a) / (1 + a)
    0 < ρ ∧ ρ ≤ 1 ∧
      (d : ℝ) * (1 - ρ) ≤ 1 / 200 := by
  dsimp
  have hden : 0 < 1 + a := by linarith
  have hpos : 0 < (1 - a) / (1 + a) :=
    div_pos (by linarith) hden
  have hle : (1 - a) / (1 + a) ≤ 1 := by
    apply (div_le_iff₀ hden).2
    linarith
  have he :
      1 - (1 - a) / (1 + a) =
        (2 * a) / (1 + a) := by
    field_simp [ne_of_gt hden]
    <;> ring
  have hd : (2 * a) / (1 + a) ≤ 2 * a := by
    apply (div_le_iff₀ hden).2
    nlinarith [sq_nonneg a]
  have hdiff : 1 - (1 - a) / (1 + a) ≤ 2 * a :=
    he.le.trans hd
  refine ⟨hpos, hle, ?_⟩
  have hm := mul_le_mul_of_nonneg_left
    hdiff (show 0 ≤ (d : ℝ) by positivity)
  nlinarith only [hm, hsmall]

def costA (d : ℕ) (ρ : ℝ) : ℝ :=
  1 / ρ ^ (6 * d - 2) - 1

def costB (d : ℕ) (ρ : ℝ) : ℝ :=
  6 * (1 - ρ ^ (d - 1)) / ρ ^ (3 * d - 2)

theorem costA_bound
    (d : ℕ) (ρ : ℝ)
    (h₀ : 0 < ρ) (h₁ : ρ ≤ 1)
    (hsmall : (d : ℝ) * (1 - ρ) ≤ 1 / 200) :
    costA d ρ ≤ 3 / 97 := by
  have hb := bernoulli_deficit ρ h₀.le h₁ (6 * d - 2)
  have hc : ((6 * d - 2 : ℕ) : ℝ) ≤ 6 * (d : ℝ) := by
    exact_mod_cast Nat.sub_le (6 * d) 2
  have hm := mul_le_mul_of_nonneg_right
    hc (sub_nonneg.mpr h₁)
  have hp : 97 / 100 ≤ ρ ^ (6 * d - 2) := by
    nlinarith only [hb, hm, hsmall]
  unfold costA
  apply (sub_le_iff_le_add).2
  apply (div_le_iff₀ (pow_pos h₀ _)).2
  linarith only [hp]

theorem costB_bound
    (d : ℕ) (ρ : ℝ)
    (h₀ : 0 < ρ) (h₁ : ρ ≤ 1)
    (hsmall : (d : ℝ) * (1 - ρ) ≤ 1 / 200) :
    costB d ρ ≤ 6 / 197 := by
  have hb := bernoulli_deficit ρ h₀.le h₁ (3 * d - 2)
  have hc : ((3 * d - 2 : ℕ) : ℝ) ≤ 3 * (d : ℝ) := by
    exact_mod_cast Nat.sub_le (3 * d) 2
  have hm := mul_le_mul_of_nonneg_right
    hc (sub_nonneg.mpr h₁)
  have hp : 197 / 200 ≤ ρ ^ (3 * d - 2) := by
    nlinarith only [hb, hm, hsmall]
  have hb₂ := bernoulli_deficit ρ h₀.le h₁ (d - 1)
  have hc₂ : ((d - 1 : ℕ) : ℝ) ≤ (d : ℝ) := by
    exact_mod_cast Nat.sub_le d 1
  have hm₂ := mul_le_mul_of_nonneg_right
    hc₂ (sub_nonneg.mpr h₁)
  have hs : 1 - ρ ^ (d - 1) ≤ 1 / 200 := by
    linarith only [hb₂, hm₂, hsmall]
  unfold costB
  apply (div_le_iff₀ (pow_pos h₀ _)).2
  linarith only [hs, hp]

theorem costB_nonnegative
    (d : ℕ) (ρ : ℝ)
    (h₀ : 0 < ρ) (h₁ : ρ ≤ 1) :
    0 ≤ costB d ρ := by
  unfold costB
  apply div_nonneg
  · have hp := power_upper ρ h₀.le h₁ (d - 1)
    linarith
  · exact (pow_pos h₀ _).le

theorem combined_budget
    (d : ℕ) (ρ : ℝ)
    (h₀ : 0 < ρ) (h₁ : ρ ≤ 1)
    (hsmall : (d : ℝ) * (1 - ρ) ≤ 1 / 200) :
    costA d ρ + (840 / 403 : ℝ) * costB d ρ ≤ 1 / 10 := by
  have hA := costA_bound d ρ h₀ h₁ hsmall
  have hB := costB_bound d ρ h₀ h₁ hsmall
  linarith only [hA, hB]

theorem exact_rational_margin :
    (3 / 97 : ℝ) + (840 / 403) * (6 / 197) < 1 / 10 := by
  norm_num

theorem local_relative_identification
    (d : ℕ) (hd : 2 ≤ d)
    (ρ q : ℝ)
    (h₀ : 0 < ρ) (h₁ : ρ ≤ 1)
    (hsmall : (d : ℝ) * (1 - ρ) ≤ 1 / 200)
    (hp : 0 ≤ p d)
    (herr :
      |q - p d| ≤ costA d ρ * p d +
        costB d ρ * R (d : ℝ)) :
    |q - p d| ≤ p d / 10 := by
  have h :=
    physical_comparability_relative_transfer
      d hd q (costA d ρ) (costB d ρ)
      (costB_nonnegative d ρ h₀ h₁) herr
  have hb := combined_budget d ρ h₀ h₁ hsmall
  calc
    _ ≤ (costA d ρ + (840 / 403 : ℝ) * costB d ρ) * p d := h
    _ ≤ (1 / 10 : ℝ) * p d :=
      mul_le_mul_of_nonneg_right hb hp
    _ = p d / 10 := by ring

theorem final_conditional_uniqueness
    (d e : ℕ) (hd : 2 ≤ d) (he : 2 ≤ e)
    (q : ℝ)
    (h_d : |q - p d| ≤ p d / 10)
    (h_e : |q - p e| ≤ p e / 10) :
    d = e :=
  physical_one_tenth_identification d e hd he q h_d h_e

end Chronos.DimensionLocalBudget

#print axioms Chronos.DimensionLocalBudget.power_upper
#print axioms Chronos.DimensionLocalBudget.bernoulli_deficit
#print axioms Chronos.DimensionLocalBudget.distortion_parameter
#print axioms Chronos.DimensionLocalBudget.costA_bound
#print axioms Chronos.DimensionLocalBudget.costB_bound
#print axioms Chronos.DimensionLocalBudget.costB_nonnegative
#print axioms Chronos.DimensionLocalBudget.combined_budget
#print axioms Chronos.DimensionLocalBudget.exact_rational_margin
#print axioms Chronos.DimensionLocalBudget.local_relative_identification
#print axioms Chronos.DimensionLocalBudget.final_conditional_uniqueness
