import DimensionIntegrated
import FinalExactClosure
import Mathlib.Analysis.Real.Pi.Bounds
import Mathlib.Tactic

namespace Chronos.DimensionContraction

open Chronos.DimensionComparison

theorem exact_four_value_upper :
    32 * Real.pi^2 / 7 - 13239637 / 294000
      ≤ (78666727 : ℝ) / 918750000 := by
  have hp : Real.pi ≤ (3927 : ℝ) / 1250 := by
    have h := Real.pi_lt_d4
    linarith
  have hs := mul_nonneg
    (sub_nonneg.mpr hp)
    (show 0 ≤ (3927 : ℝ) / 1250 + Real.pi by
      positivity)
  nlinarith only [hs]

theorem physical_four_probability_upper :
    ChronosFinite.physicalFourEventProbability
      ≤ (78666727 : ℝ) / 918750000 := by
  rw [ChronosFinite.physical_four_event_probability_exact]
  exact exact_four_value_upper

theorem contraction_four_fifths
    (M : Model)
    (hfour : M.p 4 =
      32 * Real.pi^2 / 7 - 13239637 / 294000)
    (d : ℕ) (hd : 1 ≤ d) :
    M.p (d + 1) < (4 / 5 : ℝ) * M.p d := by
  by_cases ht : 4 ≤ d
  · have h := tail_separation M d ht
    have hp := M.positive d ht
    linarith [h.1, h.2]
  · have hc : d = 1 ∨ d = 2 ∨ d = 3 := by
      omega
    rcases hc with h | h | h
    · subst d
      norm_num [M.one_exact, M.two_exact]
    · subst d
      have hu := (three_dimensional_bounds M).2
      change M.p 3 < (4 / 5 : ℝ) * M.p 2
      rw [M.two_exact]
      linarith
    · subst d
      have hl := (three_dimensional_bounds M).1
      have hu := exact_four_value_upper
      change M.p 4 < (4 / 5 : ℝ) * M.p 3
      rw [hfour]
      linarith

theorem physical_geometry_contraction
    (G : Chronos.DimensionBridge.GeometryData)
    (hfour : G.p 4 =
      ChronosFinite.physicalFourEventProbability)
    (d : ℕ) (hd : 1 ≤ d) :
    G.p (d + 1) < (4 / 5 : ℝ) * G.p d := by
  exact contraction_four_fifths
    (Chronos.DimensionBridge.toModel G)
    (hfour.trans
      ChronosFinite.physical_four_event_probability_exact)
    d hd

end Chronos.DimensionContraction

#print axioms Chronos.DimensionContraction.exact_four_value_upper
#print axioms Chronos.DimensionContraction.physical_four_probability_upper
#print axioms Chronos.DimensionContraction.contraction_four_fifths
#print axioms Chronos.DimensionContraction.physical_geometry_contraction
