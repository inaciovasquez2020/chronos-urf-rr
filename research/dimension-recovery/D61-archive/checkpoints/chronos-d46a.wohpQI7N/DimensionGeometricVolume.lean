import DimensionReferenceVolume
import DimensionMetricDiamond
import Mathlib

set_option maxHeartbeats 2000000

namespace Chronos.DimensionGeometricVolume

open Set MeasureTheory MeasureTheory.Measure
open scoped ENNReal

open Chronos.DimensionCausalEndpoint
open Chronos.DimensionReferenceVolume

noncomputable section

variable {E : Type*}
  [NormedAddCommGroup E]
  [NormedSpace ℝ E]
  [FiniteDimensional ℝ E]
  [MeasurableSpace E]
  [BorelSpace E]

variable (μ : Measure (ℝ × E))
  [IsAddHaarMeasure μ]

theorem reference_cross_product
    (l h : ℝ)
    (hl : 0 < l) (hh : 0 < h) :
    ENNReal.ofReal (l ^ Module.finrank ℝ E) *
      μ (speedDiamond h) =
    ENNReal.ofReal (h ^ Module.finrank ℝ E) *
      μ (speedDiamond l) := by
  rw [exact_reference_volume μ h hh,
      exact_reference_volume μ l hl]
  ac_rfl

theorem reference_volume_comparison
    (l h r : ℝ)
    (hl : 0 < l) (hh : 0 < h)
    (hr : 0 ≤ r)
    (hbudget :
      h ^ Module.finrank ℝ E ≤
        r * l ^ Module.finrank ℝ E) :
    μ (speedDiamond h) ≤
      ENNReal.ofReal r * μ (speedDiamond l) := by
  rw [exact_reference_volume μ h hh,
      exact_reference_volume μ l hl]
  rw [← mul_assoc,
      ← ENNReal.ofReal_mul hr]
  exact mul_le_mul_right'
    (ENNReal.ofReal_le_ofReal hbudget) _

theorem curved_volume_positive
    (C : Set (ℝ × E))
    (l : ℝ) (hl : 0 < l)
    (hinner : speedDiamond l ⊆ C) :
    0 < μ C := by
  exact lt_of_lt_of_le
    (reference_volume_positive μ l hl)
    (measure_mono hinner)

theorem curved_volume_finite
    (C : Set (ℝ × E))
    (h : ℝ) (hh : 0 < h)
    (houter : C ⊆ speedDiamond h) :
    μ C < ⊤ := by
  exact lt_of_le_of_lt
    (measure_mono houter)
    (reference_volume_finite μ h hh)

theorem curved_volume_comparison
    (C : Set (ℝ × E))
    (l h r : ℝ)
    (hl : 0 < l) (hh : 0 < h)
    (hr : 0 ≤ r)
    (hinner : speedDiamond l ⊆ C)
    (houter : C ⊆ speedDiamond h)
    (hbudget :
      h ^ Module.finrank ℝ E ≤
        r * l ^ Module.finrank ℝ E) :
    0 < μ C ∧
      μ C < ⊤ ∧
      μ (speedDiamond l) ≤ μ C ∧
      μ C ≤ ENNReal.ofReal r *
        μ (speedDiamond l) := by
  refine ⟨
    curved_volume_positive μ C l hl hinner,
    curved_volume_finite μ C h hh houter,
    measure_mono hinner,
    ?_⟩
  exact le_trans
    (measure_mono houter)
    (reference_volume_comparison
      μ l h r hl hh hr hbudget)

end
end Chronos.DimensionGeometricVolume

#print axioms Chronos.DimensionGeometricVolume.reference_cross_product
#print axioms Chronos.DimensionGeometricVolume.reference_volume_comparison
#print axioms Chronos.DimensionGeometricVolume.curved_volume_positive
#print axioms Chronos.DimensionGeometricVolume.curved_volume_finite
#print axioms Chronos.DimensionGeometricVolume.curved_volume_comparison
