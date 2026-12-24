import PhysicalExpectation

open MeasureTheory Set
open scoped ENNReal BigOperators

namespace Chronos.PhysicalEventExpectation

open Chronos.DimensionFinite
open Chronos.DimensionBridge
open Chronos.DimensionEncoding
open Chronos.FinitePushforward
open Chronos.PhysicalFourEvent
open Chronos.PhysicalExpectation

noncomputable section

variable {E : Type*}
variable [NormedAddCommGroup E]
variable [InnerProductSpace ℝ E]
variable [FiniteDimensional ℝ E]
variable [ProperSpace E]
variable [MeasurableSpace E]
variable [BorelSpace E]

theorem physical_event_probability
    (μ : Measure E) [μ.IsAddHaarMeasure]
    (q : Code → Bool) :
    ((sampleLaw μ)
      {x : Sample E | q (physicalCode x) = true}).toReal =
      ∑ k : Code, (physicalFiniteLaw μ).weight k *
        (if q k = true then (1 : ℝ) else 0) := by
  classical
  letI : IsProbabilityMeasure (sampleLaw μ) :=
    sampleLaw_probability μ
  let A : Set (Sample E) :=
    {x | q (physicalCode x) = true}
  have hS : MeasurableSet {k : Code | q k = true} :=
    (Set.toFinite _).measurableSet
  have hA : MeasurableSet A :=
    physicalCode_measurable hS
  have hp :
      (fun x : Sample E =>
        if q (physicalCode x) = true
        then (1 : ℝ) else 0) =
      A.indicator (fun _ : Sample E => (1 : ℝ)) := by
    funext x
    by_cases h : q (physicalCode x) = true <;>
      simp [A, h, Set.indicator_apply]
  calc
    ((sampleLaw μ) A).toReal =
        (∫ x : Sample E,
          (if q (physicalCode x) = true
            then (1 : ℝ) else 0) ∂sampleLaw μ) := by
      rw [hp, integral_indicator_const (1 : ℝ) hA] <;>
        change ((sampleLaw μ) A).toReal =
          ((sampleLaw μ) A).toReal * 1 <;>
        simp
    _ = ∑ k : Code, (physicalFiniteLaw μ).weight k *
        (if q k = true then (1 : ℝ) else 0) :=
      physical_expectation μ
        (fun k : Code => if q k = true then (1 : ℝ) else 0)

#print axioms physical_event_probability

end
end Chronos.PhysicalEventExpectation
