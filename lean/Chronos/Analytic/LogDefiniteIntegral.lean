import Chronos.Analytic.LogPrimitive
import Mathlib.Analysis.SpecialFunctions.Log.NegMulLog
import Mathlib.MeasureTheory.Integral.IntervalIntegral.FundThmCalculus

open MeasureTheory Set Filter
open scoped Topology

namespace ChronosAnalytic

theorem logPrimitive_zero (n : ℕ) :
    logPrimitive n 0 = 0 := by
  simp [logPrimitive]

theorem logPrimitive_one (n : ℕ) :
    logPrimitive n 1 = 1 / ((n : ℝ) + 1)^2 := by
  simp [logPrimitive]

theorem logPrimitive_continuous (n : ℕ) :
    Continuous (logPrimitive n) := by
  have hlog :
      Continuous (fun x : ℝ => x * Real.log x) :=
    Real.continuous_mul_log
  have hp :
      Continuous (fun x : ℝ => x ^ n) :=
    continuous_id.pow n
  have hprod :
      Continuous
        (fun x : ℝ => x ^ (n + 1) * Real.log x) := by
    convert hp.mul hlog using 1
    ext x
    change x ^ (n + 1) * Real.log x =
      x ^ n * (x * Real.log x)
    rw [pow_succ]
    ring
  unfold logPrimitive
  exact
    ((continuous_id.pow (n + 1)).div_const _).sub
      (hprod.div_const _)

theorem logMonomial_integrable
    (n : ℕ) (hn : 1 ≤ n) :
    IntervalIntegrable
      (fun x : ℝ => -(x ^ n * Real.log x))
      volume 0 1 := by
  have hlog :
      Continuous (fun x : ℝ => x * Real.log x) :=
    Real.continuous_mul_log
  have hp :
      Continuous (fun x : ℝ => x ^ (n - 1)) :=
    continuous_id.pow (n - 1)
  have hc :
      Continuous (fun x : ℝ => -(x ^ n * Real.log x)) := by
    convert (hp.mul hlog).neg using 1
    ext x
    change -(x ^ n * Real.log x) =
      -(x ^ (n - 1) * (x * Real.log x))
    have he : n - 1 + 1 = n := by omega
    calc
      -(x ^ n * Real.log x) =
          -(x ^ (n - 1 + 1) * Real.log x) := by rw [he]
      _ = -(x ^ (n - 1) * (x * Real.log x)) := by
        rw [pow_succ]
        ring
  exact hc.intervalIntegrable 0 1

theorem logMonomial_integral
    (n : ℕ) (hn : 1 ≤ n) :
    (∫ x in (0 : ℝ)..1, -(x ^ n * Real.log x)) =
      1 / ((n : ℝ) + 1)^2 := by
  have h :=
    intervalIntegral.integral_eq_sub_of_hasDerivAt_of_le
      (show (0 : ℝ) ≤ 1 by norm_num)
      (logPrimitive_continuous n).continuousOn
      (fun x hx => logPrimitive_hasDerivAt n x hx.1)
      (logMonomial_integrable n hn)
  rw [logPrimitive_one, logPrimitive_zero, sub_zero] at h
  exact h

end ChronosAnalytic

#print axioms ChronosAnalytic.logPrimitive_zero
#print axioms ChronosAnalytic.logPrimitive_one
#print axioms ChronosAnalytic.logPrimitive_continuous
#print axioms ChronosAnalytic.logMonomial_integrable
#print axioms ChronosAnalytic.logMonomial_integral
