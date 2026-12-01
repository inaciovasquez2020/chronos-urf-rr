import Mathlib.Data.Real.Basic
import Mathlib.Tactic.Linarith
import Mathlib.Tactic.Ring
import Mathlib.Tactic.Positivity

namespace Chronos.ReverseSelection

/-- Real parameter count of a Hermitian matrix family. -/
noncomputable def capacity (β n : ℝ) : ℝ :=
  n + β * n * (n - 1) / 2

/-- Binary compositional tomography selects the complex
parameter count within the assumed matrix families. -/
theorem tomography_selects_complex
    (β : ℝ)
    (hβ : 0 < β)
    (h : capacity β 4 = (capacity β 2)^2) :
    β = 2 := by
  have he : β * (β - 2) = 0 := by
    unfold capacity at h
    nlinarith [h]
  rcases mul_eq_zero.mp he with hz | hz
  · exact False.elim ((ne_of_gt hβ) hz)
  · linarith

theorem tomography_selects_four
    (β : ℝ)
    (hβ : 0 < β)
    (h : capacity β 4 = (capacity β 2)^2) :
    capacity β 2 = 4 := by
  have hb := tomography_selects_complex β hβ h
  rw [hb]
  unfold capacity
  norm_num

/-- Determinant identity for complex Hermitian binary records,
expressed using real components. -/
theorem hermitian_lorentz_determinant
    (t x y z : ℝ) :
    (t + z) * (t - z) - (x^2 + y^2) =
      t^2 - x^2 - y^2 - z^2 := by
  ring

/-- Algebraic description of the positive cone. -/
theorem lorentz_cone_characterization
    (t x y z : ℝ) :
    (0 ≤ t ∧ x^2 + y^2 + z^2 ≤ t^2) ↔
    (0 ≤ t ∧
      0 ≤ (t + z) * (t - z) - (x^2 + y^2)) := by
  rw [hermitian_lorentz_determinant]
  constructor
  · rintro ⟨ht, h⟩
    exact ⟨ht, by linarith⟩
  · rintro ⟨ht, h⟩
    exact ⟨ht, by linarith⟩

#print axioms tomography_selects_complex
#print axioms tomography_selects_four
#print axioms hermitian_lorentz_determinant
#print axioms lorentz_cone_characterization

end Chronos.ReverseSelection
