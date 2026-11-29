import EndpointTestLimit

open MeasureTheory Set Filter ProbabilityTheory
open scoped Topology ENNReal BigOperators Classical

noncomputable section

namespace Chronos.ContinuumCertificate

abbrev EndpointObservation (m : ℕ) := OrderPattern m 0 × (EndpointPair m → ℝ)

def endpointPattern {α : Type*} {m : ℕ} (R : α × α → Prop) (x : Fin m → α) :
    OrderPattern m 0 :=
  orderPattern R (x, Fin.elim0)

def normalizedEndpointObservation {α : Type*} [Fintype α] [PartialOrder α] {m : ℕ}
    (x : Fin m → α) : EndpointObservation m :=
  (endpointPattern (fun q : α × α => q.1 < q.2) x,
    fun p => (openIntervalCount (x p.val.1) (x p.val.2) : ℝ) / ((Fintype.card α : ℝ) - 2))

def continuumEndpointObservation {α : Type*} [MeasurableSpace α] {m : ℕ}
    (μ : Measure α) (R : α × α → Prop) (x : Fin m → α) : EndpointObservation m :=
  (endpointPattern R x, fun p => intervalMass μ R x p)

/-- Together with the range [0,1], this is the unit Lipschitz condition for
the maximum of order disagreement and the supremum of directed volume errors. -/
def EndpointTestRegular {m : ℕ} (F : EndpointObservation m → ℝ) : Prop :=
  ∀ x y, x.1 = y.1 → ∀ a : ℝ, 0 ≤ a →
    (∀ i, |x.2 i - y.2 i| ≤ a) → |F x - F y| ≤ a

theorem endpointPattern_of_full_match {α β : Type*} {m r : ℕ}
    (R : α × α → Prop) (S : β × β → Prop) (x : Sample α m r) (y : Sample β m r)
    (h : orderPattern R x = orderPattern S y) :
    endpointPattern R x.1 = endpointPattern S y.1 := by
  funext p
  obtain ⟨i, j⟩ := p
  rcases i with i | i
  · rcases j with j | j
    · exact congrFun h (Sum.inl i, Sum.inl j)
    · exact Fin.elim0 j
  · exact Fin.elim0 i

theorem measurable_continuum_endpoint_observation {α : Type*} [MeasurableSpace α] {m : ℕ}
    (μ : Measure α) [IsProbabilityMeasure μ] (R : α × α → Prop)
    (hR : MeasurableSet {z | R z}) : Measurable (continuumEndpointObservation (m := m) μ R) := by
  exact ((orderPattern_measurable (r := 0) R hR).comp
    (measurable_id.prodMk measurable_const)).prodMk
      (measurable_pi_lambda _ (intervalMass_measurable μ R hR))

set_option maxHeartbeats 1000000 in
/-- A quantitative comparison of tests on the actual endpoint observations,
in terms of distinct-sample pattern TV. The test laws are IID endpoints. -/
theorem finite_poset_endpoint_test_bound {α β : Type*}
    [MeasurableSpace α] [MeasurableSingletonClass α] [Fintype α] [Nonempty α]
    [PartialOrder α] [MeasurableSpace β] (ζ : Measure β) [IsProbabilityMeasure ζ]
    (S : β × β → Prop) (hS : MeasurableSet {z | S z})
    (hN : 2 < Fintype.card α) (m r : ℕ) (hr : 0 < r)
    (hmr : m + r ≤ Fintype.card α) (t : ℝ) (ht : 0 < t)
    (F : EndpointObservation m → ℝ) (hF : Measurable F)
    (hFb : ∀ o, F o ∈ Icc (0 : ℝ) 1) (hLip : EndpointTestRegular F) :
    let N := Fintype.card α
    let R := fun q : α × α => q.1 < q.2
    let δ := massTV
      (samplePatternMass (uniformOn (distinctSamples α m r)) R)
      (samplePatternMass (sampleLaw ζ m r) S)
    let c := 1 - ((N.descFactorial (m + r) : ℝ) / (N : ℝ) ^ (m + r))
    |(∫ x, F (normalizedEndpointObservation (α := α) x)
        ∂Measure.pi (fun _ : Fin m => uniformVertex)) -
      (∫ y, F (continuumEndpointObservation ζ S y) ∂Measure.pi (fun _ : Fin m => ζ))| ≤
      2 * t + 2 / (N : ℝ) + δ + c + ((m * (m - 1) : ℕ) : ℝ) / (2 * (r : ℝ) * t ^ 2) := by
  let N := Fintype.card α
  let R := fun q : α × α => q.1 < q.2
  let P := sampleLaw (uniformVertex : Measure α) m r
  let Q := sampleLaw ζ m r
  let δ := massTV
      (samplePatternMass (uniformOn (distinctSamples α m r)) R)
      (samplePatternMass Q S)
  let c := 1 - ((N.descFactorial (m + r) : ℝ) / (N : ℝ) ^ (m + r))
  let a := 2 * t + 2 / (N : ℝ)
  let f := fun x : Fin m → α => F (normalizedEndpointObservation x)
  let g := fun y : Fin m → β => F (continuumEndpointObservation ζ S y)
  let B : Set (Sample α m r × Sample β m r) := {w |
    orderPattern R w.1 ≠ orderPattern S w.2 ∨
    ∃ p : EndpointPair m, a <
      |(normalizedEndpointObservation w.1.1).2 p - (continuumEndpointObservation ζ S w.2.1).2 p|}
  letI : IsProbabilityMeasure (uniformVertex : Measure α) := uniformVertex_probability
  letI : IsProbabilityMeasure P := by unfold P sampleLaw; infer_instance
  letI : IsProbabilityMeasure Q := by unfold Q sampleLaw; infer_instance
  have hNm : Measurable (normalizedEndpointObservation (α := α) (m := m)) :=
    fun _ _ => (Set.toFinite _).measurableSet
  have hCm := measurable_continuum_endpoint_observation (m := m) ζ S hS
  have hB : MeasurableSet B := by
    have hpatR := (orderPattern_measurable (r := r) R (Set.toFinite _).measurableSet).comp
      (measurable_fst : Measurable (Prod.fst : Sample α m r × Sample β m r → Sample α m r))
    have hpatS := (orderPattern_measurable (r := r) S hS).comp
      (measurable_snd : Measurable (Prod.snd : Sample α m r × Sample β m r → Sample β m r))
    have hdiff : MeasurableSet {w : Sample α m r × Sample β m r |
        orderPattern R w.1 ≠ orderPattern S w.2} :=
      (measurableSet_diagonal.preimage (hpatR.prodMk hpatS)).compl
    have hp (p : EndpointPair m) : MeasurableSet {w : Sample α m r × Sample β m r | a <
        |(normalizedEndpointObservation w.1.1).2 p -
          (continuumEndpointObservation ζ S w.2.1).2 p|} := by
      have hx : Measurable (fun w : Sample α m r × Sample β m r => w.1.1) :=
        measurable_fst.comp measurable_fst
      have hy : Measurable (fun w : Sample α m r × Sample β m r => w.2.1) :=
        measurable_fst.comp measurable_snd
      have hf := (measurable_pi_apply p).comp (measurable_snd.comp (hNm.comp hx))
      have hg := (measurable_pi_apply p).comp (measurable_snd.comp (hCm.comp hy))
      exact measurableSet_lt measurable_const (continuous_abs.measurable.comp (hf.sub hg))
    have hlarge : MeasurableSet {w : Sample α m r × Sample β m r | ∃ p : EndpointPair m, a <
        |(normalizedEndpointObservation w.1.1).2 p -
          (continuumEndpointObservation ζ S w.2.1).2 p|} := by
      rw [show {w : Sample α m r × Sample β m r | ∃ p : EndpointPair m, a <
        |(normalizedEndpointObservation w.1.1).2 p -
          (continuumEndpointObservation ζ S w.2.1).2 p|} =
        ⋃ p : EndpointPair m, {w | a < |(normalizedEndpointObservation w.1.1).2 p -
          (continuumEndpointObservation ζ S w.2.1).2 p|} from by ext; simp]
      exact MeasurableSet.iUnion hp
    exact hdiff.union hlarge
  have ha : 0 ≤ a := by dsimp [a, N]; positivity
  have hgood (w : Sample α m r × Sample β m r) (hw : w ∉ B) :
      |f w.1.1 - g w.2.1| ≤ a := by
    have hp : ¬(orderPattern R w.1 ≠ orderPattern S w.2) := fun h => hw (Or.inl h)
    exact hLip _ _ (endpointPattern_of_full_match R S w.1 w.2 (not_ne_iff.mp hp))
      a ha (fun p => le_of_not_gt (fun h => hw (Or.inr ⟨p, h⟩)))
  obtain ⟨Γ, hP, hQ, hbound⟩ :=
    finite_poset_distinct_pattern_interval_bound (α := α) ζ S hS hN m r hr hmr t ht
  have htest := coupling_real_test_difference P Q Γ hP hQ (f ∘ Prod.fst) (g ∘ Prod.fst)
    ((hF.comp hNm).comp measurable_fst) ((hF.comp hCm).comp measurable_fst)
    (fun x => hFb _) (fun y => hFb _) B hB a ha hgood
  have hf := integral_map_of_stronglyMeasurable (μ := P)
    measurable_fst (hF.comp hNm).stronglyMeasurable
  have hg := integral_map_of_stronglyMeasurable (μ := Q)
    measurable_fst (hF.comp hCm).stronglyMeasurable
  have hPfst : Measure.map Prod.fst P =
      Measure.pi (fun _ : Fin m => (uniformVertex : Measure α)) :=
    (measurePreserving_fst (ν := Measure.pi (fun _ : Fin r => (uniformVertex : Measure α)))).map_eq
  have hQfst : Measure.map Prod.fst Q = Measure.pi (fun _ : Fin m => ζ) :=
    (measurePreserving_fst (ν := Measure.pi (fun _ : Fin r => ζ))).map_eq
  rw [hPfst] at hf
  rw [hQfst] at hg
  change |(∫ x, f x.1 ∂P) - ∫ y, g y.1 ∂Q| ≤ a + (Γ B).toReal at htest
  change (∫ x, f x ∂Measure.pi (fun _ : Fin m => uniformVertex)) =
    (∫ x, f x.1 ∂P) at hf
  change (∫ y, g y ∂Measure.pi (fun _ : Fin m => ζ)) =
    (∫ y, g y.1 ∂Q) at hg
  rw [← hf, ← hg] at htest
  have hδ : 0 ≤ δ := div_nonneg (Finset.sum_nonneg (fun i _ => abs_nonneg _)) (by norm_num)
  have hc : 0 ≤ c := by
    dsimp [c]
    apply sub_nonneg.mpr
    have hN' : 0 < (N : ℝ) := by dsimp [N]; positivity
    apply (div_le_iff₀ (pow_pos hN' _)).2
    rw [one_mul, ← Nat.cast_pow]
    exact_mod_cast Nat.descFactorial_le_pow N (m + r)
  have hnc : 0 ≤ 1 / (2 * (r : ℝ) * t ^ 2) := by positivity
  have hbnd : Γ B ≤ ENNReal.ofReal (δ + c) +
      ((m * (m - 1) : ℕ) : ℝ≥0∞) * ENNReal.ofReal (1 / (2 * (r : ℝ) * t ^ 2)) := hbound
  have hfinite : ((m * (m - 1) : ℕ) : ℝ≥0∞) *
      ENNReal.ofReal (1 / (2 * (r : ℝ) * t ^ 2)) ≠ ⊤ :=
    ENNReal.mul_ne_top (ENNReal.natCast_ne_top _) ENNReal.ofReal_ne_top
  have hreal := ENNReal.toReal_mono
    (ENNReal.add_ne_top.2 ⟨ENNReal.ofReal_ne_top, hfinite⟩) hbnd
  rw [ENNReal.toReal_add ENNReal.ofReal_ne_top hfinite, ENNReal.toReal_mul,
    ENNReal.toReal_ofReal (add_nonneg hδ hc), ENNReal.toReal_ofReal hnc,
    ENNReal.toReal_natCast, mul_one_div] at hreal
  change |(∫ x, f x ∂Measure.pi (fun _ : Fin m => uniformVertex)) -
    (∫ y, g y ∂Measure.pi (fun _ : Fin m => ζ))| ≤
      a + δ + c + ((m * (m - 1) : ℕ) : ℝ) / (2 * (r : ℝ) * t ^ 2)
  exact htest.trans (by linarith only [hreal])

end Chronos.ContinuumCertificate

#print axioms Chronos.ContinuumCertificate.endpointPattern_of_full_match
#print axioms Chronos.ContinuumCertificate.measurable_continuum_endpoint_observation
#print axioms Chronos.ContinuumCertificate.finite_poset_endpoint_test_bound
