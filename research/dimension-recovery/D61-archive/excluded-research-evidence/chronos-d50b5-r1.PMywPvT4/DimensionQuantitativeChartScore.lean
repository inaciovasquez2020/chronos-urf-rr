import DimensionChartScoreTransfer
import DimensionReferenceShellBridge
import Mathlib.Tactic

set_option autoImplicit false

noncomputable section

open Set MeasureTheory
open scoped ENNReal

namespace Chronos.DimensionQuantitativeChartScore

open Chronos.DimensionBridge
open Chronos.DimensionFinite
open Chronos.DimensionEncoding
open Chronos.PhysicalFourEvent
open Chronos.GeneralDirectedMotifs
open Chronos.DimensionPhysicalShell
open Chronos.DimensionCausalEndpoint
open Chronos.DimensionMetricDensity
open Chronos.DimensionMetricCone
open Chronos.DimensionMetricDiamond
open Chronos.DimensionReferenceShellBridge
open Chronos.DimensionReferenceProbabilityTransport
open Chronos.DimensionMeasureDominance
open Chronos.DimensionCausalShellTransfer
open Chronos.DimensionChartScoreTransfer
open Chronos.DimensionMoments

theorem outer_chart_R_budget
    {n : ℕ}
    [Nontrivial (Vec n)]
    (m : ℕ)
    (hdim : Module.finrank ℝ (Vec n) = m+1)
    (μ : Measure (Vec n)) [μ.IsAddHaarMeasure]
    (ν : Measure (ℝ × Vec n))
    [IsProbabilityMeasure ν]
    (U : Set (ℝ × Vec n))
    (G : ℝ × Vec n → MetricMatrix (n+1))
    (a k : ℝ)
    (ha : 0 ≤ a)
    (ha1 : a < 1)
    (hk : 1 ≤ k)
    (hρ0 : 0 ≤ innerSpeed a / outerSpeed a)
    (hρ1 : innerSpeed a / outerSpeed a ≤ 1)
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
          6*((1-(innerSpeed a /
            outerSpeed a)^(m+1)) *
              R ((m+2 : ℕ) : ℝ)) := by

  have ht :=
    outer_chart_score_transfer μ ν U G a k
      ha ha1 hk hU hSymm hpert hm hdom

  have hs :=
    reference_inner_shell_bound μ m hdim
      (innerSpeed a / outerSpeed a)
      hρ0 hρ1

  rw [reference_event_law μ] at hs

  exact ht.trans
    (add_le_add
      (le_refl (1-1/k^4))
      (mul_le_mul_of_nonneg_left hs
        (by norm_num : (0 : ℝ) ≤ 6)))

end Chronos.DimensionQuantitativeChartScore

#print axioms Chronos.DimensionQuantitativeChartScore.outer_chart_R_budget
