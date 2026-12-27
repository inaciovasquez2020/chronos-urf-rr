import PrefixPhysical
import Mathlib.MeasureTheory.Measure.WithDensity
import Mathlib.MeasureTheory.Integral.Bochner.ContinuousLinearMap

open MeasureTheory

namespace ChronosFinite.Perturbation

noncomputable section

set_option maxHeartbeats 4000000

variable {X : Type*} [MeasurableSpace X]

abbrev Sample4 (X : Type*) :=
  X × (X × (X × X))

def sampleMeasure4 (μ : Measure X) :
    Measure (Sample4 X) :=
  μ.prod (μ.prod (μ.prod μ))

def density4
    (r : X → ENNReal)
    (x : Sample4 X) : ENNReal :=
  r x.1 *
    (r x.2.1 *
      (r x.2.2.1 * r x.2.2.2))

-- Measurability of the product density.

theorem density4_measurable
    (r : X → ENNReal)
    (hr : Measurable r) :
    Measurable (density4 r) := by
  unfold density4
  exact
    (hr.comp measurable_fst).mul
      ((hr.comp
          (measurable_fst.comp measurable_snd)).mul
        ((hr.comp
            (measurable_fst.comp
              (measurable_snd.comp measurable_snd))).mul
          (hr.comp
            (measurable_snd.comp
              (measurable_snd.comp measurable_snd)))))

-- A normalized density defines a probability measure.

theorem normalized_density_probability
    (μ : Measure X)
    (r : X → ENNReal)
    (hn : (∫⁻ x, r x ∂μ) = 1) :
    IsProbabilityMeasure (μ.withDensity r) := by
  constructor
  rw [withDensity_apply _ MeasurableSet.univ,
      Measure.restrict_univ]
  exact hn

-- Four independent draws from a probability measure
-- again define a probability measure.

theorem sampleMeasure4_probability
    (μ : Measure X) [IsProbabilityMeasure μ] :
    IsProbabilityMeasure (sampleMeasure4 μ) := by
  unfold sampleMeasure4
  infer_instance

-- Exact four-factor Radon–Nikodym product identity.

theorem sampleMeasure4_withDensity
    (μ : Measure X) [IsProbabilityMeasure μ]
    (r : X → ENNReal)
    (hr : Measurable r) :
    sampleMeasure4 (μ.withDensity r) =
      (sampleMeasure4 μ).withDensity (density4 r) := by

  have h2 :
      Measurable
        (fun x : X × X => r x.1 * r x.2) :=
    (hr.comp measurable_fst).mul
      (hr.comp measurable_snd)

  have h3 :
      Measurable
        (fun x : X × (X × X) =>
          r x.1 * (r x.2.1 * r x.2.2)) :=
    (hr.comp measurable_fst).mul
      (h2.comp measurable_snd)

  unfold sampleMeasure4

  rw [prod_withDensity hr hr,
      prod_withDensity hr h2,
      prod_withDensity hr h3]

  rfl

-- The weighted four-event law is normalized whenever
-- its one-event density is normalized.

theorem density4_probability
    (μ : Measure X) [IsProbabilityMeasure μ]
    (r : X → ENNReal)
    (hr : Measurable r)
    (hn : (∫⁻ x, r x ∂μ) = 1) :
    IsProbabilityMeasure
      ((sampleMeasure4 μ).withDensity (density4 r)) := by

  rw [← sampleMeasure4_withDensity μ r hr]

  letI := normalized_density_probability μ r hn

  exact sampleMeasure4_probability
    (μ.withDensity r)

-- Convert the perturbed four-event expectation into
-- an integral against the original sampling measure.

theorem density4_integral_conversion
    (μ : Measure X) [IsProbabilityMeasure μ]
    (r : X → ENNReal)
    (hr : Measurable r)
    (hfinite : ∀ x, r x < ⊤)
    (q : Sample4 X → ℝ) :
    (∫ x, q x ∂sampleMeasure4 (μ.withDensity r)) =
      ∫ x, (density4 r x).toReal * q x
        ∂sampleMeasure4 μ := by

  rw [sampleMeasure4_withDensity μ r hr]

  have hf :
      ∀ᵐ x ∂sampleMeasure4 μ,
        density4 r x < ⊤ := by
    apply Filter.Eventually.of_forall
    intro x
    unfold density4
    exact ENNReal.mul_lt_top
      (hfinite x.1)
      (ENNReal.mul_lt_top
        (hfinite x.2.1)
        (ENNReal.mul_lt_top
          (hfinite x.2.2.1)
          (hfinite x.2.2.2)))

  simpa only [smul_eq_mul] using
    (integral_withDensity_eq_integral_toReal_smul
      (μ := sampleMeasure4 μ)
      (density4_measurable r hr) hf q)

end

end ChronosFinite.Perturbation
