import PrefixNoncancellation
import PhysicalExchangeability

open MeasureTheory Set
open scoped ENNReal

namespace ChronosFinite.Perturbation

noncomputable section

abbrev ReversalEvent := Chronos.FourEvent.Event

def physicalReverseEvent (x : ReversalEvent) :
    ReversalEvent :=
  (1 - x.1, -x.2)

theorem physical_reverse_involution (x : ReversalEvent) :
    physicalReverseEvent (physicalReverseEvent x) = x := by
  apply Prod.ext
  · change 1 - (1 - x.1) = x.1
    ring
  · change -(-x.2) = x.2
    simp

theorem physical_reverse_chronology
    (x y : ReversalEvent) :
    physicalChronologicalBefore
      (physicalReverseEvent y)
      (physicalReverseEvent x) ↔
    physicalChronologicalBefore x y := by
  unfold physicalChronologicalBefore
  change ‖-x.2 - (-y.2)‖ <
      (1 - x.1) - (1 - y.1) ↔
    ‖y.2 - x.2‖ < y.1 - x.1
  have hs : -x.2 - (-y.2) = y.2 - x.2 := by
    abel
  have ht : (1 - x.1) - (1 - y.1) =
      y.1 - x.1 := by ring
  rw [hs, ht]

theorem physical_reverse_diamond :
    physicalReverseEvent ⁻¹' Chronos.FourEvent.diamond =
      Chronos.FourEvent.diamond := by
  ext x
  change
    (‖-x.2‖ < 1 - x.1 ∧
      ‖-x.2‖ < 1 - (1 - x.1)) ↔
    (‖x.2‖ < x.1 ∧ ‖x.2‖ < 1 - x.1)
  have ht : 1 - (1 - x.1) = x.1 := by ring
  rw [norm_neg, ht, and_comm]

theorem physical_reverse_volume_preserving :
    MeasurePreserving physicalReverseEvent
      (volume : Measure ReversalEvent)
      (volume : Measure ReversalEvent) := by
  letI : (volume : Measure ReversalEvent).IsAddHaarMeasure := by
    change ((volume : Measure ℝ).prod
      (volume : Measure (EuclideanSpace ℝ (Fin 3)))).IsAddHaarMeasure
    infer_instance
  let tip : ReversalEvent := (1, 0)
  have hn : MeasurePreserving
      (fun x : ReversalEvent => -x)
      volume volume :=
    Measure.measurePreserving_neg volume
  have ha : MeasurePreserving
      (fun x : ReversalEvent => x + tip)
      volume volume :=
    measurePreserving_add_right volume tip
  have he : physicalReverseEvent =
      (fun x : ReversalEvent => x + tip) ∘
      (fun x : ReversalEvent => -x) := by
    funext x
    apply Prod.ext
    · change 1 - x.1 = -x.1 + 1
      ring
    · change -x.2 = -x.2 + 0
      simp
  rw [he]
  exact ha.comp hn

theorem physical_reverse_uniform_preserving :
    MeasurePreserving physicalReverseEvent
      Chronos.FourEvent.uniform
      Chronos.FourEvent.uniform := by
  have h := physical_reverse_volume_preserving
  have hD :=
    Chronos.FourEvent.diamond_isOpen.measurableSet
  have hr :
      ((volume : Measure ReversalEvent).restrict
        Chronos.FourEvent.diamond).map
          physicalReverseEvent =
      (volume : Measure ReversalEvent).restrict
        Chronos.FourEvent.diamond := by
    have H := Measure.restrict_map
      (μ := (volume : Measure ReversalEvent))
      h.measurable hD
    rw [physical_reverse_diamond, h.map_eq] at H
    exact H.symm
  refine ⟨h.measurable, ?_⟩
  unfold Chronos.FourEvent.uniform
  rw [Measure.map_smul, hr] <;>
    exact h.measurable.aemeasurable

def physicalReverseSample (x : PhysicalSample) :
    PhysicalSample :=
  (physicalReverseEvent x.1,
   physicalReverseEvent x.2.1,
   physicalReverseEvent x.2.2.1,
   physicalReverseEvent x.2.2.2)

theorem physical_reverse_sample_preserving :
    MeasurePreserving physicalReverseSample
      physicalFourEventMeasure
      physicalFourEventMeasure := by
  have h := physical_reverse_uniform_preserving
  exact h.prod (h.prod (h.prod h))

end

end ChronosFinite.Perturbation
