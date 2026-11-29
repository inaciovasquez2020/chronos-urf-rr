import NormalizedPosetInterval
import UniformDistinctSampling

open MeasureTheory Set ProbabilityTheory
open scoped ENNReal BigOperators

noncomputable section

namespace Chronos.ContinuumCertificate

def massTV {ι : Type*} [Fintype ι] (p q : ι → ℝ) : ℝ :=
  (∑ i, |p i - q i|) / 2

theorem massTV_triangle {ι : Type*} [Fintype ι] (p q u : ι → ℝ) :
    massTV p u ≤ massTV p q + massTV q u := by
  unfold massTV
  rw [← add_div, ← Finset.sum_add_distrib]
  exact div_le_div_of_nonneg_right
    (Finset.sum_le_sum (fun i _ => abs_sub_le (p i) (q i) (u i))) (by norm_num)

def samplePatternMass {α : Type*} [MeasurableSpace α] {m r : ℕ}
    (P : Measure (Sample α m r)) (R : α × α → Prop) (i : OrderPattern m r) : ℝ :=
  (P {s | orderPattern R s = i}).toReal

set_option maxHeartbeats 1000000 in
/-- The quantitative normalized IID endpoint coupling with its discrepancy
expressed in terms of the uniform distinct-tuple order experiment and the
finite population's exact no-collision mass. -/
theorem finite_poset_distinct_pattern_interval_bound {α β : Type*}
    [MeasurableSpace α] [MeasurableSingletonClass α] [Fintype α] [Nonempty α]
    [PartialOrder α] [MeasurableSpace β] (ζ : Measure β) [IsProbabilityMeasure ζ]
    (S : β × β → Prop) (hS : MeasurableSet {z | S z})
    (hN : 2 < Fintype.card α) (m r : ℕ) (hr : 0 < r)
    (hmr : m + r ≤ Fintype.card α) (t : ℝ) (ht : 0 < t) :
    let N := Fintype.card α
    let R := fun q : α × α => q.1 < q.2
    let P := sampleLaw uniformVertex m r
    let Q := sampleLaw ζ m r
    let U := uniformOn (distinctSamples α m r)
    let δ := massTV (samplePatternMass U R) (samplePatternMass Q S)
    let c := 1 - ((N.descFactorial (m + r) : ℝ) / (N : ℝ) ^ (m + r))
    ∃ Γ : Measure (Sample α m r × Sample β m r),
      Measure.map Prod.fst Γ = P ∧ Measure.map Prod.snd Γ = Q ∧
      Γ {w | orderPattern R w.1 ≠ orderPattern S w.2 ∨
        ∃ p : EndpointPair m, 2 * t + 2 / (N : ℝ) <
          |(openIntervalCount (w.1.1 p.val.1) (w.1.1 p.val.2) : ℝ) /
              ((N : ℝ) - 2) - intervalMass ζ S w.2.1 p|} ≤
        ENNReal.ofReal (δ + c) +
        ((m * (m - 1) : ℕ) : ℝ≥0∞) * ENNReal.ofReal (1 / (2 * (r : ℝ) * t ^ 2)) := by
  let N := Fintype.card α
  let R := fun q : α × α => q.1 < q.2
  let P := sampleLaw (uniformVertex : Measure α) m r
  let Q := sampleLaw ζ m r
  let E := distinctSamples α m r
  let U := uniformOn E
  letI : IsProbabilityMeasure (uniformVertex : Measure α) := uniformVertex_probability
  letI : IsProbabilityMeasure P := by unfold P sampleLaw; infer_instance
  have hE : MeasurableSet E := (Set.toFinite E).measurableSet
  have hE0 : P E ≠ 0 := by
    change sampleLaw (uniformVertex : Measure α) m r (distinctSamples α m r) ≠ 0
    rw [uniform_distinct_mass, ENNReal.div_ne_zero]
    constructor
    · exact_mod_cast (Nat.descFactorial_pos.2 hmr).ne'
    · simp
  have hcond : massTV (samplePatternMass P R) (samplePatternMass U R) ≤ (P Eᶜ).toReal := by
    have h := order_pattern_distinct_conditioning_tv (uniformVertex : Measure α) R m r hE0
    change massTV (samplePatternMass P R) (samplePatternMass (normalizedCell P E) R) ≤
      (P Eᶜ).toReal at h
    rwa [normalized_uniform_distinct m r hmr] at h
  have hcollision :
      (P Eᶜ).toReal = 1 - ((N.descFactorial (m + r) : ℝ) / (N : ℝ) ^ (m + r)) := by
    rw [measure_compl hE (measure_ne_top _ _), measure_univ,
      ENNReal.toReal_sub_of_le (prob_le_one : P E ≤ 1) ENNReal.one_ne_top, ENNReal.toReal_one]
    change 1 - (sampleLaw (uniformVertex : Measure α) m r (distinctSamples α m r)).toReal = _
    rw [uniform_distinct_mass, ENNReal.toReal_div]
    simp [N]
  have htv := (massTV_triangle (samplePatternMass P R) (samplePatternMass U R)
    (samplePatternMass Q S)).trans (add_le_add hcond le_rfl)
  rw [hcollision, add_comm] at htv
  obtain ⟨Γ, h₁, h₂, hbound⟩ := finite_poset_normalized_interval_coupling (α := α)
    ζ S hS hN m r hr t ht
  refine ⟨Γ, h₁, h₂, hbound.trans ?_⟩
  exact add_le_add (ENNReal.ofReal_le_ofReal htv) le_rfl

end Chronos.ContinuumCertificate

#print axioms Chronos.ContinuumCertificate.massTV_triangle
#print axioms Chronos.ContinuumCertificate.finite_poset_distinct_pattern_interval_bound
