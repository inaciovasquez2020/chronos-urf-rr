import DimensionTwoSidedShell
import DimensionMarginals
import PhysicalExpectation
import Mathlib.Tactic

noncomputable section

open MeasureTheory Set
open scoped ENNReal BigOperators

namespace Chronos.DimensionScoreTransfer

open Chronos.DimensionBridge
open Chronos.DimensionFinite
open Chronos.DimensionEncoding
open Chronos.DimensionMarginals
open Chronos.PhysicalFourEvent
open Chronos.PhysicalExpectation
open Chronos.GeneralDirectedMotifs

theorem prefix_le_extension (r : Rel) :
    prefixCount r ≤ extensionCount r := by
  unfold prefixCount extensionCount
  have he :
      orders.filter (fun p => compatible r p && r p.a p.b) =
        (orders.filter (compatible r)).filter
          (fun p => r p.a p.b) := by
    simp [List.filter_filter,Bool.and_comm]
  rw [he]
  exact List.length_filter_le _ _

theorem front_bounds (k : Code) :
    0 ≤ front k ∧ front k ≤ 1 := by
  unfold front
  constructor
  · positivity
  · by_cases he : extensionCount (decode k.val) = 0
    · simp [he]
    · have hp :
          0 < (extensionCount (decode k.val) : ℝ) := by
        exact_mod_cast Nat.pos_of_ne_zero he
      apply (div_le_iff₀ hp).2
      rw [one_mul]
      exact_mod_cast prefix_le_extension (decode k.val)

theorem finite_score_integrable
    {Ω : Type*} [MeasurableSpace Ω]
    (m : Measure Ω) [IsFiniteMeasure m]
    (c : Ω → Code) (hc : Measurable c) :
    Integrable (fun x => front (c x)) m := by
  apply (integrable_const (1 : ℝ)).mono'
    ((measurable_of_countable front).comp hc).aestronglyMeasurable
  filter_upwards [] with x
  change ‖front (c x)‖ ≤ 1
  rw [Real.norm_eq_abs,abs_of_nonneg (front_bounds (c x)).1]
  exact (front_bounds (c x)).2


end Chronos.DimensionScoreTransfer

#print axioms Chronos.DimensionScoreTransfer.prefix_le_extension
#print axioms Chronos.DimensionScoreTransfer.front_bounds
#print axioms Chronos.DimensionScoreTransfer.finite_score_integrable
