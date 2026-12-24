import PrefixPhysicalDensity

open MeasureTheory

namespace ChronosFinite.Perturbation

noncomputable section

set_option maxHeartbeats 4000000

def physicalResponseLinear
    (f : PrefixEvent → ℝ) : ℝ :=
  ∫ x, coeff1
    physicalPrefixObservable
    (coordinateOne f)
    (coordinateTwo f)
    (coordinateThree f)
    (coordinateFour f) x
    ∂physicalFourEventMeasure

def physicalResponseCubic
    (f : PrefixEvent → ℝ) : ℝ :=
  ∫ x, coeff3
    physicalPrefixObservable
    (coordinateOne f)
    (coordinateTwo f)
    (coordinateThree f)
    (coordinateFour f) x
    ∂physicalFourEventMeasure

theorem physical_coordinate_measurability
    (f : PrefixEvent → ℝ)
    (hf : Measurable f) :
    Measurable (coordinateOne f) ∧
    Measurable (coordinateTwo f) ∧
    Measurable (coordinateThree f) ∧
    Measurable (coordinateFour f) := by
  refine ⟨?_, ?_, ?_, ?_⟩
  · exact hf.comp measurable_fst
  · exact hf.comp
      (measurable_fst.comp measurable_snd)
  · exact hf.comp
      (measurable_fst.comp
        (measurable_snd.comp measurable_snd))
  · exact hf.comp
      (measurable_snd.comp
        (measurable_snd.comp measurable_snd))

theorem physical_coordinate_bounds
    (f : PrefixEvent → ℝ)
    (M : ℝ)
    (hM : ∀ x, |f x| ≤ M) :
    (∀ᵐ x ∂physicalFourEventMeasure,
      ‖coordinateOne f x‖ ≤ M) ∧
    (∀ᵐ x ∂physicalFourEventMeasure,
      ‖coordinateTwo f x‖ ≤ M) ∧
    (∀ᵐ x ∂physicalFourEventMeasure,
      ‖coordinateThree f x‖ ≤ M) ∧
    (∀ᵐ x ∂physicalFourEventMeasure,
      ‖coordinateFour f x‖ ≤ M) := by
  refine ⟨?_, ?_, ?_, ?_⟩
  · exact Filter.Eventually.of_forall
      (fun x => by
        simpa [coordinateOne, Real.norm_eq_abs]
          using hM x.1)
  · exact Filter.Eventually.of_forall
      (fun x => by
        simpa [coordinateTwo, Real.norm_eq_abs]
          using hM x.2.1)
  · exact Filter.Eventually.of_forall
      (fun x => by
        simpa [coordinateThree, Real.norm_eq_abs]
          using hM x.2.2.1)
  · exact Filter.Eventually.of_forall
      (fun x => by
        simpa [coordinateFour, Real.norm_eq_abs]
          using hM x.2.2.2)

theorem perturbed_physical_odd_response
    (f : PrefixEvent → ℝ)
    (e M : ℝ)
    (hf : Measurable f)
    (hM : ∀ x, |f x| ≤ M)
    (he : |e| * M < 1) :
    perturbedPhysicalProbability f e -
      perturbedPhysicalProbability f (-e) =
      2 * e * physicalResponseLinear f +
      2 * e ^ 3 * physicalResponseCubic f := by

  have hneg : |(-e)| * M < 1 := by
    simpa only [abs_neg] using he

  rw [
    perturbed_physical_expectation_eq_weighted
      f e M hf hM he,
    perturbed_physical_expectation_eq_weighted
      f (-e) M hf hM hneg
  ]

  obtain ⟨ha, hb, hc, hd⟩ :=
    physical_coordinate_measurability f hf

  obtain ⟨hA, hB, hC, hD⟩ :=
    physical_coordinate_bounds f M hM

  exact physical_prefix_odd_response
    (coordinateOne f)
    (coordinateTwo f)
    (coordinateThree f)
    (coordinateFour f)
    M e
    ha.aestronglyMeasurable
    hb.aestronglyMeasurable
    hc.aestronglyMeasurable
    hd.aestronglyMeasurable
    hA hB hC hD

-- Both sides of the odd-response identity are
-- expectations under normalized probability measures
-- when the perturbation has zero mean.

theorem normalized_physical_response
    (f : PrefixEvent → ℝ)
    (e M : ℝ)
    (hf : Measurable f)
    (hi : Integrable f Chronos.FourEvent.uniform)
    (hz : (∫ x, f x
      ∂Chronos.FourEvent.uniform) = 0)
    (hM : ∀ x, |f x| ≤ M)
    (he : |e| * M < 1) :
    IsProbabilityMeasure
      (perturbedPhysicalMeasure f e) ∧
    IsProbabilityMeasure
      (perturbedPhysicalMeasure f (-e)) ∧
    (perturbedPhysicalProbability f e -
      perturbedPhysicalProbability f (-e) =
      2 * e * physicalResponseLinear f +
      2 * e ^ 3 * physicalResponseCubic f) := by

  have hneg : |(-e)| * M < 1 := by
    simpa only [abs_neg] using he

  exact ⟨
    perturbed_physical_probability_measure
      f e M hi hz hM he,
    perturbed_physical_probability_measure
      f (-e) M hi hz hM hneg,
    perturbed_physical_odd_response
      f e M hf hM he
  ⟩

end

end ChronosFinite.Perturbation
