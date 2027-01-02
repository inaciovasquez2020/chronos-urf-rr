import Mathlib

open Set MeasureTheory

namespace Chronos.DimensionMeasureReflection

theorem reflection_difference_comparison
    {X : Type*} [MeasurableSpace X]
    (μ : Measure X)
    (f : X → X)
    (A B : Set X)
    (hA : MeasurableSet A)
    (hB : MeasurableSet B)
    (hf : MeasurePreserving f μ μ)
    (hmap : ∀ x ∈ B \ A, f x ∈ A \ B) :
    μ (B \ A) ≤ μ (A \ B) := by
  have hsub : B \ A ⊆ f ⁻¹' (A \ B) := by
    intro x hx
    exact hmap x hx
  calc
    μ (B \ A) ≤ μ (f ⁻¹' (A \ B)) :=
      measure_mono hsub
    _ = μ (A \ B) :=
      hf.measure_preimage (hA.diff hB).nullMeasurableSet

theorem reflection_overlap_comparison
    {X : Type*} [MeasurableSpace X]
    (μ : Measure X)
    (f : X → X)
    (A B : Set X)
    (hA : MeasurableSet A)
    (hB : MeasurableSet B)
    (hf : MeasurePreserving f μ μ)
    (hmap : ∀ x ∈ B \ A, f x ∈ A \ B) :
    μ B ≤ μ A := by
  have h := reflection_difference_comparison
    μ f A B hA hB hf hmap
  calc
    μ B = μ (B \ A) + μ (B ∩ A) :=
      (measure_diff_add_inter B hA).symm
    _ ≤ μ (A \ B) + μ (B ∩ A) := by
      gcongr
    _ = μ (A \ B) + μ (A ∩ B) := by
      rw [Set.inter_comm B A]
    _ = μ A :=
      measure_diff_add_inter A hB

end Chronos.DimensionMeasureReflection

#print axioms Chronos.DimensionMeasureReflection.reflection_difference_comparison
#print axioms Chronos.DimensionMeasureReflection.reflection_overlap_comparison
