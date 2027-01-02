import DimensionPullbackUnconditional
import Mathlib.Tactic

open Set MeasureTheory Filter
open scoped ENNReal BigOperators

open Chronos.DimensionBridge
open Chronos.DimensionFinite
open Chronos.DimensionEncoding
open Chronos.DimensionPhysicalTail
open Chronos.DimensionDecoder
open Chronos.DimensionMoments
open Chronos.PhysicalFourEvent
open Chronos.DimensionMetricDensity
open Chronos.DimensionMetricDiamond
open Chronos.DimensionCausalEndpoint
open Chronos.DimensionMeasureDominance
open Chronos.DimensionPhysicalConfidence
open Chronos.DimensionLocalConfidence
open Chronos.DimensionOriginalMetricRecovery
open Chronos.DimensionDecoderScale
open Chronos.DimensionNormalizedPhysicalMeasure
open Chronos.DimensionPullbackUnconditional

set_option autoImplicit false
set_option maxHeartbeats 3000000

namespace Chronos.DimensionIntrinsicTransport

noncomputable section

def intrinsicRel
    {M : Type*}
    (R : M → M → Prop)
    (x : Fin 4 → M) : Rel := by
  classical
  exact fun i j =>
    decide (R (x (slot i)) (x (slot j)))

def intrinsicBlockScore
    {M : Type*}
    (R : M → M → Prop)
    (x : Fin 4 → M) : ℝ :=
  front (encode (intrinsicRel R x))

def intrinsicFailure4
    {M : Type*}
    [MeasurableSpace M]
    (D n : ℕ)
    (ν : Measure M)
    (R : M → M → Prop) : ℝ :=
  (Measure.pi (fun _ : Fin n => FourLaw ν)).real
    {x | recoverDimension D
      (blockMean n (intrinsicBlockScore R) x) ≠ some 4}

theorem intrinsic_block_score_agrees
    {M : Type*}
    (F : ℝ × Vec 3 → M)
    (R : M → M → Prop)
    (U : Set (ℝ × Vec 3))
    (G : ℝ × Vec 3 → MetricMatrix 4)
    (x : Fin 4 → ℝ × Vec 3)
    (hrel : ∀ i j : ℕ,
      R (F (x (slot i))) (F (x (slot j))) ↔
      chartBefore U (metricTimelike G)
        (x (slot i)) (x (slot j))) :
    intrinsicBlockScore R (fun j => F (x j)) =
      curvedBlockScore U G x := by

  classical

  have he :
      intrinsicRel R (fun j => F (x j)) =
        originalChartRel U G x := by
    funext i j
    unfold intrinsicRel originalChartRel
    by_cases h :
        chartBefore U (metricTimelike G)
          (x (slot i)) (x (slot j))
    · have hi :
          R (F (x (slot i))) (F (x (slot j))) :=
        (hrel i j).mpr h
      simp [h, hi]
    · have hi :
          ¬ R (F (x (slot i))) (F (x (slot j))) :=
        fun hh => h ((hrel i j).mp hh)
      simp [h, hi]

  unfold intrinsicBlockScore curvedBlockScore
  rw [he]

theorem independent_block_transport
    {X Y : Type*}
    [MeasurableSpace X]
    [MeasurableSpace Y]
    (P : Measure X)
    (Q : Measure Y)
    [IsProbabilityMeasure P]
    [IsProbabilityMeasure Q]
    (F : X → Y)
    (hF : MeasurePreserving F P Q)
    (n : ℕ) :
    MeasurePreserving
      (fun x : Fin n → Fin 4 → X =>
        fun i j => F (x i j))
      (Measure.pi (fun _ : Fin n => FourLaw P))
      (Measure.pi (fun _ : Fin n => FourLaw Q)) := by

  have hFour :
      MeasurePreserving
        (fun x : Fin 4 → X =>
          fun j => F (x j))
        (FourLaw P)
        (FourLaw Q) := by
    first
    | exact MeasurePreserving.pi
        (fun _ : Fin 4 => hF)
    | exact?

  letI : IsProbabilityMeasure (FourLaw P) := by
    unfold FourLaw
    infer_instance

  letI : IsProbabilityMeasure (FourLaw Q) := by
    unfold FourLaw
    infer_instance

  exact measurePreserving_pi
    (fun _ : Fin n => FourLaw P)
    (fun _ : Fin n => FourLaw Q)
    (fun _ : Fin n => hFour)


end

end Chronos.DimensionIntrinsicTransport

#print axioms Chronos.DimensionIntrinsicTransport.intrinsic_block_score_agrees
#print axioms Chronos.DimensionIntrinsicTransport.independent_block_transport
