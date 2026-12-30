import DimensionRareEvent
import Mathlib.Tactic

open scoped BigOperators

namespace Chronos.DimensionSampleComplexity
open Chronos.DimensionBridge
open Chronos.DimensionPhysicalTail
open Chronos.DimensionScoreBounds
open Chronos.DimensionIdentification
open Chronos.DimensionStability
open Chronos.DimensionAbsoluteRecovery

noncomputable section

-- Nested product: n independently drawn codes, no assumptions on absent data.
def Trials : Nat → Type
  | 0 => Unit
  | n+1 => Code × Trials n

def iidExpect (L : Law) : (n : Nat) → (Trials n → ℝ) → ℝ
  | 0, f => f ()
  | n+1, f => expectation L (fun k => iidExpect L n (fun t => f (k,t)))

theorem expect_const (L : Law) (a : ℝ) :
    expectation L (fun _ => a) = a := by
  unfold expectation
  rw [← Finset.sum_mul, L.normalized, one_mul]

theorem expect_scale (L : Law) (a : ℝ) (f : Code → ℝ) :
    expectation L (fun k => a * f k) = a * expectation L f := by
  unfold expectation
  rw [Finset.mul_sum]
  apply Finset.sum_congr rfl
  intro k _
  ring

theorem expect_mono (L : Law) (f g : Code → ℝ)
    (h : ∀ k, f k ≤ g k) : expectation L f ≤ expectation L g :=
  expectation_mono_valid L f g (fun k _ => h k)

theorem iid_const (L : Law) : ∀ (n : Nat) (a : ℝ),
    iidExpect L n (fun _ => a) = a := by
  intro n
  induction n with
  | zero => intro a; rfl
  | succ n ih =>
    intro a
    simp only [iidExpect, ih, expect_const]

theorem iid_add (L : Law) : ∀ (n : Nat) (f g : Trials n → ℝ),
    iidExpect L n (fun t => f t + g t) =
      iidExpect L n f + iidExpect L n g := by
  intro n
  induction n with
  | zero => intros; rfl
  | succ n ih =>
    intro f g
    simp only [iidExpect, ih, expectation_add]

theorem iid_scale (L : Law) : ∀ (n : Nat) (a : ℝ) (f : Trials n → ℝ),
    iidExpect L n (fun t => a * f t) = a * iidExpect L n f := by
  intro n
  induction n with
  | zero => intros; rfl
  | succ n ih =>
    intro a f
    simp only [iidExpect, ih, expect_scale]

theorem iid_mono (L : Law) : ∀ (n : Nat) (f g : Trials n → ℝ),
    (∀ t, f t ≤ g t) → iidExpect L n f ≤ iidExpect L n g := by
  intro n
  induction n with
  | zero =>
    intro f g h
    exact h ()
  | succ n ih =>
    intro f g h
    change expectation L (fun k => iidExpect L n (fun t => f (k,t))) ≤
      expectation L (fun k => iidExpect L n (fun t => g (k,t)))
    exact expect_mono L _ _ (fun k => ih _ _ (fun t => h (k,t)))

def totalScore : (n : Nat) → Trials n → ℝ
  | 0, _ => 0
  | n+1, t => front t.1 + totalScore n t.2

def centered (L : Law) (n : Nat) (t : Trials n) : ℝ :=
  totalScore n t - (n : ℝ) * expectation L front

theorem centered_succ (L : Law) (n : Nat) (k : Code) (t : Trials n) :
    centered L (n+1) (k,t) =
      (front k - expectation L front) + centered L n t := by
  simp only [centered, totalScore, Nat.cast_add, Nat.cast_one]
  ring

theorem one_centered_mean (L : Law) :
    expectation L (fun k => front k - expectation L front) = 0 := by
  rw [expectation_sub, expect_const, sub_self]

theorem one_variance (L : Law) :
    expectation L (fun k => (front k - expectation L front)^2) ≤
      expectation L front := by
  let a := expectation L front
  have hs : expectation L (fun k => front k ^ 2) ≤ a :=
    expect_mono L _ _ (fun k => by
      have h := front_range k
      nlinarith only [mul_nonneg h.1 (sub_nonneg.mpr h.2)])
  change expectation L (fun k => (front k-a)^2) ≤ a
  rw [show (fun k : Code => (front k-a)^2) =
    (fun k => front k^2 - (2*a)*front k + a^2) from funext (fun k => by ring)]
  rw [expectation_add, expectation_sub, expect_scale, expect_const]
  change expectation L (fun k => front k^2) - 2*a*a + a^2 ≤ a
  nlinarith only [hs, sq_nonneg a]

theorem iid_centered_mean (L : Law) : ∀ n : Nat,
    iidExpect L n (centered L n) = 0 := by
  intro n
  induction n with
  | zero => simp [iidExpect, centered, totalScore]
  | succ n ih =>
    change expectation L (fun k => iidExpect L n (fun t => centered L (n+1) (k,t))) = 0
    simp only [centered_succ, iid_add, iid_const, ih, add_zero]
    exact one_centered_mean L

theorem iid_variance (L : Law) : ∀ n : Nat,
    iidExpect L n (fun t => centered L n t ^ 2) ≤
      (n : ℝ) * expectation L front := by
  intro n
  induction n with
  | zero => simp [iidExpect, centered, totalScore]
  | succ n ih =>
    change expectation L (fun k => iidExpect L n (fun t => centered L (n+1) (k,t)^2)) ≤ _
    have he (k : Code) :
        iidExpect L n (fun t => centered L (n+1) (k,t)^2) =
        (front k - expectation L front)^2 +
          iidExpect L n (fun t => centered L n t^2) := by
      rw [show (fun t : Trials n => centered L (n+1) (k,t)^2) =
        (fun t => (front k - expectation L front)^2 +
          2*(front k - expectation L front)*centered L n t +
          centered L n t^2) from funext (fun t => by rw [centered_succ]; ring)]
      simp only [iid_add, iid_const, iid_scale, iid_centered_mean, mul_zero, add_zero]
    rw [show (fun k : Code => iidExpect L n (fun t => centered L (n+1) (k,t)^2)) =
      (fun k => (front k-expectation L front)^2 +
        iidExpect L n (fun t => centered L n t^2)) from funext he]
    rw [expectation_add, expect_const, Nat.cast_succ]
    linarith [one_variance L, ih]

def failure (L : Law) (n : Nat) (t : Trials n) : ℝ :=
  if |centered L n t| > (n : ℝ) * expectation L front / 9 then 1 else 0

theorem failure_probability (L : Law) (n : Nat) (hn : 0 < n)
    (hp : 0 < expectation L front) :
    iidExpect L n (failure L n) ≤ 81 / ((n : ℝ) * expectation L front) := by
  let a : ℝ := (n : ℝ) * expectation L front
  have ha : 0 < a := mul_pos (by exact_mod_cast hn) hp
  have hpoint (t : Trials n) : (a/9)^2 * failure L n t ≤ centered L n t ^ 2 := by
    unfold failure
    change (a/9)^2 * (if |centered L n t| > a/9 then 1 else 0) ≤ _
    split_ifs with ht
    · have h := sq_nonneg (|centered L n t| - a/9)
      have hmul := mul_nonneg (sub_nonneg.mpr ht.le)
        (show 0 ≤ |centered L n t| + a/9 from
          add_nonneg (abs_nonneg (centered L n t))
            (div_nonneg ha.le (show (0 : ℝ) ≤ 9 by norm_num)))
      rw [mul_one]
      nlinarith only [hmul, sq_abs (centered L n t)]
    · simp only [mul_zero]
      exact sq_nonneg _
  have hm := iid_mono L n _ _ hpoint
  rw [iid_scale] at hm
  have hv := iid_variance L n
  change iidExpect L n (fun t => centered L n t^2) ≤ a at hv
  have hbound := hm.trans hv
  change iidExpect L n (failure L n) ≤ 81 / a
  apply (le_div_iff₀ ha).2
  by_contra! hbad
  have hpos := mul_pos ha (sub_pos.mpr hbad)
  nlinarith only [hpos, hbound]

def sampleMean (n : Nat) (t : Trials n) : ℝ := totalScore n t / n

theorem nonfailure_relative (L : Law) (n : Nat) (hn : 0 < n)
    (t : Trials n) (h : failure L n t = 0) :
    |sampleMean n t - expectation L front| ≤ expectation L front / 9 := by
  have hnR : (0 : ℝ) < n := by exact_mod_cast hn
  have hh : |centered L n t| ≤ (n : ℝ) * expectation L front / 9 := by
    by_contra! hbad
    simp [failure, hbad] at h
  have he : sampleMean n t - expectation L front = centered L n t / n := by
    unfold sampleMean centered
    field_simp [ne_of_gt hnR]
    <;> ring
  rw [he, abs_div, abs_of_pos hnR]
  apply (div_le_iff₀ hnR).2
  linarith only [hh]

theorem physical_failure (d n : Nat) (hd : 1 ≤ d) (hn : 0 < n) :
    iidExpect (law d) n (failure (law d) n) ≤ 81 / ((n : ℝ) * p d) := by
  exact failure_probability (law d) n hn (physical_positive_all d hd)

theorem physical_unique_recovery
    (d e n : Nat) (hd : 1 ≤ d) (he : 1 ≤ e) (hn : 0 < n)
    (t : Trials n) (h : failure (law d) n t = 0)
    (hc : |sampleMean n t - p e| ≤ p e / 9) : d = e := by
  exact physical_relative_error_identification d e hd he (sampleMean n t)
    (nonfailure_relative (law d) n hn t h) hc

theorem physical_uniform_failure
    (d D n : Nat) (hd : 1 ≤ d) (hdD : d ≤ D) (hn : 0 < n)
    (δ : ℝ) (hδ : 0 < δ)
    (hN : 81 ≤ δ * ((n : ℝ) * p D)) :
    iidExpect (law d) n (failure (law d) n) ≤ δ := by
  have hnR : (0 : ℝ) < n := by exact_mod_cast hn
  have hp := physical_positive_all d hd
  have hm := physical_bounded_monotonicity d D hd hdD
  have hmul := mul_le_mul_of_nonneg_left hm hnR.le
  have hmul' := mul_le_mul_of_nonneg_left hmul hδ.le
  apply (physical_failure d n hd hn).trans
  apply (div_le_iff₀ (mul_pos hnR hp)).2
  linarith only [hN, hmul']

end
end Chronos.DimensionSampleComplexity

#print axioms Chronos.DimensionSampleComplexity.expect_const
#print axioms Chronos.DimensionSampleComplexity.expect_scale
#print axioms Chronos.DimensionSampleComplexity.expect_mono
#print axioms Chronos.DimensionSampleComplexity.iid_const
#print axioms Chronos.DimensionSampleComplexity.iid_add
#print axioms Chronos.DimensionSampleComplexity.iid_scale
#print axioms Chronos.DimensionSampleComplexity.iid_mono
#print axioms Chronos.DimensionSampleComplexity.centered_succ
#print axioms Chronos.DimensionSampleComplexity.one_centered_mean
#print axioms Chronos.DimensionSampleComplexity.one_variance
#print axioms Chronos.DimensionSampleComplexity.iid_centered_mean
#print axioms Chronos.DimensionSampleComplexity.iid_variance
#print axioms Chronos.DimensionSampleComplexity.failure_probability
#print axioms Chronos.DimensionSampleComplexity.nonfailure_relative
#print axioms Chronos.DimensionSampleComplexity.physical_failure
#print axioms Chronos.DimensionSampleComplexity.physical_unique_recovery
#print axioms Chronos.DimensionSampleComplexity.physical_uniform_failure
