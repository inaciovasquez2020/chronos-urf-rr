import DimensionSharpTransfer
import DimensionCausalShellTransfer
import DimensionReferenceShellBridge
import Mathlib.Tactic

set_option autoImplicit false

noncomputable section

open Set MeasureTheory
open scoped ENNReal

namespace Chronos.DimensionChartScoreTransfer

open Chronos.DimensionBridge
open Chronos.DimensionFinite
open Chronos.DimensionEncoding
open Chronos.FinitePushforward
open Chronos.PhysicalFourEvent
open Chronos.GeneralDirectedMotifs
open Chronos.DimensionPhysicalShell
open Chronos.DimensionCausalEndpoint
open Chronos.DimensionMetricDensity
open Chronos.DimensionMetricCone
open Chronos.DimensionMetricDiamond
open Chronos.DimensionCausalShellTransfer
open Chronos.DimensionReferenceProbabilityTransport
open Chronos.DimensionReferenceShellBridge
open Chronos.DimensionMeasureDominance
open Chronos.DimensionSharpTransfer
open Chronos.DimensionMoments

theorem slot_fin (i : Fin 4) :
    slot i.val = i := by
  apply Fin.ext
  change i.val % 4 = i.val
  exact Nat.mod_eq_of_lt i.isLt

def chartRel
    {n : ℕ}
    (U : Set (ℝ × Vec n))
    (G : ℝ × Vec n → MetricMatrix (n+1))
    (c : ℝ)
    (x : Sample (Vec n)) : Rel := by
  classical
  exact fun i j =>
    decide (chartPullback U G c
      (x (slot i)) (x (slot j)))

theorem chart_code_measurable
    {n : ℕ}
    (U : Set (ℝ × Vec n))
    (G : ℝ × Vec n → MetricMatrix (n+1))
    (c : ℝ)
    (hm : MeasurableSet
      {z : (ℝ × Vec n) × (ℝ × Vec n) |
        chartPullback U G c z.1 z.2}) :
    Measurable (fun x => encode (chartRel U G c x)) := by
  classical
  apply encode_measurable
  intro i j
  have hi : Measurable
      (fun x : Sample (Vec n) => x (slot i)) :=
    measurable_pi_apply _
  have hj : Measurable
      (fun x : Sample (Vec n) => x (slot j)) :=
    measurable_pi_apply _
  have h := (hi.prodMk hj) hm
  simpa [chartRel] using h

theorem pair_test_measurable
    {n : ℕ}
    (c : ℝ) :
    MeasurableSet (pairTest c :
      Set ((ℝ × Vec n) × (ℝ × Vec n))) := by
  change MeasurableSet
    {z : (ℝ × Vec n) × (ℝ × Vec n) |
      ‖z.2.2-z.1.2‖ < c*|z.2.1-z.1.1|}
  exact measurableSet_lt
    (measurable_snd.snd.sub measurable_fst.snd).norm
    (measurable_const.mul
      (measurable_snd.fst.sub measurable_fst.fst).abs)

theorem outer_chart_digits
    {n : ℕ}
    (U : Set (ℝ × Vec n))
    (G : ℝ × Vec n → MetricMatrix (n+1))
    (a : ℝ)
    (ha : 0 ≤ a) (ha1 : a < 1)
    (hU : Convex ℝ U)
    (hSymm : ∀ z ∈ U, (G z).IsHermitian)
    (hpert : ∀ z ∈ U, ∀ w : Vec (n+1),
      ‖matrixAction (G z) w -
        referenceReflection w‖ ≤ a*‖w‖)
    (x : Sample (Vec n))
    (i j : Fin 4)
    (hgap :
      (x i,x j) ∉
        pairTest 1 \
          pairTest (innerSpeed a / outerSpeed a)) :
    directedDigit
      (chartRel U G (outerSpeed a) x)
      i.val j.val =
    directedDigit (physicalRel x) i.val j.val := by
  classical

  have hrevgap :
      (x j,x i) ∉
        pairTest 1 \
          pairTest (innerSpeed a / outerSpeed a) := by
    intro h
    exact hgap
      ((shell_swap 1
        (innerSpeed a / outerSpeed a)
        (x i) (x j)).1 h)

  have hf :=
    outer_shell_agreement U G a ha ha1
      hU hSymm hpert (x i) (x j) hgap

  have hb :=
    outer_shell_agreement U G a ha ha1
      hU hSymm hpert (x j) (x i) hrevgap

  have he₁ :
      chartRel U G (outerSpeed a) x
        i.val j.val =
      physicalRel x i.val j.val := by
    simp [chartRel, physicalRel, slot_fin, hf]

  have he₂ :
      chartRel U G (outerSpeed a) x
        j.val i.val =
      physicalRel x j.val i.val := by
    simp [chartRel, physicalRel, slot_fin, hb]

  simp only [directedDigit, he₁, he₂]

theorem outer_chart_score_transfer
    {n : ℕ}
    (μ : Measure (Vec n)) [μ.IsAddHaarMeasure]
    (ν : Measure (ℝ × Vec n))
    [IsProbabilityMeasure ν]
    (U : Set (ℝ × Vec n))
    (G : ℝ × Vec n → MetricMatrix (n+1))
    (a k : ℝ)
    (ha : 0 ≤ a) (ha1 : a < 1)
    (hk : 1 ≤ k)
    (hU : Convex ℝ U)
    (hSymm : ∀ z ∈ U, (G z).IsHermitian)
    (hpert : ∀ z ∈ U, ∀ w : Vec (n+1),
      ‖matrixAction (G z) w -
        referenceReflection w‖ ≤ a*‖w‖)
    (hm : MeasurableSet
      {z : (ℝ × Vec n) × (ℝ × Vec n) |
        chartPullback U G (outerSpeed a) z.1 z.2})
    (hdom : ν ≤ ENNReal.ofReal k • eventLaw μ) :
    |(∫ x : Sample (Vec n),
        front (encode
          (chartRel U G (outerSpeed a) x))
          ∂FourLaw ν) -
      expectation (physicalFiniteLaw μ) front| ≤
        1-1/k^4 +
        6 * (((eventLaw μ).prod (eventLaw μ))
          (pairTest 1 \
            pairTest (innerSpeed a /
              outerSpeed a))).toReal := by

  have hs := (pair_test_measurable (n := n) 1).diff
    (pair_test_measurable (n := n)
      (innerSpeed a / outerSpeed a))

  exact physical_dominated_score_transfer
    μ ν k hk hdom
    (pairTest 1 \
      pairTest (innerSpeed a / outerSpeed a))
    hs
    (chartRel U G (outerSpeed a))
    (chart_code_measurable U G (outerSpeed a) hm)
    (fun x i j _ hgap =>
      outer_chart_digits U G a ha ha1
        hU hSymm hpert x i j hgap)

end Chronos.DimensionChartScoreTransfer

#print axioms Chronos.DimensionChartScoreTransfer.slot_fin

#print axioms Chronos.DimensionChartScoreTransfer.chart_code_measurable

#print axioms Chronos.DimensionChartScoreTransfer.pair_test_measurable

#print axioms Chronos.DimensionChartScoreTransfer.outer_chart_digits

#print axioms Chronos.DimensionChartScoreTransfer.outer_chart_score_transfer
