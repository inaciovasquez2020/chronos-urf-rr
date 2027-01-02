import DimensionNormalizedVolume
import Mathlib.Tactic

open MeasureTheory
open scoped ENNReal

namespace Chronos.DimensionVolumeRatio

noncomputable section

theorem factor_ratio_bound
    (lo hi α β : ℝ≥0∞)
    (hlo0 : lo ≠ 0)
    (hloT : lo ≠ ⊤)
    (a b : ℝ)
    (ha : 0 ≤ a)
    (hD : hi/lo ≤ ENNReal.ofReal a)
    (hV : β/α ≤ ENNReal.ofReal b) :
    (hi*β)/(lo*α) ≤ ENNReal.ofReal (a*b) := by

  rw [ENNReal.mul_div_mul_comm
      (Or.inl hlo0) (Or.inl hloT),
    ENNReal.ofReal_mul ha]

  exact mul_le_mul' hD hV

theorem geometric_ratio_cap
    (d : ℕ) (hd : 2 ≤ d)
    (ρ k a b : ℝ)
    (hρ : 0 < ρ)
    (hk : 1 ≤ k)
    (ha : 0 ≤ a)
    (hb : 0 ≤ b)
    (hk2 : k^2 = 1/ρ^(3*d-2))
    (ha2 : a^2 ≤ 1/ρ^d)
    (hbnd : b ≤ 1/ρ^(d-1)) :
    a*b ≤ k := by

  have hb2 : b^2 ≤ (1/ρ^(d-1))^2 := by
    simpa only [pow_two] using
      (mul_le_mul hbnd hbnd hb
        (by positivity : 0 ≤ 1/ρ^(d-1)))

  have hs :
      a^2*b^2 ≤
        (1/ρ^d)*(1/ρ^(d-1))^2 :=
    mul_le_mul ha2 hb2 (sq_nonneg b)
      (by positivity)

  have he : d+(d-1)*2 = 3*d-2 := by omega

  have heq :
      ρ^d*(ρ^(d-1))^2 = ρ^(3*d-2) := by
    rw [← pow_mul, ← pow_add, he]

  have hf :
      (1/ρ^d)*(1/ρ^(d-1))^2 =
        1/ρ^(3*d-2) := by
    rw [div_pow, one_pow,
      div_mul_div_comm, one_mul, heq]

  have hsq : (a*b)^2 ≤ k^2 := by
    rw [mul_pow, hk2]
    exact hs.trans_eq hf

  by_contra! hn

  have hpos1 : 0 < a*b-k := sub_pos.mpr hn

  have hpos2 : 0 < a*b+k := by
    linarith only [hn, hk]

  have hc := mul_pos hpos1 hpos2

  nlinarith only [hc, hsq]

theorem dimension_density_ratio_budget
    (d : ℕ) (hd : 2 ≤ d)
    (ρ k a b : ℝ)
    (hρ : 0 < ρ)
    (hk : 1 ≤ k)
    (ha : 0 ≤ a)
    (hb : 0 ≤ b)
    (hk2 : k^2 = 1/ρ^(3*d-2))
    (ha2 : a^2 ≤ 1/ρ^d)
    (hbnd : b ≤ 1/ρ^(d-1))
    (lo hi α β : ℝ≥0∞)
    (hlo0 : lo ≠ 0)
    (hloT : lo ≠ ⊤)
    (hD : hi/lo ≤ ENNReal.ofReal a)
    (hV : β/α ≤ ENNReal.ofReal b) :
    (hi*β)/(lo*α) ≤ ENNReal.ofReal k := by

  have hf := factor_ratio_bound
    lo hi α β hlo0 hloT a b ha hD hV

  have hc := geometric_ratio_cap
    d hd ρ k a b hρ hk ha hb hk2 ha2 hbnd

  exact hf.trans (ENNReal.ofReal_le_ofReal hc)

theorem comparison_constant
    (d : ℕ) (ρ : ℝ)
    (hρ0 : 0 < ρ)
    (hρ1 : ρ ≤ 1) :
    ∃ k : ℝ, 1 ≤ k ∧
      k^2 = 1/ρ^(3*d-2) := by

  have hp : ρ^(3*d-2) ≤ 1 := by
    simpa using
      Chronos.DimensionChartBudget.decreasing_power
        ρ hρ0.le hρ1 0 (3*d-2) (Nat.zero_le _)

  have hr : (1:ℝ) ≤ 1/ρ^(3*d-2) := by
    apply (le_div_iff₀ (pow_pos hρ0 _)).2
    simpa only [one_mul] using hp

  refine ⟨Real.sqrt (1/ρ^(3*d-2)), ?_, ?_⟩

  · calc
      (1:ℝ) = Real.sqrt 1 := by simp
      _ ≤ Real.sqrt (1/ρ^(3*d-2)) :=
        Real.sqrt_le_sqrt hr

  · exact Real.sq_sqrt (by positivity)

end
end Chronos.DimensionVolumeRatio

#print axioms Chronos.DimensionVolumeRatio.factor_ratio_bound
#print axioms Chronos.DimensionVolumeRatio.geometric_ratio_cap
#print axioms Chronos.DimensionVolumeRatio.dimension_density_ratio_budget
#print axioms Chronos.DimensionVolumeRatio.comparison_constant
