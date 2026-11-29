import FinitePosetInterval
import PatternConditioning
import Mathlib.Data.Fintype.CardEmbedding

open MeasureTheory Set ProbabilityTheory
open scoped ENNReal BigOperators Classical

noncomputable section

namespace Chronos.ContinuumCertificate

/-- For a uniform population, separate IID endpoint and probe blocks are
equivalently one uniform law on all labeled tuples. -/
theorem uniformVertex_sampleLaw {α : Type*} [MeasurableSpace α]
    [MeasurableSingletonClass α] [Fintype α] [Nonempty α] (m r : ℕ) :
    sampleLaw (uniformVertex : Measure α) m r = uniformOn (univ : Set (Sample α m r)) := by
  letI : IsProbabilityMeasure (uniformVertex : Measure α) := uniformVertex_probability
  have hcard : Fintype.card (Sample α m r) = Fintype.card α ^ (m + r) := by
    simp [Sample, pow_add]
  apply Measure.ext_of_singleton
  rintro ⟨x, y⟩
  rw [sampleLaw, ← singleton_prod_singleton, Measure.prod_prod,
    Measure.pi_singleton, Measure.pi_singleton, singleton_prod_singleton]
  simp only [uniformVertex, uniformOn_univ, Measure.count_singleton, one_div, Finset.prod_const,
    Finset.card_univ, Fintype.card_fin, hcard]
  rw [← pow_add, Nat.cast_pow, ENNReal.inv_pow]

def distinctSamples (α : Type*) (m r : ℕ) : Set (Sample α m r) :=
  {s | Function.Injective (samplePoint s)}

theorem distinctSamples_card {α : Type*} [Fintype α] (m r : ℕ) :
    Fintype.card (distinctSamples α m r) = (Fintype.card α).descFactorial (m + r) := by
  let e : (Sum (Fin m) (Fin r) → α) ≃ Sample α m r := Equiv.sumArrowEquivProdArrow _ _ _
  let f : distinctSamples α m r ≃ (Sum (Fin m) (Fin r) ↪ α) :=
    { toFun := fun s => ⟨samplePoint s.val, s.property⟩
      invFun := fun g => ⟨e g, by
        change Function.Injective (e.symm (e g))
        rw [e.symm_apply_apply]
        exact g.injective⟩
      left_inv := fun s => Subtype.ext (e.apply_symm_apply s.val)
      right_inv := fun g => DFunLike.ext _ _ (fun i =>
        congrFun (e.symm_apply_apply (g : Sum (Fin m) (Fin r) → α)) i) }
  rw [Fintype.card_congr f, Fintype.card_embedding_eq]
  simp

/-- Actual no-collision mass of the split product experiment. -/
theorem uniform_distinct_mass {α : Type*} [MeasurableSpace α]
    [MeasurableSingletonClass α] [Fintype α] [Nonempty α] (m r : ℕ) :
    sampleLaw (uniformVertex : Measure α) m r (distinctSamples α m r) =
      ((Fintype.card α).descFactorial (m + r) : ℝ≥0∞) /
        (Fintype.card α : ℝ≥0∞) ^ (m + r) := by
  have hcard : Fintype.card (Sample α m r) = Fintype.card α ^ (m + r) := by
    simp [Sample, pow_add]
  rw [uniformVertex_sampleLaw, uniformOn_univ,
    Measure.count_apply_finite _ (Set.toFinite (distinctSamples α m r)),
    Set.Finite.card_toFinset, distinctSamples_card, hcard, Nat.cast_pow]

/-- Conditioning the IID experiment on no collision gives precisely the
uniform measure on ordered tuples of distinct vertices. -/
theorem normalized_uniform_distinct {α : Type*} [MeasurableSpace α]
    [MeasurableSingletonClass α] [Fintype α] [Nonempty α] (m r : ℕ)
    (hmr : m + r ≤ Fintype.card α) :
    normalizedCell (sampleLaw (uniformVertex : Measure α) m r) (distinctSamples α m r) =
      uniformOn (distinctSamples α m r) := by
  let E := distinctSamples α m r
  let P := sampleLaw (uniformVertex : Measure α) m r
  have hE0 : P E ≠ 0 := by
    change sampleLaw (uniformVertex : Measure α) m r (distinctSamples α m r) ≠ 0
    rw [uniform_distinct_mass]
    apply ENNReal.div_ne_zero.2
    constructor
    · exact_mod_cast (Nat.descFactorial_pos.2 hmr).ne'
    · simp
  haveI : IsProbabilityMeasure (uniformVertex : Measure α) := uniformVertex_probability
  letI : IsProbabilityMeasure P := by
    unfold P sampleLaw
    infer_instance
  have hEtop : P E ≠ ⊤ := measure_ne_top _ _
  apply Measure.ext
  intro V hV
  change (normalizedCell P E) V = uniformOn E V
  rw [normalizedCell, Measure.smul_apply, smul_eq_mul, Measure.restrict_apply hV, inter_comm]
  have hrest : P (E ∩ V) = uniformOn E V * P E := by
    simp only [P, uniformVertex_sampleLaw]
    rw [uniformOn_inter (finite_univ : (univ : Set (Sample α m r)).Finite), univ_inter]
  rw [hrest, mul_left_comm, ENNReal.inv_mul_cancel hE0 hEtop, mul_one]

end Chronos.ContinuumCertificate

#print axioms Chronos.ContinuumCertificate.uniformVertex_sampleLaw
#print axioms Chronos.ContinuumCertificate.distinctSamples_card
#print axioms Chronos.ContinuumCertificate.uniform_distinct_mass
#print axioms Chronos.ContinuumCertificate.normalized_uniform_distinct
