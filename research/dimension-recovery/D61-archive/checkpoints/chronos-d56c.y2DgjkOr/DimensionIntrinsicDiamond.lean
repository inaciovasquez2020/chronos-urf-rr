import DimensionIntrinsicTransport
import Mathlib.Tactic

open Set MeasureTheory Filter
open scoped ENNReal BigOperators

open Chronos.DimensionMetricDensity
open Chronos.DimensionMetricDiamond
open Chronos.DimensionCausalEndpoint
open Chronos.DimensionMeasureDominance
open Chronos.DimensionPhysicalConfidence
open Chronos.DimensionLocalConfidence
open Chronos.DimensionDecoderScale
open Chronos.DimensionNormalizedPhysicalMeasure
open Chronos.DimensionIntrinsicTransport
open Chronos.PhysicalFourEvent

set_option autoImplicit false
set_option maxHeartbeats 3000000

namespace Chronos.DimensionIntrinsicDiamond

noncomputable section

theorem finite_iid_full_rectangle
    {I X : Type*}
    [Fintype I]
    [MeasurableSpace X]
    (P : Measure X)
    [IsProbabilityMeasure P]
    (S : Set X)
    (hS : MeasurableSet S)
    (hfull : P S = 1) :
    MeasurableSet
      (Set.pi (Set.univ : Set I) (fun _ => S)) ∧
    (Measure.pi (fun _ : I => P))
      (Set.pi Set.univ (fun _ => S)) = 1 := by

  constructor

  · have hFam :
        ∀ i ∈ (Set.univ : Set I),
          MeasurableSet S :=
      fun _ _ => hS
    first
    | exact MeasurableSet.pi
        (Set.to_countable _) hFam
    | exact?

  · rw [Measure.pi_pi]
    simp [hfull]

theorem intrinsic_failure_on_diamond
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
    intrinsicFailure4 D n ν R =
      failureProbability4 D U G n := by

  let P := physicalProbability coordinateBase4 U G
  let B := chartDiamond U (metricTimelike G)

  letI : IsProbabilityMeasure P := hP

  letI : IsProbabilityMeasure (FourLaw P) := by
    unfold FourLaw
    infer_instance

  let S : Set (Fin 4 → ℝ × Vec 3) :=
    Set.pi Set.univ (fun _ => B)

  obtain ⟨hS, hSfull⟩ :=
    finite_iid_full_rectangle
      (I := Fin 4) P B hB hfull

  let L := Measure.pi
    (fun _ : Fin n => FourLaw P)

  letI : IsProbabilityMeasure L := by
    dsimp [L]
    infer_instance

  let T : Set (Fin n → Fin 4 → ℝ × Vec 3) :=
    Set.pi Set.univ (fun _ => S)

  obtain ⟨hT, hTfull⟩ :=
    finite_iid_full_rectangle
      (I := Fin n) (FourLaw P) S hS hSfull

  have hT0 : L Tᶜ = 0 := by
    have ht : MeasurableSet T := hT
    have hmass : L T = 1 := hTfull
    rw [measure_compl ht (measure_ne_top L T),
        hmass, measure_univ, tsub_self]

  have hae : ∀ᵐ x ∂L, x ∈ T := by
    rw [ae_iff]
    exact hT0

  have hrelAE :
      ∀ᵐ x ∂L,
        ∀ b : Fin n, ∀ i j : ℕ,
          R (F (x b (slot i)))
            (F (x b (slot j))) ↔
          chartBefore U (metricTimelike G)
            (x b (slot i)) (x b (slot j)) := by

    filter_upwards [hae] with x hx

    intro b i j

    have hb : x b ∈ S :=
      hx b (Set.mem_univ b)

    have hi : x b (slot i) ∈ B :=
      hb (slot i) (Set.mem_univ _)

    have hj : x b (slot j) ∈ B :=
      hb (slot j) (Set.mem_univ _)

    exact hrel
      (x b (slot i)) hi
      (x b (slot j)) hj

  exact intrinsic_failure_transport
    D n hD U G ν F R
    hP hF hscore hrelAE

end

end Chronos.DimensionIntrinsicDiamond

#print axioms Chronos.DimensionIntrinsicDiamond.finite_iid_full_rectangle
#print axioms Chronos.DimensionIntrinsicDiamond.intrinsic_failure_on_diamond
