import PrefixAffine

open MeasureTheory

namespace ChronosFinite.Perturbation

noncomputable section

set_option maxHeartbeats 4000000

abbrev PrefixEvent := Chronos.FourEvent.Event

def coordinateOne
    (f : PrefixEvent → ℝ)
    (x : PhysicalSample) : ℝ :=
  f x.1

def coordinateTwo
    (f : PrefixEvent → ℝ)
    (x : PhysicalSample) : ℝ :=
  f x.2.1

def coordinateThree
    (f : PrefixEvent → ℝ)
    (x : PhysicalSample) : ℝ :=
  f x.2.2.1

def coordinateFour
    (f : PrefixEvent → ℝ)
    (x : PhysicalSample) : ℝ :=
  f x.2.2.2

def perturbedPhysicalMeasure
    (f : PrefixEvent → ℝ)
    (e : ℝ) : Measure PhysicalSample :=
  sampleMeasure4
    (Chronos.FourEvent.uniform.withDensity
      (affineDensity f e))

def perturbedPhysicalProbability
    (f : PrefixEvent → ℝ)
    (e : ℝ) : ℝ :=
  ∫ x, physicalPrefixObservable x
    ∂perturbedPhysicalMeasure f e

-- The generic fourfold product agrees definitionally
-- with the existing production sampling measure.

theorem physical_sampleMeasure4_eq :
    sampleMeasure4 Chronos.FourEvent.uniform =
      physicalFourEventMeasure := by
  rfl

-- Each admissible affine perturbation defines a
-- normalized physical four-event probability measure.

theorem perturbed_physical_probability_measure
    (f : PrefixEvent → ℝ)
    (e M : ℝ)
    (hf : Integrable f Chronos.FourEvent.uniform)
    (hz : (∫ x, f x
      ∂Chronos.FourEvent.uniform) = 0)
    (hM : ∀ x, |f x| ≤ M)
    (he : |e| * M < 1) :
    IsProbabilityMeasure
      (perturbedPhysicalMeasure f e) := by

  unfold perturbedPhysicalMeasure

  exact affine_four_sampling_probability
    Chronos.FourEvent.uniform f e M hf hz hM he

-- Convert the ENNReal product density into the
-- exact real polynomial weight.

theorem affine_density4_toReal
    (f : PrefixEvent → ℝ)
    (e M : ℝ)
    (hM : ∀ x, |f x| ≤ M)
    (he : |e| * M < 1)
    (x : PhysicalSample) :

    (density4 (affineDensity f e) x).toReal =
      weight e
        (coordinateOne f x)
        (coordinateTwo f x)
        (coordinateThree f x)
        (coordinateFour f x) := by

  have h1 :=
    (affine_density_positive f e M hM he x.1).le

  have h2 :=
    (affine_density_positive f e M hM he x.2.1).le

  have h3 :=
    (affine_density_positive f e M hM he x.2.2.1).le

  have h4 :=
    (affine_density_positive f e M hM he x.2.2.2).le

  unfold density4 affineDensity

  simp only [
    ENNReal.toReal_mul,
    ENNReal.toReal_ofReal h1,
    ENNReal.toReal_ofReal h2,
    ENNReal.toReal_ofReal h3,
    ENNReal.toReal_ofReal h4
  ]

  unfold affineRealDensity weight
    coordinateOne coordinateTwo
    coordinateThree coordinateFour

  ring

-- Load-bearing physical change-of-measure theorem.

theorem perturbed_physical_expectation_eq_weighted
    (f : PrefixEvent → ℝ)
    (e M : ℝ)
    (hf : Measurable f)
    (hM : ∀ x, |f x| ≤ M)
    (he : |e| * M < 1) :

    perturbedPhysicalProbability f e =
      integratedObservable
        physicalFourEventMeasure
        physicalPrefixObservable
        (coordinateOne f)
        (coordinateTwo f)
        (coordinateThree f)
        (coordinateFour f)
        e := by

  unfold perturbedPhysicalProbability
    perturbedPhysicalMeasure

  rw [density4_integral_conversion
        Chronos.FourEvent.uniform
        (affineDensity f e)
        (affine_density_measurable f e hf)
        (affine_density_finite f e)
        physicalPrefixObservable,
      physical_sampleMeasure4_eq]

  unfold integratedObservable weightedObservable

  apply integral_congr_ae
  apply Filter.Eventually.of_forall

  intro x

  change
    (density4 (affineDensity f e) x).toReal *
      physicalPrefixObservable x =
    physicalPrefixObservable x *
      weight e
        (coordinateOne f x)
        (coordinateTwo f x)
        (coordinateThree f x)
        (coordinateFour f x)

  calc
    _ = weight e
          (coordinateOne f x)
          (coordinateTwo f x)
          (coordinateThree f x)
          (coordinateFour f x) *
          physicalPrefixObservable x :=
        congrArg
          (fun z : ℝ => z * physicalPrefixObservable x)
          (affine_density4_toReal f e M hM he x)
    _ = _ := mul_comm _ _

-- The zero-perturbation limit is precisely the
-- existing physical probability.

theorem perturbed_physical_at_zero
    (f : PrefixEvent → ℝ)
    (M : ℝ)
    (hf : Measurable f)
    (hM : ∀ x, |f x| ≤ M) :
    perturbedPhysicalProbability f 0 =
      physicalFourEventProbability := by

  have he : |(0 : ℝ)| * M < 1 := by
    simp

  rw [perturbed_physical_expectation_eq_weighted
        f 0 M hf hM he]

  unfold integratedObservable weightedObservable weight

  simpa using physical_prefix_expectation

end

end ChronosFinite.Perturbation
