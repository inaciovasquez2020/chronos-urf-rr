import DimensionDecoder
import Mathlib.Tactic

set_option autoImplicit false

namespace Chronos.DimensionPerturbedDecoder

open Chronos.DimensionBridge
open Chronos.DimensionPhysicalTail
open Chronos.DimensionDecoder

#check p
#check DimensionCandidate
#check recoverDimension_correct

theorem recover_under_transfer
    (D d : Nat) (y B : ℝ)
    (hd : 1 ≤ d)
    (hdD : d ≤ D)
    (htransfer : |y - p d| ≤ B)
    (hbudget : B ≤ p d / 9) :
    recoverDimension D y = some d := by
  exact recoverDimension_correct D d y
    ⟨hd, hdD, htransfer.trans hbudget⟩

theorem recover_under_linear_transfer
    (D d : Nat) (y a C : ℝ)
    (hd : 1 ≤ d)
    (hdD : d ≤ D)
    (htransfer : |y - p d| ≤ C * a)
    (hbudget : 9 * (C * a) ≤ p d) :
    recoverDimension D y = some d := by
  apply recover_under_transfer D d y (C * a)
    hd hdD htransfer
  linarith

theorem recover_under_316_bound
    (D d : Nat) (y a : ℝ)
    (hd : 1 ≤ d)
    (hdD : d ≤ D)
    (htransfer : |y - p d| ≤ 316 * a)
    (ha : a ≤ p d / 2844) :
    recoverDimension D y = some d := by
  apply recover_under_linear_transfer D d y a 316
    hd hdD htransfer
  linarith

end Chronos.DimensionPerturbedDecoder

#print axioms Chronos.DimensionDecoder.recoverDimension_correct
#print axioms Chronos.DimensionPerturbedDecoder.recover_under_transfer
#print axioms Chronos.DimensionPerturbedDecoder.recover_under_linear_transfer
#print axioms Chronos.DimensionPerturbedDecoder.recover_under_316_bound
