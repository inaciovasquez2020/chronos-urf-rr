import FourEventEncoding
import Mathlib.MeasureTheory.Measure.Prod
import Mathlib.Tactic

open MeasureTheory Set
open scoped ENNReal BigOperators

namespace Chronos.FinitePushforward

open Chronos.DimensionFinite
open Chronos.DimensionBridge
open Chronos.DimensionEncoding

noncomputable section

variable {Ω : Type*} [MeasurableSpace Ω]

theorem fiber_mass_sum
    (μ : Measure Ω) [IsProbabilityMeasure μ]
    (c : Ω → Code) (hc : Measurable c) :
    (∑ k : Code, μ (c ⁻¹' {k})) = 1 := by
  classical
  let A : Code → Set Ω :=
    fun k => c ⁻¹' {k}

  have hd :
      PairwiseDisjoint
        (↑(Finset.univ : Finset Code) : Set Code) A := by
    intro i hi j hj hij
    apply Set.disjoint_left.mpr
    intro x hxi hxj
    have h₁ : c x = i := by simpa [A] using hxi
    have h₂ : c x = j := by simpa [A] using hxj
    exact hij (h₁.symm.trans h₂)

  have hm : ∀ k ∈ (Finset.univ : Finset Code),
      MeasurableSet (A k) := by
    intro k hk
    exact hc (measurableSet_singleton k)

  have hu :
      (⋃ k ∈ (Finset.univ : Finset Code), A k) =
        (Set.univ : Set Ω) := by
    ext x
    constructor
    · intro _
      exact Set.mem_univ x
    · intro _
      apply Set.mem_iUnion.mpr
      refine ⟨c x, ?_⟩
      apply Set.mem_iUnion.mpr
      exact ⟨Finset.mem_univ _, by simp [A]⟩

  have h := measure_biUnion_finset
    (μ := μ) hd hm
  rw [hu, measure_univ] at h
  exact h.symm

theorem fiber_real_mass_sum
    (μ : Measure Ω) [IsProbabilityMeasure μ]
    (c : Ω → Code) (hc : Measurable c) :
    (∑ k : Code, (μ (c ⁻¹' {k})).toReal) = 1 := by
  classical
  have hf :
      ∀ k ∈ (Finset.univ : Finset Code),
        μ (c ⁻¹' {k}) ≠ ∞ :=
    fun k _ => measure_ne_top μ _
  have h := ENNReal.toReal_sum hf
  rw [fiber_mass_sum μ c hc] at h
  simpa using h.symm

theorem fiber_support
    (μ : Measure Ω)
    (c : Ω → Code)
    (hvalid : ∀ x, valid (decode (c x).val) = true)
    (k : Code)
    (hk : (μ (c ⁻¹' {k})).toReal ≠ 0) :
    valid (decode k.val) = true := by
  classical
  by_contra h
  have he :
      c ⁻¹' ({k} : Set Code) = (∅ : Set Ω) := by
    ext x
    constructor
    · intro hx
      have hx' : c x = k := by simpa using hx
      have hv := hvalid x
      rw [hx'] at hv
      exact False.elim (h hv)
    · intro hx
      simp at hx
  exact hk (by simp [he])

def pushforwardLaw
    (μ : Measure Ω) [IsProbabilityMeasure μ]
    (c : Ω → Code)
    (hc : Measurable c)
    (hvalid : ∀ x, valid (decode (c x).val) = true) :
    Law where
  weight := fun k => (μ (c ⁻¹' {k})).toReal
  nonnegative := fun _ => ENNReal.toReal_nonneg
  normalized := fiber_real_mass_sum μ c hc
  supported := fiber_support μ c hvalid

theorem pushforwardLaw_weight
    (μ : Measure Ω) [IsProbabilityMeasure μ]
    (c : Ω → Code)
    (hc : Measurable c)
    (hvalid : ∀ x, valid (decode (c x).val) = true)
    (k : Code) :
    (pushforwardLaw μ c hc hvalid).weight k =
      (μ (c ⁻¹' {k})).toReal := rfl

theorem encode_measurable
    (r : Ω → Rel)
    (hr : ∀ i j : ℕ,
      MeasurableSet {x : Ω | r x i j = true}) :
    Measurable (fun x => encode (r x)) := by
  classical
  have hd (i j : ℕ) :
      Measurable
        (fun x => directedDigit (r x) i j) := by
    unfold directedDigit
    exact Measurable.ite (hr i j) measurable_const
      (Measurable.ite (hr j i)
        measurable_const measurable_const)

  let pack6 :
      Fin 3 × Fin 3 × Fin 3 ×
        Fin 3 × Fin 3 × Fin 3 → Code :=
    fun t =>
      ⟨pack
        t.1
        t.2.1
        t.2.2.1
        t.2.2.2.1
        t.2.2.2.2.1
        t.2.2.2.2.2,
        (pack_spec
          t.1
          t.2.1
          t.2.2.1
          t.2.2.2.1
          t.2.2.2.2.1
          t.2.2.2.2.2).1⟩

  have ht :
      Measurable (fun x : Ω =>
        (directedDigit (r x) 0 1,
         directedDigit (r x) 0 2,
         directedDigit (r x) 0 3,
         directedDigit (r x) 1 2,
         directedDigit (r x) 1 3,
         directedDigit (r x) 2 3)) :=
    (hd 0 1).prodMk
      ((hd 0 2).prodMk
        ((hd 0 3).prodMk
          ((hd 1 2).prodMk
            ((hd 1 3).prodMk (hd 2 3)))))

  exact (measurable_of_countable pack6).comp ht

#print axioms fiber_mass_sum
#print axioms fiber_real_mass_sum
#print axioms fiber_support
#print axioms pushforwardLaw
#print axioms pushforwardLaw_weight
#print axioms encode_measurable

end

end Chronos.FinitePushforward
