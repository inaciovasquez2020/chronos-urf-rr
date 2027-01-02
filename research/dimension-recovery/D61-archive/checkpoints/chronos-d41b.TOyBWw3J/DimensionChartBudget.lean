import DimensionMeasureDominance
import DimensionLocalBudget
import Mathlib.Tactic

open MeasureTheory
open scoped ENNReal

namespace Chronos.DimensionChartBudget

open Chronos.DimensionMeasureDominance

noncomputable section

variable {X : Type*} [MeasurableSpace X]

def scoreIntegral
    (ν : Measure X)
    (f : (Fin 4 → X) → ℝ) : ℝ :=
  ∫ x, f x ∂FourLaw ν

theorem two_chart_score_bracket
    (νplus νminus η : Measure X)
    [IsProbabilityMeasure νplus]
    [IsProbabilityMeasure νminus]
    [IsProbabilityMeasure η]
    (k : ℝ) (hk : 0 ≤ k)
    (hplus : νplus ≤ ENNReal.ofReal k • η)
    (hminus : η ≤ ENNReal.ofReal k • νminus)
    (f gplus gminus : (Fin 4 → X) → ℝ)
    (hf : Measurable f)
    (hf0 : ∀ x, 0 ≤ f x)
    (hf1 : ∀ x, f x ≤ 1)
    (hg : Measurable gminus)
    (hg0 : ∀ x, 0 ≤ gminus x)
    (hg1 : ∀ x, gminus x ≤ 1)
    (Splus Sminus : Set (X × X))
    (hchart :
      scoreIntegral νplus gplus =
        scoreIntegral νminus gminus)
    (hgapplus :
      |scoreIntegral νplus gplus -
        scoreIntegral νplus f| ≤
      6 * ((νplus.prod νplus) Splus).toReal)
    (hgapminus :
      |scoreIntegral η gminus -
        scoreIntegral η f| ≤
      6 * ((η.prod η) Sminus).toReal) :
    scoreIntegral νplus gplus ≤
      k ^ 4 * scoreIntegral η f +
        6 * k ^ 2 * ((η.prod η) Splus).toReal
    ∧
    scoreIntegral η f ≤
      k ^ 4 * scoreIntegral νplus gplus +
        6 * ((η.prod η) Sminus).toReal := by

  have hIplus :
      scoreIntegral νplus f ≤
        k ^ 4 * scoreIntegral η f :=
    four_integral_domination
      νplus η k hk hplus f hf hf0 hf1

  have hIminus :
      scoreIntegral η gminus ≤
        k ^ 4 * scoreIntegral νminus gminus :=
    four_integral_domination
      η νminus k hk hminus gminus hg hg0 hg1

  have hpair := pair_real_domination
    νplus η k hk hplus Splus

  have hu := (abs_le.mp hgapplus).2
  have hl := (abs_le.mp hgapminus).1

  constructor
  · calc
      scoreIntegral νplus gplus ≤
          scoreIntegral νplus f +
            6 * ((νplus.prod νplus) Splus).toReal := by
        linarith only [hu]
      _ ≤ k ^ 4 * scoreIntegral η f +
          6 * (k ^ 2 * ((η.prod η) Splus).toReal) :=
        add_le_add hIplus
          (mul_le_mul_of_nonneg_left hpair (by norm_num))
      _ = _ := by ring
  · calc
      scoreIntegral η f ≤
          scoreIntegral η gminus +
            6 * ((η.prod η) Sminus).toReal := by
        linarith only [hl]
      _ ≤ k ^ 4 * scoreIntegral νminus gminus +
          6 * ((η.prod η) Sminus).toReal :=
        add_le_add hIminus le_rfl
      _ = _ := by rw [hchart]

theorem bracket_error
    (p q a b k : ℝ)
    (hk : 1 ≤ k)
    (hb : b ≤ a)
    (hu : q ≤ k ^ 4 * p + a)
    (hl : p ≤ k ^ 4 * q + b) :
    |q-p| ≤ (k ^ 4-1) * p + a := by

  have hsq : 1 ≤ k ^ 2 := by
    nlinarith only [hk, sq_nonneg (k-1)]

  have hfour : 1 ≤ k ^ 4 := by
    nlinarith only [hsq, sq_nonneg (k^2-1)]

  by_cases hqp : q ≤ p
  · rw [abs_of_nonpos (sub_nonpos.mpr hqp)]
    have hm := mul_le_mul_of_nonneg_left hqp
      (sub_nonneg.mpr hfour)
    nlinarith only [hl, hb, hm]
  · rw [abs_of_nonneg
      (sub_nonneg.mpr (le_of_lt (lt_of_not_ge hqp)))]
    nlinarith only [hu]

theorem decreasing_power
    (ρ : ℝ)
    (h0 : 0 ≤ ρ) (h1 : ρ ≤ 1)
    (m n : ℕ) (hmn : m ≤ n) :
    ρ ^ n ≤ ρ ^ m := by

  have hp : ∀ j : ℕ, ρ ^ j ≤ 1 := by
    intro j
    induction j with
    | zero => simp
    | succ j ih =>
      rw [pow_succ]
      calc
        ρ ^ j * ρ ≤ 1 * ρ :=
          mul_le_mul_of_nonneg_right ih h0
        _ ≤ 1 := by simpa using h1

  have he : m + (n-m) = n := by omega

  calc
    ρ ^ n = ρ ^ m * ρ ^ (n-m) := by
      rw [← pow_add, he]
    _ ≤ ρ ^ m * 1 :=
      mul_le_mul_of_nonneg_left
        (hp (n-m)) (pow_nonneg h0 m)
    _ = ρ ^ m := mul_one _

theorem geometric_error
    (d : ℕ) (hd : 2 ≤ d)
    (ρ k p q R : ℝ)
    (hρ0 : 0 < ρ) (hρ1 : ρ ≤ 1)
    (hk : 1 ≤ k)
    (hp : 0 ≤ p)
    (hR : 0 ≤ R)
    (hk2 : k ^ 2 = 1 / ρ ^ (3*d-2))
    (hu :
      q ≤ k ^ 4 * p +
        6 * k ^ 2 * ((1-ρ^(d-1))*R))
    (hl :
      p ≤ k ^ 4 * q +
        6 * ((1-ρ^(d-1))/ρ^(d-1)*R)) :
    |q-p| ≤
      (1/ρ^(6*d-2)-1)*p +
        (6*(1-ρ^(d-1))/ρ^(3*d-2))*R := by

  have hpow :
      ρ ^ (3*d-2) ≤ ρ ^ (d-1) :=
    decreasing_power ρ hρ0.le hρ1
      (d-1) (3*d-2) (by omega)

  have hrec :
      1 / ρ ^ (d-1) ≤ k ^ 2 := by
    rw [hk2]
    exact one_div_le_one_div_of_le
      (pow_pos hρ0 _) hpow

  have hunit : ρ ^ (d-1) ≤ 1 := by
    simpa using decreasing_power ρ hρ0.le hρ1
      0 (d-1) (Nat.zero_le _)

  have hdelta : 0 ≤ 1-ρ^(d-1) :=
    sub_nonneg.mpr hunit

  have hshell :
      6 * ((1-ρ^(d-1))/ρ^(d-1)*R) ≤
        6 * k ^ 2 * ((1-ρ^(d-1))*R) := by
    calc
      6 * ((1-ρ^(d-1))/ρ^(d-1)*R) =
        6 * ((1/ρ^(d-1))*((1-ρ^(d-1))*R)) := by ring
      _ ≤ 6 * (k^2*((1-ρ^(d-1))*R)) :=
        mul_le_mul_of_nonneg_left
          (mul_le_mul_of_nonneg_right hrec
            (mul_nonneg hdelta hR))
          (by norm_num)
      _ = _ := by ring

  have hpow4 :
      ρ ^ (6*d-2) ≤ (ρ ^ (3*d-2)) ^ 2 := by
    have h := decreasing_power ρ hρ0.le hρ1
      ((3*d-2)*2) (6*d-2) (by omega)
    rw [pow_mul] at h
    exact h

  have hk4 : k ^ 4 ≤ 1/ρ^(6*d-2) := by
    calc
      k ^ 4 = (k ^ 2)^2 := by ring
      _ = (1/ρ^(3*d-2))^2 := by rw [hk2]
      _ = 1/(ρ^(3*d-2))^2 := by rw [div_pow, one_pow]
      _ ≤ 1/ρ^(6*d-2) :=
        one_div_le_one_div_of_le
          (pow_pos hρ0 _) hpow4

  have hc := bracket_error
    p q
    (6*k^2*((1-ρ^(d-1))*R))
    (6*((1-ρ^(d-1))/ρ^(d-1)*R))
    k hk hshell hu hl

  have ha := mul_le_mul_of_nonneg_right
    (sub_le_sub_right hk4 1) hp

  calc
    |q-p| ≤
        (k^4-1)*p + 6*k^2*((1-ρ^(d-1))*R) := hc
    _ ≤ (1/ρ^(6*d-2)-1)*p +
        6*k^2*((1-ρ^(d-1))*R) :=
      add_le_add ha le_rfl
    _ = _ := by rw [hk2]; ring

theorem integrated_chart_error
    (d : ℕ) (hd : 2 ≤ d)
    (ρ k R : ℝ)
    (hρ0 : 0 < ρ) (hρ1 : ρ ≤ 1)
    (hk : 1 ≤ k)
    (hR : 0 ≤ R)
    (hk2 : k^2 = 1/ρ^(3*d-2))
    (νplus νminus η : Measure X)
    [IsProbabilityMeasure νplus]
    [IsProbabilityMeasure νminus]
    [IsProbabilityMeasure η]
    (hplus : νplus ≤ ENNReal.ofReal k • η)
    (hminus : η ≤ ENNReal.ofReal k • νminus)
    (f gplus gminus : (Fin 4 → X) → ℝ)
    (hf : Measurable f)
    (hf0 : ∀ x, 0 ≤ f x)
    (hf1 : ∀ x, f x ≤ 1)
    (hg : Measurable gminus)
    (hg0 : ∀ x, 0 ≤ gminus x)
    (hg1 : ∀ x, gminus x ≤ 1)
    (Splus Sminus : Set (X × X))
    (hchart :
      scoreIntegral νplus gplus =
        scoreIntegral νminus gminus)
    (hgapplus :
      |scoreIntegral νplus gplus -
        scoreIntegral νplus f| ≤
      6 * ((νplus.prod νplus) Splus).toReal)
    (hgapminus :
      |scoreIntegral η gminus -
        scoreIntegral η f| ≤
      6 * ((η.prod η) Sminus).toReal)
    (hinner :
      ((η.prod η) Splus).toReal ≤
        (1-ρ^(d-1))*R)
    (houter :
      ((η.prod η) Sminus).toReal ≤
        (1-ρ^(d-1))/ρ^(d-1)*R) :
    |scoreIntegral νplus gplus -
      scoreIntegral η f| ≤
      (1/ρ^(6*d-2)-1)*scoreIntegral η f +
        (6*(1-ρ^(d-1))/ρ^(3*d-2))*R := by

  have hk0 : 0 ≤ k := by linarith only [hk]

  have hb := two_chart_score_bracket
    νplus νminus η k hk0 hplus hminus
    f gplus gminus hf hf0 hf1 hg hg0 hg1
    Splus Sminus hchart hgapplus hgapminus

  have hp : 0 ≤ scoreIntegral η f := by
    unfold scoreIntegral
    exact integral_nonneg hf0

  have hu :
      scoreIntegral νplus gplus ≤
        k^4*scoreIntegral η f +
          6*k^2*((1-ρ^(d-1))*R) :=
    hb.1.trans
      (add_le_add le_rfl
        (mul_le_mul_of_nonneg_left hinner
          (by positivity : 0 ≤ 6*k^2)))

  have hl :
      scoreIntegral η f ≤
        k^4*scoreIntegral νplus gplus +
          6*((1-ρ^(d-1))/ρ^(d-1)*R) :=
    hb.2.trans
      (add_le_add le_rfl
        (mul_le_mul_of_nonneg_left houter
          (by norm_num : (0:ℝ) ≤ 6)))

  exact geometric_error d hd ρ k
    (scoreIntegral η f)
    (scoreIntegral νplus gplus)
    R hρ0 hρ1 hk hp hR hk2 hu hl

end
end Chronos.DimensionChartBudget

#print axioms Chronos.DimensionChartBudget.two_chart_score_bracket
#print axioms Chronos.DimensionChartBudget.bracket_error
#print axioms Chronos.DimensionChartBudget.decreasing_power
#print axioms Chronos.DimensionChartBudget.geometric_error
#print axioms Chronos.DimensionChartBudget.integrated_chart_error
