/-! Continuum recovery via actual measurable error sets and product measure.
    Candidate; compilation and dependency audit are required. Include after the
    existing continuum modules, with Mathlib.MeasureTheory.Measure.WithDensity
    imported at the top of the combined file. -/

open MeasureTheory Set
open scoped ENNReal

namespace Chronos.CosmologyBridge.Continuum

section ProductRisk
open scoped Classical
variable {A B : Type*} [MeasurableSpace A] [MeasurableSpace B]

/-- D is the measurable visible decision region for predicting comparable.
    C and N are the full-space comparable and noncomparable regions. -/
def decoderError (C N : Set (A × B)) (D : Set A) : Set (A × B) :=
  (Prod.fst ⁻¹' D ∩ N) ∪ ((Prod.fst ⁻¹' D)ᶜ ∩ C)

theorem measurableSet_decoderError {C N : Set (A × B)} {D : Set A}
    (hC : MeasurableSet C) (hN : MeasurableSet N) (hD : MeasurableSet D) :
    MeasurableSet (decoderError C N D) := by
  have hp : MeasurableSet (Prod.fst ⁻¹' D : Set (A × B)) := measurable_fst hD
  exact (hp.inter hN).union (hp.compl.inter hC)

theorem decoderError_section (C N : Set (A × B)) (D : Set A) (x : A) :
    Prod.mk x ⁻¹' decoderError C N D =
      if x ∈ D then Prod.mk x ⁻¹' N else Prod.mk x ⁻¹' C := by
  classical
  by_cases hx : x ∈ D <;> ext y <;> simp [decoderError, hx]

noncomputable def optimalVisibleRegion (ν : Measure B) (C N : Set (A × B)) : Set A :=
  {x | ν (Prod.mk x ⁻¹' N) ≤ ν (Prod.mk x ⁻¹' C)}

theorem measurableSet_optimalVisibleRegion (ν : Measure B) [SFinite ν]
    {C N : Set (A × B)} (hC : MeasurableSet C) (hN : MeasurableSet N) :
    MeasurableSet (optimalVisibleRegion ν C N) := by
  exact measurableSet_le (measurable_measure_prodMk_left hN)
    (measurable_measure_prodMk_left hC)

/-- Actual error measure, including the exact conditional section masses. -/
theorem decoderError_prod_measure (μ : Measure A) (ν : Measure B) [SFinite ν]
    {C N : Set (A × B)} {D : Set A}
    (hC : MeasurableSet C) (hN : MeasurableSet N) (hD : MeasurableSet D) :
    μ.prod ν (decoderError C N D) =
      ∫⁻ x, (if x ∈ D then ν (Prod.mk x ⁻¹' N) else ν (Prod.mk x ⁻¹' C)) ∂μ := by
  classical
  rw [Measure.prod_apply (measurableSet_decoderError hC hN hD)]
  apply lintegral_congr
  intro x
  rw [decoderError_section]
  split <;> rfl

/-- The exact optimal error over measurable visible-only classifiers.
    No conditional probability, finite-support approximation, or integration
    equality is assumed. Works even for unequal section volumes. -/
theorem integrated_visible_bayes (μ : Measure A) (ν : Measure B) [SFinite ν]
    {C N : Set (A × B)} (hC : MeasurableSet C) (hN : MeasurableSet N) :
    IsLeast {r : ℝ≥0∞ | ∃ D : Set A, MeasurableSet D ∧
      μ.prod ν (decoderError C N D) = r}
      (∫⁻ x, min (ν (Prod.mk x ⁻¹' C)) (ν (Prod.mk x ⁻¹' N)) ∂μ) := by
  classical
  refine ⟨⟨optimalVisibleRegion ν C N, measurableSet_optimalVisibleRegion ν hC hN, ?_⟩, ?_⟩
  · rw [decoderError_prod_measure μ ν hC hN (measurableSet_optimalVisibleRegion ν hC hN)]
    apply lintegral_congr
    intro x
    by_cases h : ν (Prod.mk x ⁻¹' N) ≤ ν (Prod.mk x ⁻¹' C)
    · have hx : x ∈ optimalVisibleRegion ν C N := h
      rw [if_pos hx, min_eq_right h]
    · have hx : x ∉ optimalVisibleRegion ν C N := h
      rw [if_neg hx, min_eq_left (le_of_not_ge h)]
  · rintro r ⟨D,hD,rfl⟩
    rw [decoderError_prod_measure μ ν hC hN hD]
    apply lintegral_mono
    intro x
    dsimp only
    by_cases hx : x ∈ D
    · rw [if_pos hx]
      exact min_le_right _ _
    · rw [if_neg hx]
      exact min_le_left _ _

/-- Scaling and restricting to the actual event-pair support. -/
theorem integrated_restricted_bayes (μ : Measure A) (ν : Measure B) [SFinite ν]
    (H C N : Set (A × B)) (hC : MeasurableSet C) (hN : MeasurableSet N)
    (hCH : C ⊆ H) (hNH : N ⊆ H) (k : ℝ≥0∞) :
    IsLeast {r : ℝ≥0∞ | ∃ D : Set A, MeasurableSet D ∧
      (k • (μ.prod ν).restrict H) (decoderError C N D) = r}
      (k * ∫⁻ x, min (ν (Prod.mk x ⁻¹' C)) (ν (Prod.mk x ⁻¹' N)) ∂μ) := by
  have heq (D : Set A) (hD : MeasurableSet D) :
      (k • (μ.prod ν).restrict H) (decoderError C N D) =
        k * μ.prod ν (decoderError C N D) := by
    have hs : decoderError C N D ⊆ H := by
      intro z hz
      rcases hz with hz | hz
      · exact hNH hz.2
      · exact hCH hz.2
    rw [Measure.smul_apply, smul_eq_mul,
      Measure.restrict_apply (measurableSet_decoderError hC hN hD), Set.inter_eq_left.mpr hs]
  obtain ⟨⟨D,hD,hmin⟩,hlower⟩ := integrated_visible_bayes μ ν hC hN
  refine ⟨⟨D,hD, ?_⟩, ?_⟩
  · rw [heq D hD, hmin]
  · rintro r ⟨D',hD',rfl⟩
    rw [heq D' hD']
    exact mul_le_mul_left' (hlower ⟨D',hD',rfl⟩) k

end ProductRisk

/-! Concrete common-lift expanding-circle model. Coordinates are already
    dimensionless; the geometric reduction from the original metric is a
    separate obligation. The law below is the actual weighted volume law in
    those coordinates, not a postulated conditional law. -/

abbrev VisibleEvent := ℝ × ℝ × ℝ × ℝ
abbrev VisibleEventPair := VisibleEvent × VisibleEvent
abbrev HiddenEventPair := ℝ × ℝ
abbrev FullEventPair := VisibleEventPair × HiddenEventPair

def visibleNormSq (v : VisibleEvent) : ℝ := v.2.1^2 + v.2.2.1^2 + v.2.2.2^2

def visibleDiffSq (v w : VisibleEvent) : ℝ :=
  (v.2.1-w.2.1)^2 + (v.2.2.1-w.2.2.1)^2 + (v.2.2.2-w.2.2.2)^2

def pairSupport : Set FullEventPair :=
  {z | |z.1.1.1| ≤ 1} ∩
  {z | visibleNormSq z.1.1 + z.2.1^2 ≤ (1-|z.1.1.1|)^2} ∩
  {z | |z.1.2.1| ≤ 1} ∩
  {z | visibleNormSq z.1.2 + z.2.2^2 ≤ (1-|z.1.2.1|)^2}

def pairCausal : Set FullEventPair :=
  {z | visibleDiffSq z.1.1 z.1.2 + (z.2.1-z.2.2)^2 ≤ (z.1.1.1-z.1.2.1)^2}

theorem measurableSet_pairSupport : MeasurableSet pairSupport := by
  unfold pairSupport visibleNormSq
  exact (((measurableSet_le (by fun_prop) measurable_const).inter
    (measurableSet_le (by fun_prop) (by fun_prop))).inter
    (measurableSet_le (by fun_prop) measurable_const)).inter
    (measurableSet_le (by fun_prop) (by fun_prop))

theorem measurableSet_pairCausal : MeasurableSet pairCausal := by
  unfold pairCausal visibleDiffSq
  exact measurableSet_le (by fun_prop) (by fun_prop)

noncomputable def visibleWeight (e : ℝ) (v : VisibleEventPair) : ℝ≥0∞ :=
  ENNReal.ofReal (((1-e*v.1.1)^5)⁻¹ * ((1-e*v.2.1)^5)⁻¹)

noncomputable def weightedVisibleVolume (e : ℝ) : Measure VisibleEventPair :=
  (volume : Measure VisibleEventPair).withDensity (visibleWeight e)

noncomputable def hiddenVolume : Measure HiddenEventPair :=
  (volume : Measure ℝ).prod volume

noncomputable def fullPairBase (e : ℝ) : Measure FullEventPair :=
  (weightedVisibleVolume e).prod hiddenVolume

noncomputable def fullPairLaw (e : ℝ) : Measure FullEventPair :=
  (fullPairBase e pairSupport)⁻¹ • (fullPairBase e).restrict pairSupport

/-- This theorem records the nondegeneracy obligations explicitly. -/
theorem fullPairLaw_univ (e : ℝ) (h0 : fullPairBase e pairSupport ≠ 0)
    (ht : fullPairBase e pairSupport ≠ ∞) : fullPairLaw e univ = 1 := by
  rw [fullPairLaw, Measure.smul_apply, smul_eq_mul,
    Measure.restrict_apply MeasurableSet.univ, Set.univ_inter]
  exact ENNReal.inv_mul_cancel h0 ht

/-- Exact optimal measurable visible-only recovery under the concrete
    dimensionless weighted full-space law. The displayed integral is over
    actual hidden sections of the full comparable/noncomparable sets. -/
theorem fullPairLaw_integrated_bayes (e : ℝ) :
    IsLeast {r : ℝ≥0∞ | ∃ D : Set VisibleEventPair, MeasurableSet D ∧
      fullPairLaw e (decoderError (pairSupport ∩ pairCausal)
        (pairSupport \ pairCausal) D) = r}
      ((fullPairBase e pairSupport)⁻¹ * ∫⁻ v,
        min (hiddenVolume (Prod.mk v ⁻¹' (pairSupport ∩ pairCausal)))
          (hiddenVolume (Prod.mk v ⁻¹' (pairSupport \ pairCausal)))
        ∂weightedVisibleVolume e) := by
  letI : SFinite hiddenVolume := by unfold hiddenVolume; infer_instance
  exact integrated_restricted_bayes (weightedVisibleVolume e) hiddenVolume
    pairSupport (pairSupport ∩ pairCausal) (pairSupport \ pairCausal)
    (measurableSet_pairSupport.inter measurableSet_pairCausal)
    (measurableSet_pairSupport.diff measurableSet_pairCausal)
    inter_subset_left diff_subset (fullPairBase e pairSupport)⁻¹

#print axioms measurableSet_decoderError
#print axioms decoderError_section
#print axioms measurableSet_optimalVisibleRegion
#print axioms decoderError_prod_measure
#print axioms integrated_visible_bayes
#print axioms integrated_restricted_bayes
#print axioms measurableSet_pairSupport
#print axioms measurableSet_pairCausal
#print axioms fullPairLaw_univ
#print axioms fullPairLaw_integrated_bayes

end Chronos.CosmologyBridge.Continuum
