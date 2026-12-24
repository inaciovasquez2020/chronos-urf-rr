import PrefixResponseBridge

open MeasureTheory

namespace ChronosFinite.Perturbation

noncomputable section

theorem canonical_physical_integrable :
    Integrable canonicalPhysicalPerturbation
      Chronos.FourEvent.uniform := by
  apply bounded_observable_integrable
    Chronos.FourEvent.uniform _ 1
  · exact canonical_physical_measurable.aestronglyMeasurable
  · apply Filter.Eventually.of_forall
    intro x
    rw [Real.norm_eq_abs]
    exact canonical_physical_bounded x

theorem canonical_physical_square_integrable :
    Integrable
      (fun x => canonicalPhysicalPerturbation x ^ 2)
      Chronos.FourEvent.uniform := by
  apply bounded_observable_integrable
    Chronos.FourEvent.uniform _ 1
  · have hm : Measurable
        (fun x => canonicalPhysicalPerturbation x *
          canonicalPhysicalPerturbation x) :=
      canonical_physical_measurable.mul
        canonical_physical_measurable
    simpa only [pow_two] using hm.aestronglyMeasurable
  · apply Filter.Eventually.of_forall
    intro x
    rw [Real.norm_eq_abs, abs_of_nonneg (sq_nonneg _)]
    have H := canonical_physical_bounded x
    have H1 : 0 ≤ |canonicalPhysicalPerturbation x| :=
      abs_nonneg _
    calc
      canonicalPhysicalPerturbation x ^ 2 =
          |canonicalPhysicalPerturbation x| ^ 2 := by
        rw [sq_abs]
      _ ≤ 1 := by nlinarith

theorem canonical_physical_square_zero_iff :
    (∫ x, canonicalPhysicalPerturbation x ^ 2
      ∂Chronos.FourEvent.uniform) = 0 ↔
    canonicalPhysicalPerturbation =ᵐ[
      Chronos.FourEvent.uniform] 0 := by
  have H :=
    integral_eq_zero_iff_of_nonneg_ae
      (μ := Chronos.FourEvent.uniform)
      (f := fun x => canonicalPhysicalPerturbation x ^ 2)
      (Filter.Eventually.of_forall
        (fun x => sq_nonneg (canonicalPhysicalPerturbation x)))
      canonical_physical_square_integrable
  constructor
  · intro hz
    have ha := H.mp hz
    filter_upwards [ha] with x hx
    change canonicalPhysicalPerturbation x ^ 2 = 0 at hx
    change canonicalPhysicalPerturbation x = 0
    nlinarith
  · intro hz
    apply H.mpr
    filter_upwards [hz] with x hx
    change canonicalPhysicalPerturbation x = 0 at hx
    change canonicalPhysicalPerturbation x ^ 2 = 0
    rw [hx]
    norm_num

theorem canonical_physical_response_zero_iff :
    physicalResponseLinear canonicalPhysicalPerturbation = 0 ↔
    canonicalPhysicalPerturbation =ᵐ[
      Chronos.FourEvent.uniform] 0 := by
  rw [canonical_physical_response_square]
  constructor
  · intro hz
    apply canonical_physical_square_zero_iff.mp
    linarith only [hz]
  · intro hz
    rw [canonical_physical_square_zero_iff.mpr hz]
    ring

theorem canonical_physical_response_positive_iff :
    0 < physicalResponseLinear canonicalPhysicalPerturbation ↔
    ¬ (canonicalPhysicalPerturbation =ᵐ[
      Chronos.FourEvent.uniform] 0) := by
  constructor
  · intro hp hz
    have H := canonical_physical_response_zero_iff.mpr hz
    linarith only [hp, H]
  · intro hn
    have H := canonical_physical_response_nonnegative
    by_contra hp
    have hz :
        physicalResponseLinear canonicalPhysicalPerturbation = 0 :=
      le_antisymm (le_of_not_gt hp) H
    exact hn (canonical_physical_response_zero_iff.mp hz)

theorem canonical_physical_normalized_measure
    (e : ℝ)
    (he : |e| < 1) :
    IsProbabilityMeasure
      (perturbedPhysicalMeasure canonicalPhysicalPerturbation e) := by
  apply perturbed_physical_probability_measure
    canonicalPhysicalPerturbation e 1
  · exact canonical_physical_integrable
  · exact canonical_physical_mean_zero
  · exact canonical_physical_bounded
  · simpa using he

end

end ChronosFinite.Perturbation
