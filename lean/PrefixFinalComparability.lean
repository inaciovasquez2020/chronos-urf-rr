import PrefixUnconditionalSeparation

open MeasureTheory Set
open scoped ENNReal

namespace ChronosFinite.Perturbation

noncomputable section

def physicalComparableObservable
    (z : PrefixEvent × PrefixEvent) : ℝ := by
  classical
  exact if physicalChronologicalBefore z.1 z.2 ∨
      physicalChronologicalBefore z.2 z.1
    then 1 else 0

def canonicalPairMeasure (e : ℝ) :
    Measure (PrefixEvent × PrefixEvent) :=
  let ν := Chronos.FourEvent.uniform.withDensity
    (affineDensity canonicalPhysicalPerturbation e)
  ν.prod ν

def canonicalComparability (e : ℝ) : ℝ :=
  ∫ z, physicalComparableObservable z
    ∂canonicalPairMeasure e

set_option maxHeartbeats 2000000 in
theorem canonical_comparability_even (e : ℝ) :
    canonicalComparability e =
      canonicalComparability (-e) := by
  classical

  let μ := Chronos.FourEvent.uniform
  let f := canonicalPhysicalPerturbation

  let R : PrefixEvent ≃ᵐ PrefixEvent :=
    { toEquiv :=
        { toFun := physicalReverseEvent
          invFun := physicalReverseEvent
          left_inv := physical_reverse_involution
          right_inv := physical_reverse_involution }
      measurable_toFun :=
        physical_reverse_uniform_preserving.measurable
      measurable_invFun :=
        physical_reverse_uniform_preserving.measurable }

  let T : (PrefixEvent × PrefixEvent) ≃ᵐ
      (PrefixEvent × PrefixEvent) :=
    R.prodCongr R

  have hT :
      MeasurePreserving T (μ.prod μ) (μ.prod μ) := by
    change MeasurePreserving
      (Prod.map physicalReverseEvent physicalReverseEvent)
      (μ.prod μ) (μ.prod μ)
    exact physical_reverse_uniform_preserving.prod
      physical_reverse_uniform_preserving

  have hodd (x : PrefixEvent) :
      f (physicalReverseEvent x) = -f x :=
    physical_odd_part_reversal physicalAveragedInfluence x

  have hdensity (t : ℝ) :
      Measurable (affineDensity f t) := by
    unfold affineDensity affineRealDensity
    exact (measurable_const.add
      (measurable_const.mul
        canonical_physical_measurable)).ennreal_ofReal

  have hreverse (t : ℝ) (x : PrefixEvent) :
      affineDensity f t (physicalReverseEvent x) =
        affineDensity f (-t) x := by
    unfold affineDensity affineRealDensity
    rw [hodd]
    congr 1
    ring

  have hobservable (z : PrefixEvent × PrefixEvent) :
      physicalComparableObservable (T z) =
        physicalComparableObservable z := by
    change physicalComparableObservable
      (physicalReverseEvent z.1,
        physicalReverseEvent z.2) =
      physicalComparableObservable z
    unfold physicalComparableObservable
    simp only [physical_reverse_chronology]
    simp only [or_comm]

  let W (t : ℝ) (z : PrefixEvent × PrefixEvent) :
      ℝ≥0∞ :=
    affineDensity f t z.1 *
      affineDensity f t z.2

  let F (t : ℝ) (z : PrefixEvent × PrefixEvent) :
      ℝ :=
    (W t z).toReal • physicalComparableObservable z

  have hweighted (t : ℝ) :
      canonicalComparability t =
        ∫ z, F t z ∂(μ.prod μ) := by
    have hm : Measurable (W t) :=
      ((hdensity t).comp measurable_fst).mul
        ((hdensity t).comp measurable_snd)

    have hfinite :
        ∀ᵐ z ∂(μ.prod μ), W t z < ∞ := by
      filter_upwards with z
      unfold W affineDensity
      exact ENNReal.mul_lt_top
        ENNReal.ofReal_lt_top ENNReal.ofReal_lt_top

    unfold canonicalComparability canonicalPairMeasure

    rw [MeasureTheory.prod_withDensity
      (hdensity t) (hdensity t)]

    exact integral_withDensity_eq_integral_toReal_smul
      hm hfinite physicalComparableObservable

  have hpoint (z : PrefixEvent × PrefixEvent) :
      F e (T z) = F (-e) z := by
    unfold F
    rw [hobservable]
    congr 1
    change
      (affineDensity f e (physicalReverseEvent z.1) *
        affineDensity f e
          (physicalReverseEvent z.2)).toReal =
      (affineDensity f (-e) z.1 *
        affineDensity f (-e) z.2).toReal
    rw [hreverse, hreverse]

  calc
    canonicalComparability e =
        ∫ z, F e z ∂(μ.prod μ) :=
      hweighted e
    _ = ∫ z, F e (T z) ∂(μ.prod μ) :=
      (hT.integral_comp T.measurableEmbedding (F e)).symm
    _ = ∫ z, F (-e) z ∂(μ.prod μ) := by
      apply integral_congr_ae
      filter_upwards with z
      exact hpoint z
    _ = canonicalComparability (-e) :=
      (hweighted (-e)).symm

theorem canonical_equal_comparability_separation :
    ∃ e : ℝ,
      0 < e ∧ e < 1 ∧
      IsProbabilityMeasure
        (perturbedPhysicalMeasure
          canonicalPhysicalPerturbation e) ∧
      IsProbabilityMeasure
        (perturbedPhysicalMeasure
          canonicalPhysicalPerturbation (-e)) ∧
      canonicalComparability e =
        canonicalComparability (-e) ∧
      perturbedPhysicalProbability
          canonicalPhysicalPerturbation e ≠
        perturbedPhysicalProbability
          canonicalPhysicalPerturbation (-e) := by
  obtain ⟨e, he, he1, hp, hm, hsep⟩ :=
    canonical_physical_unconditional_separation
  exact ⟨e, he, he1, hp, hm,
    canonical_comparability_even e, hsep⟩

end

end ChronosFinite.Perturbation
