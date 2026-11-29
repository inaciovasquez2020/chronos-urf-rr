import MinkowskiExperimentLaw
import EndpointWeakLaw
import AlmostEverywhereMapping

open MeasureTheory Set Filter
open scoped Topology Classical ENNReal

noncomputable section

namespace Chronos.ContinuumCertificate

theorem extractAnchorBatch_measurable {k L m : ℕ}
    (e : Fin k ⊕ (Fin L × Fin 5) ≃ Fin m) :
    Measurable (extractAnchorBatch e) := by
  apply Measurable.prodMk
  · apply measurable_pi_lambda
    intro b
    exact ((continuous_apply b).comp
      (continuous_fst.comp
        (extractAnchorBatch_continuous e))).measurable
  · apply measurable_pi_lambda
    intro b
    apply Measurable.prodMk
    · apply measurable_pi_lambda
      intro i
      apply measurable_pi_lambda
      intro j
      exact (readEndpointVolume_continuous
        (e (Sum.inr (b,i)))
        (e (Sum.inr (b,j)))).measurable
    · apply measurable_pi_lambda
      intro i
      apply measurable_pi_lambda
      intro j
      exact (readEndpointVolume_continuous
        (e (Sum.inr (b,i)))
        (e (Sum.inl j))).measurable

theorem signedDecoderOutput_opensMeasurable (k : ℕ) :
    OpensMeasurableSpace (Unit ⊕ SignedTargetMatrix k) := by
  apply opensMeasurableSpace_iff_forall_measurableSet.mpr
  intro s hs
  obtain ⟨hl, hr⟩ := isOpen_sum_iff.mp hs
  exact measurableSet_sum_iff.mpr
    ⟨hl.measurableSet, hr.measurableSet⟩

end Chronos.ContinuumCertificate

#print axioms Chronos.ContinuumCertificate.extractAnchorBatch_measurable
#print axioms Chronos.ContinuumCertificate.signedDecoderOutput_opensMeasurable
