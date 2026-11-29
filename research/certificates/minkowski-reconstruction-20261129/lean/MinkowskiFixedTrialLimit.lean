import MinkowskiExperimentLaw
import EndpointWeakLaw
import AlmostEverywhereMapping
import MinkowskiFixedTrialInterfaces

open MeasureTheory Set Filter
open scoped Topology Classical ENNReal

noncomputable section

namespace Chronos.ContinuumCertificate

attribute [local instance] signedDecoderOutput_opensMeasurable

def nonsingularSignedMatrix {k : ℕ}
    (V : AnchorVolumeData k) : SignedTargetMatrix k :=
  if (volumeGram V).det ≠ 0
  then observedSignedMatrix V
  else fun _ _ => 0

theorem nonsingularSignedMatrix_measurable (k : ℕ) :
    Measurable
      (nonsingularSignedMatrix :
        AnchorVolumeData k → SignedTargetMatrix k) := by
  let U : Set (AnchorVolumeData k) :=
    {V | (volumeGram V).det ≠ 0}
  have hU : IsOpen U :=
    (isClosed_eq
      (volumeGram_continuous k).matrix_det
      continuous_const).isOpen_compl
  have hc : ContinuousOn observedSignedMatrix U :=
    fun V hV =>
      (observedSignedMatrix_continuousAt V hV).continuousWithinAt
  exact hc.measurable_piecewise
    continuous_const.continuousOn hU.measurableSet

theorem decodeAnchorBatch_measurable (k L : ℕ) :
    Measurable
      (decodeAnchorBatch :
        AnchorBatch k L → Unit ⊕ SignedTargetMatrix k) := by
  let flags : AnchorBatch k L → Fin L → Bool :=
    fun b i =>
      if b.1 i = true ∧ (volumeGram (b.2 i)).det ≠ 0
      then true else false
  have hf : Measurable flags := by
    apply measurable_pi_lambda
    intro i
    have hc : Continuous
        (fun b : AnchorBatch k L => b.1 i) :=
      (continuous_apply i).comp continuous_fst
    have hd : Continuous
        (fun b : AnchorBatch k L =>
          (volumeGram (b.2 i)).det) :=
      ((volumeGram_continuous k).comp
        ((continuous_apply i).comp continuous_snd)).matrix_det
    exact Measurable.ite
      ((isClosed_eq hc continuous_const).measurableSet.inter
        (isClosed_eq hd continuous_const).measurableSet.compl)
      measurable_const measurable_const

  let select :
      ((Fin L → Bool) × (Fin L → SignedTargetMatrix k)) →
        Unit ⊕ SignedTargetMatrix k :=
    fun p =>
      if h : (passingIndices p.1).Nonempty then
        Sum.inr (p.2 ((passingIndices p.1).min' h))
      else Sum.inl ()

  have hs : Measurable select := by
    apply measurable_from_prod_countable_right
    intro f
    by_cases h : (passingIndices f).Nonempty
    · simp only [select, dif_pos h]
      exact measurable_inr.comp (measurable_pi_apply _)
    · simp only [select, dif_neg h]
      exact measurable_const

  have hm : Measurable
      (fun b : AnchorBatch k L =>
        (flags b, fun i => nonsingularSignedMatrix (b.2 i))) :=
    hf.prodMk (measurable_pi_lambda _ fun i =>
      (nonsingularSignedMatrix_measurable k).comp
        ((measurable_pi_apply i).comp measurable_snd))

  have he :
      (fun b : AnchorBatch k L =>
        select (flags b,
          fun i => nonsingularSignedMatrix (b.2 i))) =
      decodeAnchorBatch := by
    funext b
    have hp : passingIndices (flags b) = batchPassing b := by
      ext i
      simp [passingIndices, flags, batchPassing]
    simp only [select, hp, decodeAnchorBatch]
    split_ifs with h
    · have hd :=
        (Finset.mem_filter.mp (Finset.min'_mem _ h)).2.2
      simp [nonsingularSignedMatrix, hd]
    · rfl

  rw [← he]
  exact hs.comp hm

def batchRegular {k L : ℕ} (b : AnchorBatch k L) : Prop :=
  ∀ i, b.1 i = true → (volumeGram (b.2 i)).det ≠ 0

theorem measurableSet_batchRegular (k L : ℕ) :
    MeasurableSet {b : AnchorBatch k L | batchRegular b} := by
  have he :
      {b : AnchorBatch k L | batchRegular b} =
        ⋂ i : Fin L,
          ({b : AnchorBatch k L | b.1 i ≠ true} ∪
            {b : AnchorBatch k L |
              (volumeGram (b.2 i)).det ≠ 0}) := by
    ext b
    simp [batchRegular, imp_iff_not_or]
  rw [he]
  apply MeasurableSet.iInter
  intro i
  have hc : Continuous
      (fun b : AnchorBatch k L => b.1 i) :=
    (continuous_apply i).comp continuous_fst
  have hd : Continuous
      (fun b : AnchorBatch k L =>
        (volumeGram (b.2 i)).det) :=
    ((volumeGram_continuous k).comp
      ((continuous_apply i).comp continuous_snd)).matrix_det
  exact
    (isClosed_eq hc continuous_const).measurableSet.compl.union
      (isClosed_eq hd continuous_const).measurableSet.compl

def endpointSignedDecoder {k L m : ℕ}
    (e : Fin k ⊕ (Fin L × Fin 5) ≃ Fin m)
    (o : EndpointObservation m) :
    Unit ⊕ SignedTargetMatrix k :=
  decodeAnchorBatch (extractAnchorBatch e o)

theorem endpointSignedDecoder_measurable {k L m : ℕ}
    (e : Fin k ⊕ (Fin L × Fin 5) ≃ Fin m) :
    Measurable (endpointSignedDecoder e) :=
  (decodeAnchorBatch_measurable k L).comp
    (extractAnchorBatch_measurable e)

def minkowskiEndpointProbability (m : ℕ) :
    ProbabilityMeasure (EndpointObservation m) :=
  continuumEndpointProbability diamondProbability
    (fun z => timelikeBefore z.1 z.2)
    isOpen_timelikeBefore.measurableSet m

theorem endpointSignedDecoder_ae_continuous {k L m : ℕ}
    (e : Fin k ⊕ (Fin L × Fin 5) ≃ Fin m) :
    ∀ᵐ o ∂(minkowskiEndpointProbability m : Measure _),
      ContinuousAt (endpointSignedDecoder e) o := by

  have hreg :
      ∀ᵐ p ∂diamondExperiment k L,
        batchRegular (geometricAnchorBatch p) := by
    filter_upwards
      [diamondExperiment_ae_regular (k := k) (n := L)]
      with p hp
    intro i hi
    have hc : chronologyOnly p.1 (p.2 i) := by
      by_contra h
      simp [geometricAnchorBatch, h] at hi
    have hu : p.2 i ∈ usableFrame p.1 :=
      ⟨hp.2.1 i, hc.1, hc.2, hp.2.2 i⟩
    change (volumeGram
      (geometricAnchorVolumes (p.2 i) p.1)).det ≠ 0
    rw [volumeGram_geometric p.1 (p.2 i) hu,
      frameGram_det_ne_zero_iff]
    exact hp.2.2 i

  let O : (Fin m → EventVector) → EndpointObservation m :=
    continuumEndpointObservation diamondProbability
      (fun z => timelikeBefore z.1 z.2)

  have hm : Measurable O :=
    measurable_continuum_endpoint_observation
      (m := m) diamondProbability
      (fun z => timelikeBefore z.1 z.2)
      isOpen_timelikeBefore.measurableSet

  have hflat :
      ∀ᵐ x ∂Measure.pi (fun _ : Fin m => diamondProbability),
        batchRegular
          (geometricAnchorBatch (splitAnchorEndpoints e x)) :=
    (splitAnchorEndpoints_measurePreserving e).quasiMeasurePreserving.ae hreg

  have hg :
      ∀ᵐ o ∂(Measure.pi
        (fun _ : Fin m => diamondProbability)).map O,
        batchRegular (extractAnchorBatch e o) := by
    apply (ae_map_iff hm.aemeasurable
      ((measurableSet_batchRegular k L).preimage
        (extractAnchorBatch_measurable e))).2
    filter_upwards [hflat] with x hx
    change batchRegular (extractAnchorBatch e (O x))
    rw [show extractAnchorBatch e (O x) =
        geometricAnchorBatch (splitAnchorEndpoints e x)
      from extractAnchorBatch_diamond e x]
    exact hx

  change ∀ᵐ o ∂(Measure.pi
    (fun _ : Fin m => diamondProbability)).map O,
      ContinuousAt (endpointSignedDecoder e) o
  filter_upwards [hg] with o ho
  exact (decodeAnchorBatch_continuousAt _ ho).comp
    (extractAnchorBatch_continuous e).continuousAt

def decodedEndpointProbability {k L m : ℕ}
    (e : Fin k ⊕ (Fin L × Fin 5) ≃ Fin m)
    (μ : ProbabilityMeasure (EndpointObservation m)) :
    ProbabilityMeasure (Unit ⊕ SignedTargetMatrix k) :=
  μ.map (endpointSignedDecoder_measurable e).aemeasurable

set_option maxHeartbeats 1000000 in
theorem minkowski_fixed_trial_signed_law
    {k L m : ℕ}
    (e : Fin k ⊕ (Fin L × Fin 5) ≃ Fin m)
    (α : ℕ → Type*)
    [∀ n, Fintype (α n)] [∀ n, Nonempty (α n)]
    [∀ n, PartialOrder (α n)]
    [∀ n, MeasurableSpace (α n)]
    [∀ n, MeasurableSingletonClass (α n)]
    (hN : Tendsto (fun n => Fintype.card (α n))
      atTop atTop)
    (hpattern : ∀ r, Tendsto
      (fun n => distinctPatternDiscrepancy
        (α := α n) diamondProbability
        (fun z => timelikeBefore z.1 z.2) m r)
      atTop (𝓝 0)) :
    Tendsto
      (fun n => decodedEndpointProbability e
        (finiteEndpointProbability (α := α n) m))
      atTop
      (𝓝 (decodedEndpointProbability e
        (minkowskiEndpointProbability m))) := by
  have hlim : Tendsto
      (fun n => finiteEndpointProbability (α := α n) m)
      atTop (𝓝 (minkowskiEndpointProbability m)) :=
    joint_interval_volume_weak_convergence
      diamondProbability
      (fun z => timelikeBefore z.1 z.2)
      isOpen_timelikeBefore.measurableSet
      m α hN hpattern
  exact ae_continuous_probability_map_tendsto hlim
    (endpointSignedDecoder_measurable e)
    (endpointSignedDecoder_ae_continuous e)

theorem continuumDecoded_measure_eq_experiment {k L m : ℕ}
    (e : Fin k ⊕ (Fin L × Fin 5) ≃ Fin m) :
    (decodedEndpointProbability e
      (minkowskiEndpointProbability m) : Measure _) =
      (diamondExperiment k L).map
        (fun p => decodeAnchorBatch (geometricAnchorBatch p)) := by

  let O : (Fin m → EventVector) → EndpointObservation m :=
    continuumEndpointObservation diamondProbability
      (fun z => timelikeBefore z.1 z.2)

  have hm : Measurable O :=
    measurable_continuum_endpoint_observation
      (m := m) diamondProbability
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

  have hgeom : Measurable
      (fun p : TrialExperiment k L =>
        decodeAnchorBatch (geometricAnchorBatch p)) := by
    rw [he]
    exact (endpointSignedDecoder_measurable e).comp
      (hm.comp (joinAnchorEndpoints_measurable e))

  change ((Measure.pi
    (fun _ : Fin m => diamondProbability)).map O).map
      (endpointSignedDecoder e) = _

  rw [Measure.map_map
    (endpointSignedDecoder_measurable e) hm,
    ← (splitAnchorEndpoints_measurePreserving e).map_eq,
    Measure.map_map hgeom
      (splitAnchorEndpoints_measurable e)]

  apply congrArg
    (fun f : (Fin m → EventVector) → Unit ⊕ SignedTargetMatrix k =>
      (Measure.pi
        (fun _ : Fin m => diamondProbability)).map f)
  funext x
  exact congrArg decodeAnchorBatch (extractAnchorBatch_diamond e x)

end Chronos.ContinuumCertificate

#print axioms Chronos.ContinuumCertificate.nonsingularSignedMatrix_measurable
#print axioms Chronos.ContinuumCertificate.decodeAnchorBatch_measurable
#print axioms Chronos.ContinuumCertificate.measurableSet_batchRegular
#print axioms Chronos.ContinuumCertificate.endpointSignedDecoder_measurable
#print axioms Chronos.ContinuumCertificate.endpointSignedDecoder_ae_continuous
#print axioms Chronos.ContinuumCertificate.minkowski_fixed_trial_signed_law
#print axioms Chronos.ContinuumCertificate.continuumDecoded_measure_eq_experiment
