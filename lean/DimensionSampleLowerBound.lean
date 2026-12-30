import DimensionSampleComplexity
import DimensionTenMotifs
import Mathlib.Analysis.SpecialFunctions.Log.Basic

namespace Chronos.DimensionSampleLowerBound

open Chronos.DimensionBridge
open Chronos.DimensionPhysicalTail
open Chronos.DimensionScoreBounds
open Chronos.DimensionIdentification
open Chronos.DimensionAbsoluteRecovery
open Chronos.DimensionRareEvent
open Chronos.DimensionTenMotifs
open Chronos.DimensionSampleComplexity

noncomputable section

def zeroIndicator (k : Code) : ℝ :=
  if front k = 0 then 1 else 0

theorem zero_mass (L : Law) :
    expectation L zeroIndicator = 1 - positiveMass L := by
  have hf :
      (fun k : Code => zeroIndicator k + positiveIndicator k) =
        (fun _ => (1 : ℝ)) := by
    funext k
    by_cases hz : front k = 0
    · simp [zeroIndicator, positiveIndicator, hz]
    · have hp : 0 < front k :=
        lt_of_le_of_ne (front_nonnegative k) (Ne.symm hz)
      simp [zeroIndicator, positiveIndicator, hz, hp]
  have h :
      expectation L (fun k => zeroIndicator k + positiveIndicator k) =
        expectation L zeroIndicator + expectation L positiveIndicator := by
    rw [expectation_add]
  rw [hf, expect_const] at h
  change 1 = expectation L zeroIndicator + positiveMass L at h
  linarith only [h]

def scoreList : (n : Nat) → Trials n → List ℝ
  | 0, _ => []
  | n+1, t => front t.1 :: scoreList n t.2

def zeroBlock (n : Nat) (t : Trials n) : ℝ :=
  if scoreList n t = List.replicate n 0 then 1 else 0

theorem zeroBlock_succ (n : Nat) (k : Code) (t : Trials n) :
    zeroBlock (n+1) (k,t) =
      zeroIndicator k * zeroBlock n t := by
  by_cases hk : front k = 0 <;>
    by_cases ht : scoreList n t = List.replicate n (0 : ℝ) <;>
    simp [zeroBlock, scoreList, zeroIndicator,
      List.replicate_succ, hk, ht]

theorem zeroBlock_expectation (L : Law) (n : Nat) :
    iidExpect L n (zeroBlock n) = (1-positiveMass L)^n := by
  induction n with
  | zero =>
    simp [iidExpect, zeroBlock, scoreList]
  | succ n ih =>
    change expectation L
      (fun k => iidExpect L n
        (fun t => zeroBlock (n+1) (k,t))) = _
    simp only [zeroBlock_succ, iid_scale, ih]
    rw [show
      (fun k : Code => zeroIndicator k * (1-positiveMass L)^n) =
      (fun k => (1-positiveMass L)^n * zeroIndicator k)
      from funext (fun k => mul_comm _ _)]
    rw [expect_scale, zero_mass, pow_succ]

def scoreError (f : List ℝ → Option Nat)
    (d n : Nat) (t : Trials n) : ℝ :=
  if f (scoreList n t) = some d then 0 else 1

def errorProbability (f : List ℝ → Option Nat)
    (d n : Nat) : ℝ :=
  iidExpect (law d) n (scoreError f d n)

theorem zeroBlock_error_lower
    (L : Law) (f : List ℝ → Option Nat) (d n : Nat)
    (hf : f (List.replicate n 0) ≠ some d) :
    (1-positiveMass L)^n ≤ iidExpect L n (scoreError f d n) := by
  have hp (t : Trials n) : zeroBlock n t ≤ scoreError f d n t := by
    by_cases h : scoreList n t = List.replicate n (0 : ℝ)
    · simp [zeroBlock, scoreError, h, hf]
    · by_cases he : f (scoreList n t) = some d <;>
        simp [zeroBlock, scoreError, h, he]
  have h := iid_mono L n _ _ hp
  rw [zeroBlock_expectation] at h
  exact h

theorem real_power_mono (x y : ℝ) (hx : 0 ≤ x)
    (hxy : x ≤ y) (n : Nat) : x^n ≤ y^n := by
  have hy : 0 ≤ y := hx.trans hxy
  induction n with
  | zero => simp
  | succ n ih =>
    rw [pow_succ, pow_succ]
    exact (mul_le_mul_of_nonneg_right ih hx).trans
      (mul_le_mul_of_nonneg_left hxy (pow_nonneg hy n))

theorem physical_pair_lower
    (f : List ℝ → Option Nat) (d n : Nat)
    (hd : 1 ≤ d) (hs : 6*p d ≤ 1) :
    (1-6*p d)^n ≤
      max (errorProbability f d n)
          (errorProbability f (d+1) n) := by
  have hm := physical_bounded_monotonicity d (d+1) hd (by omega)
  have h₁ : positiveMass (law d) ≤ 6*p d :=
    positive_mass_six (law d)
  have h₂ : positiveMass (law (d+1)) ≤ 6*p d := by
    have h : positiveMass (law (d+1)) ≤ 6*p (d+1) :=
      positive_mass_six (law (d+1))
    linarith only [h, hm]
  have hz : 0 ≤ 1-6*p d := by linarith only [hs]
  by_cases hf : f (List.replicate n (0 : ℝ)) = some d
  · have hn : f (List.replicate n (0 : ℝ)) ≠ some (d+1) := by
      intro he
      have heq : some d = some (d+1) := hf.symm.trans he
      have h := Option.some.inj heq
      omega
    calc
      _ ≤ (1-positiveMass (law (d+1)))^n :=
        real_power_mono _ _ hz (by linarith only [h₂]) n
      _ ≤ errorProbability f (d+1) n :=
        zeroBlock_error_lower (law (d+1)) f (d+1) n hn
      _ ≤ _ := le_max_right _ _
  · calc
      _ ≤ (1-positiveMass (law d))^n :=
        real_power_mono _ _ hz (by linarith only [h₁]) n
      _ ≤ errorProbability f d n :=
        zeroBlock_error_lower (law d) f d n hf
      _ ≤ _ := le_max_left _ _

theorem bernoulli_lower (x : ℝ) (hx : 0 ≤ x)
    (hx₁ : x ≤ 1) (n : Nat) :
    1-(n : ℝ)*x ≤ (1-x)^n := by
  induction n with
  | zero => simp
  | succ n ih =>
    have hm := mul_le_mul_of_nonneg_right ih (sub_nonneg.mpr hx₁)
    have hp : 0 ≤ (n : ℝ)*x*x :=
      mul_nonneg (mul_nonneg (Nat.cast_nonneg n) hx) hx
    rw [pow_succ, Nat.cast_succ]
    nlinarith only [hm, hp]

theorem physical_pair_linear_lower
    (f : List ℝ → Option Nat) (d n : Nat)
    (hd : 1 ≤ d) (hs : 6*p d ≤ 1) :
    1-6*(n : ℝ)*p d ≤
      max (errorProbability f d n)
          (errorProbability f (d+1) n) := by
  have hp := physical_positive_all d hd
  calc
    _ = 1-(n : ℝ)*(6*p d) := by ring
    _ ≤ (1-6*p d)^n :=
      bernoulli_lower _ (by linarith only [hp]) hs n
    _ ≤ _ := physical_pair_lower f d n hd hs

theorem exponential_minorant (x : ℝ)
    (hx : 0 ≤ x) (hx₁ : x ≤ 1/2) :
    Real.exp (-(2*x)) ≤ 1-x := by
  have he := Real.add_one_le_exp (2*x)
  have hh : 0 ≤ 1-2*x := by linarith only [hx₁]
  have hp : (1 : ℝ) ≤ (1-x)*(1+2*x) := by
    nlinarith only [mul_nonneg hx hh]
  have hm : (1 : ℝ) ≤ (1-x)*Real.exp (2*x) :=
    hp.trans (mul_le_mul_of_nonneg_left
      (show 1+2*x ≤ Real.exp (2*x) by linarith only [he])
      (show 0 ≤ 1-x by linarith only [hx₁]))
  have hdiv : (1 : ℝ)/Real.exp (2*x) ≤ 1-x :=
    (div_le_iff₀ (Real.exp_pos _)).2 hm
  simpa only [Real.exp_neg, one_div] using hdiv

theorem exponential_power (a : ℝ) (n : Nat) :
    Real.exp (a*(n : ℝ)) = (Real.exp a)^n := by
  induction n with
  | zero => simp
  | succ n ih =>
    rw [Nat.cast_succ, mul_add, mul_one, Real.exp_add, ih, pow_succ]

theorem physical_pair_exponential_lower
    (f : List ℝ → Option Nat) (d n : Nat)
    (hd : 1 ≤ d) (hs : 12*p d ≤ 1) :
    Real.exp (-12*(n : ℝ)*p d) ≤
      max (errorProbability f d n)
          (errorProbability f (d+1) n) := by
  have hp := physical_positive_all d hd
  have hx : 0 ≤ 6*p d := by linarith only [hp]
  have hh : 6*p d ≤ 1/2 := by linarith only [hs]
  calc
    _ = Real.exp (-(2*(6*p d))*(n : ℝ)) := by
      congr 1
      ring
    _ = (Real.exp (-(2*(6*p d))))^n :=
      exponential_power _ n
    _ ≤ (1-6*p d)^n :=
      real_power_mono _ _ (Real.exp_pos _).le
        (exponential_minorant _ hx hh) n
    _ ≤ _ := physical_pair_lower f d n hd (by linarith only [hh])

theorem necessary_log_budget
    (f : List ℝ → Option Nat) (d n : Nat)
    (hd : 1 ≤ d) (hs : 12*p d ≤ 1)
    (δ : ℝ) (hδ : 0 < δ)
    (h₁ : errorProbability f d n ≤ δ)
    (h₂ : errorProbability f (d+1) n ≤ δ) :
    Real.log (1/δ) ≤ 12*(n : ℝ)*p d := by
  have h := (physical_pair_exponential_lower f d n hd hs).trans
    (max_le h₁ h₂)
  have he : Real.exp (-12*(n : ℝ)*p d) ≤ Real.exp (Real.log δ) := by
    rwa [Real.exp_log hδ]
  have hl := Real.exp_le_exp.mp he
  rw [one_div, Real.log_inv]
  linarith only [hl]

theorem fixed_budget_obstruction
    (f : List ℝ → Option Nat) (n : Nat)
    (δ : ℝ) (hδ₀ : 0 ≤ δ) (hδ₁ : δ < 1) :
    ∃ d : Nat, 1 ≤ d ∧ δ <
      max (errorProbability f d n)
          (errorProbability f (d+1) n) := by
  have hden : 0 < 6*((n : ℝ)+1) := by positivity
  obtain ⟨d, hd, hp, hsmall⟩ :=
    physical_positive_arbitrarily_small
      ((1-δ)/(6*((n : ℝ)+1)))
      (div_pos (sub_pos.mpr hδ₁) hden)
  have hm := (lt_div_iff₀ hden).mp hsmall
  have hprod : 0 ≤ (n : ℝ)*p d :=
    mul_nonneg (Nat.cast_nonneg n) hp.le
  have hs : 6*p d ≤ 1 := by
    nlinarith only [hm, hprod, hδ₀]
  have hl : δ < 1-6*(n : ℝ)*p d := by
    nlinarith only [hm, hp]
  exact ⟨d, hd, hl.trans_le (physical_pair_linear_lower f d n hd hs)⟩

end
end Chronos.DimensionSampleLowerBound

#print axioms Chronos.DimensionSampleLowerBound.zero_mass
#print axioms Chronos.DimensionSampleLowerBound.zeroBlock_succ
#print axioms Chronos.DimensionSampleLowerBound.zeroBlock_expectation
#print axioms Chronos.DimensionSampleLowerBound.zeroBlock_error_lower
#print axioms Chronos.DimensionSampleLowerBound.real_power_mono
#print axioms Chronos.DimensionSampleLowerBound.physical_pair_lower
#print axioms Chronos.DimensionSampleLowerBound.bernoulli_lower
#print axioms Chronos.DimensionSampleLowerBound.physical_pair_linear_lower
#print axioms Chronos.DimensionSampleLowerBound.exponential_minorant
#print axioms Chronos.DimensionSampleLowerBound.exponential_power
#print axioms Chronos.DimensionSampleLowerBound.physical_pair_exponential_lower
#print axioms Chronos.DimensionSampleLowerBound.necessary_log_budget
#print axioms Chronos.DimensionSampleLowerBound.fixed_budget_obstruction
