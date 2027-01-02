import DimensionPerturbedDecoder
import Mathlib.Tactic

set_option autoImplicit false

namespace Chronos.DimensionGeometricBudget

open Chronos.DimensionPhysicalTail
open Chronos.DimensionDecoder
open Chronos.DimensionPerturbedDecoder

noncomputable def coneRatio (a : ℝ) : ℝ :=
  (1 - a) / (1 + a)

theorem coneRatio_nonneg
    (a : ℝ) (ha : 0 ≤ a) (ha1 : a < 1) :
    0 ≤ coneRatio a := by
  unfold coneRatio
  exact div_nonneg (by linarith) (by linarith)

theorem coneRatio_le_one
    (a : ℝ) (ha : 0 ≤ a) :
    coneRatio a ≤ 1 := by
  unfold coneRatio
  apply (div_le_iff₀ (show 0 < 1 + a by linarith)).2
  linarith

theorem coneRatio_defect
    (a : ℝ) (ha : 0 ≤ a) :
    1 - coneRatio a ≤ 2 * a := by
  have hp : 0 < 1 + a := by linarith
  have hsq : 0 ≤ a * a := mul_nonneg ha ha
  have h :
      1 - 2 * a ≤ coneRatio a := by
    unfold coneRatio
    apply (le_div_iff₀ hp).2
    nlinarith only [hsq]
  linarith

theorem power_defect
    (r : ℝ) (hr0 : 0 ≤ r) (hr1 : r ≤ 1)
    (k : ℕ) :
    1 - r ^ k ≤ (k : ℝ) * (1 - r) := by
  induction k with
  | zero => simp
  | succ k ih =>
      have hp : 0 ≤ r ^ k := pow_nonneg hr0 k
      have hle : r ^ k ≤ 1 := by
        exact pow_le_one₀ hr0 hr1
      have hm :
          r ^ k * (1 - r) ≤ 1 * (1 - r) :=
        mul_le_mul_of_nonneg_right hle (by linarith)
      rw [pow_succ, Nat.cast_succ]
      linarith only [ih, hm]

noncomputable def geometricBudget3 (a : ℝ) : ℝ :=
  (1 - coneRatio a ^ 12) +
  48 * (1 - coneRatio a ^ 3) +
  (1 - (1 - a) ^ 4)

theorem domain_budget
    (a : ℝ) (ha : 0 ≤ a) (ha1 : a < 1) :
    1 - coneRatio a ^ 12 ≤ 24 * a := by
  have h := power_defect (coneRatio a)
    (coneRatio_nonneg a ha ha1)
    (coneRatio_le_one a ha) 12
  norm_num at h
  have hd := coneRatio_defect a ha
  linarith only [h, hd]

theorem causal_budget
    (a : ℝ) (ha : 0 ≤ a) (ha1 : a < 1) :
    48 * (1 - coneRatio a ^ 3) ≤ 288 * a := by
  have h := power_defect (coneRatio a)
    (coneRatio_nonneg a ha ha1)
    (coneRatio_le_one a ha) 3
  norm_num at h
  have hd := coneRatio_defect a ha
  linarith only [h, hd]

theorem density_budget
    (a : ℝ) (ha : 0 ≤ a) (ha1 : a < 1) :
    1 - (1 - a) ^ 4 ≤ 4 * a := by
  have h := power_defect (1 - a)
    (by linarith) (by linarith) 4
  norm_num at h
  linarith only [h]

theorem geometric_budget_le_316
    (a : ℝ) (ha : 0 ≤ a) (ha1 : a < 1) :
    geometricBudget3 a ≤ 316 * a := by
  have hD := domain_budget a ha ha1
  have hC := causal_budget a ha ha1
  have hV := density_budget a ha ha1
  unfold geometricBudget3
  linarith only [hD, hC, hV]

theorem recover_under_geometric_budget
    (D d : ℕ) (y a : ℝ)
    (hd : 1 ≤ d) (hdD : d ≤ D)
    (ha : 0 ≤ a) (ha1 : a < 1)
    (htransfer : |y - p d| ≤ geometricBudget3 a)
    (hsmall : a ≤ p d / 2844) :
    recoverDimension D y = some d := by
  exact recover_under_316_bound D d y a hd hdD
    (htransfer.trans (geometric_budget_le_316 a ha ha1))
    hsmall

end Chronos.DimensionGeometricBudget

#print axioms Chronos.DimensionGeometricBudget.coneRatio_nonneg
#print axioms Chronos.DimensionGeometricBudget.coneRatio_le_one
#print axioms Chronos.DimensionGeometricBudget.coneRatio_defect
#print axioms Chronos.DimensionGeometricBudget.power_defect
#print axioms Chronos.DimensionGeometricBudget.domain_budget
#print axioms Chronos.DimensionGeometricBudget.causal_budget
#print axioms Chronos.DimensionGeometricBudget.density_budget
#print axioms Chronos.DimensionGeometricBudget.geometric_budget_le_316
#print axioms Chronos.DimensionGeometricBudget.recover_under_geometric_budget
