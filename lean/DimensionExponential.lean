import DimensionSampleComplexity
import Mathlib.Analysis.Convex.SpecificFunctions.Basic
import Mathlib.Analysis.Complex.Exponential

namespace Chronos.DimensionExponential

open Chronos.DimensionBridge
open Chronos.DimensionPhysicalTail
open Chronos.DimensionScoreBounds
open Chronos.DimensionIdentification
open Chronos.DimensionAbsoluteRecovery
open Chronos.DimensionSampleComplexity

noncomputable section

theorem positive_tilt_bound :
    Real.exp (1 / 10 : ℝ) ≤ 199 / 180 := by
  have h := Real.exp_bound
    (x := (1 / 10 : ℝ)) (n := 3)
    (by norm_num) (by decide)
  have hu := (abs_le.mp h).2
  norm_num [Finset.sum_range_succ, Nat.factorial] at hu
  linarith only [hu]

theorem negative_tilt_bound :
    Real.exp (-1 / 10 : ℝ) ≤ 163 / 180 := by
  have h := Real.exp_bound
    (x := (-1 / 10 : ℝ)) (n := 3)
    (by norm_num) (by decide)
  have hu := (abs_le.mp h).2
  norm_num [Finset.sum_range_succ, Nat.factorial] at hu
  linarith only [hu]

theorem exp_chord (s x : ℝ)
    (hx : 0 ≤ x) (hx1 : x ≤ 1) :
    Real.exp (s*x) ≤ 1 + (Real.exp s-1)*x := by
  have hc : ConvexOn ℝ (Set.univ : Set ℝ) Real.exp :=
    convexOn_exp
  have h : Real.exp (x • s + (1-x) • (0 : ℝ)) ≤
      x • Real.exp s + (1-x) • Real.exp (0 : ℝ) :=
    hc.2 (Set.mem_univ s) (Set.mem_univ (0 : ℝ))
      hx (sub_nonneg.mpr hx1) (by ring)
  simp only [smul_eq_mul, mul_zero, add_zero,
    Real.exp_zero, mul_one] at h
  rw [mul_comm s x]
  nlinarith only [h]

theorem one_mgf (L : Law) (s : ℝ) :
    expectation L (fun k => Real.exp (s * front k)) ≤
      Real.exp (expectation L front * (Real.exp s-1)) := by
  calc
    _ ≤ expectation L
        (fun k => 1 + (Real.exp s-1)*front k) :=
      expect_mono L _ _ (fun k =>
        exp_chord s (front k)
          (front_range k).1 (front_range k).2)
    _ = 1 + (Real.exp s-1)*expectation L front := by
      rw [expectation_add, expect_const, expect_scale]
    _ ≤ _ := by
      have h := Real.add_one_le_exp
        (expectation L front * (Real.exp s-1))
      nlinarith only [h]

theorem total_mgf_succ (L : Law) (s : ℝ) (n : Nat) :
    iidExpect L (n+1)
      (fun t => Real.exp (s*totalScore (n+1) t)) =
    iidExpect L n (fun t => Real.exp (s*totalScore n t)) *
      expectation L (fun k => Real.exp (s*front k)) := by
  change expectation L (fun k =>
    iidExpect L n (fun t =>
      Real.exp (s*(front k+totalScore n t)))) = _
  have hk (k : Code) :
      iidExpect L n (fun t =>
        Real.exp (s*(front k+totalScore n t))) =
      Real.exp (s*front k) *
        iidExpect L n (fun t =>
          Real.exp (s*totalScore n t)) := by
    rw [show (fun t : Trials n =>
        Real.exp (s*(front k+totalScore n t))) =
        (fun t => Real.exp (s*front k) *
          Real.exp (s*totalScore n t)) from
          funext (fun t => by rw [mul_add, Real.exp_add])]
    exact iid_scale L n _ _
  rw [show (fun k : Code => iidExpect L n
      (fun t => Real.exp (s*(front k+totalScore n t)))) =
      (fun k => Real.exp (s*front k) *
        iidExpect L n (fun t =>
          Real.exp (s*totalScore n t))) from funext hk]
  rw [show (fun k : Code =>
      Real.exp (s*front k) *
        iidExpect L n (fun t => Real.exp (s*totalScore n t))) =
      (fun k => iidExpect L n
        (fun t => Real.exp (s*totalScore n t)) *
          Real.exp (s*front k)) from funext (fun k => mul_comm _ _)]
  exact expect_scale L _ _

theorem total_mgf (L : Law) (s : ℝ) :
    ∀ n : Nat,
      iidExpect L n (fun t => Real.exp (s*totalScore n t)) ≤
        Real.exp ((n : ℝ)*expectation L front*(Real.exp s-1)) := by
  intro n
  induction n with
  | zero =>
    simp [iidExpect, totalScore]
  | succ n ih =>
    rw [total_mgf_succ]
    have hn : 0 ≤ expectation L
        (fun k => Real.exp (s*front k)) := by
      have h := expect_mono L
        (fun _ => 0)
        (fun k => Real.exp (s*front k))
        (fun k => Real.exp_nonneg _)
      rw [expect_const] at h
      exact h
    calc
      _ ≤ Real.exp ((n : ℝ)*expectation L front*(Real.exp s-1)) *
          expectation L (fun k => Real.exp (s*front k)) :=
        mul_le_mul_of_nonneg_right ih hn
      _ ≤ Real.exp ((n : ℝ)*expectation L front*(Real.exp s-1)) *
          Real.exp (expectation L front*(Real.exp s-1)) :=
        mul_le_mul_of_nonneg_left (one_mgf L s) (Real.exp_nonneg _)
      _ = _ := by
        rw [← Real.exp_add, Nat.cast_succ]
        congr 1 <;> ring

theorem tilted_expectation (L : Law) (n : Nat) (s b : ℝ) :
    iidExpect L n
      (fun t => Real.exp (s*centered L n t-b)) ≤
    Real.exp ((n : ℝ)*expectation L front*
      (Real.exp s-1-s)-b) := by
  have hf :
      (fun t : Trials n =>
        Real.exp (s*centered L n t-b)) =
      (fun t => Real.exp (-(s*((n : ℝ)*expectation L front)+b)) *
        Real.exp (s*totalScore n t)) := by
    funext t
    rw [← Real.exp_add]
    congr 1
    unfold centered
    ring
  rw [hf, iid_scale]
  calc
    _ ≤ Real.exp (-(s*((n : ℝ)*expectation L front)+b)) *
      Real.exp ((n : ℝ)*expectation L front*(Real.exp s-1)) :=
      mul_le_mul_of_nonneg_left
        (total_mgf L s n) (Real.exp_nonneg _)
    _ = _ := by
      rw [← Real.exp_add]
      congr 1 <;> ring

theorem failure_exponential (L : Law) (n : Nat)
    (hp : 0 ≤ expectation L front) :
    iidExpect L n (failure L n) ≤
      2*Real.exp (-((n : ℝ)*expectation L front)/180) := by
  let a : ℝ := (n : ℝ)*expectation L front
  have ha : 0 ≤ a := mul_nonneg (Nat.cast_nonneg n) hp
  have hpoint (t : Trials n) :
      failure L n t ≤
        Real.exp ((1/10)*centered L n t-a/90) +
        Real.exp ((-1/10)*centered L n t-a/90) := by
    unfold Chronos.DimensionSampleComplexity.failure
    change (if |centered L n t| > a/9 then (1 : ℝ) else 0) ≤ _
    split_ifs with h
    · by_cases hc : 0 ≤ centered L n t
      · rw [abs_of_nonneg hc] at h
        have he : 1 ≤ Real.exp ((1/10)*centered L n t-a/90) :=
          Real.one_le_exp (by linarith only [h])
        linarith only [he, Real.exp_nonneg ((-1/10)*centered L n t-a/90)]
      · rw [abs_of_neg (lt_of_not_ge hc)] at h
        have he : 1 ≤ Real.exp ((-1/10)*centered L n t-a/90) :=
          Real.one_le_exp (by linarith only [h])
        linarith only [he, Real.exp_nonneg ((1/10)*centered L n t-a/90)]
    · exact add_nonneg (Real.exp_nonneg _) (Real.exp_nonneg _)
  have h := iid_mono L n _ _ hpoint
  rw [iid_add] at h
  have hplus := tilted_expectation L n (1/10) (a/90)
  have hminus := tilted_expectation L n (-1/10) (a/90)
  have hbplus : a*(Real.exp (1/10)-1-1/10)-a/90 ≤ -a/180 := by
    have hm := mul_le_mul_of_nonneg_left positive_tilt_bound ha
    nlinarith only [hm]
  have hbminus : a*(Real.exp (-1/10)-1-(-1/10))-a/90 ≤ -a/180 := by
    have hm := mul_le_mul_of_nonneg_left negative_tilt_bound ha
    nlinarith only [hm]
  change iidExpect L n (failure L n) ≤ 2*Real.exp (-a/180)
  calc
    _ ≤ _ := h
    _ ≤ Real.exp (-a/180) + Real.exp (-a/180) :=
      add_le_add
        (hplus.trans (Real.exp_le_exp_of_le hbplus))
        (hminus.trans (Real.exp_le_exp_of_le hbminus))
    _ = _ := by ring

theorem physical_exponential_failure (d n : Nat) (hd : 1 ≤ d) :
    iidExpect (law d) n (failure (law d) n) ≤
      2*Real.exp (-((n : ℝ)*p d)/180) :=
  failure_exponential (law d) n (physical_positive_all d hd).le

end

end Chronos.DimensionExponential

#print axioms Chronos.DimensionExponential.positive_tilt_bound
#print axioms Chronos.DimensionExponential.negative_tilt_bound
#print axioms Chronos.DimensionExponential.exp_chord
#print axioms Chronos.DimensionExponential.one_mgf
#print axioms Chronos.DimensionExponential.total_mgf_succ
#print axioms Chronos.DimensionExponential.total_mgf
#print axioms Chronos.DimensionExponential.tilted_expectation
#print axioms Chronos.DimensionExponential.failure_exponential
#print axioms Chronos.DimensionExponential.physical_exponential_failure
