import PhysicalAngularTransport
import Mathlib.Tactic

open MeasureTheory Set
open scoped ENNReal

namespace ChronosAnalytic

theorem physical_null_radial_normalization
    (U V : ℝ) :
    96 * ((V-U)/2)^2 * (1/2) =
      12 * (V-U)^2 := by
  ring

theorem physical_joint_angular_normalization
    (U V P Q a : ℝ)
    (hUV : U < V)
    (hPQ : P < Q) :
    (12*(V-U)^2) *
      (12*(Q-P)^2) *
      (2*a/((V-U)*(Q-P))) =
        288*a*(V-U)*(Q-P) := by
  have h1 : V-U ≠ 0 := by
    linarith
  have h2 : Q-P ≠ 0 := by
    linarith
  field_simp [h1,h2] <;> ring

theorem physical_joint_normalization_ennreal
    (U V P Q a : ℝ)
    (hUV : U < V)
    (hPQ : P < Q)
    (ha : 0 ≤ a) :
    ENNReal.ofReal (12*(V-U)^2) *
      ENNReal.ofReal (12*(Q-P)^2) *
      ENNReal.ofReal
        (2*a/((V-U)*(Q-P))) =
      ENNReal.ofReal
        (288*a*(V-U)*(Q-P)) := by
  have h1 : 0 ≤ 12*(V-U)^2 := by
    positivity
  have h2 : 0 ≤ 12*(Q-P)^2 := by
    positivity
  rw [← ENNReal.ofReal_mul h1]
  rw [← ENNReal.ofReal_mul (mul_nonneg h1 h2)]
  rw [physical_joint_angular_normalization
    U V P Q a hUV hPQ]

end ChronosAnalytic

#print axioms ChronosAnalytic.physical_null_radial_normalization
#print axioms ChronosAnalytic.physical_joint_angular_normalization
#print axioms ChronosAnalytic.physical_joint_normalization_ennreal
