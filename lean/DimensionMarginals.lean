import PhysicalExpectation
import Mathlib.Tactic

open MeasureTheory
open scoped ENNReal

namespace Chronos.DimensionMarginals

noncomputable section

variable {X : Type*} [MeasurableSpace X]

theorem pair_marginal
    {n : ℕ}
    (ν : Measure X) [IsProbabilityMeasure ν]
    (i j : Fin (n+1)) (hij : i ≠ j) :
    MeasurePreserving
      (fun x : Fin (n+1) → X => (x i, x j))
      (Measure.pi (fun _ : Fin (n+1) => ν))
      (ν.prod ν) := by

  obtain ⟨j', hj'⟩ :=
    Fin.exists_succAbove_eq hij.symm

  have hs :=
    measurePreserving_piFinSuccAbove
      (fun _ : Fin (n+1) => ν) i

  have he : MeasurePreserving
      (Function.eval j' : (Fin n → X) → X)
      (Measure.pi (fun _ : Fin n => ν)) ν :=
    measurePreserving_eval
      (μ := fun _ : Fin n => ν) j'

  have h :=
    ((MeasurePreserving.id ν).prod he).comp hs

  rw [← hj']
  exact h

theorem triple_marginal
    {n : ℕ}
    (ν : Measure X) [IsProbabilityMeasure ν]
    (i j k : Fin (n+2))
    (hij : i ≠ j)
    (hik : i ≠ k)
    (hjk : j ≠ k) :
    MeasurePreserving
      (fun x : Fin (n+2) → X => (x i, x j, x k))
      (Measure.pi (fun _ : Fin (n+2) => ν))
      (ν.prod (ν.prod ν)) := by

  obtain ⟨j', hj'⟩ :=
    Fin.exists_succAbove_eq hij.symm

  obtain ⟨k', hk'⟩ :=
    Fin.exists_succAbove_eq hik.symm

  have hjk' : j' ≠ k' := by
    intro he
    apply hjk
    rw [← hj', ← hk', he]

  have hs :=
    measurePreserving_piFinSuccAbove
      (fun _ : Fin (n+2) => ν) i

  have hp := pair_marginal ν j' k' hjk'

  have h :=
    ((MeasurePreserving.id ν).prod hp).comp hs

  rw [← hj', ← hk']
  exact h

theorem quadruple_marginal
    {n : ℕ}
    (ν : Measure X) [IsProbabilityMeasure ν]
    (i j k l : Fin (n+3))
    (hij : i ≠ j)
    (hik : i ≠ k)
    (hil : i ≠ l)
    (hjk : j ≠ k)
    (hjl : j ≠ l)
    (hkl : k ≠ l) :
    MeasurePreserving
      (fun x : Fin (n+3) → X =>
        (x i, x j, x k, x l))
      (Measure.pi (fun _ : Fin (n+3) => ν))
      (ν.prod (ν.prod (ν.prod ν))) := by

  obtain ⟨j', hj'⟩ :=
    Fin.exists_succAbove_eq hij.symm

  obtain ⟨k', hk'⟩ :=
    Fin.exists_succAbove_eq hik.symm

  obtain ⟨l', hl'⟩ :=
    Fin.exists_succAbove_eq hil.symm

  have hjk' : j' ≠ k' := by
    intro he
    apply hjk
    rw [← hj', ← hk', he]

  have hjl' : j' ≠ l' := by
    intro he
    apply hjl
    rw [← hj', ← hl', he]

  have hkl' : k' ≠ l' := by
    intro he
    apply hkl
    rw [← hk', ← hl', he]

  have hs :=
    measurePreserving_piFinSuccAbove
      (fun _ : Fin (n+3) => ν) i

  have ht := triple_marginal
    ν j' k' l' hjk' hjl' hkl'

  have h :=
    ((MeasurePreserving.id ν).prod ht).comp hs

  rw [← hj', ← hk', ← hl']
  exact h

theorem paired_quadruple_marginal
    {n : ℕ}
    (ν : Measure X) [IsProbabilityMeasure ν]
    (i j k l : Fin (n+3))
    (hij : i ≠ j)
    (hik : i ≠ k)
    (hil : i ≠ l)
    (hjk : j ≠ k)
    (hjl : j ≠ l)
    (hkl : k ≠ l) :
    MeasurePreserving
      (fun x : Fin (n+3) → X =>
        ((x i, x j), (x k, x l)))
      (Measure.pi (fun _ : Fin (n+3) => ν))
      ((ν.prod ν).prod (ν.prod ν)) := by

  have h := quadruple_marginal
    ν i j k l hij hik hil hjk hjl hkl

  exact
    (measurePreserving_prodAssoc
      ν ν (ν.prod ν)).symm.comp h

theorem preserving_lintegral
    {A B : Type*}
    [MeasurableSpace A] [MeasurableSpace B]
    (μ : Measure A) (ν : Measure B)
    (f : A → B) (h : MeasurePreserving f μ ν)
    (g : B → ℝ≥0∞) (hg : Measurable g) :
    (∫⁻ x, g (f x) ∂μ) = ∫⁻ y, g y ∂ν := by

  have hm :
      (∫⁻ y, g y ∂Measure.map f μ) =
        ∫⁻ x, g (f x) ∂μ :=
    lintegral_map hg h.measurable

  rw [h.map_eq] at hm
  exact hm.symm

end
end Chronos.DimensionMarginals

#print axioms Chronos.DimensionMarginals.pair_marginal
#print axioms Chronos.DimensionMarginals.triple_marginal
#print axioms Chronos.DimensionMarginals.quadruple_marginal
#print axioms Chronos.DimensionMarginals.paired_quadruple_marginal
#print axioms Chronos.DimensionMarginals.preserving_lintegral
