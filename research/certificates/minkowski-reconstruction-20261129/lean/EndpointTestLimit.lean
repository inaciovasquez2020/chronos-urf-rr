import DistinctPatternInterval
import TwoScaleLimit
import Mathlib.Analysis.SpecificLimits.Basic

open MeasureTheory Set Filter ProbabilityTheory
open scoped Topology ENNReal BigOperators

noncomputable section

namespace Chronos.ContinuumCertificate

theorem iid_collision_tends_to_zero (k : ℕ) :
    Tendsto (fun n : ℕ => 1 - ((n.descFactorial k : ℝ) / (n : ℝ)^k)) atTop (𝓝 0) := by
  suffices h : Tendsto (fun n : ℕ => (n.descFactorial k : ℝ) / (n : ℝ)^k) atTop (𝓝 1) by
    simpa using (tendsto_const_nhds : Tendsto (fun _ : ℕ => (1 : ℝ)) atTop (𝓝 1)).sub h
  induction k with
  | zero => simp
  | succ k ih =>
    have hfactor : Tendsto (fun n : ℕ => (1 : ℝ) - (k : ℝ) / (n : ℝ)) atTop (𝓝 1) := by
      simpa using (tendsto_const_nhds.sub (tendsto_const_div_atTop_nhds_zero_nat (k : ℝ)) :
        Tendsto (fun n : ℕ => (1 : ℝ) - (k : ℝ) / (n : ℝ)) atTop (𝓝 (1 - 0)))
    have h := hfactor.mul ih
    rw [one_mul] at h
    apply h.congr'
    filter_upwards [eventually_ge_atTop (max k 1)] with n hn
    have hk : k ≤ n := (le_max_left _ _).trans hn
    have hn0 : (n : ℝ) ≠ 0 := by exact_mod_cast (Nat.ne_of_gt ((le_max_right k 1).trans hn))
    have hs : (1 : ℝ) - (k : ℝ) / (n : ℝ) = ((n : ℝ) - k) / n := by
      rw [sub_div, div_self hn0]
    rw [Nat.descFactorial_succ, Nat.cast_mul, Nat.cast_sub hk, pow_succ, hs,
      div_mul_div_comm, mul_comm (n : ℝ) ((n : ℝ) ^ k)]

theorem coupling_real_test_difference {α β : Type*}
    [MeasurableSpace α] [MeasurableSpace β]
    (P : Measure α) (Q : Measure β) [IsProbabilityMeasure P] [IsProbabilityMeasure Q]
    (Γ : Measure (α × β)) (hP : Measure.map Prod.fst Γ = P)
    (hQ : Measure.map Prod.snd Γ = Q)
    (F : α → ℝ) (G : β → ℝ) (hFm : Measurable F) (hGm : Measurable G)
    (hFb : ∀ x, F x ∈ Icc (0 : ℝ) 1) (hGb : ∀ y, G y ∈ Icc (0 : ℝ) 1)
    (B : Set (α × β)) (hB : MeasurableSet B) (a : ℝ) (ha : 0 ≤ a)
    (hgood : ∀ w, w ∉ B → |F w.1 - G w.2| ≤ a) :
    |(∫ x, F x ∂P) - ∫ y, G y ∂Q| ≤ a + (Γ B).toReal := by
  letI : IsProbabilityMeasure Γ := ⟨by
    have h := congrArg (fun μ : Measure α => μ univ) hP
    simpa [Measure.map_apply measurable_fst MeasurableSet.univ] using h⟩
  let f := fun w : α × β => F w.1
  let g := fun w : α × β => G w.2
  let i := B.indicator (fun _ : α × β => (1 : ℝ))
  have hf : Integrable f Γ := Integrable.of_bound
    (hFm.comp measurable_fst).aestronglyMeasurable 1 (ae_of_all _ fun w => by
      rw [Real.norm_eq_abs, abs_of_nonneg (hFb w.1).1]
      exact (hFb w.1).2)
  have hg : Integrable g Γ := Integrable.of_bound
    (hGm.comp measurable_snd).aestronglyMeasurable 1 (ae_of_all _ fun w => by
      rw [Real.norm_eq_abs, abs_of_nonneg (hGb w.2).1]
      exact (hGb w.2).2)
  have hi : Integrable i Γ := (integrable_const (1 : ℝ)).indicator hB
  have hfmap := integral_map_of_stronglyMeasurable (μ := Γ)
    measurable_fst hFm.stronglyMeasurable
  have hgmap := integral_map_of_stronglyMeasurable (μ := Γ)
    measurable_snd hGm.stronglyMeasurable
  rw [hP] at hfmap
  rw [hQ] at hgmap
  rw [hfmap, hgmap]
  change |(∫ w, f w ∂Γ) - ∫ w, g w ∂Γ| ≤ _
  rw [← integral_sub hf hg]
  calc
    _ ≤ ∫ w, |f w - g w| ∂Γ := abs_integral_le_integral_abs
    _ ≤ ∫ w, a + i w ∂Γ := by
      apply integral_mono (hf.sub hg).abs ((integrable_const a).add hi)
      intro w
      by_cases hw : w ∈ B
      · have hle : |F w.1 - G w.2| ≤ 1 := by
          rw [abs_le]
          constructor <;> linarith [(hFb w.1).1, (hFb w.1).2, (hGb w.2).1, (hGb w.2).2]
        change |F w.1 - G w.2| ≤ a + i w
        rw [show i w = 1 from Set.indicator_of_mem hw _]
        linarith
      · change |F w.1 - G w.2| ≤ a + i w
        rw [show i w = 0 from Set.indicator_of_notMem hw _, add_zero]
        exact hgood w hw
    _ = _ := by
      rw [integral_add (integrable_const a) hi, integral_const, probReal_univ,
        one_smul]
      exact congrArg (fun x => a + x) (integral_indicator_one hB)

end Chronos.ContinuumCertificate

#print axioms Chronos.ContinuumCertificate.iid_collision_tends_to_zero
#print axioms Chronos.ContinuumCertificate.coupling_real_test_difference
