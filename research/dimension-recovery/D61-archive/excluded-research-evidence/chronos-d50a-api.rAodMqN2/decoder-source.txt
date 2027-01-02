import DimensionExponential
import Mathlib.Analysis.SpecialFunctions.Log.Basic

namespace Chronos.DimensionDecoder

open Chronos.DimensionBridge
open Chronos.DimensionPhysicalTail
open Chronos.DimensionStability
open Chronos.DimensionAbsoluteRecovery
open Chronos.DimensionSampleComplexity
open Chronos.DimensionExponential

noncomputable section

def DimensionCandidate (D : Nat) (y : ℝ) (d : Nat) : Prop :=
  1 ≤ d ∧ d ≤ D ∧ |y-p d| ≤ p d/9

def recoverDimension (D : Nat) (y : ℝ) : Option Nat := by
  classical
  exact if h : ∃ e, DimensionCandidate D y e then
    some (Classical.choose h)
  else none

theorem recoverDimension_correct
    (D d : Nat) (y : ℝ)
    (hd : DimensionCandidate D y d) :
    recoverDimension D y = some d := by
  classical
  have hex : ∃ e, DimensionCandidate D y e := ⟨d, hd⟩
  unfold recoverDimension
  rw [dif_pos hex]
  have hc := Classical.choose_spec hex
  have hsame : Classical.choose hex = d :=
    physical_relative_error_identification
      (Classical.choose hex) d hc.1 hd.1 y hc.2.2 hd.2.2
  rw [hsame]

theorem recoverDimension_sound
    (D d : Nat) (y : ℝ)
    (h : recoverDimension D y = some d) :
    DimensionCandidate D y d := by
  classical
  by_cases hex : ∃ e, DimensionCandidate D y e
  · unfold recoverDimension at h
    rw [dif_pos hex] at h
    have he := Option.some.inj h
    simpa only [he] using Classical.choose_spec hex
  · simp [recoverDimension, hex] at h

theorem recoverDimension_empty
    (D : Nat) (y : ℝ)
    (h : ¬ ∃ e, DimensionCandidate D y e) :
    recoverDimension D y = none := by
  classical
  simp [recoverDimension, h]

def decoderError (d D n : Nat) (t : Trials n) : ℝ :=
  if recoverDimension D (sampleMean n t) = some d then 0 else 1

def decoderSuccess (d D n : Nat) (t : Trials n) : ℝ :=
  if recoverDimension D (sampleMean n t) = some d then 1 else 0

theorem decoder_error_pointwise
    (d D n : Nat) (hd : 1 ≤ d) (hdD : d ≤ D)
    (hn : 0 < n) (t : Trials n) :
    decoderError d D n t ≤
      Chronos.DimensionSampleComplexity.failure (law d) n t := by
  by_cases hb : |centered (law d) n t| >
    (n : ℝ)*expectation (law d) front/9
  · have hf :
        Chronos.DimensionSampleComplexity.failure (law d) n t = 1 :=
      if_pos hb
    rw [hf]
    unfold decoderError
    split_ifs <;> norm_num
  · have hf :
        Chronos.DimensionSampleComplexity.failure (law d) n t = 0 :=
      if_neg hb
    have hr := nonfailure_relative (law d) n hn t hf
    have hc := recoverDimension_correct
      D d (sampleMean n t) ⟨hd, hdD, hr⟩
    simp [decoderError, hc, hf]

theorem decoder_error_exponential
    (d D n : Nat) (hd : 1 ≤ d)
    (hdD : d ≤ D) (hn : 0 < n) :
    iidExpect (law d) n (decoderError d D n) ≤
      2*Real.exp (-((n : ℝ)*p d)/180) := by
  exact (iid_mono (law d) n _ _
    (fun t => decoder_error_pointwise d D n hd hdD hn t)).trans
      (physical_exponential_failure d n hd)

theorem decoder_uniform_exponential
    (d D n : Nat) (hd : 1 ≤ d)
    (hdD : d ≤ D) (hn : 0 < n) :
    iidExpect (law d) n (decoderError d D n) ≤
      2*Real.exp (-((n : ℝ)*p D)/180) := by
  have hm := mul_le_mul_of_nonneg_left
    (physical_bounded_monotonicity d D hd hdD)
    (show (0 : ℝ) ≤ (n : ℝ) from Nat.cast_nonneg n)
  have he :
      -((n : ℝ)*p d)/180 ≤ -((n : ℝ)*p D)/180 := by
    linarith only [hm]
  exact (decoder_error_exponential d D n hd hdD hn).trans
    (mul_le_mul_of_nonneg_left
      (Real.exp_le_exp_of_le he) (by norm_num))

theorem decoder_confidence
    (d D n : Nat) (hd : 1 ≤ d)
    (hdD : d ≤ D) (hn : 0 < n)
    (δ : ℝ) (hδ : 0 < δ)
    (hN : 180*Real.log (2/δ) ≤ (n : ℝ)*p D) :
    iidExpect (law d) n (decoderError d D n) ≤ δ := by
  have hdiv : 0 < (2 : ℝ)/δ :=
    div_pos (by norm_num) hδ
  have he :
      -((n : ℝ)*p D)/180 ≤ -Real.log (2/δ) := by
    linarith only [hN]
  calc
    _ ≤ 2*Real.exp (-((n : ℝ)*p D)/180) :=
      decoder_uniform_exponential d D n hd hdD hn
    _ ≤ 2*Real.exp (-Real.log (2/δ)) :=
      mul_le_mul_of_nonneg_left
        (Real.exp_le_exp_of_le he) (by norm_num)
    _ = δ := by
      rw [Real.exp_neg, Real.exp_log hdiv]
      field_simp [ne_of_gt hδ] <;> ring

theorem decoder_error_success
    (d D n : Nat) :
    iidExpect (law d) n (decoderSuccess d D n) +
      iidExpect (law d) n (decoderError d D n) = 1 := by
  have he : (fun t : Trials n =>
      decoderSuccess d D n t + decoderError d D n t) =
      (fun _ => (1 : ℝ)) := by
    funext t
    unfold decoderSuccess decoderError
    split_ifs <;> norm_num
  rw [← iid_add, he, iid_const]

theorem decoder_success_confidence
    (d D n : Nat) (hd : 1 ≤ d)
    (hdD : d ≤ D) (hn : 0 < n)
    (δ : ℝ) (hδ : 0 < δ)
    (hN : 180*Real.log (2/δ) ≤ (n : ℝ)*p D) :
    1-δ ≤ iidExpect (law d) n (decoderSuccess d D n) := by
  have hs := decoder_error_success d D n
  have hf := decoder_confidence d D n hd hdD hn δ hδ hN
  linarith only [hs, hf]

end
end Chronos.DimensionDecoder

#print axioms Chronos.DimensionDecoder.recoverDimension_correct
#print axioms Chronos.DimensionDecoder.recoverDimension_sound
#print axioms Chronos.DimensionDecoder.recoverDimension_empty
#print axioms Chronos.DimensionDecoder.decoder_error_pointwise
#print axioms Chronos.DimensionDecoder.decoder_error_exponential
#print axioms Chronos.DimensionDecoder.decoder_uniform_exponential
#print axioms Chronos.DimensionDecoder.decoder_confidence
#print axioms Chronos.DimensionDecoder.decoder_error_success
#print axioms Chronos.DimensionDecoder.decoder_success_confidence
