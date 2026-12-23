import PhysicalFourEvent
import Mathlib.MeasureTheory.Integral.Bochner.Set

open MeasureTheory Set
open scoped ENNReal BigOperators

namespace Chronos.PhysicalExpectation

open Chronos.DimensionFinite
open Chronos.DimensionBridge
open Chronos.DimensionEncoding
open Chronos.FinitePushforward
open Chronos.PhysicalFourEvent

noncomputable section

variable {Ω : Type*} [MeasurableSpace Ω]

theorem finite_expectation_transport
    (μ : Measure Ω) [IsProbabilityMeasure μ]
    (c : Ω → Code) (hc : Measurable c)
    (f : Code → ℝ) :
    (∫ x, f (c x) ∂μ) =
      ∑ k : Code, (μ (c ⁻¹' {k})).toReal * f k := by
  classical
  let A : Code → Set Ω := fun k => c ⁻¹' {k}
  have hm (k : Code) : MeasurableSet (A k) :=
    hc (measurableSet_singleton k)
  have hi (k : Code) :
      Integrable
        ((A k).indicator (fun _ : Ω => f k)) μ :=
    (integrable_const (f k)).indicator (hm k)
  have hp :
      (fun x : Ω => f (c x)) =
        fun x => ∑ k : Code,
          (A k).indicator (fun _ : Ω => f k) x := by
    funext x
    symm
    rw [Finset.sum_eq_single (c x)]
    · simp [A]
    · intro k _ hk
      simp [A, Ne.symm hk]
    · simp
  rw [hp, integral_finset_sum Finset.univ
    (fun k _ => hi k)]
  apply Finset.sum_congr rfl
  intro k _
  rw [integral_indicator_const (f k) (hm k)]
  rfl

theorem pushforward_expectation
    (μ : Measure Ω) [IsProbabilityMeasure μ]
    (c : Ω → Code) (hc : Measurable c)
    (hv : ∀ x, valid (decode (c x).val) = true)
    (f : Code → ℝ) :
    (∫ x, f (c x) ∂μ) =
      ∑ k : Code, (pushforwardLaw μ c hc hv).weight k * f k := by
  exact finite_expectation_transport μ c hc f

variable {E : Type*}
variable [NormedAddCommGroup E]
variable [InnerProductSpace ℝ E]
variable [FiniteDimensional ℝ E]
variable [ProperSpace E]
variable [MeasurableSpace E]
variable [BorelSpace E]

theorem physical_expectation
    (μ : Measure E) [μ.IsAddHaarMeasure]
    (f : Code → ℝ) :
    (∫ x : Sample E, f (physicalCode x) ∂sampleLaw μ) =
      ∑ k : Code, (physicalFiniteLaw μ).weight k * f k := by
  letI : IsProbabilityMeasure (sampleLaw μ) :=
    sampleLaw_probability μ
  exact finite_expectation_transport
    (sampleLaw μ) physicalCode
    physicalCode_measurable f

#print axioms finite_expectation_transport
#print axioms pushforward_expectation
#print axioms physical_expectation

end
end Chronos.PhysicalExpectation
