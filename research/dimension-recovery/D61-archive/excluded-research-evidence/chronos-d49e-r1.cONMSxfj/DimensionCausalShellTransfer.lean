import DimensionReferenceShellBridge
import DimensionMetricIntegrated
import DimensionMetricDiamond
import Mathlib.Tactic

noncomputable section

open Set MeasureTheory

namespace Chronos.DimensionCausalShellTransfer

open Chronos.DimensionBridge
open Chronos.GeneralDirectedMotifs
open Chronos.PhysicalFourEvent
open Chronos.DimensionPhysicalShell
open Chronos.DimensionCausalEndpoint
open Chronos.DimensionReferenceDilation
open Chronos.DimensionMetricDensity
open Chronos.DimensionMetricCone
open Chronos.DimensionMetricDiamond
open Chronos.DimensionMetricIntegrated

set_option maxHeartbeats 3000000

variable {E : Type*}
  [NormedAddCommGroup E]
  [InnerProductSpace ℝ E]

theorem speed_before_unit
    (p q : ℝ × E) :
    speedBefore 1 p q ↔ Chronos.MinkowskiDiamond.precedes p q := by
  change
    (p.1 < q.1 ∧
      ‖q.2-p.2‖ < 1*(q.1-p.1)) ↔
      ‖q.2-p.2‖ < q.1-p.1
  rw [one_mul]
  constructor
  · exact fun h => h.2
  · intro h
    refine ⟨?_,h⟩
    have hn := norm_nonneg (q.2-p.2)
    linarith

theorem speed_before_pair
    (c : ℝ) (p q : ℝ × E) :
    speedBefore c p q ↔
      p.1 < q.1 ∧ (p,q) ∈ pairTest c := by
  constructor
  · intro h
    refine ⟨h.1, ?_⟩
    change
      ‖q.2-p.2‖ < c*|q.1-p.1|
    rw [abs_of_pos (sub_pos.mpr h.1)]
    exact h.2
  · rintro ⟨ht,hs⟩
    refine ⟨ht,?_⟩
    change
      ‖q.2-p.2‖ < c*|q.1-p.1| at hs
    rw [abs_of_pos (sub_pos.mpr ht)] at hs
    exact hs

theorem scaled_speed_before
    (c b : ℝ) (hc : 0 < c)
    (p q : ℝ × E) :
    speedBefore (c*b)
      (spatialDilation c p)
      (spatialDilation c q) ↔
    speedBefore b p q := by
  change
    (p.1 < q.1 ∧
      ‖c • q.2-c • p.2‖ <
        (c*b)*(q.1-p.1)) ↔
    (p.1 < q.1 ∧
      ‖q.2-p.2‖ < b*(q.1-p.1))
  rw [← smul_sub, norm_smul,
      Real.norm_eq_abs, abs_of_pos hc, mul_assoc]
  constructor
  · rintro ⟨ht,h⟩
    refine ⟨ht,?_⟩
    by_contra! hn
    have hh :=
      mul_le_mul_of_nonneg_left hn hc.le
    linarith
  · rintro ⟨ht,h⟩
    exact ⟨ht,mul_lt_mul_of_pos_left h hc⟩

theorem pairTest_swap
    (c : ℝ) (p q : ℝ × E) :
    (q,p) ∈ pairTest c ↔
      (p,q) ∈ pairTest c := by
  change
    ‖p.2-q.2‖ < c*|p.1-q.1| ↔
      ‖q.2-p.2‖ < c*|q.1-p.1|
  rw [norm_sub_rev p.2 q.2,
      abs_sub_comm p.1 q.1]

theorem shell_swap
    (c b : ℝ) (p q : ℝ × E) :
    (q,p) ∈ pairTest c \ pairTest b ↔
      (p,q) ∈ pairTest c \ pairTest b := by
  change
    ((q,p) ∈ pairTest c ∧
      (q,p) ∉ pairTest b) ↔
    ((p,q) ∈ pairTest c ∧
      (p,q) ∉ pairTest b)
  rw [pairTest_swap c p q,
      pairTest_swap b p q]

def chartPullback
    {n : ℕ}
    (U : Set (ℝ × Vec n))
    (G : ℝ × Vec n → MetricMatrix (n+1))
    (c : ℝ)
    (p q : ℝ × Vec n) : Prop := by
  classical
  exact
    if spatialDilation c p ∈ U ∧
       spatialDilation c q ∈ U then
      chartBefore U (metricTimelike G)
        (spatialDilation c p)
        (spatialDilation c q)
    else Chronos.MinkowskiDiamond.precedes p q

theorem pullback_on_chart
    {n : ℕ}
    (U : Set (ℝ × Vec n))
    (G : ℝ × Vec n → MetricMatrix (n+1))
    (c : ℝ)
    (p q : ℝ × Vec n)
    (hp : spatialDilation c p ∈ U)
    (hq : spatialDilation c q ∈ U) :
    chartPullback U G c p q ↔
      chartBefore U (metricTimelike G)
        (spatialDilation c p)
        (spatialDilation c q) := by
  classical
  rw [chartPullback, if_pos ⟨hp,hq⟩]

theorem outer_shell_agreement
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
    (p q : ℝ × Vec n)
    (hgap :
      (p,q) ∉ pairTest 1 \
        pairTest (innerSpeed a / outerSpeed a)) :
    chartPullback U G (outerSpeed a) p q ↔
      Chronos.MinkowskiDiamond.precedes p q := by
  classical
  have hs := metric_speeds_positive a ha ha1
  have hprod :
      outerSpeed a *
        (innerSpeed a / outerSpeed a) =
        innerSpeed a := by
    field_simp [ne_of_gt hs.2] <;> ring

  by_cases hz :
      spatialDilation (outerSpeed a) p ∈ U ∧
      spatialDilation (outerSpeed a) q ∈ U
  · rw [chartPullback, if_pos hz]
    have hcmp :=
      metric_endpoint_sandwich U G a ha ha1
        hU hSymm hpert _ _ hz.1 hz.2
    constructor
    · intro h
      have houter := hcmp.2 h
      have hscaled :
          speedBefore (outerSpeed a * 1)
            (spatialDilation (outerSpeed a) p)
            (spatialDilation (outerSpeed a) q) := by
        simpa only [mul_one] using houter
      exact
        (speed_before_unit p q).1
          ((scaled_speed_before
            (outerSpeed a) 1 hs.2 p q).1 hscaled)
    · intro h
      have hflat := (speed_before_unit p q).2 h
      have hpair := (speed_before_pair 1 p q).1 hflat
      have hr :
          (p,q) ∈
            pairTest (innerSpeed a / outerSpeed a) := by
        by_contra hn
        exact hgap ⟨hpair.2,hn⟩
      have hslow :=
        (speed_before_pair
          (innerSpeed a / outerSpeed a) p q).2
          ⟨hpair.1,hr⟩
      have hscaled :=
        (scaled_speed_before
          (outerSpeed a)
          (innerSpeed a / outerSpeed a)
          hs.2 p q).2 hslow
      rw [hprod] at hscaled
      exact hcmp.1 hscaled
  · rw [chartPullback, if_neg hz]

theorem inner_shell_agreement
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
    (p q : ℝ × Vec n)
    (hgap :
      (p,q) ∉
        pairTest (innerSpeed a / outerSpeed a)⁻¹ \
          pairTest 1) :
    chartPullback U G (innerSpeed a) p q ↔
      Chronos.MinkowskiDiamond.precedes p q := by
  classical
  have hs := metric_speeds_positive a ha ha1
  have hprod :
      innerSpeed a *
        (innerSpeed a / outerSpeed a)⁻¹ =
        outerSpeed a := by
    rw [inv_div]
    field_simp [ne_of_gt hs.1] <;> ring

  by_cases hz :
      spatialDilation (innerSpeed a) p ∈ U ∧
      spatialDilation (innerSpeed a) q ∈ U
  · rw [chartPullback, if_pos hz]
    have hcmp :=
      metric_endpoint_sandwich U G a ha ha1
        hU hSymm hpert _ _ hz.1 hz.2
    constructor
    · intro h
      have hfast := hcmp.2 h
      rw [← hprod] at hfast
      have hscaled :=
        (scaled_speed_before
          (innerSpeed a)
          (innerSpeed a / outerSpeed a)⁻¹
          hs.1 p q).1 hfast
      have hpair :=
        (speed_before_pair
          (innerSpeed a / outerSpeed a)⁻¹
          p q).1 hscaled
      have hr : (p,q) ∈ pairTest 1 := by
        by_contra hn
        exact hgap ⟨hpair.2,hn⟩
      exact
        (speed_before_unit p q).1
          ((speed_before_pair 1 p q).2
            ⟨hpair.1,hr⟩)
    · intro h
      have hflat := (speed_before_unit p q).2 h
      have hscaled :=
        (scaled_speed_before
          (innerSpeed a) 1 hs.1 p q).2 hflat
      apply hcmp.1
      simpa only [mul_one] using hscaled
  · rw [chartPullback, if_neg hz]

end Chronos.DimensionCausalShellTransfer

#print axioms Chronos.DimensionCausalShellTransfer.speed_before_unit
#print axioms Chronos.DimensionCausalShellTransfer.speed_before_pair
#print axioms Chronos.DimensionCausalShellTransfer.scaled_speed_before
#print axioms Chronos.DimensionCausalShellTransfer.pairTest_swap
#print axioms Chronos.DimensionCausalShellTransfer.shell_swap
#print axioms Chronos.DimensionCausalShellTransfer.pullback_on_chart
#print axioms Chronos.DimensionCausalShellTransfer.outer_shell_agreement
#print axioms Chronos.DimensionCausalShellTransfer.inner_shell_agreement
