import Mathlib.MeasureTheory.Measure.Prod
import Mathlib.MeasureTheory.Measure.Lebesgue.Basic
import Mathlib.Tactic

/-! First continuum verification gate, not a compiled certificate.
Pinned to the Chronos causal-projection receipt: Lean 4.29.0,
Mathlib 69cbc416b3f58ba11e331db067644d0508e78341.
The target uses actual product Lebesgue measure, not an algebraic substitute. -/

open MeasureTheory Set
open scoped ENNReal

namespace Chronos.CosmologyBridge.Continuum

def stripRegion (a b d : ℝ) : Set (ℝ × ℝ) :=
  {z | z.1 ∈ Icc (-a) a ∧ z.2 ∈ Icc (-b) b ∧ |z.1 - z.2| ≤ d}

theorem measurableSet_stripRegion (a b d : ℝ) :
    MeasurableSet (stripRegion a b d) := by
  have h1 : MeasurableSet {z : ℝ × ℝ | z.1 ∈ Icc (-a) a} :=
    measurable_fst measurableSet_Icc
  have h2 : MeasurableSet {z : ℝ × ℝ | z.2 ∈ Icc (-b) b} :=
    measurable_snd measurableSet_Icc
  have h3 : MeasurableSet {z : ℝ × ℝ | |z.1 - z.2| ≤ d} :=
    measurableSet_le (by fun_prop) measurable_const
  exact h1.inter (h2.inter h3)

/-- The exact vertical section, including empty sections and endpoints. -/
theorem stripRegion_section (a b d x : ℝ) :
    Prod.mk x ⁻¹' stripRegion a b d =
      if x ∈ Icc (-a) a then Icc (max (-b) (x-d)) (min b (x+d)) else ∅ := by
  classical
  by_cases hx : x ∈ Icc (-a) a
  · rw [if_pos hx]
    ext y
    change (x ∈ Icc (-a) a ∧ y ∈ Icc (-b) b ∧ |x-y| ≤ d) ↔
      y ∈ Icc (max (-b) (x-d)) (min b (x+d))
    simp only [hx, true_and, mem_Icc, max_le_iff, le_min_iff, abs_le]
    constructor <;> intro h <;> rcases h with ⟨⟨h1,h2⟩,h3,h4⟩
    · exact ⟨⟨h1, by linarith⟩, h2, by linarith⟩
    · exact ⟨⟨h1,h3⟩, by linarith, by linarith⟩
  · rw [if_neg hx]
    ext y
    change (x ∈ Icc (-a) a ∧ y ∈ Icc (-b) b ∧ |x-y| ≤ d) ↔ y ∈ (∅ : Set ℝ)
    simp [hx]

/-- Exact vertical section mass, using the actual Lebesgue measure of an interval. -/
theorem stripRegion_section_volume (a b d x : ℝ) :
    (volume : Measure ℝ) (Prod.mk x ⁻¹' stripRegion a b d) =
      if x ∈ Icc (-a) a then
        ENNReal.ofReal (min b (x+d) - max (-b) (x-d)) else 0 := by
  classical
  rw [stripRegion_section]
  split <;> simp [Real.volume_Icc]

/-- First continuum closure gate: product measure equals a genuine slice integral.
No conditional-distribution or integral-evaluation assumption occurs here. -/
theorem stripRegion_prod_volume_eq_lintegral (a b d : ℝ) :
    ((volume : Measure ℝ).prod volume) (stripRegion a b d) =
      ∫⁻ x : ℝ, (if x ∈ Icc (-a) a then
        ENNReal.ofReal (min b (x+d) - max (-b) (x-d)) else 0) ∂volume := by
  rw [Measure.prod_apply (measurableSet_stripRegion a b d)]
  exact lintegral_congr (stripRegion_section_volume a b d)

#print axioms measurableSet_stripRegion
#print axioms stripRegion_section
#print axioms stripRegion_section_volume
#print axioms stripRegion_prod_volume_eq_lintegral

end Chronos.CosmologyBridge.Continuum
