import Mathlib.MeasureTheory.Measure.Prod
import Mathlib.Data.ENNReal.BigOperators
import Mathlib.Algebra.Order.BigOperators.Group.Finset

open MeasureTheory Set
open scoped ENNReal BigOperators
noncomputable section
namespace Chronos.ContinuumCertificate

/-- A zero-mass cell has zero normalized restriction. -/
def normalizedCell {α : Type*} [MeasurableSpace α] (μ : Measure α) (s : Set α) : Measure α :=
  (μ s)⁻¹ • μ.restrict s

theorem normalized_cell_total {α : Type*} [MeasurableSpace α] (μ : Measure α)
    [IsFiniteMeasure μ] (s : Set α) :
    normalizedCell μ s univ = if μ s = 0 then 0 else 1 := by
  classical
  rw [normalizedCell, Measure.smul_apply, smul_eq_mul, Measure.restrict_apply_univ]
  split_ifs with h
  · simp [h]
  · exact ENNReal.inv_mul_cancel h (measure_ne_top μ s)

instance normalizedCellFinite {α : Type*} [MeasurableSpace α] (μ : Measure α)
    [IsFiniteMeasure μ] (s : Set α) : IsFiniteMeasure (normalizedCell μ s) := by
  constructor
  rw [normalized_cell_total]
  split_ifs <;> simp

theorem normalized_cell_restore {α : Type*} [MeasurableSpace α] (μ : Measure α)
    [IsFiniteMeasure μ] (s : Set α) : (μ s) • normalizedCell μ s = μ.restrict s := by
  by_cases h : μ s = 0
  · rw [h, zero_smul, Measure.restrict_eq_zero.mpr h]
  · rw [normalizedCell, smul_smul, ENNReal.mul_inv_cancel h (measure_ne_top μ s), one_smul]

theorem normalized_cell_self {α : Type*} [MeasurableSpace α] (μ : Measure α)
    [IsFiniteMeasure μ] (s : Set α) (hs : μ s ≠ 0) : normalizedCell μ s s = 1 := by
  rw [normalizedCell, Measure.smul_apply, smul_eq_mul, Measure.restrict_apply_self]
  exact ENNReal.inv_mul_cancel hs (measure_ne_top μ s)

theorem partition_mass_sum {α ι : Type*} [MeasurableSpace α] [Fintype ι]
    (μ : Measure α) (A : ι → Set α) (hm : ∀ i, MeasurableSet (A i))
    (hd : Pairwise (fun i j => Disjoint (A i) (A j))) (hu : (⋃ i, A i) = univ) :
    (∑ i, μ (A i)) = μ univ := by
  have h := Measure.restrict_iUnion (μ := μ) hd hm
  rw [hu, Measure.restrict_univ, Measure.sum_fintype] at h
  have ht := congrArg (fun ν : Measure α => ν univ) h
  simpa only [Measure.finset_sum_apply, Measure.restrict_apply_univ] using ht.symm

theorem partition_normalized_restore {α ι : Type*} [MeasurableSpace α] [Fintype ι]
    (μ : Measure α) [IsFiniteMeasure μ] (A : ι → Set α)
    (hm : ∀ i, MeasurableSet (A i)) (hd : Pairwise (fun i j => Disjoint (A i) (A j)))
    (hu : (⋃ i, A i) = univ) :
    (∑ i, μ (A i) • normalizedCell μ (A i)) = μ := by
  simp_rw [normalized_cell_restore]
  have h := Measure.restrict_iUnion (μ := μ) hd hm
  rw [hu, Measure.restrict_univ, Measure.sum_fintype] at h
  exact h.symm

/-- Actual product-measure lift. D agrees with the label mismatch on each rectangle.
    Zero-mass rows and columns are handled without choosing conditional laws there. -/
theorem finite_partition_measure_lift {α β ι : Type*} [MeasurableSpace α] [MeasurableSpace β]
    [Fintype ι] [DecidableEq ι] (μ : Measure α) (ν : Measure β)
    [IsFiniteMeasure μ] [IsFiniteMeasure ν]
    (A : ι → Set α) (B : ι → Set β) (D : Set (α × β)) (W : ι → ι → ℝ≥0∞)
    (hAm : ∀ i, MeasurableSet (A i)) (hBm : ∀ i, MeasurableSet (B i))
    (hAd : Pairwise (fun i j => Disjoint (A i) (A j)))
    (hBd : Pairwise (fun i j => Disjoint (B i) (B j)))
    (hAu : (⋃ i, A i) = univ) (hBu : (⋃ i, B i) = univ)
    (hrow : ∀ i, ∑ j, W i j = μ (A i)) (hcol : ∀ j, ∑ i, W i j = ν (B j))
    (hDsame : ∀ i, D ⊆ (A i ×ˢ B i)ᶜ)
    (hDdiff : ∀ i j, i ≠ j → A i ×ˢ B j ⊆ D) :
    ∃ Γ : Measure (α × β), Measure.map Prod.fst Γ = μ ∧ Measure.map Prod.snd Γ = ν ∧
      Γ D = ∑ i, ∑ j, if i = j then 0 else W i j := by
  let a := fun i => normalizedCell μ (A i)
  let b := fun j => normalizedCell ν (B j)
  let Γ : Measure (α × β) := ∑ i, ∑ j, W i j • (a i).prod (b j)
  have hzeroA : ∀ i j, μ (A i) = 0 → W i j = 0 := by
    intro i j h
    have hh : W i j ≤ ∑ k, W i k := Finset.single_le_sum (fun k _ => zero_le (W i k)) (Finset.mem_univ j)
    rw [hrow, h] at hh
    exact le_antisymm hh (zero_le _)
  have hzeroB : ∀ i j, ν (B j) = 0 → W i j = 0 := by
    intro i j h
    have hh : W i j ≤ ∑ k, W k j := Finset.single_le_sum (fun k _ => zero_le (W k j)) (Finset.mem_univ i)
    rw [hcol, h] at hh
    exact le_antisymm hh (zero_le _)
  have ha : ∀ i j, W i j ≠ 0 → a i univ = 1 := by
    intro i j h
    have hp : μ (A i) ≠ 0 := fun hz => h (hzeroA i j hz)
    simp [a, normalized_cell_total, hp]
  have hb : ∀ i j, W i j ≠ 0 → b j univ = 1 := by
    intro i j h
    have hp : ν (B j) ≠ 0 := fun hz => h (hzeroB i j hz)
    simp [b, normalized_cell_total, hp]
  have hf : ∀ i j (s : Set α), W i j * (a i s * b j univ) = W i j * a i s := by
    intro i j s
    by_cases h : W i j = 0
    · simp [h]
    · rw [hb i j h, mul_one]
  have hg : ∀ i j (s : Set β), W i j * (a i univ * b j s) = W i j * b j s := by
    intro i j s
    by_cases h : W i j = 0
    · simp [h]
    · rw [ha i j h, one_mul]
  refine ⟨Γ, ?_, ?_, ?_⟩
  · ext s hs
    rw [Measure.map_apply measurable_fst hs]
    have he : Prod.fst ⁻¹' s = s ×ˢ (univ : Set β) := by ext x; simp
    rw [he]
    simp only [Γ, Measure.finset_sum_apply, Measure.smul_apply, smul_eq_mul, Measure.prod_prod, hf]
    simp_rw [← Finset.sum_mul, hrow]
    have h := partition_normalized_restore μ A hAm hAd hAu
    exact (by simpa only [Measure.finset_sum_apply, Measure.smul_apply, smul_eq_mul, a] using
      congrArg (fun ξ : Measure α => ξ s) h)
  · ext s hs
    rw [Measure.map_apply measurable_snd hs]
    have he : Prod.snd ⁻¹' s = (univ : Set α) ×ˢ s := by ext x; simp
    rw [he]
    simp only [Γ, Measure.finset_sum_apply, Measure.smul_apply, smul_eq_mul, Measure.prod_prod, hg]
    rw [Finset.sum_comm]
    simp_rw [← Finset.sum_mul, hcol]
    have h := partition_normalized_restore ν B hBm hBd hBu
    exact (by simpa only [Measure.finset_sum_apply, Measure.smul_apply, smul_eq_mul, b] using
      congrArg (fun ξ : Measure β => ξ s) h)
  · simp only [Γ, Measure.finset_sum_apply, Measure.smul_apply, smul_eq_mul]
    apply Finset.sum_congr rfl
    intro i _
    apply Finset.sum_congr rfl
    intro j _
    by_cases hw : W i j = 0
    · simp [hw]
    have hai : a i (A i) = 1 := normalized_cell_self μ (A i) (fun h => hw (hzeroA i j h))
    have hbj : b j (B j) = 1 := normalized_cell_self ν (B j) (fun h => hw (hzeroB i j h))
    let ρ := (a i).prod (b j)
    have hcell : ρ (A i ×ˢ B j) = 1 := by
      change (a i).prod (b j) (A i ×ˢ B j) = 1
      rw [Measure.prod_prod, hai, hbj, mul_one]
    have htotal : ρ univ = 1 := by
      change (a i).prod (b j) univ = 1
      rw [← Set.univ_prod_univ, Measure.prod_prod, ha i j hw, hb i j hw, mul_one]
    by_cases hij : i = j
    · subst j
      have hn : ρ (A i ×ˢ B i)ᶜ = 0 := by
        rw [measure_compl ((hAm i).prod (hBm i)) (by rw [hcell]; exact ENNReal.one_ne_top), htotal, hcell, tsub_self]
      have hz := measure_mono_null (hDsame i) hn
      simp [ρ] at hz
      simp [hz]
    · have hh : ρ D = 1 := le_antisymm
        (by rw [← htotal]; exact measure_mono (subset_univ _))
        (by rw [← hcell]; exact measure_mono (hDdiff i j hij))
      simpa [hij, ρ] using congrArg (fun z : ℝ≥0∞ => W i j * z) hh

end Chronos.ContinuumCertificate
#print axioms Chronos.ContinuumCertificate.normalized_cell_total
#print axioms Chronos.ContinuumCertificate.normalized_cell_restore
#print axioms Chronos.ContinuumCertificate.normalized_cell_self
#print axioms Chronos.ContinuumCertificate.partition_mass_sum
#print axioms Chronos.ContinuumCertificate.partition_normalized_restore
#print axioms Chronos.ContinuumCertificate.finite_partition_measure_lift
