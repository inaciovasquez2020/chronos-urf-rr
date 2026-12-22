import PhysicalFinalScalar
import PhysicalLensMass
import LorentzBase

open MeasureTheory Set
open scoped ENNReal

namespace ChronosFinite

open Chronos.FourEvent

noncomputable section

theorem physical_diamond_strict_endpoints
    (x : Event) :
    x ∈ diamond ↔
      physicalChronologicalBefore (0 : Event) x ∧
      physicalChronologicalBefore x (1,0) := by
  change
    (‖x.2‖ < x.1 ∧ ‖x.2‖ < 1-x.1) ↔
      (‖x.2-0‖ < x.1-0 ∧
        ‖0-x.2‖ < 1-x.1)
  simp [norm_neg]

theorem physical_generic_diamond_match :
    diamond =
      Chronos.MinkowskiDiamond.diamond
        (0 : Event)
        Chronos.MinkowskiDiamond.tip := by
  ext p
  change
    (‖p.2‖ < p.1 ∧ ‖p.2‖ < 1-p.1) ↔
      (‖p.2-0‖ < p.1-0 ∧
        ‖0-p.2‖ < 1-p.1)
  simp [norm_neg]

theorem physical_event_dimension :
    Module.finrank ℝ Event = 4 := by
  change Module.finrank ℝ
    (ℝ × EuclideanSpace ℝ (Fin 3)) = 4
  simp [Module.finrank_prod]

theorem physical_normalized_subdiamond_volume
    (a b : Event)
    (hab : Chronos.MinkowskiDiamond.precedes a b) :
    ((volume : Measure Event) diamond)⁻¹ *
      volume (Chronos.MinkowskiDiamond.diamond a b) =
      ENNReal.ofReal
        (((b.1-a.1)^2-‖b.2-a.2‖^2)^2) := by
  have hstrict := hab
  change ‖b.2-a.2‖ < b.1-a.1 at hstrict

  have hnorm : 0 ≤ ‖b.2-a.2‖ :=
    norm_nonneg _

  have hpos :
      0 ≤ (b.1-a.1)^2-‖b.2-a.2‖^2 := by
    have hp :
        0 ≤
          ((b.1-a.1)-‖b.2-a.2‖) *
          ((b.1-a.1)+‖b.2-a.2‖) :=
      mul_nonneg (by linarith) (by linarith)
    nlinarith only [hp]

  have hsqrt :
      (Real.sqrt
        ((b.1-a.1)^2-‖b.2-a.2‖^2))^4 =
        ((b.1-a.1)^2-‖b.2-a.2‖^2)^2 := by
    rw [show (4 : ℕ) = 2*2 by decide,
      pow_mul, Real.sq_sqrt hpos]

  letI : (volume : Measure Event).IsAddHaarMeasure := by
    change ((volume : Measure ℝ).prod
      (volume : Measure Space)).IsAddHaarMeasure
    infer_instance

  rw [Chronos.MinkowskiVolume.diamond_volume_scaling
        (volume : Measure Event) a b hab,
      physical_event_dimension,
      hsqrt,
      ← physical_generic_diamond_match]

  rw [mul_comm
    (ENNReal.ofReal
      (((b.1-a.1)^2-‖b.2-a.2‖^2)^2))
    ((volume : Measure Event) diamond)]

  rw [← mul_assoc]

  rw [ENNReal.inv_mul_cancel
    (ne_of_gt diamond_volume_pos)
    (ne_of_lt diamond_volume_lt_top)]

  simp

theorem physical_single_future_polynomial
    (y : Event)
    (hy : y ∈ diamond) :
    futureMass y y =
      ENNReal.ofReal
        (((1-y.1)^2-‖y.2‖^2)^2) := by
  have hend :=
    (physical_diamond_strict_endpoints y).mp hy

  have htip :
      Chronos.MinkowskiDiamond.precedes
        y ((1,0) : Event) :=
    hend.2

  have hset :
      physicalStrictCommonFuture y y ∩ diamond =
        Chronos.MinkowskiDiamond.diamond
          y ((1,0) : Event) := by
    ext z
    change
      ((physicalChronologicalBefore y z ∧
        physicalChronologicalBefore y z) ∧
          z ∈ diamond) ↔
        (physicalChronologicalBefore y z ∧
          physicalChronologicalBefore z (1,0))

    rw [physical_diamond_strict_endpoints]

    constructor
    · rintro ⟨⟨hyz,_⟩,⟨_,hzt⟩⟩
      exact ⟨hyz,hzt⟩
    · rintro ⟨hyz,hzt⟩
      have h0z :
          physicalChronologicalBefore
            (0 : Event) z := by
        first
        | exact physical_chronology_transitive
            _ _ _ hend.1 hyz
        | exact physical_chronology_transitive
            hend.1 hyz
      exact ⟨⟨hyz,hyz⟩,⟨h0z,hzt⟩⟩

  rw [← physical_strict_common_future_mass y y]

  unfold uniform

  rw [Measure.smul_apply, smul_eq_mul,
    Measure.restrict_apply
      (physical_strict_common_future_measurable y y),
    hset,
    physical_normalized_subdiamond_volume
      y (1,0) htip]

  simp [norm_neg]

def physicalStrictPast (y : Event) : Set Event :=
  {x | physicalChronologicalBefore x y}

theorem physical_strict_past_measurable
    (y : Event) :
    MeasurableSet (physicalStrictPast y) := by
  change MeasurableSet
    {x : Event | ‖y.2-x.2‖ < y.1-x.1}
  have hn :
      Measurable (fun x : Event => ‖y.2-x.2‖) := by
    fun_prop
  have ht :
      Measurable (fun x : Event => y.1-x.1) := by
    fun_prop
  exact measurableSet_lt hn ht

theorem physical_strict_past_polynomial
    (y : Event)
    (hy : y ∈ diamond) :
    uniform (physicalStrictPast y) =
      ENNReal.ofReal
        ((y.1^2-‖y.2‖^2)^2) := by
  have hend :=
    (physical_diamond_strict_endpoints y).mp hy

  have h0 :
      Chronos.MinkowskiDiamond.precedes
        (0 : Event) y :=
    hend.1

  have hset :
      physicalStrictPast y ∩ diamond =
        Chronos.MinkowskiDiamond.diamond
          (0 : Event) y := by
    ext x
    change
      (physicalChronologicalBefore x y ∧
        x ∈ diamond) ↔
        (physicalChronologicalBefore (0 : Event) x ∧
          physicalChronologicalBefore x y)

    rw [physical_diamond_strict_endpoints]

    constructor
    · rintro ⟨hxy,⟨h0x,_⟩⟩
      exact ⟨h0x,hxy⟩
    · rintro ⟨h0x,hxy⟩
      have hxt :
          physicalChronologicalBefore x (1,0) := by
        first
        | exact physical_chronology_transitive
            _ _ _ hxy hend.2
        | exact physical_chronology_transitive
            hxy hend.2
      exact ⟨hxy,⟨h0x,hxt⟩⟩

  unfold uniform

  rw [Measure.smul_apply, smul_eq_mul,
    Measure.restrict_apply
      (physical_strict_past_measurable y),
    hset,
    physical_normalized_subdiamond_volume
      (0 : Event) y h0]

  simp

end

end ChronosFinite

#print axioms ChronosFinite.physical_diamond_strict_endpoints
#print axioms ChronosFinite.physical_generic_diamond_match
#print axioms ChronosFinite.physical_event_dimension
#print axioms ChronosFinite.physical_normalized_subdiamond_volume
#print axioms ChronosFinite.physical_single_future_polynomial
#print axioms ChronosFinite.physical_strict_past_measurable
#print axioms ChronosFinite.physical_strict_past_polynomial

