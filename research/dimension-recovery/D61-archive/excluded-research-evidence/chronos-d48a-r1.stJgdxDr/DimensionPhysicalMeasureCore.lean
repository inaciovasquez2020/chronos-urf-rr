import Mathlib.MeasureTheory.Measure.WithDensity

open Set MeasureTheory
open scoped ENNReal

noncomputable section

namespace Chronos.DimensionPhysicalMeasureCore

variable {X : Type*} [MeasurableSpace X]

def weightedMeasure
    (μ : Measure X)
    (C : Set X)
    (ρ : X → ℝ≥0∞) : Measure X :=
  μ.withDensity (C.indicator ρ)

theorem weightedMeasure_apply
    (μ : Measure X)
    (C A : Set X)
    (ρ : X → ℝ≥0∞)
    (hC : MeasurableSet C)
    (hA : MeasurableSet A) :
    weightedMeasure μ C ρ A =
      ∫⁻ x in C ∩ A, ρ x ∂μ := by
  rw [weightedMeasure,
    MeasureTheory.withDensity_apply _ hA,
    lintegral_indicator hC,
    Measure.restrict_restrict hC]

theorem weightedMeasure_total
    (μ : Measure X)
    (C : Set X)
    (ρ : X → ℝ≥0∞) :
    weightedMeasure μ C ρ univ =
      ∫⁻ x, C.indicator ρ x ∂μ := by
  rw [weightedMeasure,
    MeasureTheory.withDensity_apply _ MeasurableSet.univ]
  simp

theorem weightedMeasure_bounds
    (μ : Measure X)
    (C : Set X)
    (ρ : X → ℝ≥0∞)
    (lo hi : ℝ≥0∞)
    (hC : MeasurableSet C)
    (hlo : ∀ x ∈ C, lo ≤ ρ x)
    (hhi : ∀ x ∈ C, ρ x ≤ hi) :
    lo * μ C ≤ weightedMeasure μ C ρ univ ∧
      weightedMeasure μ C ρ univ ≤ hi * μ C := by
  classical

  have hlow :
      C.indicator (fun _ : X => lo) ≤
        C.indicator ρ := by
    intro x
    by_cases hx : x ∈ C
    · simpa [Set.indicator, hx] using hlo x hx
    · simp [Set.indicator, hx]

  have hupp :
      C.indicator ρ ≤
        C.indicator (fun _ : X => hi) := by
    intro x
    by_cases hx : x ∈ C
    · simpa [Set.indicator, hx] using hhi x hx
    · simp [Set.indicator, hx]

  constructor
  · calc
      lo * μ C =
          ∫⁻ x, C.indicator (fun _ : X => lo) x ∂μ :=
        (lintegral_indicator_const hC lo).symm
      _ ≤ ∫⁻ x, C.indicator ρ x ∂μ :=
        lintegral_mono hlow
      _ = weightedMeasure μ C ρ univ :=
        (weightedMeasure_total μ C ρ).symm
  · calc
      weightedMeasure μ C ρ univ =
          ∫⁻ x, C.indicator ρ x ∂μ :=
        weightedMeasure_total μ C ρ
      _ ≤ ∫⁻ x, C.indicator (fun _ : X => hi) x ∂μ :=
        lintegral_mono hupp
      _ = hi * μ C :=
        lintegral_indicator_const hC hi

end Chronos.DimensionPhysicalMeasureCore

#print axioms Chronos.DimensionPhysicalMeasureCore.weightedMeasure_apply
#print axioms Chronos.DimensionPhysicalMeasureCore.weightedMeasure_total
#print axioms Chronos.DimensionPhysicalMeasureCore.weightedMeasure_bounds
