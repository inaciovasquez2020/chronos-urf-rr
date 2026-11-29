import IIDIntegrated
import Mathlib.MeasureTheory.Integral.Prod

open MeasureTheory Set
open scoped ENNReal BigOperators Classical

noncomputable section

namespace Chronos.ContinuumCertificate

abbrev EndpointPair (m : ℕ) := {p : Fin m × Fin m // p.1 ≠ p.2}

abbrev Sample (α : Type*) (m r : ℕ) := (Fin m → α) × (Fin r → α)

abbrev OrderPattern (m r : ℕ) := (Sum (Fin m) (Fin r) × Sum (Fin m) (Fin r)) → Bool

def sampleLaw {α : Type*} [MeasurableSpace α] (ν : Measure α) (m r : ℕ) :
    Measure (Sample α m r) :=
  (Measure.pi (fun _ : Fin m => ν)).prod (Measure.pi (fun _ : Fin r => ν))

def samplePoint {α : Type*} {m r : ℕ} (s : Sample α m r) :
    Sum (Fin m) (Fin r) → α :=
  Sum.elim s.1 s.2

def orderPattern {α : Type*} {m r : ℕ} (R : α × α → Prop)
    (s : Sample α m r) : OrderPattern m r :=
  fun p => if R (samplePoint s p.1, samplePoint s p.2) then true else false

def intervalProbe {α : Type*} {m : ℕ} (R : α × α → Prop) (p : EndpointPair m)
    (s : (Fin m → α) × α) : ℝ :=
  if R (s.1 p.val.1, s.2) ∧ R (s.2, s.1 p.val.2) then 1 else 0

def intervalMass {α : Type*} [MeasurableSpace α] {m : ℕ} (ν : Measure α)
    (R : α × α → Prop) (s : Fin m → α) (p : EndpointPair m) : ℝ :=
  ∫ z, intervalProbe R p (s, z) ∂ν

theorem orderPattern_measurable {α : Type*} [MeasurableSpace α] {m r : ℕ}
    (R : α × α → Prop) (hR : MeasurableSet {z | R z}) :
    Measurable (orderPattern (m := m) (r := r) R) := by
  have hpoint (i : Sum (Fin m) (Fin r)) :
      Measurable (fun s : Sample α m r => samplePoint s i) := by
    cases i with
    | inl i => exact (measurable_pi_apply i).comp measurable_fst
    | inr i => exact (measurable_pi_apply i).comp measurable_snd
  apply measurable_pi_lambda
  intro p
  exact Measurable.ite (hR.preimage ((hpoint p.1).prodMk (hpoint p.2)))
    measurable_const measurable_const

theorem intervalProbe_measurable {α : Type*} [MeasurableSpace α] {m : ℕ}
    (R : α × α → Prop) (hR : MeasurableSet {z | R z}) (p : EndpointPair m) :
    Measurable (intervalProbe R p) := by
  have hpoint (i : Fin m) : Measurable (fun s : (Fin m → α) × α => s.1 i) :=
    (measurable_pi_apply i).comp measurable_fst
  exact Measurable.ite
    ((hR.preimage ((hpoint p.val.1).prodMk measurable_snd)).inter
      (hR.preimage (measurable_snd.prodMk (hpoint p.val.2))))
    measurable_const measurable_const

theorem intervalMass_measurable {α : Type*} [MeasurableSpace α] {m : ℕ}
    (ν : Measure α) [IsProbabilityMeasure ν]
    (R : α × α → Prop) (hR : MeasurableSet {z | R z}) (p : EndpointPair m) :
    Measurable (fun s => intervalMass ν R s p) :=
  (intervalProbe_measurable R hR p).stronglyMeasurable.integral_prod_right'.measurable

theorem intervalProbe_mem_Icc {γ : Type*} {m : ℕ} (T : γ × γ → Prop)
    (p : EndpointPair m) (z : (Fin m → γ) × γ) : intervalProbe T p z ∈ Icc (0 : ℝ) 1 := by
  unfold intervalProbe
  split <;> simp

theorem squared_interval_probe_error_measurable {γ : Type*} [MeasurableSpace γ] {m r : ℕ}
    (μ : Measure γ) [IsProbabilityMeasure μ]
    (T : γ × γ → Prop) (hT : MeasurableSet {z | T z}) (p : EndpointPair m) :
    Measurable (fun s : Sample γ m r => ENNReal.ofReal
      (((∑ i, intervalProbe T p (s.1, s.2 i)) / (r : ℝ) -
          intervalMass μ T s.1 p) ^ 2)) := by
  have hprobe (i : Fin r) : Measurable (fun s : Sample γ m r =>
      intervalProbe T p (s.1, s.2 i)) :=
    (intervalProbe_measurable T hT p).comp
      (measurable_fst.prodMk ((measurable_pi_apply i).comp measurable_snd))
  have hm := (intervalMass_measurable μ T hT p).comp
    (measurable_fst : Measurable (Prod.fst : Sample γ m r → (Fin m → γ)))
  fun_prop

/-- Finite order cells and actual interval probes give joint recovery for two IID
measurable orders. The same probes are reused for every directed endpoint pair. -/
theorem iid_order_interval_coupling {α β : Type*}
    [MeasurableSpace α] [MeasurableSpace β]
    (ν : Measure α) (ζ : Measure β) [IsProbabilityMeasure ν] [IsProbabilityMeasure ζ]
    (R : α × α → Prop) (S : β × β → Prop)
    (hR : MeasurableSet {z | R z}) (hS : MeasurableSet {z | S z})
    (m r : ℕ) (hr : 0 < r) (t : ℝ) (ht : 0 < t) :
    ∃ Γ : Measure (Sample α m r × Sample β m r),
      Measure.map Prod.fst Γ = sampleLaw ν m r ∧
      Measure.map Prod.snd Γ = sampleLaw ζ m r ∧
      Γ {w | orderPattern R w.1 ≠ orderPattern S w.2 ∨
        ∃ p : EndpointPair m, 2 * t <
          |intervalMass ν R w.1.1 p - intervalMass ζ S w.2.1 p|} ≤
        ENNReal.ofReal ((∑ i : OrderPattern m r,
          |(sampleLaw ν m r {x | orderPattern R x = i}).toReal -
           (sampleLaw ζ m r {y | orderPattern S y = i}).toReal|) / 2) +
        (Fintype.card (EndpointPair m) : ℝ≥0∞) *
          ENNReal.ofReal (1 / (2 * (r : ℝ) * t ^ 2)) := by
  classical
  let A (i : OrderPattern m r) : Set (Sample α m r) := {x | orderPattern R x = i}
  let B (i : OrderPattern m r) : Set (Sample β m r) := {y | orderPattern S y = i}
  let D : Set (Sample α m r × Sample β m r) := {w | orderPattern R w.1 ≠ orderPattern S w.2}
  have hAm (i : OrderPattern m r) : MeasurableSet (A i) :=
    (orderPattern_measurable R hR) (measurableSet_singleton i)
  have hBm (i : OrderPattern m r) : MeasurableSet (B i) :=
    (orderPattern_measurable S hS) (measurableSet_singleton i)
  have hAd : Pairwise (fun i j => Disjoint (A i) (A j)) := by
    intro i j hij
    exact Set.disjoint_left.2 (fun _ hx hy => hij (hx.symm.trans hy))
  have hBd : Pairwise (fun i j => Disjoint (B i) (B j)) := by
    intro i j hij
    exact Set.disjoint_left.2 (fun _ hx hy => hij (hx.symm.trans hy))
  have hAu : (⋃ i, A i) = univ := by
    ext x
    simp [A]
  have hBu : (⋃ i, B i) = univ := by
    ext x
    simp [B]
  have hsame (i : OrderPattern m r) : D ⊆ (A i ×ˢ B i)ᶜ := by
    intro w hd hi
    exact hd (hi.1.trans hi.2.symm)
  have hdiff (i j : OrderPattern m r) (hij : i ≠ j) : A i ×ˢ B j ⊆ D := by
    intro w hw he
    exact hij (hw.1.symm.trans (he.trans hw.2))
  have hmatch (x : Sample α m r) (y : Sample β m r) (p : EndpointPair m) (i : Fin r)
      (h : (x, y) ∉ D) : intervalProbe R p (x.1, x.2 i) = intervalProbe S p (y.1, y.2 i) := by
    have he : orderPattern R x = orderPattern S y := not_ne_iff.mp h
    have hl := congrFun he (Sum.inl p.val.1, Sum.inr i)
    have hu := congrFun he (Sum.inr i, Sum.inl p.val.2)
    simp only [orderPattern, samplePoint, Sum.elim_inl, Sum.elim_inr] at hl hu
    have h₁ : R (x.1 p.val.1, x.2 i) ↔ S (y.1 p.val.1, y.2 i) := by
      by_cases a : R (x.1 p.val.1, x.2 i) <;>
        by_cases b : S (y.1 p.val.1, y.2 i) <;> simp_all
    have h₂ : R (x.2 i, x.1 p.val.2) ↔ S (y.2 i, y.1 p.val.2) := by
      by_cases a : R (x.2 i, x.1 p.val.2) <;>
        by_cases b : S (y.2 i, y.1 p.val.2) <;> simp_all
    exact if_congr (and_congr h₁ h₂) rfl rfl
  exact iid_integrated_pattern_bound
    (Measure.pi (fun _ : Fin m => ν)) ν (Measure.pi (fun _ : Fin m => ζ)) ζ r hr t ht
    A B D hAm hBm hAd hBd hAu hBu hsame hdiff
    (intervalProbe R) (intervalProbe S)
    (intervalProbe_measurable R hR) (intervalProbe_measurable S hS)
    (intervalProbe_mem_Icc R) (intervalProbe_mem_Icc S) hmatch
    (squared_interval_probe_error_measurable ν R hR)
    (squared_interval_probe_error_measurable ζ S hS)

end Chronos.ContinuumCertificate

#print axioms Chronos.ContinuumCertificate.orderPattern_measurable
#print axioms Chronos.ContinuumCertificate.intervalProbe_measurable
#print axioms Chronos.ContinuumCertificate.intervalMass_measurable
#print axioms Chronos.ContinuumCertificate.iid_order_interval_coupling
#print axioms Chronos.ContinuumCertificate.intervalProbe_mem_Icc
#print axioms Chronos.ContinuumCertificate.squared_interval_probe_error_measurable
