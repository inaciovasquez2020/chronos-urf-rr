import PrefixDensity
import Mathlib.Tactic.Linarith

open MeasureTheory

namespace ChronosFinite.Perturbation

noncomputable section

set_option maxHeartbeats 4000000

variable {X : Type*} [MeasurableSpace X]

def affineRealDensity
    (f : X → ℝ) (e : ℝ) (x : X) : ℝ :=
  1 + e * f x

def affineDensity
    (f : X → ℝ) (e : ℝ) (x : X) : ENNReal :=
  ENNReal.ofReal (affineRealDensity f e x)

theorem affine_density_positive
    (f : X → ℝ) (e M : ℝ)
    (hM : ∀ x, |f x| ≤ M)
    (he : |e| * M < 1)
    (x : X) :
    0 < affineRealDensity f e x := by

  have h :
      |e * f x| ≤ |e| * M := by
    rw [abs_mul]
    exact mul_le_mul_of_nonneg_left
      (hM x) (abs_nonneg e)

  have hneg := neg_abs_le (e * f x)

  unfold affineRealDensity

  linarith

theorem affine_density_measurable
    (f : X → ℝ) (e : ℝ)
    (hf : Measurable f) :
    Measurable (affineDensity f e) := by

  unfold affineDensity affineRealDensity

  exact
    (measurable_const.add
      (measurable_const.mul hf)).ennreal_ofReal

theorem affine_density_finite
    (f : X → ℝ) (e : ℝ) (x : X) :
    affineDensity f e x < ⊤ := by

  unfold affineDensity
  exact ENNReal.ofReal_lt_top

theorem affine_real_integrable
    (μ : Measure X) [IsProbabilityMeasure μ]
    (f : X → ℝ) (e : ℝ)
    (hf : Integrable f μ) :
    Integrable (affineRealDensity f e) μ := by

  unfold affineRealDensity

  exact (integrable_const (1 : ℝ)).add
    (hf.const_mul e)

theorem affine_real_normalized
    (μ : Measure X) [IsProbabilityMeasure μ]
    (f : X → ℝ) (e : ℝ)
    (hf : Integrable f μ)
    (hz : (∫ x, f x ∂μ) = 0) :
    (∫ x, affineRealDensity f e x ∂μ) = 1 := by

  unfold affineRealDensity

  rw [integral_add
        (integrable_const (1 : ℝ))
        (hf.const_mul e),
      integral_const_mul, hz]

  simp

theorem affine_density_normalized
    (μ : Measure X) [IsProbabilityMeasure μ]
    (f : X → ℝ) (e M : ℝ)
    (hf : Integrable f μ)
    (hz : (∫ x, f x ∂μ) = 0)
    (hM : ∀ x, |f x| ≤ M)
    (he : |e| * M < 1) :
    (∫⁻ x, affineDensity f e x ∂μ) = 1 := by

  have hi := affine_real_integrable μ f e hf

  have hp :
      ∀ᵐ x ∂μ, 0 ≤ affineRealDensity f e x :=
    Filter.Eventually.of_forall
      (fun x =>
        (affine_density_positive f e M hM he x).le)

  unfold affineDensity

  rw [← ofReal_integral_eq_lintegral_ofReal hi hp,
      affine_real_normalized μ f e hf hz]

  simp

theorem affine_sampling_probability
    (μ : Measure X) [IsProbabilityMeasure μ]
    (f : X → ℝ) (e M : ℝ)
    (hf : Integrable f μ)
    (hz : (∫ x, f x ∂μ) = 0)
    (hM : ∀ x, |f x| ≤ M)
    (he : |e| * M < 1) :
    IsProbabilityMeasure
      (μ.withDensity (affineDensity f e)) := by

  exact normalized_density_probability
    μ (affineDensity f e)
    (affine_density_normalized μ f e M hf hz hM he)

theorem affine_four_sampling_probability
    (μ : Measure X) [IsProbabilityMeasure μ]
    (f : X → ℝ) (e M : ℝ)
    (hf : Integrable f μ)
    (hz : (∫ x, f x ∂μ) = 0)
    (hM : ∀ x, |f x| ≤ M)
    (he : |e| * M < 1) :
    IsProbabilityMeasure
      (sampleMeasure4
        (μ.withDensity (affineDensity f e))) := by

  letI := affine_sampling_probability
    μ f e M hf hz hM he

  exact sampleMeasure4_probability
    (μ.withDensity (affineDensity f e))

end

end ChronosFinite.Perturbation
