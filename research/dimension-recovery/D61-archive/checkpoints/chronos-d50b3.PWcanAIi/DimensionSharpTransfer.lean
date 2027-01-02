import DimensionScoreTransfer
import DimensionMeasureDominance
import DimensionDecoder
import Mathlib.Tactic

set_option autoImplicit false

noncomputable section

open MeasureTheory Set
open scoped ENNReal BigOperators

namespace Chronos.DimensionSharpTransfer

open Chronos.DimensionBridge
open Chronos.DimensionFinite
open Chronos.DimensionEncoding
open Chronos.DimensionScoreTransfer
open Chronos.DimensionMeasureDominance
open Chronos.DimensionPhysicalTail
open Chronos.PhysicalFourEvent
open Chronos.GeneralDirectedMotifs

theorem sharp_scalar_domination
    (u v K : ℝ)
    (hK : 1 ≤ K)
    (hu0 : 0 ≤ u)
    (hu1 : u ≤ 1)
    (hvu : u ≤ K * v)
    (hcomp : 1-u ≤ K*(1-v)) :
    |u-v| ≤ 1-1/K := by
  have hp : 0 < K := by linarith
  have h₁ :
      0 ≤ (K-1)*(1-u) :=
    mul_nonneg (by linarith) (by linarith)
  have h₂ :
      0 ≤ (K-1)*u :=
    mul_nonneg (by linarith) hu0
  have ha : K*(u-v) ≤ K-1 := by
    nlinarith only [hvu, h₁]
  have hb : K*(v-u) ≤ K-1 := by
    nlinarith only [hcomp, h₂]
  have ha' : u-v ≤ (K-1)/K := by
    apply (le_div_iff₀ hp).2
    simpa only [mul_comm] using ha
  have hb' : v-u ≤ (K-1)/K := by
    apply (le_div_iff₀ hp).2
    simpa only [mul_comm] using hb
  calc
    |u-v| ≤ (K-1)/K :=
      abs_le.mpr ⟨by linarith, ha'⟩
    _ = 1-1/K := by
      field_simp [ne_of_gt hp] <;> ring

theorem four_score_domination
    {X : Type*} [MeasurableSpace X]
    (ν η : Measure X)
    [IsProbabilityMeasure ν]
    [IsProbabilityMeasure η]
    (k : ℝ)
    (hk : 1 ≤ k)
    (hdom : ν ≤ ENNReal.ofReal k • η)
    (c : (Fin 4 → X) → Code)
    (hc : Measurable c) :
    |(∫ x, front (c x) ∂FourLaw ν) -
      (∫ x, front (c x) ∂FourLaw η)| ≤
      1-1/k^4 := by
  letI : IsProbabilityMeasure (FourLaw ν) := by
    constructor
    unfold FourLaw
    rw [Measure.pi_univ]
    simp
  letI : IsProbabilityMeasure (FourLaw η) := by
    constructor
    unfold FourLaw
    rw [Measure.pi_univ]
    simp

  let f : (Fin 4 → X) → ℝ :=
    fun x => front (c x)

  have hf : Measurable f :=
    (measurable_of_countable front).comp hc

  have h0 : ∀ x, 0 ≤ f x :=
    fun x => (front_bounds (c x)).1

  have h1 : ∀ x, f x ≤ 1 :=
    fun x => (front_bounds (c x)).2

  have hk0 : 0 ≤ k := by linarith

  have hK : 1 ≤ k^4 := by
    have h : (1 : ℝ)^4 ≤ k^4 :=
      pow_le_pow_left₀ zero_le_one hk 4
    simpa using h

  have hν : Integrable f (FourLaw ν) :=
    finite_score_integrable (FourLaw ν) c hc

  have hη : Integrable f (FourLaw η) :=
    finite_score_integrable (FourLaw η) c hc

  have hOneν :
      (∫ _ : Fin 4 → X, (1 : ℝ) ∂FourLaw ν) = 1 := by
    simp

  have hOneη :
      (∫ _ : Fin 4 → X, (1 : ℝ) ∂FourLaw η) = 1 := by
    simp

  have hu0 :
      0 ≤ ∫ x, f x ∂FourLaw ν :=
    integral_nonneg h0

  have hu1 :
      (∫ x, f x ∂FourLaw ν) ≤ 1 := by
    rw [← hOneν]
    exact integral_mono hν (integrable_const 1) h1

  have hforward :=
    four_integral_domination ν η k hk0 hdom
      f hf h0 h1

  have hcomplement :=
    four_integral_domination ν η k hk0 hdom
      (fun x => 1-f x)
      (measurable_const.sub hf)
      (fun x => by linarith [h1 x])
      (fun x => by linarith [h0 x])

  rw [integral_sub (integrable_const 1) hν,
      integral_sub (integrable_const 1) hη,
      hOneν, hOneη] at hcomplement

  exact sharp_scalar_domination
    _ _ (k^4) hK hu0 hu1 hforward hcomplement

variable {E : Type*}
    [NormedAddCommGroup E]
    [InnerProductSpace ℝ E]
    [FiniteDimensional ℝ E]
    [ProperSpace E]
    [MeasurableSpace E]
    [BorelSpace E]

theorem physical_dominated_score_transfer
    (μ : Measure E) [μ.IsAddHaarMeasure]
    (ν : Measure (ℝ × E))
    [IsProbabilityMeasure ν]
    (k : ℝ) (hk : 1 ≤ k)
    (hdom : ν ≤ ENNReal.ofReal k • eventLaw μ)
    (S : Set ((ℝ × E) × (ℝ × E)))
    (hS : MeasurableSet S)
    (r : Sample E → Rel)
    (hr : Measurable (fun x => encode (r x)))
    (hgap : ∀ x (i j : Fin 4), i < j →
      (x i,x j) ∉ S →
      directedDigit (r x) i.val j.val =
        directedDigit (physicalRel x) i.val j.val) :
    |(∫ x : Sample E, front (encode (r x))
        ∂FourLaw ν) -
      expectation (physicalFiniteLaw μ) front| ≤
      1-1/k^4 +
        6 * (((eventLaw μ).prod (eventLaw μ)) S).toReal := by

  letI : IsProbabilityMeasure (eventLaw μ) :=
    eventLaw_probability μ

  have hmeasure :=
    four_score_domination ν (eventLaw μ)
      k hk hdom (fun x => encode (r x)) hr

  have hcausal :=
    physical_score_stability μ S hS r hr hgap

  change
    |(∫ x : Sample E, front (encode (r x))
        ∂FourLaw ν) -
      (∫ x : Sample E, front (encode (r x))
        ∂sampleLaw μ)| ≤ 1-1/k^4 at hmeasure

  exact (abs_sub_le _ _ _).trans
    (add_le_add hmeasure hcausal)

end Chronos.DimensionSharpTransfer

#print axioms Chronos.DimensionSharpTransfer.sharp_scalar_domination
#print axioms Chronos.DimensionSharpTransfer.four_score_domination
#print axioms Chronos.DimensionSharpTransfer.physical_dominated_score_transfer
