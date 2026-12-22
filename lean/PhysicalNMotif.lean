import PhysicalNestedMotifExact
import Mathlib.Tactic

open MeasureTheory Set
open scoped ENNReal

namespace ChronosFinite

open Chronos.FourEvent

noncomputable section

set_option maxHeartbeats 8000000

def physicalNEdges : List (Nat × Nat) :=
  [(0,2),(0,3),(1,2)]

theorem physical_n_motif_relabel :
    physicalLabeledExpectation physicalNEdges =
      physicalLabeledExpectation
        (anchoredEdges .outgoing
          .pastRight .futureLeft) := by
  have h :=
    physical_labeled_expectation_relabel
      (anchoredEdges .outgoing
        .pastRight .futureLeft)
      (0,2,1,3)
      (by decide)
  change
    physicalLabeledExpectation
      [(0,2),(1,2),(0,3)] =
      physicalLabeledExpectation
        (anchoredEdges .outgoing
          .pastRight .futureLeft) at h
  calc
    _ = physicalLabeledExpectation
          [(0,2),(1,2),(0,3)] := by
      unfold physicalLabeledExpectation
      apply integral_congr_ae
      filter_upwards [] with x
      simp [physicalNEdges,
        physicalLabeledMotif,
        Bool.and_assoc,
        Bool.and_comm,
        Bool.and_left_comm]
    _ = _ := h

theorem physical_n_motif_kernel :
    ENNReal.ofReal
      (physicalLabeledExpectation physicalNEdges) =
      ∫⁻ x : Event, ∫⁻ y : Event,
        starIndicator .outgoing (x,y) *
          (physicalPastMass y * futureMass x x)
        ∂uniform ∂uniform := by
  rw [physical_n_motif_relabel,
    physical_anchored_motif_lintegral]
  apply lintegral_congr_ae
  filter_upwards [physical_uniform_ae_diamond]
    with x hx
  apply lintegral_congr_ae
  filter_upwards [physical_uniform_ae_diamond]
    with y hy
  rw [physical_anchor_leaf_mass_values
        .pastRight x y hx hy,
      physical_anchor_leaf_mass_values
        .futureLeft x y hx hy] <;> rfl

theorem physical_n_motif_polynomial_kernel :
    ENNReal.ofReal
      (physicalLabeledExpectation physicalNEdges) =
      ∫⁻ x : Event, ∫⁻ y : Event,
        starIndicator .outgoing (x,y) *
          (ENNReal.ofReal
            ((y.1^2 - ‖y.2‖^2)^2) *
           ENNReal.ofReal
            (((1-x.1)^2 - ‖x.2‖^2)^2))
        ∂uniform ∂uniform := by
  rw [physical_n_motif_kernel]
  apply lintegral_congr_ae
  filter_upwards [physical_uniform_ae_diamond]
    with x hx
  apply lintegral_congr_ae
  filter_upwards [physical_uniform_ae_diamond]
    with y hy
  rw [physical_causal_past_polynomial y hy,
    physical_single_future_polynomial x hx]

end
end ChronosFinite

#print axioms ChronosFinite.physical_n_motif_relabel
#print axioms ChronosFinite.physical_n_motif_kernel
#print axioms ChronosFinite.physical_n_motif_polynomial_kernel
