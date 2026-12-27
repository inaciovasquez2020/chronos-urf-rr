import PrefixSeparation
import Mathlib.Data.Real.Basic
import Mathlib.Tactic.Ring

namespace ChronosFinite.Perturbation

set_option maxHeartbeats 2000000

def s1 (a b c d : ℝ) : ℝ :=
  a + b + c + d

def s2 (a b c d : ℝ) : ℝ :=
  a*b + a*c + a*d + b*c + b*d + c*d

def s3 (a b c d : ℝ) : ℝ :=
  a*b*c + a*b*d + a*c*d + b*c*d

def s4 (a b c d : ℝ) : ℝ :=
  a*b*c*d

def weight (e a b c d : ℝ) : ℝ :=
  (1 + e*a) *
  (1 + e*b) *
  (1 + e*c) *
  (1 + e*d)

-- 1. Exact fourth-degree density expansion.
theorem weight_expansion
    (e a b c d : ℝ) :
    weight e a b c d =
      1 +
      e * s1 a b c d +
      e^2 * s2 a b c d +
      e^3 * s3 a b c d +
      e^4 * s4 a b c d := by
  unfold weight s1 s2 s3 s4
  ring

-- 2. Normalization at the unperturbed density.
theorem weight_at_zero
    (a b c d : ℝ) :
    weight 0 a b c d = 1 := by
  unfold weight
  ring

-- 3. Exact factorization of the first-order remainder.
theorem weight_first_order_remainder
    (e a b c d : ℝ) :
    weight e a b c d -
      1 - e * s1 a b c d =
    e^2 *
      (s2 a b c d +
       e * s3 a b c d +
       e^2 * s4 a b c d) := by
  unfold weight s1 s2 s3 s4
  ring

-- 4. Exact odd response.
theorem weight_odd_response
    (e a b c d : ℝ) :
    weight e a b c d -
      weight (-e) a b c d =
    2 * e * s1 a b c d +
    2 * e^3 * s3 a b c d := by
  unfold weight s1 s3
  ring

-- 5. Exact even response.
theorem weight_even_response
    (e a b c d : ℝ) :
    weight e a b c d +
      weight (-e) a b c d =
    2 +
    2 * e^2 * s2 a b c d +
    2 * e^4 * s4 a b c d := by
  unfold weight s2 s4
  ring

-- 6. Expansion weighted by an arbitrary observable.
theorem observable_weight_expansion
    (q e a b c d : ℝ) :
    q * weight e a b c d =
      q +
      e * (q * s1 a b c d) +
      e^2 * (q * s2 a b c d) +
      e^3 * (q * s3 a b c d) +
      e^4 * (q * s4 a b c d) := by
  unfold weight s1 s2 s3 s4
  ring

-- 7. Observable-weighted odd response.
theorem observable_odd_response
    (q e a b c d : ℝ) :
    q * weight e a b c d -
      q * weight (-e) a b c d =
    2 * e * (q * s1 a b c d) +
    2 * e^3 * (q * s3 a b c d) := by
  unfold weight s1 s3
  ring

-- 8. Exact first-order observable remainder.
theorem observable_first_order_remainder
    (q e a b c d : ℝ) :
    q * weight e a b c d -
      q - e * (q * s1 a b c d) =
    e^2 *
      (q * s2 a b c d +
       e * (q * s3 a b c d) +
       e^2 * (q * s4 a b c d)) := by
  unfold weight s1 s2 s3 s4
  ring

end ChronosFinite.Perturbation
