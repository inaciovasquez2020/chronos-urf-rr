import Mathlib.Analysis.Real.Pi.Bounds
import PhysicalComparableExact
import PhysicalTriangularAssembly
import Mathlib.Tactic

open MeasureTheory Set
open scoped ENNReal

namespace ChronosFinite

open Chronos.FourEvent

noncomputable section

theorem physical_bipartite_exact_ennreal :
    ENNReal.ofReal
      (physicalLabeledExpectation physicalBipartiteEdges) =
      ENNReal.ofReal
        (80*Real.pi^2/21-3316139/88200) +
      2 * ENNReal.ofReal ((1 : ℝ)/35280) := by
  rw [physical_bipartite_spacelike_comparable,
    ChronosAnalytic.spacelikeMoment_unconditional_exact,
    physical_comparable_exact]

theorem physical_bipartite_exact :
    physicalLabeledExpectation physicalBipartiteEdges =
      80*Real.pi^2/21-552689/14700 := by
  have hp :
      (314159 : ℝ)/100000 ≤ Real.pi := by
    have hpi := Real.pi_gt_d20
    norm_num at hpi
    linarith only [hpi]
  have hs :
      ((314159 : ℝ)/100000)^2 ≤ Real.pi^2 := by
    nlinarith [
      mul_nonneg
        (sub_nonneg.mpr hp)
        (show 0 ≤ Real.pi + 314159/100000 by
          linarith)]
  have hj :
      0 ≤ 80*Real.pi^2/21-3316139/88200 := by
    nlinarith
  have hc : 0 ≤ (1 : ℝ)/35280 := by
    norm_num
  have hn :
      0 ≤ physicalLabeledExpectation
        physicalBipartiteEdges := by
    unfold physicalLabeledExpectation
    apply integral_nonneg
    intro x
    unfold physicalLabeledMotif
    split <;> norm_num
  have htwo :
      (2 : ℝ≥0∞) *
        ENNReal.ofReal ((1 : ℝ)/35280) =
      ENNReal.ofReal ((2 : ℝ)*(1/35280)) := by
    rw [← show ENNReal.ofReal (2 : ℝ) = 2 by norm_num,
      ← ENNReal.ofReal_mul (by norm_num : (0 : ℝ) ≤ 2)]
  have h := physical_bipartite_exact_ennreal
  rw [htwo,
    ← ENNReal.ofReal_add hj
      (mul_nonneg (by norm_num) hc)] at h
  have hr := congrArg ENNReal.toReal h
  rw [ENNReal.toReal_ofReal hn,
    ENNReal.toReal_ofReal
      (add_nonneg hj
        (mul_nonneg (by norm_num) hc))] at hr
  calc
    _ = _ := hr
    _ = _ := by ring

end

end ChronosFinite

#print axioms ChronosFinite.physical_bipartite_exact_ennreal
#print axioms ChronosFinite.physical_bipartite_exact
