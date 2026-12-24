import PrefixBounded
import PhysicalMotifMeasure

open MeasureTheory

namespace ChronosFinite.Perturbation

noncomputable section

set_option maxHeartbeats 4000000

-- Prefix extensions form a subset of all extensions.

theorem prefix_count_le_extensions (n : Nat) :
    prefixCount n ≤ extensionCount n := by
  unfold prefixCount extensionCount
  have H :=
    List.length_filter_le
      (fun p : Perm4 => precedes n p.1 p.2.1)
      (permutations4.filter (orderedExtension n))
  rw [List.filter_filter] at H
  simpa only [Bool.and_comm] using H

-- The actual finite probability is bounded on
-- every valid four-event encoding.

theorem finite_prefix_probability_bounds
    (n : Nat)
    (hn : n < 729)
    (hv : probabilityStrictOrder n = true) :
    0 ≤ finitePrefixProbability n ∧
    finitePrefixProbability n ≤ 1 := by

  have he :=
    strict_order_extension_positive n hn hv

  have heR : 0 < (extensionCount n : ℝ) := by
    exact_mod_cast he

  have hpR :
      (prefixCount n : ℝ) ≤
        (extensionCount n : ℝ) := by
    exact_mod_cast prefix_count_le_extensions n

  unfold finitePrefixProbability

  exact ⟨
    div_nonneg (Nat.cast_nonneg _) heR.le,
    (div_le_one heR).2 hpR
  ⟩

-- The observable used by the production theorem.

def physicalPrefixObservable
    (x : PhysicalSample) : ℝ :=
  finitePrefixProbability (physicalEventEncoding x)

theorem physical_prefix_bounds
    (x : PhysicalSample) :
    0 ≤ physicalPrefixObservable x ∧
    physicalPrefixObservable x ≤ 1 := by

  obtain ⟨hn, hv⟩ := physical_encoding_valid x

  exact finite_prefix_probability_bounds
    (physicalEventEncoding x) hn hv

theorem physical_prefix_measurable :
    Measurable physicalPrefixObservable := by

  have hf : Measurable finitePrefixProbability :=
    measurable_of_countable _

  exact hf.comp ChronosFinite.physical_encoding_measurable

theorem physical_sampling_probability :
    IsProbabilityMeasure physicalFourEventMeasure := by

  unfold physicalFourEventMeasure
  infer_instance

theorem physical_prefix_integrable :
    Integrable physicalPrefixObservable
      physicalFourEventMeasure := by

  letI := physical_sampling_probability

  apply bounded_observable_integrable
    physicalFourEventMeasure
    physicalPrefixObservable 1

  · exact physical_prefix_measurable.aestronglyMeasurable

  · apply Filter.Eventually.of_forall
    intro x
    rw [Real.norm_eq_abs,
        abs_of_nonneg (physical_prefix_bounds x).1]
    exact (physical_prefix_bounds x).2

-- The unperturbed integral is precisely the
-- existing physical probability, not a new proxy.

theorem physical_prefix_expectation :
    (∫ x, physicalPrefixObservable x
      ∂physicalFourEventMeasure) =
    physicalFourEventProbability := by
  rfl

-- Exact response of the actual physical observable
-- under bounded measurable four-coordinate weights.

theorem physical_prefix_odd_response
    (a b c d : PhysicalSample → ℝ)
    (M e : ℝ)
    (ha : AEStronglyMeasurable a physicalFourEventMeasure)
    (hb : AEStronglyMeasurable b physicalFourEventMeasure)
    (hc : AEStronglyMeasurable c physicalFourEventMeasure)
    (hd : AEStronglyMeasurable d physicalFourEventMeasure)
    (hA : ∀ᵐ x ∂physicalFourEventMeasure, ‖a x‖ ≤ M)
    (hB : ∀ᵐ x ∂physicalFourEventMeasure, ‖b x‖ ≤ M)
    (hC : ∀ᵐ x ∂physicalFourEventMeasure, ‖c x‖ ≤ M)
    (hD : ∀ᵐ x ∂physicalFourEventMeasure, ‖d x‖ ≤ M) :

    integratedObservable physicalFourEventMeasure
      physicalPrefixObservable a b c d e -

    integratedObservable physicalFourEventMeasure
      physicalPrefixObservable a b c d (-e) =

    2 * e *
      (∫ x, coeff1 physicalPrefixObservable
        a b c d x ∂physicalFourEventMeasure) +

    2 * e^3 *
      (∫ x, coeff3 physicalPrefixObservable
        a b c d x ∂physicalFourEventMeasure) := by

  obtain ⟨h1, h2, h3, h4⟩ :=
    bounded_coefficients_integrable
      physicalFourEventMeasure
      physicalPrefixObservable a b c d M
      physical_prefix_integrable
      ha hb hc hd hA hB hC hD

  exact integrated_odd_response
    physicalFourEventMeasure
    physicalPrefixObservable a b c d e
    physical_prefix_integrable h1 h2 h3 h4

end

end ChronosFinite.Perturbation
