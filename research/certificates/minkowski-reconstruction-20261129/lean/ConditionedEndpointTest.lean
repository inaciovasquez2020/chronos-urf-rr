import EndpointObservation

open MeasureTheory Set Filter ProbabilityTheory
open scoped Topology ENNReal BigOperators

noncomputable section

namespace Chronos.ContinuumCertificate

theorem conditioned_real_test_difference {α : Type*} [MeasurableSpace α]
    (P : Measure α) [IsProbabilityMeasure P] (E : Set α)
    (hE : MeasurableSet E) (he : P E ≠ 0)
    (f : α → ℝ) (hf : Measurable f) (hfb : ∀ x, f x ∈ Icc (0 : ℝ) 1) :
    |(∫ x, f x ∂normalizedCell P E) - ∫ x, f x ∂P| ≤ (P Eᶜ).toReal := by
  let Q := normalizedCell P E
  let C := P.restrict Eᶜ
  haveI : IsProbabilityMeasure Q := ⟨by simp [Q, normalized_cell_total, he]⟩
  have hmix : (P E) • Q + C = P := by
    rw [show (P E) • Q = P.restrict E from normalized_cell_restore P E]
    exact Measure.restrict_add_restrict_compl hE
  have intg (μ : Measure α) [IsFiniteMeasure μ] : Integrable f μ :=
    Integrable.of_bound hf.aestronglyMeasurable 1 (ae_of_all _ fun x => by
      rw [Real.norm_eq_abs, abs_of_nonneg (hfb x).1]
      exact (hfb x).2)
  have hnonneg (μ : Measure α) : 0 ≤ ∫ x, f x ∂μ :=
    integral_nonneg (fun x => (hfb x).1)
  have hle (μ : Measure α) [IsFiniteMeasure μ] :
      (∫ x, f x ∂μ) ≤ (μ univ).toReal := by
    calc
      _ ≤ ∫ _x : α, (1 : ℝ) ∂μ :=
        integral_mono (intg μ) (integrable_const _) (fun x => (hfb x).2)
      _ = _ := by simp [measureReal_def]
  have hprob : (P E).toReal + (P Eᶜ).toReal = 1 := by
    have h := measure_add_measure_compl (μ := P) hE
    have h' := congrArg ENNReal.toReal h
    rwa [ENNReal.toReal_add (measure_ne_top _ _) (measure_ne_top _ _),
      measure_univ, ENNReal.toReal_one] at h'
  have hscale : Integrable f ((P E) • Q) := (intg Q).smul_measure (measure_ne_top P E)
  have hsplit : (∫ x, f x ∂P) = (P E).toReal * (∫ x, f x ∂Q) + ∫ x, f x ∂C := by
    calc
      _ = ∫ x, f x ∂((P E) • Q + C) := by rw [hmix]
      _ = _ := by rw [integral_add_measure hscale (intg C), integral_smul_measure, smul_eq_mul]
  have hQc : (∫ x, f x ∂Q) ≤ 1 := by simpa using hle Q
  have hCp : (∫ x, f x ∂C) ≤ (P Eᶜ).toReal := by
    simpa [C] using hle C
  have hrew :
      (∫ x, f x ∂Q) - (∫ x, f x ∂P) =
        (P Eᶜ).toReal * (∫ x, f x ∂Q) - ∫ x, f x ∂C := by
    rw [hsplit, show (P E).toReal = 1 - (P Eᶜ).toReal by linarith]
    ring
  change |(∫ x, f x ∂Q) - ∫ x, f x ∂P| ≤ _
  rw [hrew, abs_le]
  have hb := mul_nonneg (ENNReal.toReal_nonneg (a := P Eᶜ)) (hnonneg Q)
  have hb' := mul_le_mul_of_nonneg_left hQc (ENNReal.toReal_nonneg (a := P Eᶜ))
  constructor <;> linarith [hnonneg C]

def distinctEndpointExpectation {α : Type*} [Fintype α] [PartialOrder α]
    [MeasurableSpace α] {m : ℕ} (F : EndpointObservation m → ℝ) : ℝ :=
  ∫ s : Sample α m 0, F (normalizedEndpointObservation s.1) ∂uniformOn (distinctSamples α m 0)

theorem distinct_endpoint_test_bias {α : Type*}
    [MeasurableSpace α] [MeasurableSingletonClass α] [Fintype α] [Nonempty α] [PartialOrder α]
    (m : ℕ) (hm : m ≤ Fintype.card α) (F : EndpointObservation m → ℝ)
    (hFb : ∀ o, F o ∈ Icc (0 : ℝ) 1) :
    let N := Fintype.card α
    |distinctEndpointExpectation (α := α) F -
      ∫ x, F (normalizedEndpointObservation x) ∂Measure.pi (fun _ : Fin m => (uniformVertex : Measure α))| ≤
        1 - ((N.descFactorial m : ℝ) / (N : ℝ) ^ m) := by
  let P := sampleLaw (uniformVertex : Measure α) m 0
  let E := distinctSamples α m 0
  let f := fun s : Sample α m 0 => F (normalizedEndpointObservation s.1)
  letI : IsProbabilityMeasure (uniformVertex : Measure α) := uniformVertex_probability
  letI : IsProbabilityMeasure P := by unfold P sampleLaw; infer_instance
  have he : MeasurableSet E := (Set.toFinite E).measurableSet
  have hpos : P E ≠ 0 := by
    change sampleLaw (uniformVertex : Measure α) m 0 (distinctSamples α m 0) ≠ 0
    rw [uniform_distinct_mass, Nat.add_zero, ENNReal.div_ne_zero]
    constructor
    · exact_mod_cast (Nat.descFactorial_pos.2 hm).ne'
    · simp
  have hf : Measurable f := fun _ _ => (Set.toFinite _).measurableSet
  have h := conditioned_real_test_difference P E he hpos f hf (fun _ => hFb _)
  have hdist : normalizedCell P E = uniformOn E :=
    normalized_uniform_distinct m 0 (by simpa using hm)
  rw [hdist] at h
  have hMap := integral_map_of_stronglyMeasurable (μ := P)
    measurable_fst (f := fun x : Fin m → α => F (normalizedEndpointObservation x))
    (show Measurable (fun x : Fin m → α => F (normalizedEndpointObservation x)) from
      fun _ _ => (Set.toFinite _).measurableSet).stronglyMeasurable
  have hPfst : Measure.map Prod.fst P =
      Measure.pi (fun _ : Fin m => (uniformVertex : Measure α)) :=
    (measurePreserving_fst (ν := Measure.pi (fun _ : Fin 0 => (uniformVertex : Measure α)))).map_eq
  rw [hPfst] at hMap
  change _ = ∫ s, f s ∂P at hMap
  rw [← hMap, measure_compl he (measure_ne_top _ _), measure_univ,
    ENNReal.toReal_sub_of_le (prob_le_one : P E ≤ 1) ENNReal.one_ne_top,
    ENNReal.toReal_one] at h
  change _ ≤ 1 - (sampleLaw (uniformVertex : Measure α) m 0 (distinctSamples α m 0)).toReal at h
  simpa only [uniform_distinct_mass, Nat.add_zero, ENNReal.toReal_div, ENNReal.toReal_natCast,
    ENNReal.toReal_pow] using h

end Chronos.ContinuumCertificate

#print axioms Chronos.ContinuumCertificate.conditioned_real_test_difference
#print axioms Chronos.ContinuumCertificate.distinct_endpoint_test_bias
