import PrefixGeometricClosure

open MeasureTheory

namespace ChronosFinite.Perturbation

noncomputable section

theorem canonical_physical_unconditional_separation :
    ∃ e : ℝ,
      0 < e ∧ e < 1 ∧
      IsProbabilityMeasure
        (perturbedPhysicalMeasure
          canonicalPhysicalPerturbation e) ∧
      IsProbabilityMeasure
        (perturbedPhysicalMeasure
          canonicalPhysicalPerturbation (-e)) ∧
      perturbedPhysicalProbability
          canonicalPhysicalPerturbation e ≠
        perturbedPhysicalProbability
          canonicalPhysicalPerturbation (-e) := by

  let a := physicalResponseLinear
    canonicalPhysicalPerturbation

  let b := |physicalResponseCubic
    canonicalPhysicalPerturbation|

  have ha : 0 < a :=
    canonical_physical_response_strictly_positive

  have hb : 0 ≤ b := abs_nonneg _

  have hab : 0 < b + a := by linarith

  let e : ℝ := min (1 / 2) (a / (2 * (b + a)))

  have he : 0 < e := by
    dsimp [e]
    exact lt_min (by norm_num)
      (div_pos ha (by positivity))

  have hehalf : e ≤ 1 / 2 :=
    min_le_left _ _

  have heone : e < 1 := by linarith

  have heratio : e ≤ a / (2 * (b + a)) :=
    min_le_right _ _

  have hmul : e * (2 * (b + a)) ≤ a :=
    (le_div_iff₀ (by positivity :
      0 < 2 * (b + a))).mp heratio

  have heab : 0 ≤ e * a :=
    mul_nonneg he.le ha.le

  have heb : 0 ≤ e * b :=
    mul_nonneg he.le hb

  have hbound : e * b ≤ a / 2 := by
    nlinarith only [hmul, heab]

  have hsq : e ^ 2 ≤ e := by
    nlinarith only
      [mul_nonneg he.le (show 0 ≤ 1 - e by linarith)]

  have hsqb : e ^ 2 * b ≤ e * b :=
    mul_le_mul_of_nonneg_right hsq hb

  have hdom : e ^ 2 * b < a := by
    linarith

  have hdom' :
      e ^ 2 *
        |physicalResponseCubic
          canonicalPhysicalPerturbation| <
      |physicalResponseLinear
        canonicalPhysicalPerturbation| := by
    change e ^ 2 * b < |a|
    rw [abs_of_pos ha]
    exact hdom

  refine ⟨e, he, heone, ?_⟩

  exact normalized_physical_separation
    canonicalPhysicalPerturbation e 1
    canonical_physical_measurable
    canonical_physical_integrable
    canonical_physical_mean_zero
    canonical_physical_bounded
    (by rw [mul_one, abs_of_pos he]; exact heone)
    he.ne'
    hdom'

end

end ChronosFinite.Perturbation
