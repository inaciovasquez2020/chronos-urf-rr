import Mathlib.Analysis.SpecialFunctions.Log.Deriv
import Mathlib.Tactic

namespace ChronosAnalytic

noncomputable def logPrimitive (n : ℕ) (x : ℝ) : ℝ :=
  x ^ (n + 1) / ((n : ℝ) + 1)^2 -
    x ^ (n + 1) * Real.log x / ((n : ℝ) + 1)

theorem logPrimitive_hasDerivAt
    (n : ℕ) (x : ℝ) (hx : 0 < x) :
    HasDerivAt (logPrimitive n)
      (-(x ^ n * Real.log x)) x := by
  have hx0 : x ≠ 0 := ne_of_gt hx
  have hn : (n : ℝ) + 1 ≠ 0 := by positivity
  have hp :
      HasDerivAt (fun y : ℝ => y ^ (n + 1))
        (((n : ℝ) + 1) * x ^ n) x := by
    convert (hasDerivAt_id x).pow (n + 1) using 1 <;>
      simp
  have hl := Real.hasDerivAt_log hx0
  have hd :=
    (hp.div_const (((n : ℝ) + 1)^2)).sub
      ((hp.mul hl).div_const ((n : ℝ) + 1))
  unfold logPrimitive
  convert hd using 1
  rw [pow_succ]
  field_simp [hx0, hn]
  <;> ring

end ChronosAnalytic

#print axioms ChronosAnalytic.logPrimitive_hasDerivAt
