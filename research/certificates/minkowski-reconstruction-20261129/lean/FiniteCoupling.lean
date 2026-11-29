import Mathlib.Algebra.BigOperators.Ring.Finset
import Mathlib.Algebra.Order.BigOperators.Group.Finset
import Mathlib.Data.Real.Basic
import Mathlib.Algebra.Order.Ring.Abs
import Mathlib.Tactic.Ring
import Mathlib.Tactic.Linarith
import Mathlib.Tactic.FieldSimp
import Mathlib.Tactic.SplitIfs

open scoped BigOperators
noncomputable section
namespace Chronos.ContinuumCertificate

/-- Total variation of normalized finite laws in half-L1 convention. -/
theorem finite_overlap_tv {ι : Type*} [Fintype ι]
    (p q : ι → ℝ) (hp : ∑ i, p i = 1) (hq : ∑ i, q i = 1) :
    (∑ i, |p i - q i|) / 2 = 1 - ∑ i, min (p i) (q i) := by
  have h : (∑ i, |p i - q i|) =
      ∑ i, ((p i - min (p i) (q i)) + (q i - min (p i) (q i))) := by
    apply Finset.sum_congr rfl
    intro i _
    rcases le_total (p i) (q i) with hi | hi
    · rw [min_eq_left hi, abs_of_nonpos (sub_nonpos.mpr hi)]
      ring
    · rw [min_eq_right hi, abs_of_nonneg (sub_nonneg.mpr hi)]
      ring
  rw [h, Finset.sum_add_distrib, Finset.sum_sub_distrib, Finset.sum_sub_distrib, hp, hq]
  ring

/-- Explicit maximal coupling of finite probability masses, including the
    equal-law (zero residual mass) case. Diagonal overlap is exact. -/
theorem finite_maximal_coupling {ι : Type*} [Fintype ι] [DecidableEq ι]
    (p q : ι → ℝ) (hp : ∑ i, p i = 1) (hq : ∑ i, q i = 1)
    (hp0 : ∀ i, 0 ≤ p i) (hq0 : ∀ i, 0 ≤ q i) :
    ∃ W : ι → ι → ℝ, (∀ i j, 0 ≤ W i j) ∧
      (∀ i, ∑ j, W i j = p i) ∧ (∀ j, ∑ i, W i j = q j) ∧
      (∀ i, W i i = min (p i) (q i)) ∧
      (∑ i, ∑ j, if i = j then 0 else W i j) = (∑ i, |p i-q i|)/2 := by
  let c : ι → ℝ := fun i => min (p i) (q i)
  let a : ι → ℝ := fun i => p i - c i
  let b : ι → ℝ := fun i => q i - c i
  let d : ℝ := 1 - ∑ i, c i
  have hc : ∀ i, 0 ≤ c i := fun i => le_min (hp0 i) (hq0 i)
  have ha : ∀ i, 0 ≤ a i := fun i => sub_nonneg.mpr (min_le_left _ _)
  have hb : ∀ i, 0 ≤ b i := fun i => sub_nonneg.mpr (min_le_right _ _)
  have hsa : ∑ i, a i = d := by simp [a, d, Finset.sum_sub_distrib, hp]
  have hsb : ∑ i, b i = d := by simp [b, d, Finset.sum_sub_distrib, hq]
  have hd : 0 ≤ d := by
    rw [← hsa]
    exact Finset.sum_nonneg fun i _ => ha i
  have haz : d = 0 → ∀ i, a i = 0 := by
    intro hz i
    have h := Finset.single_le_sum (fun j (_ : j ∈ (Finset.univ : Finset ι)) => ha j) (Finset.mem_univ i)
    rw [hsa, hz] at h
    exact le_antisymm h (ha i)
  have hbz : d = 0 → ∀ i, b i = 0 := by
    intro hz i
    have h := Finset.single_le_sum (fun j (_ : j ∈ (Finset.univ : Finset ι)) => hb j) (Finset.mem_univ i)
    rw [hsb, hz] at h
    exact le_antisymm h (hb i)
  let W : ι → ι → ℝ := fun i j => (if i = j then c i else 0) + a i * b j / d
  have hW : ∀ i j, 0 ≤ W i j := by
    intro i j
    apply add_nonneg
    · split_ifs
      · exact hc i
      · exact le_rfl
    · exact div_nonneg (mul_nonneg (ha i) (hb j)) hd
  have hrowR : ∀ i, (∑ j, a i * b j / d) = a i := by
    intro i
    calc
      _ = ∑ j, (a i / d) * b j := by
        apply Finset.sum_congr rfl
        intro j _
        ring
      _ = (a i / d) * d := by rw [← Finset.mul_sum, hsb]
      _ = a i := by
        by_cases hz : d = 0
        · simp [hz, haz hz i]
        · exact div_mul_cancel₀ _ hz
  have hcolR : ∀ j, (∑ i, a i * b j / d) = b j := by
    intro j
    calc
      _ = ∑ i, a i * (b j / d) := by
        apply Finset.sum_congr rfl
        intro i _
        ring
      _ = d * (b j / d) := by rw [← Finset.sum_mul, hsa]
      _ = b j := by
        by_cases hz : d = 0
        · simp [hz, hbz hz j]
        · rw [mul_comm]
          exact div_mul_cancel₀ _ hz
  have hrow : ∀ i, ∑ j, W i j = p i := by
    intro i
    calc
      _ = c i + a i := by simp [W, Finset.sum_add_distrib, hrowR]
      _ = p i := by dsimp [a]; ring
  have hcol : ∀ j, ∑ i, W i j = q j := by
    intro j
    calc
      _ = c j + b j := by simp [W, Finset.sum_add_distrib, hcolR]
      _ = q j := by dsimp [b]; ring
  have hdiag : ∀ i, W i i = c i := by
    intro i
    have hab : a i * b i = 0 := by
      rcases le_total (p i) (q i) with hi | hi
      · simp [a, c, min_eq_left hi]
      · simp [b, c, min_eq_right hi]
    simp [W, hab]
  refine ⟨W, hW, hrow, hcol, hdiag, ?_⟩
  calc
    _ = ∑ i, (p i - c i) := by
      apply Finset.sum_congr rfl
      intro i _
      calc
        _ = ∑ j, (W i j - if i = j then W i i else 0) := by
          apply Finset.sum_congr rfl
          intro j _
          split_ifs with h
          · subst j; ring
          · ring
        _ = _ := by rw [Finset.sum_sub_distrib, hrow]; simp [hdiag]
    _ = d := hsa
    _ = _ := (finite_overlap_tv p q hp hq).symm

end Chronos.ContinuumCertificate

#print axioms Chronos.ContinuumCertificate.finite_overlap_tv
#print axioms Chronos.ContinuumCertificate.finite_maximal_coupling
