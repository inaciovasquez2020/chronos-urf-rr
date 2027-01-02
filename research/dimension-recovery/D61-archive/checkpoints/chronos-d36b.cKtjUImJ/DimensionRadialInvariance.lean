import Mathlib

open Set MeasureTheory

namespace Chronos.DimensionRadialInvariance

variable {E : Type*}
variable [NormedAddCommGroup E]
variable [InnerProductSpace ℝ E]
variable [FiniteDimensional ℝ E]
variable [MeasurableSpace E] [BorelSpace E]

def ballOverlap (v : E) (r s : ℝ) : Set E :=
  {x | ‖x‖ ≤ r ∧ ‖x - v‖ ≤ s}

theorem ballOverlap_measurable
    (v : E) (r s : ℝ) :
    MeasurableSet (ballOverlap v r s) := by
  have h₁ :
      MeasurableSet {x : E | ‖x‖ ≤ r} :=
    (isClosed_le continuous_norm continuous_const).measurableSet
  have h₂ :
      MeasurableSet {x : E | ‖x - v‖ ≤ s} :=
    (isClosed_le
      (continuous_id.sub continuous_const).norm
      continuous_const).measurableSet
  exact h₁.inter h₂

theorem isometry_overlap_preimage
    (T : E ≃ₗᵢ[ℝ] E)
    (v : E) (r s : ℝ) :
    T ⁻¹' ballOverlap (T v) r s =
      ballOverlap v r s := by
  ext x
  change
    (‖T x‖ ≤ r ∧ ‖T x - T v‖ ≤ s) ↔
    (‖x‖ ≤ r ∧ ‖x - v‖ ≤ s)
  rw [← T.map_sub, T.norm_map, T.norm_map]

theorem isometry_overlap_volume
    (T : E ≃ₗᵢ[ℝ] E)
    (v : E) (r s : ℝ) :
    (volume : Measure E)
      (ballOverlap (T v) r s) =
    volume (ballOverlap v r s) := by
  have hp :
      MeasurePreserving T
        (volume : Measure E) volume :=
    T.measurePreserving
  calc
    volume (ballOverlap (T v) r s) =
        volume (T ⁻¹' ballOverlap (T v) r s) :=
      (hp.measure_preimage
        (ballOverlap_measurable (T v) r s).nullMeasurableSet).symm
    _ = volume (ballOverlap v r s) := by
      rw [isometry_overlap_preimage]

theorem equal_norm_isometry
    (v w : E) (h : ‖v‖ = ‖w‖) :
    ∃ T : E ≃ₗᵢ[ℝ] E, T v = w := by
  exact ⟨Submodule.reflection (ℝ ∙ (v - w))ᗮ,
    Submodule.reflection_sub h⟩

theorem overlap_radial_invariance
    (v w : E) (r s : ℝ)
    (h : ‖v‖ = ‖w‖) :
    (volume : Measure E) (ballOverlap v r s) =
      volume (ballOverlap w r s) := by
  obtain ⟨T, hT⟩ := equal_norm_isometry v w h
  have H := isometry_overlap_volume T v r s
  rw [hT] at H
  exact H.symm

end Chronos.DimensionRadialInvariance

#print axioms Chronos.DimensionRadialInvariance.ballOverlap_measurable
#print axioms Chronos.DimensionRadialInvariance.isometry_overlap_preimage
#print axioms Chronos.DimensionRadialInvariance.isometry_overlap_volume
#print axioms Chronos.DimensionRadialInvariance.equal_norm_isometry
#print axioms Chronos.DimensionRadialInvariance.overlap_radial_invariance
