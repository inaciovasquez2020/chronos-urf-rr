import DimensionIntrinsicVolume
import Mathlib.Tactic

open Set MeasureTheory
open scoped ENNReal

open Chronos.DimensionBridge
open Chronos.DimensionFinite
open Chronos.DimensionEncoding
open Chronos.DimensionPhysicalTail
open Chronos.DimensionMoments
open Chronos.PhysicalFourEvent
open Chronos.DimensionMetricDensity
open Chronos.DimensionMetricDiamond
open Chronos.DimensionCausalEndpoint
open Chronos.DimensionPhysicalMeasure
open Chronos.DimensionPhysicalNormalizationCore
open Chronos.DimensionNormalizedPhysicalMeasure
open Chronos.DimensionDecoderScale
open Chronos.DimensionIntrinsicTransport
open Chronos.DimensionIntrinsicVolume
open Chronos.DimensionLocalConfidence

set_option autoImplicit false
set_option maxHeartbeats 3000000

namespace Chronos.DimensionIntrinsicMeasurability

noncomputable section

theorem intrinsic_score_measurable_of_relation
    {M : Type*}
    [MeasurableSpace M]
    (R : M → M → Prop)
    (hR : MeasurableSet
      {z : M × M | R z.1 z.2}) :
    Measurable (intrinsicBlockScore R) := by

  classical

  let A : (Fin 4 → M) → (Fin 4 → Fin 4 → Bool) :=
    fun x i j => decide (R (x i) (x j))

  let score : (Fin 4 → Fin 4 → Bool) → ℝ :=
    fun a => front
      (encode (fun i j => a (slot i) (slot j)))

  have hA : Measurable A := by

    apply measurable_pi_lambda
    intro i

    apply measurable_pi_lambda
    intro j

    have hpair :
        Measurable
          (fun x : Fin 4 → M =>
            (x i, x j)) :=
      (measurable_pi_apply i).prodMk
        (measurable_pi_apply j)

    have hs :
        MeasurableSet
          {x : Fin 4 → M | R (x i) (x j)} :=
      hR.preimage hpair

    change Measurable
      (fun x : Fin 4 → M =>
        decide (R (x i) (x j)))

    have he :
        (fun x : Fin 4 → M =>
          decide (R (x i) (x j))) =
        (fun x =>
          if x ∈ {y : Fin 4 → M | R (y i) (y j)}
          then true else false) := by
      funext x
      by_cases h : R (x i) (x j) <;> simp [h]

    rw [he]

    exact Measurable.ite hs
      measurable_const measurable_const

  have hscore : Measurable score := by
    first
    | exact measurable_of_countable score
    | exact?

  have he :
      intrinsicBlockScore R = score ∘ A := by
    funext x
    rfl

  rw [he]
  exact hscore.comp hA

theorem intrinsic_failure_from_measurable_volume
    {M : Type*}
    [MeasurableSpace M]
    (D n : ℕ)
    (hD : 4 ≤ D)
    (U : Set (ℝ × Vec 3))
    (G : ℝ × Vec 3 → MetricMatrix 4)
    (ν : Measure M)
    (F : ℝ × Vec 3 → M)
    (R : M → M → Prop)
    (hF : Measurable F)
    (k : ℝ≥0∞)
    (hk0 : k ≠ 0)
    (hkfin : k ≠ ⊤)
    (hraw :
      Measure.map F
        (metricMeasure coordinateBase4 U G) =
        k • ν)
    (hP : IsProbabilityMeasure
      (physicalProbability coordinateBase4 U G))
    (hR : MeasurableSet
      {z : M × M | R z.1 z.2})
    (hB : MeasurableSet
      (chartDiamond U (metricTimelike G)))
    (hfull :
      physicalProbability coordinateBase4 U G
        (chartDiamond U (metricTimelike G)) = 1)
    (hrel :
      ∀ x ∈ chartDiamond U (metricTimelike G),
      ∀ y ∈ chartDiamond U (metricTimelike G),
        R (F x) (F y) ↔
          chartBefore U (metricTimelike G) x y) :
    intrinsicFailure4 D n (normalizeMeasure ν) R =
      failureProbability4 D U G n := by

  exact intrinsic_failure_from_volume
    D n hD U G ν F R
    hF k hk0 hkfin hraw hP
    (intrinsic_score_measurable_of_relation R hR)
    hB hfull hrel

end

end Chronos.DimensionIntrinsicMeasurability

#print axioms Chronos.DimensionIntrinsicMeasurability.intrinsic_score_measurable_of_relation
#print axioms Chronos.DimensionIntrinsicMeasurability.intrinsic_failure_from_measurable_volume
