import MeasureLifting
import PosetIntervalRecovery

open MeasureTheory Set
open scoped ENNReal BigOperators

noncomputable section

namespace Chronos.ContinuumCertificate

/-- Conditioning a probability law on a positive-mass event changes any finite
pattern law in TV by at most the probability of the excluded event. -/
theorem finite_pattern_conditioning_tv {α ι : Type*}
    [MeasurableSpace α] [Fintype ι]
    (μ : Measure α) [IsProbabilityMeasure μ] (E : Set α)
    (hE : MeasurableSet E) (hpos : μ E ≠ 0)
    (A : ι → Set α) (hm : ∀ i, MeasurableSet (A i))
    (hd : Pairwise (fun i j => Disjoint (A i) (A j)))
    (hu : (⋃ i, A i) = univ) :
    (∑ i, |(μ (A i)).toReal - (normalizedCell μ E (A i)).toReal|) / 2 ≤
      (μ Eᶜ).toReal := by
  let Q := normalizedCell μ E
  let R := μ.restrict Eᶜ
  have hQ : Q univ = 1 := by simp [Q, normalized_cell_total, hpos]
  have hR : R univ = μ Eᶜ := Measure.restrict_apply_univ Eᶜ
  have hmix : (μ E) • Q + R = μ := by
    rw [show (μ E) • Q = μ.restrict E from normalized_cell_restore μ E]
    exact Measure.restrict_add_restrict_compl hE
  have hreal (V : Set α) :
      (μ V).toReal = (μ E).toReal * (Q V).toReal + (R V).toReal := by
    have h := congrArg (fun ξ : Measure α => ξ V) hmix
    change ((μ E) • Q + R) V = μ V at h
    rw [Measure.add_apply, Measure.smul_apply, smul_eq_mul] at h
    rw [← h, ENNReal.toReal_add (ENNReal.mul_ne_top (measure_ne_top μ E)
        (measure_ne_top Q V)) (measure_ne_top R V), ENNReal.toReal_mul]
  have hunit : (μ E).toReal + (μ Eᶜ).toReal = 1 := by
    have h := hreal (univ : Set α)
    rwa [measure_univ, ENNReal.toReal_one, hQ, ENNReal.toReal_one, mul_one, hR, eq_comm] at h
  have hsumQ : (∑ i, (Q (A i)).toReal) = 1 := by
    rw [← ENNReal.toReal_sum (fun i _ => measure_ne_top Q (A i)),
        partition_mass_sum Q A hm hd hu, hQ, ENNReal.toReal_one]
  have hsumR : (∑ i, (R (A i)).toReal) = (μ Eᶜ).toReal := by
    rw [← ENNReal.toReal_sum (fun i _ => measure_ne_top R (A i)),
        partition_mass_sum R A hm hd hu, hR]
  have hpoint (i : ι) :
      |(μ (A i)).toReal - (Q (A i)).toReal| ≤
        (R (A i)).toReal + (μ Eᶜ).toReal * (Q (A i)).toReal := by
    rw [hreal]
    have hrewrite :
      (μ E).toReal * (Q (A i)).toReal + (R (A i)).toReal - (Q (A i)).toReal =
        (R (A i)).toReal - (μ Eᶜ).toReal * (Q (A i)).toReal := by
      rw [show (μ E).toReal = 1 - (μ Eᶜ).toReal by linarith]
      ring
    rw [hrewrite, abs_le]
    constructor <;> linarith only [ENNReal.toReal_nonneg (a := R (A i)),
      mul_nonneg (ENNReal.toReal_nonneg (a := μ Eᶜ)) (ENNReal.toReal_nonneg (a := Q (A i)))]
  apply (div_le_iff₀ (by norm_num : (0 : ℝ) < 2)).2
  calc
    _ ≤ ∑ i, ((R (A i)).toReal + (μ Eᶜ).toReal * (Q (A i)).toReal) :=
      Finset.sum_le_sum (fun i _ => hpoint i)
    _ = _ := by rw [Finset.sum_add_distrib, ← Finset.mul_sum, hsumR, hsumQ, mul_one]; ring

/-- Both sample spaces in the conditioning step are the actual endpoint/probe
product space. Here E is pairwise distinctness of all sampled vertices. -/
theorem order_pattern_distinct_conditioning_tv {α : Type*}
    [MeasurableSpace α] [MeasurableSingletonClass α] [Fintype α]
    (μ : Measure α) [IsProbabilityMeasure μ]
    (R : α × α → Prop) (m r : ℕ)
    (hpos : sampleLaw μ m r {s | Function.Injective (samplePoint s)} ≠ 0) :
    let E : Set (Sample α m r) := {s | Function.Injective (samplePoint s)}
    let P := sampleLaw μ m r
    (∑ i : OrderPattern m r,
      |(P {s | orderPattern R s = i}).toReal -
        (normalizedCell P E {s | orderPattern R s = i}).toReal|) / 2 ≤
      (P Eᶜ).toReal := by
  classical
  dsimp only
  letI : IsProbabilityMeasure (sampleLaw μ m r) := by
    unfold sampleLaw
    infer_instance
  let A (i : OrderPattern m r) : Set (Sample α m r) := {x | orderPattern R x = i}
  apply finite_pattern_conditioning_tv (sampleLaw μ m r) _ (Set.toFinite _).measurableSet hpos A
  · intro i
    exact (orderPattern_measurable R (Set.toFinite _).measurableSet) (measurableSet_singleton i)
  · intro i j hij
    exact Set.disjoint_left.2 (fun _ hx hy => hij (hx.symm.trans hy))
  · ext x
    simp [A]

end Chronos.ContinuumCertificate

#print axioms Chronos.ContinuumCertificate.finite_pattern_conditioning_tv
#print axioms Chronos.ContinuumCertificate.order_pattern_distinct_conditioning_tv
