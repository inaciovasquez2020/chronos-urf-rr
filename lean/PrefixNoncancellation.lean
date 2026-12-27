import PrefixResponse
import Mathlib.Tactic

open MeasureTheory

namespace ChronosFinite.Perturbation

noncomputable section

theorem linear_cubic_noncancellation
    (a b e : ℝ)
    (he : e ≠ 0)
    (hdom : e ^ 2 * |b| < |a|) :
    2 * e * a + 2 * e ^ 3 * b ≠ 0 := by
  intro h
  have hfactor :
      (2 * e) * (a + e ^ 2 * b) = 0 := by
    calc
      _ = 2 * e * a + 2 * e ^ 3 * b := by ring
      _ = 0 := h
  have h2e : 2 * e ≠ 0 :=
    mul_ne_zero (by norm_num) he
  have hsum : a + e ^ 2 * b = 0 :=
    (mul_eq_zero.mp hfactor).resolve_left h2e
  have ha : a = -(e ^ 2 * b) := by
    linarith only [hsum]
  have habs : |a| = e ^ 2 * |b| := by
    calc
      |a| = |-(e ^ 2 * b)| :=
        congrArg abs ha
      _ = |e ^ 2 * b| := abs_neg _
      _ = |e ^ 2| * |b| := abs_mul _ _
      _ = e ^ 2 * |b| := by
        rw [abs_of_nonneg (sq_nonneg e)]
  rw [habs] at hdom
  exact (lt_irrefl _) hdom

theorem physical_response_separation
    (f : PrefixEvent → ℝ)
    (e M : ℝ)
    (hf : Measurable f)
    (hM : ∀ x, |f x| ≤ M)
    (he : |e| * M < 1)
    (hne : e ≠ 0)
    (hdom :
      e ^ 2 * |physicalResponseCubic f| <
        |physicalResponseLinear f|) :
    perturbedPhysicalProbability f e ≠
      perturbedPhysicalProbability f (-e) := by
  intro h
  have hr :=
    perturbed_physical_odd_response f e M hf hM he
  have hz :
      2 * e * physicalResponseLinear f +
        2 * e ^ 3 * physicalResponseCubic f = 0 := by
    calc
      _ = perturbedPhysicalProbability f e -
          perturbedPhysicalProbability f (-e) := hr.symm
      _ = 0 := sub_eq_zero.mpr h
  exact
    linear_cubic_noncancellation
      (physicalResponseLinear f)
      (physicalResponseCubic f)
      e hne hdom hz

theorem normalized_physical_separation
    (f : PrefixEvent → ℝ)
    (e M : ℝ)
    (hf : Measurable f)
    (hi : Integrable f Chronos.FourEvent.uniform)
    (hz : (∫ x, f x ∂Chronos.FourEvent.uniform) = 0)
    (hM : ∀ x, |f x| ≤ M)
    (he : |e| * M < 1)
    (hne : e ≠ 0)
    (hdom :
      e ^ 2 * |physicalResponseCubic f| <
        |physicalResponseLinear f|) :
    IsProbabilityMeasure (perturbedPhysicalMeasure f e) ∧
    IsProbabilityMeasure (perturbedPhysicalMeasure f (-e)) ∧
    perturbedPhysicalProbability f e ≠
      perturbedPhysicalProbability f (-e) := by
  obtain ⟨hp, hm, _⟩ :=
    normalized_physical_response f e M hf hi hz hM he
  exact ⟨hp, hm,
    physical_response_separation f e M hf hM he hne hdom⟩

end

end ChronosFinite.Perturbation
