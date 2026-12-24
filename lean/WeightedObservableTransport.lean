import FiniteObservableEquivalence
import FinitePushforward
import Mathlib.Tactic

open MeasureTheory Set
open scoped ENNReal BigOperators

namespace Chronos.WeightedObservableTransport

open Chronos.DimensionBridge
open Chronos.FiniteObservableEquivalence

noncomputable section

theorem weighted_observable_agreement
    (w : Code → ℝ) :
    (∑ k : Code,
      w k * ChronosFinite.finitePrefixProbability k.val) =
    (∑ k : Code, w k * front k) := by
  apply Finset.sum_congr rfl
  intro k hk
  rw [finite_prefix_observable_agreement k]

theorem pushforward_observable_agreement
    {Ω : Type*} [MeasurableSpace Ω]
    (μ : Measure Ω) [IsProbabilityMeasure μ]
    (c : Ω → Code) (hc : Measurable c)
    (hvalid : ∀ x,
      Chronos.DimensionFinite.valid
        (Chronos.DimensionFinite.decode (c x).val) = true) :
    (∑ k : Code,
      (Chronos.FinitePushforward.pushforwardLaw
        μ c hc hvalid).weight k *
        ChronosFinite.finitePrefixProbability k.val) =
    (∑ k : Code,
      (μ (c ⁻¹' {k})).toReal * front k) := by
  calc
    _ = ∑ k : Code,
        (Chronos.FinitePushforward.pushforwardLaw
          μ c hc hvalid).weight k * front k :=
      weighted_observable_agreement _
    _ = _ := by
      apply Finset.sum_congr rfl
      intro k hk
      rw [Chronos.FinitePushforward.pushforwardLaw_weight]

#print axioms weighted_observable_agreement
#print axioms pushforward_observable_agreement

end
end Chronos.WeightedObservableTransport
