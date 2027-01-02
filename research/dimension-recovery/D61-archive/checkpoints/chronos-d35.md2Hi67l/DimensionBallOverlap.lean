import Mathlib
import DimensionReflection
import DimensionMeasureReflection

open Set MeasureTheory

namespace Chronos.DimensionBallOverlap

open Chronos.DimensionReflection
open Chronos.DimensionMeasureReflection

variable {E : Type*}
variable [NormedAddCommGroup E]
variable [MeasurableSpace E] [BorelSpace E]

def axialReflect (a b : ℝ) (p : ℝ × E) :
    ℝ × E :=
  (reflect a b p.1, p.2)

def axialSq (c : ℝ) (p : ℝ × E) : ℝ :=
  distanceSq c p.1 (‖p.2‖ ^ 2)

def overlap (c r s : ℝ) : Set (ℝ × E) :=
  {p | axialSq 0 p ≤ r ∧ axialSq c p ≤ s}

theorem axialSq_continuous (c : ℝ) :
    Continuous (axialSq c : ℝ × E → ℝ) := by
  unfold axialSq distanceSq
  fun_prop

theorem overlap_measurable (c r s : ℝ) :
    MeasurableSet (overlap c r s : Set (ℝ × E)) := by
  have h₁ :
      MeasurableSet {p : ℝ × E | axialSq 0 p ≤ r} :=
    isClosed_le (axialSq_continuous 0)
      continuous_const |>.measurableSet
  have h₂ :
      MeasurableSet {p : ℝ × E | axialSq c p ≤ s} :=
    isClosed_le (axialSq_continuous c)
      continuous_const |>.measurableSet
  exact h₁.inter h₂

theorem axial_reflection_preserving
    (a b : ℝ) (ν : Measure E) [SFinite ν] :
    MeasurePreserving
      (axialReflect a b : ℝ × E → ℝ × E)
      ((volume : Measure ℝ).prod ν)
      ((volume : Measure ℝ).prod ν) := by
  have h :
      MeasurePreserving
        (fun x : ℝ => a + b - x)
        (volume : Measure ℝ)
        (volume : Measure ℝ) :=
    (volume : Measure ℝ).measurePreserving_sub_left (a+b)
  exact h.prod (MeasurePreserving.id ν)

theorem axial_far_to_near
    (a b r s : ℝ)
    (ha : 0 ≤ a) (hab : a ≤ b)
    (p : ℝ × E)
    (hp : p ∈ overlap b r s \ overlap a r s) :
    axialReflect a b p ∈
      overlap a r s \ overlap b r s := by
  have hc : axialSq 0 p ≤ r := hp.1.1
  have hb : axialSq b p ≤ s := hp.1.2
  have hn : s < axialSq a p := by
    apply lt_of_not_ge
    intro h
    exact hp.2 ⟨hc, h⟩
  have H := reflection_far_to_near
    a b p.1 (‖p.2‖ ^ 2) r s ha hab hc hb hn
  refine ⟨⟨H.1, H.2.1⟩, ?_⟩
  intro h
  exact (not_le_of_gt H.2.2) h.2

theorem axial_overlap_antitone
    (ν : Measure E) [SFinite ν]
    (a b r s : ℝ)
    (ha : 0 ≤ a) (hab : a ≤ b) :
    ((volume : Measure ℝ).prod ν)
        (overlap b r s) ≤
      ((volume : Measure ℝ).prod ν)
        (overlap a r s) := by
  exact reflection_overlap_comparison
    ((volume : Measure ℝ).prod ν)
    (axialReflect a b)
    (overlap a r s)
    (overlap b r s)
    (overlap_measurable a r s)
    (overlap_measurable b r s)
    (axial_reflection_preserving a b ν)
    (axial_far_to_near a b r s ha hab)

end Chronos.DimensionBallOverlap

#print axioms Chronos.DimensionBallOverlap.axialSq_continuous
#print axioms Chronos.DimensionBallOverlap.overlap_measurable
#print axioms Chronos.DimensionBallOverlap.axial_reflection_preserving
#print axioms Chronos.DimensionBallOverlap.axial_far_to_near
#print axioms Chronos.DimensionBallOverlap.axial_overlap_antitone
