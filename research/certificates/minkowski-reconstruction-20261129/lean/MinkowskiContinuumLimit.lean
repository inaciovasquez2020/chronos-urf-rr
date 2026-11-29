import MinkowskiFixedTrialLimit
import Mathlib.Logic.Equiv.Fin.Basic

open MeasureTheory Set Filter
open scoped Topology Classical ENNReal

noncomputable section

namespace Chronos.ContinuumCertificate

attribute [local instance] signedDecoderOutput_opensMeasurable

def anchorEndpointEquiv (k L : ℕ) :
    Fin k ⊕ (Fin L × Fin 5) ≃ Fin (k + L * 5) :=
  (Equiv.sumCongr (Equiv.refl (Fin k))
    finProdFinEquiv).trans finSumFinEquiv

def trueSignedTarget {k : ℕ}
    (x : Fin k → EventVector) :
    Unit ⊕ SignedTargetMatrix k :=
  Sum.inr (fun i j => signedInterval (x i) (x j))

theorem trueSignedTarget_measurable (k : ℕ) :
    Measurable
      (trueSignedTarget :
        (Fin k → EventVector) → Unit ⊕ SignedTargetMatrix k) := by
  apply measurable_inr.comp
  apply measurable_pi_lambda
  intro i
  apply measurable_pi_lambda
  intro j
  have hc : Continuous
      (fun x : Fin k → EventVector =>
        signedInterval (x i) (x j)) := by
    unfold signedInterval lorentzPair
    simp only [Pi.sub_apply]
    fun_prop
  exact hc.measurable

def trueSignedProbability (k : ℕ) :
    ProbabilityMeasure (Unit ⊕ SignedTargetMatrix k) :=
  let P : ProbabilityMeasure (Fin k → EventVector) :=
    ⟨diamondTargetLaw k, inferInstance⟩
  P.map (trueSignedTarget_measurable k).aemeasurable

def continuumSignedTrialProbability (k L : ℕ) :
    ProbabilityMeasure (Unit ⊕ SignedTargetMatrix k) :=
  decodedEndpointProbability (anchorEndpointEquiv k L)
    (minkowskiEndpointProbability (k + L * 5))

theorem geometricBatchDecoder_measurable (k L : ℕ) :
    Measurable
      (fun p : TrialExperiment k L =>
        decodeAnchorBatch (geometricAnchorBatch p)) := by
  let e := anchorEndpointEquiv k L
  let O : (Fin (k + L * 5) → EventVector) →
      EndpointObservation (k + L * 5) :=
    continuumEndpointObservation diamondProbability
      (fun z => timelikeBefore z.1 z.2)
  have hm : Measurable O :=
    measurable_continuum_endpoint_observation
      diamondProbability
      (fun z => timelikeBefore z.1 z.2)
      isOpen_timelikeBefore.measurableSet
  have he :
      (fun p : TrialExperiment k L =>
        decodeAnchorBatch (geometricAnchorBatch p)) =
      endpointSignedDecoder e ∘ O ∘ joinAnchorEndpoints e := by
    funext p
    change decodeAnchorBatch (geometricAnchorBatch p) =
      decodeAnchorBatch
        (extractAnchorBatch e (O (joinAnchorEndpoints e p)))
    rw [show extractAnchorBatch e (O (joinAnchorEndpoints e p)) =
        geometricAnchorBatch
          (splitAnchorEndpoints e (joinAnchorEndpoints e p))
      from extractAnchorBatch_diamond e _]
    rw [split_join_anchor_endpoints]
  rw [he]
  exact (endpointSignedDecoder_measurable e).comp
    (hm.comp (joinAnchorEndpoints_measurable e))

theorem trueSignedExperiment_map (k L : ℕ) :
    (diamondExperiment k L).map
        (fun p => trueSignedTarget p.1) =
      (trueSignedProbability k : Measure _) := by
  letI : IsProbabilityMeasure (diamondTrials L) := by
    unfold diamondTrials
    infer_instance
  have hf : MeasurePreserving
      (Prod.fst : TrialExperiment k L → (Fin k → EventVector))
      (diamondExperiment k L) (diamondTargetLaw k) :=
    measurePreserving_fst
  change (diamondExperiment k L).map
      (trueSignedTarget ∘ Prod.fst) =
    (diamondTargetLaw k).map trueSignedTarget
  rw [← Measure.map_map
    (trueSignedTarget_measurable k) measurable_fst,
    hf.map_eq]

theorem continuumSignedTrial_mass_le (k L : ℕ)
    (C : Set (Unit ⊕ SignedTargetMatrix k))
    (hC : MeasurableSet C) :
    (continuumSignedTrialProbability k L : Measure _) C ≤
      (trueSignedProbability k : Measure _) C +
        diamondExperiment k L (noUsableTrialJoint k L) := by

  let P := diamondExperiment k L

  let f : TrialExperiment k L → Unit ⊕ SignedTargetMatrix k :=
    fun p => decodeAnchorBatch (geometricAnchorBatch p)

  let g : TrialExperiment k L → Unit ⊕ SignedTargetMatrix k :=
    fun p => trueSignedTarget p.1

  have hf : Measurable f :=
    geometricBatchDecoder_measurable k L

  have hg : Measurable g :=
    (trueSignedTarget_measurable k).comp measurable_fst

  have hmap :
      (continuumSignedTrialProbability k L : Measure _) =
        P.map f :=
    continuumDecoded_measure_eq_experiment
      (anchorEndpointEquiv k L)

  have htrue :
      P.map g = (trueSignedProbability k : Measure _) :=
    trueSignedExperiment_map k L

  have hle :
      P (f ⁻¹' C) ≤
        P (g ⁻¹' C ∪ noUsableTrialJoint k L) := by
    apply measure_mono_ae
    filter_upwards
      [diamondExperiment_ae_decode_batch (k := k) (n := L)]
      with p hp
    intro h
    by_cases hn : p ∈ noUsableTrialJoint k L
    · exact Or.inr hn
    · apply Or.inl
      change g p ∈ C
      change f p ∈ C at h
      have he : f p = g p := by
        simpa [f, g, trueSignedTarget, hn] using hp
      rwa [← he]

  rw [hmap, ← htrue,
    Measure.map_apply hf hC,
    Measure.map_apply hg hC]
  exact hle.trans (measure_union_le _ _)

theorem continuumSignedTrial_tendsto_true (k : ℕ) :
    Tendsto (continuumSignedTrialProbability k)
      atTop (𝓝 (trueSignedProbability k)) := by
  apply MeasureTheory.tendsto_of_forall_isClosed_limsup_le'
  intro C hC
  have ht : Tendsto
      (fun L : ℕ =>
        (trueSignedProbability k : Measure _) C +
          diamondExperiment k L (noUsableTrialJoint k L))
      atTop
      (𝓝 ((trueSignedProbability k : Measure _) C)) := by
    simpa only [add_zero] using
      (tendsto_const_nhds.add
        (noUsableTrialJoint_tendsto_zero k))

  calc
    limsup
        (fun L =>
          (continuumSignedTrialProbability k L : Measure _) C)
        atTop
      ≤ limsup
        (fun L =>
          (trueSignedProbability k : Measure _) C +
            diamondExperiment k L (noUsableTrialJoint k L))
        atTop :=
          limsup_le_limsup
            (Eventually.of_forall fun L =>
              continuumSignedTrial_mass_le k L C
                hC.measurableSet)
            (by isBoundedDefault)
            (by isBoundedDefault)
    _ = (trueSignedProbability k : Measure _) C :=
      ht.limsup_eq

end Chronos.ContinuumCertificate

#print axioms Chronos.ContinuumCertificate.trueSignedTarget_measurable
#print axioms Chronos.ContinuumCertificate.geometricBatchDecoder_measurable
#print axioms Chronos.ContinuumCertificate.trueSignedExperiment_map
#print axioms Chronos.ContinuumCertificate.continuumSignedTrial_mass_le
#print axioms Chronos.ContinuumCertificate.continuumSignedTrial_tendsto_true
