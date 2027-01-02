import DimensionMetricScoreInstantiation
import DimensionGeometricBudget
import DimensionPerturbedDecoder
import Mathlib.Tactic

set_option autoImplicit false

noncomputable section

open Set MeasureTheory
open scoped ENNReal

namespace Chronos.DimensionMetricRecovery

open Chronos.DimensionBridge
open Chronos.DimensionFinite
open Chronos.DimensionEncoding
open Chronos.DimensionPhysicalTail
open Chronos.DimensionDecoder
open Chronos.DimensionPerturbedDecoder
open Chronos.DimensionGeometricBudget
open Chronos.DimensionMetricScoreInstantiation
open Chronos.DimensionMetricDensity
open Chronos.DimensionMetricCone
open Chronos.DimensionMetricVolumeBudget
open Chronos.DimensionMetricDiamond
open Chronos.DimensionCausalEndpoint
open Chronos.DimensionReferenceDilation
open Chronos.DimensionNormalizedPhysicalMeasure
open Chronos.DimensionMeasureDominance
open Chronos.DimensionChartScoreTransfer
open Chronos.DimensionMoments
open Chronos.PhysicalFourEvent

#check Chronos.DimensionMoments.r_four
#print Vec
#print distortion

theorem sharp_budget_four
    (a k : ℝ)
    (ha : 0 ≤ a)
    (ha1 : a < 1)
    (hk : 1 ≤ k)
    (hk2 : k^2 = 1/(distortion a)^10) :
    1-1/k^4 +
      6*((1-(distortion a)^3)*R 4) ≤
        (218/5 : ℝ)*a := by

  have heq : distortion a = coneRatio a := rfl

  rw [heq] at hk2 ⊢

  have hr : 0 < coneRatio a := by
    unfold coneRatio
    exact div_pos (by linarith) (by linarith)

  have hr1 := coneRatio_le_one a ha

  have hkpos : 0 < k := by linarith

  have hprod :
      k^2 * coneRatio a ^ 10 = 1 :=
    (eq_div_iff
      (pow_ne_zero 10 (ne_of_gt hr))).mp hk2

  have hprod4 :
      k^4 * coneRatio a ^ 20 = 1 := by
    calc
      k^4 * coneRatio a ^ 20 =
          (k^2 * coneRatio a ^ 10)^2 := by ring
      _ = 1 := by rw [hprod] <;> norm_num

  have hinv :
      1/k^4 = coneRatio a ^ 20 := by
    apply (div_eq_iff
      (pow_ne_zero 4 (ne_of_gt hkpos))).2
    calc
      1 = k^4 * coneRatio a ^ 20 :=
        hprod4.symm
      _ = coneRatio a ^ 20 * k^4 :=
        mul_comm _ _

  rw [hinv, r_four]

  have h20 :=
    power_defect (coneRatio a) hr.le hr1 20

  have h3 :=
    power_defect (coneRatio a) hr.le hr1 3

  have hdef := coneRatio_defect a ha

  norm_num at h20 h3

  linarith only [h20, h3, hdef]

def metricScore4
    (U : Set (ℝ × Vec 3))
    (G : ℝ × Vec 3 → MetricMatrix 4)
    (a : ℝ) : ℝ :=
  ∫ x : Sample (Vec 3),
    front (encode
      (chartRel U G (outerSpeed a) x))
    ∂FourLaw
      (Measure.map
        (dilationLinear (E := Vec 3)
          (outerSpeed a)⁻¹)
        (physicalProbability
          (Chronos.DimensionPhysicalShell.base
            (volume : Measure (Vec 3))) U G))

theorem metric_score_four_bound
    (U : Set (ℝ × Vec 3))
    (G : ℝ × Vec 3 → MetricMatrix 4)
    (a : ℝ)
    (ha : 0 ≤ a)
    (ha1 : a < 1)
    (hU : IsOpen U)
    (hconvex : Convex ℝ U)
    (hG : ContinuousOn G U)
    (hp : (0,0) ∈ U)
    (hq : (1,0) ∈ U)
    (hcontain : speedDiamond (innerSpeed a) ⊆ U)
    (hSymm : ∀ z ∈ U, (G z).IsHermitian)
    (hpert : ∀ z ∈ U, ∀ w : Vec 4,
      ‖matrixAction (G z) w -
        referenceReflection w‖ ≤ a*‖w‖) :
    |metricScore4 U G a - p 4| ≤
      (218/5 : ℝ)*a := by

  have hdim :
      Module.finrank ℝ (Vec 3) = 2+1 := by
    exact finrank_euclideanSpace_fin

  have hd :=
    actual_metric_score_budget
      (n := 3)
      2 hdim (by decide)
      (volume : Measure (Vec 3))
      U G a ha ha1
      hU hconvex hG hp hq hcontain hSymm hpert

  dsimp only at hd

  obtain ⟨k, hk, hk2, hprob, ht⟩ := hd

  change k^2 = 1/(distortion a)^10 at hk2

  change
    |metricScore4 U G a - p 4| ≤
      1-1/k^4 +
        6*((1-(distortion a)^3)*R 4) at ht

  exact ht.trans
    (sharp_budget_four a k ha ha1 hk hk2)

theorem recover_actual_metric_dimension4
    (D : ℕ)
    (hD : 4 ≤ D)
    (U : Set (ℝ × Vec 3))
    (G : ℝ × Vec 3 → MetricMatrix 4)
    (a : ℝ)
    (ha : 0 ≤ a)
    (ha1 : a < 1)
    (hU : IsOpen U)
    (hconvex : Convex ℝ U)
    (hG : ContinuousOn G U)
    (hp : (0,0) ∈ U)
    (hq : (1,0) ∈ U)
    (hcontain : speedDiamond (innerSpeed a) ⊆ U)
    (hSymm : ∀ z ∈ U, (G z).IsHermitian)
    (hpert : ∀ z ∈ U, ∀ w : Vec 4,
      ‖matrixAction (G z) w -
        referenceReflection w‖ ≤ a*‖w‖)
    (hsmall : a ≤ 5*p 4/1962) :
    recoverDimension D (metricScore4 U G a) =
      some 4 := by

  have ht :=
    metric_score_four_bound U G a
      ha ha1 hU hconvex hG
      hp hq hcontain hSymm hpert

  apply recover_under_linear_transfer
    D 4 (metricScore4 U G a)
    a (218/5)
    (by decide) hD ht

  linarith only [hsmall]

end Chronos.DimensionMetricRecovery

#print axioms Chronos.DimensionMetricRecovery.sharp_budget_four
#print axioms Chronos.DimensionMetricRecovery.metric_score_four_bound
#print axioms Chronos.DimensionMetricRecovery.recover_actual_metric_dimension4
