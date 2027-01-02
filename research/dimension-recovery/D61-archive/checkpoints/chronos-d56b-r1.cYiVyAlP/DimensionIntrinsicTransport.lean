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

theorem intrinsic_failure_transport
    {M : Type*}
    [MeasurableSpace M]
    (D n : ℕ)
    (hD : 4 ≤ D)
    (U : Set (ℝ × Vec 3))
    (G : ℝ × Vec 3 → MetricMatrix 4)
    (ν : Measure M)
    [IsProbabilityMeasure ν]
    (F : ℝ × Vec 3 → M)
    (R : M → M → Prop)
    (hP : IsProbabilityMeasure
      (physicalProbability coordinateBase4 U G))
    (hF : MeasurePreserving F
      (physicalProbability coordinateBase4 U G) ν)
    (hscore : Measurable (intrinsicBlockScore R))
    (hrel :
      ∀ᵐ x ∂(Measure.pi
        (fun _ : Fin n =>
          FourLaw (physicalProbability
            coordinateBase4 U G))),
        ∀ b : Fin n, ∀ i j : ℕ,
          R (F (x b (slot i)))
            (F (x b (slot j))) ↔
          chartBefore U (metricTimelike G)
            (x b (slot i)) (x b (slot j))) :
    intrinsicFailure4 D n ν R =
      failureProbability4 D U G n := by

  let P := physicalProbability coordinateBase4 U G

  letI : IsProbabilityMeasure P := hP

  let L := Measure.pi
    (fun _ : Fin n => FourLaw P)

  let K := Measure.pi
    (fun _ : Fin n => FourLaw ν)

  let Φ : (Fin n → Fin 4 → ℝ × Vec 3) →
      (Fin n → Fin 4 → M) :=
    fun x i j => F (x i j)

  have hΦ : MeasurePreserving Φ L K :=
    independent_block_transport P ν F hF n

  let E : Set (Fin n → Fin 4 → M) :=
    {x | recoverDimension D
      (blockMean n (intrinsicBlockScore R) x) ≠ some 4}

  let E0 : Set (Fin n → Fin 4 → ℝ × Vec 3) :=
    {x | recoverDimension D
      (blockMean n (curvedBlockScore U G) x) ≠ some 4}

  have hE : MeasurableSet E :=
    decoder4_failure_measurable
      D n hD (intrinsicBlockScore R) hscore

  have hevents : Φ ⁻¹' E =ᵐ[L] E0 := by
    filter_upwards [hrel] with x hx

    have hsum :
        (∑ b : Fin n,
          intrinsicBlockScore R (fun j => F (x b j))) =
        ∑ b : Fin n, curvedBlockScore U G (x b) := by
      apply Finset.sum_congr rfl
      intro b hb
      exact intrinsic_block_score_agrees
        F R U G (x b) (hx b)

    have hm :
        blockMean n (intrinsicBlockScore R) (Φ x) =
          blockMean n (curvedBlockScore U G) x := by
      unfold blockMean Φ
      rw [hsum]

    apply propext
    change
      (recoverDimension D
        (blockMean n (intrinsicBlockScore R) (Φ x))
          ≠ some 4) ↔
      (recoverDimension D
        (blockMean n (curvedBlockScore U G) x)
          ≠ some 4)

    rw [hm]

  have hmeasure : K E = L E0 := by
    rw [← hΦ.map_eq,
        Measure.map_apply hΦ.measurable hE]
    exact measure_congr hevents

  change (K E).toReal = (L E0).toReal
  rw [hmeasure]

end

end Chronos.DimensionIntrinsicTransport

#print axioms Chronos.DimensionIntrinsicTransport.intrinsic_block_score_agrees
#print axioms Chronos.DimensionIntrinsicTransport.independent_block_transport
#print axioms Chronos.DimensionIntrinsicTransport.intrinsic_failure_transport
