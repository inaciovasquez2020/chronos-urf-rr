import DimensionMetricRecovery
import Mathlib.MeasureTheory.Constructions.Pi
import Mathlib.Tactic

open MeasureTheory Filter

set_option autoImplicit false

namespace Chronos.DimensionOriginalTransport

noncomputable section

variable {X Y : Type*}
variable [MeasurableSpace X] [MeasurableSpace Y]

theorem four_event_map
    (P : Measure X)
    (φ : X → Y)
    [IsProbabilityMeasure P]
    [IsProbabilityMeasure (Measure.map φ P)]
    (hφ : Measurable φ) :
    Measure.map
      (fun x : Fin 4 → X => fun i => φ (x i))
      (Measure.pi (fun _ : Fin 4 => P)) =
    Measure.pi
      (fun _ : Fin 4 => Measure.map φ P) := by
  exact Measure.pi_map_pi
    (fun _ : Fin 4 => hφ.aemeasurable)

theorem four_event_support
    (P : Measure X)
    [IsProbabilityMeasure P]
    (S : Set X)
    (hS : ∀ᵐ x ∂P, x ∈ S) :
    ∀ᵐ x : Fin 4 → X
      ∂(Measure.pi (fun _ : Fin 4 => P)),
      ∀ i : Fin 4, x i ∈ S := by
  apply eventually_all.2
  intro i
  exact
    (Measure.tendsto_eval_ae_ae
      (μ := fun _ : Fin 4 => P)
      (i := i)).eventually hS

theorem original_observable_transport
    (P : Measure X)
    (φ : X → Y)
    [IsProbabilityMeasure P]
    [IsProbabilityMeasure (Measure.map φ P)]
    (hφ : Measurable φ)
    (S : Set X)
    (hS : ∀ᵐ x ∂P, x ∈ S)
    (f : (Fin 4 → X) → ℝ)
    (g : (Fin 4 → Y) → ℝ)
    (hg : Measurable g)
    (hpoint : ∀ x : Fin 4 → X,
      (∀ i : Fin 4, x i ∈ S) →
      g (fun i => φ (x i)) = f x) :
    (∫ x, g x
      ∂(Measure.pi
        (fun _ : Fin 4 => Measure.map φ P))) =
    (∫ x, f x
      ∂(Measure.pi (fun _ : Fin 4 => P))) := by
  have hm :
      Measurable
        (fun x : Fin 4 → X => fun i => φ (x i)) :=
    measurable_pi_iff.mpr
      (fun i => hφ.comp (measurable_pi_apply i))
  rw [← four_event_map P φ hφ]
  calc
    _ = ∫ x, g (fun i => φ (x i))
          ∂(Measure.pi (fun _ : Fin 4 => P)) :=
      integral_map hm.aemeasurable
        hg.aestronglyMeasurable
    _ = _ := by
      apply integral_congr_ae
      filter_upwards [four_event_support P S hS]
        with x hx
      exact hpoint x hx

end

end Chronos.DimensionOriginalTransport

#print axioms Chronos.DimensionOriginalTransport.four_event_map

#print axioms Chronos.DimensionOriginalTransport.four_event_support

#print axioms Chronos.DimensionOriginalTransport.original_observable_transport
