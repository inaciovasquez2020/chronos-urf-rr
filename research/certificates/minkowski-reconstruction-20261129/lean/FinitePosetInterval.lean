import PosetIntervalRecovery
import Mathlib.Probability.UniformOn

open MeasureTheory Set ProbabilityTheory
open scoped ENNReal BigOperators Classical

noncomputable section

namespace Chronos.ContinuumCertificate

def strictInterval {α : Type*} (R : α × α → Prop) (x y : α) : Set α :=
  {z | R (x, z) ∧ R (z, y)}

theorem intervalMass_eq_measure {α : Type*} [MeasurableSpace α] {m : ℕ}
    (μ : Measure α) (R : α × α → Prop) (hR : MeasurableSet {z | R z})
    (x : Fin m → α) (p : EndpointPair m) :
    intervalMass μ R x p = μ.real (strictInterval R (x p.val.1) (x p.val.2)) := by
  have hI : MeasurableSet (strictInterval R (x p.val.1) (x p.val.2)) :=
    (hR.preimage (measurable_const.prodMk measurable_id)).inter
      (hR.preimage (measurable_id.prodMk measurable_const))
  calc
    intervalMass μ R x p =
        ∫ z, (strictInterval R (x p.val.1) (x p.val.2)).indicator
          (fun _ => (1 : ℝ)) z ∂μ := by
      unfold intervalMass
      apply integral_congr_ae
      exact ae_of_all _ (fun z => by simp [intervalProbe, Set.indicator, strictInterval])
    _ = _ := integral_indicator_one hI

def uniformVertex {α : Type*} [MeasurableSpace α] : Measure α :=
  uniformOn univ

theorem uniformVertex_probability {α : Type*} [MeasurableSpace α]
    [MeasurableSingletonClass α] [Fintype α] [Nonempty α] :
    IsProbabilityMeasure (uniformVertex : Measure α) :=
  uniformOn_isProbabilityMeasure (finite_univ : (univ : Set α).Finite) univ_nonempty

def openIntervalCount {α : Type*} [Fintype α] [Preorder α] (a b : α) : ℕ :=
  ((Finset.univ : Finset α).filter (fun z => a < z ∧ z < b)).card

theorem uniformVertex_intervalMass {α : Type*} [MeasurableSpace α]
    [MeasurableSingletonClass α] [Fintype α] [Preorder α] {m : ℕ}
    (x : Fin m → α) (p : EndpointPair m) :
    intervalMass uniformVertex (fun q : α × α => q.1 < q.2) x p =
      (openIntervalCount (x p.val.1) (x p.val.2) : ℝ) / (Fintype.card α : ℝ) := by
  rw [intervalMass_eq_measure _ _ (Set.toFinite _).measurableSet, measureReal_def,
    uniformVertex, uniformOn_univ, ENNReal.toReal_div]
  let s := (Finset.univ : Finset α).filter (fun z => x p.val.1 < z ∧ z < x p.val.2)
  have hs : strictInterval (fun q : α × α => q.1 < q.2) (x p.val.1) (x p.val.2) =
      (s : Set α) := by
    ext
    simp [s, strictInterval]
  rw [hs, Measure.count_apply_finset]
  simp [s, openIntervalCount]

/-- The actual finite-poset IID experiment, with strict interval population
divided by the population size, coupled to IID continuum observation. -/
theorem finite_poset_iid_interval_coupling {α β : Type*}
    [MeasurableSpace α] [MeasurableSingletonClass α] [Fintype α] [Nonempty α]
    [PartialOrder α] [MeasurableSpace β] (ζ : Measure β) [IsProbabilityMeasure ζ]
    (S : β × β → Prop) (hS : MeasurableSet {z | S z})
    (m r : ℕ) (hr : 0 < r) (t : ℝ) (ht : 0 < t) :
    let R := fun q : α × α => q.1 < q.2
    ∃ Γ : Measure (Sample α m r × Sample β m r),
      Measure.map Prod.fst Γ = sampleLaw uniformVertex m r ∧
      Measure.map Prod.snd Γ = sampleLaw ζ m r ∧
      Γ {w | orderPattern R w.1 ≠ orderPattern S w.2 ∨
        ∃ p : EndpointPair m, 2 * t <
          |(openIntervalCount (w.1.1 p.val.1) (w.1.1 p.val.2) : ℝ) / (Fintype.card α : ℝ) -
            intervalMass ζ S w.2.1 p|} ≤
        ENNReal.ofReal ((∑ i : OrderPattern m r,
          |(sampleLaw uniformVertex m r {x | orderPattern R x = i}).toReal -
           (sampleLaw ζ m r {y | orderPattern S y = i}).toReal|) / 2) +
        (Fintype.card (EndpointPair m) : ℝ≥0∞) *
          ENNReal.ofReal (1 / (2 * (r : ℝ) * t ^ 2)) := by
  letI : IsProbabilityMeasure (uniformVertex : Measure α) := uniformVertex_probability
  dsimp only
  simpa only [uniformVertex_intervalMass] using iid_order_interval_coupling
    (uniformVertex : Measure α) ζ (fun q : α × α => q.1 < q.2) S
    (Set.toFinite _).measurableSet hS m r hr t ht

end Chronos.ContinuumCertificate

#print axioms Chronos.ContinuumCertificate.intervalMass_eq_measure
#print axioms Chronos.ContinuumCertificate.uniformVertex_probability
#print axioms Chronos.ContinuumCertificate.uniformVertex_intervalMass
#print axioms Chronos.ContinuumCertificate.finite_poset_iid_interval_coupling
