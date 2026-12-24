import PrefixPolynomial
import Mathlib.MeasureTheory.Integral.Bochner.Basic

open MeasureTheory

namespace ChronosFinite.Perturbation

noncomputable section

set_option maxHeartbeats 2000000

variable {X : Type*} [MeasurableSpace X]

def coeff1 (q a b c d : X → ℝ) (x : X) : ℝ :=
  q x * s1 (a x) (b x) (c x) (d x)

def coeff2 (q a b c d : X → ℝ) (x : X) : ℝ :=
  q x * s2 (a x) (b x) (c x) (d x)

def coeff3 (q a b c d : X → ℝ) (x : X) : ℝ :=
  q x * s3 (a x) (b x) (c x) (d x)

def coeff4 (q a b c d : X → ℝ) (x : X) : ℝ :=
  q x * s4 (a x) (b x) (c x) (d x)

def weightedObservable
    (q a b c d : X → ℝ) (e : ℝ) (x : X) : ℝ :=
  q x * weight e (a x) (b x) (c x) (d x)

def integratedObservable
    (μ : Measure X)
    (q a b c d : X → ℝ) (e : ℝ) : ℝ :=
  ∫ x, weightedObservable q a b c d e x ∂μ

-- 1. Exact pointwise coefficient representation.
theorem weighted_coefficients
    (q a b c d : X → ℝ) (e : ℝ) (x : X) :
    weightedObservable q a b c d e x =
      q x +
      e * coeff1 q a b c d x +
      e^2 * coeff2 q a b c d x +
      e^3 * coeff3 q a b c d x +
      e^4 * coeff4 q a b c d x := by
  exact observable_weight_expansion
    (q x) e (a x) (b x) (c x) (d x)

-- 2. Integrability of the actual weighted observable.
theorem weightedObservable_integrable
    (μ : Measure X)
    (q a b c d : X → ℝ) (e : ℝ)
    (h0 : Integrable q μ)
    (h1 : Integrable (coeff1 q a b c d) μ)
    (h2 : Integrable (coeff2 q a b c d) μ)
    (h3 : Integrable (coeff3 q a b c d) μ)
    (h4 : Integrable (coeff4 q a b c d) μ) :
    Integrable (weightedObservable q a b c d e) μ := by
  have H :=
    (((h0.add (h1.const_mul e)).add
      (h2.const_mul (e^2))).add
      (h3.const_mul (e^3))).add
      (h4.const_mul (e^4))
  apply H.congr
  exact Filter.Eventually.of_forall
    (fun x => (weighted_coefficients q a b c d e x).symm)

-- 3. Exact integrated polynomial expansion.
theorem integrated_expansion
    (μ : Measure X)
    (q a b c d : X → ℝ) (e : ℝ)
    (h0 : Integrable q μ)
    (h1 : Integrable (coeff1 q a b c d) μ)
    (h2 : Integrable (coeff2 q a b c d) μ)
    (h3 : Integrable (coeff3 q a b c d) μ)
    (h4 : Integrable (coeff4 q a b c d) μ) :
    integratedObservable μ q a b c d e =
      (∫ x, q x ∂μ) +
      e * (∫ x, coeff1 q a b c d x ∂μ) +
      e^2 * (∫ x, coeff2 q a b c d x ∂μ) +
      e^3 * (∫ x, coeff3 q a b c d x ∂μ) +
      e^4 * (∫ x, coeff4 q a b c d x ∂μ) := by
  have H1 := h1.const_mul e
  have H2 := h2.const_mul (e^2)
  have H3 := h3.const_mul (e^3)
  have H4 := h4.const_mul (e^4)
  have H01 := h0.add H1
  have H012 := H01.add H2
  have H0123 := H012.add H3
  unfold integratedObservable
  calc
    (∫ x, weightedObservable q a b c d e x ∂μ) =
        ∫ x,
          q x +
          e * coeff1 q a b c d x +
          e^2 * coeff2 q a b c d x +
          e^3 * coeff3 q a b c d x +
          e^4 * coeff4 q a b c d x ∂μ := by
            apply integral_congr_ae
            exact Filter.Eventually.of_forall
              (weighted_coefficients q a b c d e)
    _ = _ := by
      have E4 := integral_add H0123 H4
      have E3 := integral_add H012 H3
      have E2 := integral_add H01 H2
      have E1 := integral_add h0 H1
      simp only [Pi.add_apply] at E4 E3 E2 E1
      rw [E4, E3, E2, E1]
      simp only [integral_const_mul]

-- 4. Recovery of the unperturbed observable.
theorem integrated_at_zero
    (μ : Measure X)
    (q a b c d : X → ℝ) :
    integratedObservable μ q a b c d 0 =
      ∫ x, q x ∂μ := by
  unfold integratedObservable
  apply integral_congr_ae
  apply Filter.Eventually.of_forall
  intro x
  unfold weightedObservable
  rw [weight_at_zero, mul_one]

-- 5. Exact integrated odd response.
theorem integrated_odd_response
    (μ : Measure X)
    (q a b c d : X → ℝ) (e : ℝ)
    (h0 : Integrable q μ)
    (h1 : Integrable (coeff1 q a b c d) μ)
    (h2 : Integrable (coeff2 q a b c d) μ)
    (h3 : Integrable (coeff3 q a b c d) μ)
    (h4 : Integrable (coeff4 q a b c d) μ) :
    integratedObservable μ q a b c d e -
      integratedObservable μ q a b c d (-e) =
      2 * e * (∫ x, coeff1 q a b c d x ∂μ) +
      2 * e^3 * (∫ x, coeff3 q a b c d x ∂μ) := by
  rw [integrated_expansion μ q a b c d e
        h0 h1 h2 h3 h4,
      integrated_expansion μ q a b c d (-e)
        h0 h1 h2 h3 h4]
  ring

-- 6. Exact integrated first-order remainder.
theorem integrated_first_order_remainder
    (μ : Measure X)
    (q a b c d : X → ℝ) (e : ℝ)
    (h0 : Integrable q μ)
    (h1 : Integrable (coeff1 q a b c d) μ)
    (h2 : Integrable (coeff2 q a b c d) μ)
    (h3 : Integrable (coeff3 q a b c d) μ)
    (h4 : Integrable (coeff4 q a b c d) μ) :
    integratedObservable μ q a b c d e -
      integratedObservable μ q a b c d 0 -
      e * (∫ x, coeff1 q a b c d x ∂μ) =
    e^2 *
      ((∫ x, coeff2 q a b c d x ∂μ) +
       e * (∫ x, coeff3 q a b c d x ∂μ) +
       e^2 * (∫ x, coeff4 q a b c d x ∂μ)) := by
  rw [integrated_expansion μ q a b c d e
        h0 h1 h2 h3 h4,
      integrated_at_zero]
  ring

end

end ChronosFinite.Perturbation
