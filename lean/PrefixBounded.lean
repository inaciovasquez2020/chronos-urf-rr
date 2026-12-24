import PrefixIntegrated

open MeasureTheory

namespace ChronosFinite.Perturbation

noncomputable section

set_option maxHeartbeats 3000000

variable {X : Type*} [MeasurableSpace X]

-- Bounded measurable functions on finite measures
-- are integrable.

theorem bounded_observable_integrable
    (μ : Measure X) [IsFiniteMeasure μ]
    (q : X → ℝ) (B : ℝ)
    (hq : AEStronglyMeasurable q μ)
    (hB : ∀ᵐ x ∂μ, ‖q x‖ ≤ B) :
    Integrable q μ := by
  have H : Integrable (fun _ : X => B) μ :=
    integrable_const B
  exact H.mono' hq hB

-- All polynomial coefficients are integrable when
-- the base observable is integrable and the four
-- perturbation functions are essentially bounded.

theorem bounded_coefficients_integrable
    (μ : Measure X)
    (q a b c d : X → ℝ)
    (M : ℝ)
    (hq : Integrable q μ)
    (ha : AEStronglyMeasurable a μ)
    (hb : AEStronglyMeasurable b μ)
    (hc : AEStronglyMeasurable c μ)
    (hd : AEStronglyMeasurable d μ)
    (hA : ∀ᵐ x ∂μ, ‖a x‖ ≤ M)
    (hB : ∀ᵐ x ∂μ, ‖b x‖ ≤ M)
    (hC : ∀ᵐ x ∂μ, ‖c x‖ ≤ M)
    (hD : ∀ᵐ x ∂μ, ‖d x‖ ≤ M) :
    Integrable (coeff1 q a b c d) μ ∧
    Integrable (coeff2 q a b c d) μ ∧
    Integrable (coeff3 q a b c d) μ ∧
    Integrable (coeff4 q a b c d) μ := by

  have qa := hq.mul_bdd ha hA
  have qb := hq.mul_bdd hb hB
  have qc := hq.mul_bdd hc hC
  have qd := hq.mul_bdd hd hD

  have qab := qa.mul_bdd hb hB
  have qac := qa.mul_bdd hc hC
  have qad := qa.mul_bdd hd hD
  have qbc := qb.mul_bdd hc hC
  have qbd := qb.mul_bdd hd hD
  have qcd := qc.mul_bdd hd hD

  have qabc := qab.mul_bdd hc hC
  have qabd := qab.mul_bdd hd hD
  have qacd := qac.mul_bdd hd hD
  have qbcd := qbc.mul_bdd hd hD

  have qabcd := qabc.mul_bdd hd hD

  refine ⟨?_, ?_, ?_, ?_⟩

  · have H := ((qa.add qb).add qc).add qd
    apply H.congr
    apply Filter.Eventually.of_forall
    intro x
    unfold coeff1 s1
    simp only [Pi.add_apply]
    ring

  · have H :=
      ((((qab.add qac).add qad).add qbc).add qbd).add qcd
    apply H.congr
    apply Filter.Eventually.of_forall
    intro x
    unfold coeff2 s2
    simp only [Pi.add_apply]
    ring

  · have H := ((qabc.add qabd).add qacd).add qbcd
    apply H.congr
    apply Filter.Eventually.of_forall
    intro x
    unfold coeff3 s3
    simp only [Pi.add_apply]
    ring

  · apply qabcd.congr
    apply Filter.Eventually.of_forall
    intro x
    unfold coeff4 s4
    ring

-- Integrated response with no separate assumptions
-- of coefficient integrability.

theorem bounded_integrated_odd_response
    (μ : Measure X) [IsFiniteMeasure μ]
    (q a b c d : X → ℝ)
    (B M e : ℝ)
    (hq : AEStronglyMeasurable q μ)
    (ha : AEStronglyMeasurable a μ)
    (hb : AEStronglyMeasurable b μ)
    (hc : AEStronglyMeasurable c μ)
    (hd : AEStronglyMeasurable d μ)
    (hQ : ∀ᵐ x ∂μ, ‖q x‖ ≤ B)
    (hA : ∀ᵐ x ∂μ, ‖a x‖ ≤ M)
    (hB : ∀ᵐ x ∂μ, ‖b x‖ ≤ M)
    (hC : ∀ᵐ x ∂μ, ‖c x‖ ≤ M)
    (hD : ∀ᵐ x ∂μ, ‖d x‖ ≤ M) :
    integratedObservable μ q a b c d e -
      integratedObservable μ q a b c d (-e) =
      2 * e * (∫ x, coeff1 q a b c d x ∂μ) +
      2 * e^3 * (∫ x, coeff3 q a b c d x ∂μ) := by

  have h0 :=
    bounded_observable_integrable μ q B hq hQ

  obtain ⟨h1, h2, h3, h4⟩ :=
    bounded_coefficients_integrable
      μ q a b c d M h0
      ha hb hc hd hA hB hC hD

  exact integrated_odd_response
    μ q a b c d e h0 h1 h2 h3 h4

end

end ChronosFinite.Perturbation
