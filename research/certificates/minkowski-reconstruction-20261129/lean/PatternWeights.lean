import FiniteCoupling
import Mathlib.Data.ENNReal.BigOperators

open scoped ENNReal BigOperators
noncomputable section
namespace Chronos.ContinuumCertificate

/-- Maximal coupling of finite ENNReal probability vectors. -/
theorem ennreal_maximal_pattern_coupling {ι : Type*} [Fintype ι] [DecidableEq ι]
    (p q : ι → ℝ≥0∞) (hp : ∑ i, p i = 1) (hq : ∑ i, q i = 1) :
    ∃ W : ι → ι → ℝ≥0∞, (∀ i, ∑ j, W i j = p i) ∧
      (∀ j, ∑ i, W i j = q j) ∧
      (∑ i, ∑ j, if i = j then 0 else W i j) =
        ENNReal.ofReal ((∑ i, |(p i).toReal-(q i).toReal|)/2) := by
  have hpfin : ∀ i, p i ≠ ∞ := by
    intro i
    have h : p i ≤ ∑ j, p j := Finset.single_le_sum (fun j _ => zero_le (p j)) (Finset.mem_univ i)
    rw [hp] at h
    exact ne_top_of_le_ne_top ENNReal.one_ne_top h
  have hqfin : ∀ i, q i ≠ ∞ := by
    intro i
    have h : q i ≤ ∑ j, q j := Finset.single_le_sum (fun j _ => zero_le (q j)) (Finset.mem_univ i)
    rw [hq] at h
    exact ne_top_of_le_ne_top ENNReal.one_ne_top h
  have hpR : (∑ i, (p i).toReal) = 1 := by
    rw [← ENNReal.toReal_sum (fun i _ => hpfin i), hp, ENNReal.toReal_one]
  have hqR : (∑ i, (q i).toReal) = 1 := by
    rw [← ENNReal.toReal_sum (fun i _ => hqfin i), hq, ENNReal.toReal_one]
  obtain ⟨W, hW, hrow, hcol, _, hoff⟩ := finite_maximal_coupling
    (fun i => (p i).toReal) (fun i => (q i).toReal) hpR hqR
    (fun _ => ENNReal.toReal_nonneg) (fun _ => ENNReal.toReal_nonneg)
  refine ⟨fun i j => ENNReal.ofReal (W i j), ?_, ?_, ?_⟩
  · intro i
    rw [← ENNReal.ofReal_sum_of_nonneg (fun j _ => hW i j), hrow, ENNReal.ofReal_toReal (hpfin i)]
  · intro j
    rw [← ENNReal.ofReal_sum_of_nonneg (fun i _ => hW i j), hcol, ENNReal.ofReal_toReal (hqfin j)]
  · rw [← hoff]
    rw [ENNReal.ofReal_sum_of_nonneg]
    · apply Finset.sum_congr rfl
      intro i _
      rw [ENNReal.ofReal_sum_of_nonneg]
      · apply Finset.sum_congr rfl
        intro j _
        by_cases hij : i = j <;> simp [hij]
      · intro j _
        split_ifs <;> first | exact le_rfl | exact hW i j
    · intro i _
      apply Finset.sum_nonneg
      intro j _
      split_ifs <;> first | exact le_rfl | exact hW i j

end Chronos.ContinuumCertificate
#print axioms Chronos.ContinuumCertificate.ennreal_maximal_pattern_coupling
