import PhysicalInverseRapidity
import Mathlib.MeasureTheory.Function.JacobianOneDim
import Mathlib.Analysis.SpecialFunctions.Trigonometric.Deriv
import Mathlib.Tactic

open MeasureTheory Set
open scoped ENNReal

namespace ChronosAnalytic

theorem physical_angular_strictMono
    (c : ℝ) (hc : 0 < c) :
    StrictMonoOn
      (fun eta : ℝ => c * Real.cosh eta)
      (Ici 0) := by
  intro x hx y hy hxy
  have hx0 : 0 ≤ x := hx
  have hy0 : 0 ≤ y := hy
  have ha : |x| < |y| := by
    simpa only [abs_of_nonneg hx0, abs_of_nonneg hy0]
      using hxy
  have hcosh : Real.cosh x < Real.cosh y := by
    exact Real.cosh_lt_cosh.mpr ha
  exact mul_lt_mul_of_pos_left hcosh hc

theorem physical_angular_image
    (c L H : ℝ)
    (hc : 0 < c)
    (hL : 0 ≤ L)
    (hLH : L < H) :
    (fun eta : ℝ => c * Real.cosh eta) '' Ioo L H =
      Ioo (c * Real.cosh L) (c * Real.cosh H) := by
  have hm := physical_angular_strictMono c hc
  have hH : 0 ≤ H := le_trans hL hLH.le
  have hcont :
      Continuous (fun eta : ℝ => c * Real.cosh eta) := by
    fun_prop
  ext b
  constructor
  · rintro ⟨eta, heta, rfl⟩
    have he : 0 ≤ eta := le_trans hL heta.1.le
    exact ⟨hm hL he heta.1, hm he hH heta.2⟩
  · intro hb
    have hb' :
        b ∈ Icc (c * Real.cosh L) (c * Real.cosh H) :=
      ⟨hb.1.le, hb.2.le⟩
    have him :
        Icc (c * Real.cosh L) (c * Real.cosh H) ⊆
          (fun eta : ℝ => c * Real.cosh eta) '' Icc L H :=
      intermediate_value_Icc hLH.le hcont.continuousOn
    obtain ⟨eta, heta, heq⟩ := him hb'
    have hneL : eta ≠ L := by
      intro hz
      rw [hz] at heq
      exact (ne_of_lt hb.1) heq
    have hneH : eta ≠ H := by
      intro hz
      rw [hz] at heq
      exact (ne_of_gt hb.2) heq
    exact ⟨eta,
      ⟨lt_of_le_of_ne heta.1 (Ne.symm hneL),
       lt_of_le_of_ne heta.2 hneH⟩, heq⟩

theorem physical_angular_lintegral
    (c L H : ℝ)
    (hc : 0 < c)
    (hL : 0 ≤ L)
    (hLH : L < H)
    (F : ℝ → ℝ≥0∞) :
    (∫⁻ b in Ioo (c * Real.cosh L)
                       (c * Real.cosh H), F b) =
      ∫⁻ eta in Ioo L H,
        ENNReal.ofReal (c * Real.sinh eta) *
          F (c * Real.cosh eta) := by
  have hd :
      ∀ eta ∈ Ioo L H,
        HasDerivWithinAt
          (fun x : ℝ => c * Real.cosh x)
          (c * Real.sinh eta)
          (Ioo L H) eta := by
    intro eta heta
    exact
      ((Real.hasDerivAt_cosh eta).const_mul c).hasDerivWithinAt
  have hi :
      InjOn (fun eta : ℝ => c * Real.cosh eta)
        (Ioo L H) := by
    apply (physical_angular_strictMono c hc).injOn.mono
    intro eta heta
    exact le_trans hL heta.1.le
  have ht :=
    lintegral_image_eq_lintegral_abs_deriv_mul
      measurableSet_Ioo hd hi F
  rw [physical_angular_image c L H hc hL hLH] at ht
  calc
    _ = ∫⁻ eta in Ioo L H,
          ENNReal.ofReal |c * Real.sinh eta| *
            F (c * Real.cosh eta) := ht
    _ = _ := by
      apply setLIntegral_congr_fun measurableSet_Ioo
      intro eta heta
      dsimp only
      have he : 0 ≤ eta := le_trans hL heta.1.le
      have hs : 0 ≤ Real.sinh eta := by
        exact Real.sinh_nonneg_iff.mpr he
      rw [abs_of_nonneg (mul_nonneg hc.le hs)]

theorem physical_angular_cutoff
    (c L H D : ℝ)
    (hc : 0 < c)
    (hL : 0 ≤ L)
    (hLH : L < H)
    (hD : 0 ≤ D)
    (F : ℝ → ℝ≥0∞) :
    (∫⁻ eta in Ioo L H,
      ENNReal.ofReal (c * Real.sinh eta) *
        (if D < eta then F (c * Real.cosh eta)
         else 0)) =
      ∫⁻ b in Ioo (c * Real.cosh L)
                       (c * Real.cosh H),
        if c * Real.cosh D < b then F b else 0 := by
  rw [physical_angular_lintegral c L H hc hL hLH]
  apply setLIntegral_congr_fun measurableSet_Ioo
  intro eta heta
  dsimp only
  have he : 0 ≤ eta := le_trans hL heta.1.le
  have hm := physical_angular_strictMono c hc
  have hiff :
      D < eta ↔ c * Real.cosh D < c * Real.cosh eta := by
    constructor
    · intro hd
      exact hm hD he hd
    · intro hb
      by_contra hn
      have hh : eta ≤ D := le_of_not_gt hn
      have hle :
          c * Real.cosh eta ≤ c * Real.cosh D :=
        hm.monotoneOn he hD hh
      exact (not_lt_of_ge hle) hb
  by_cases hd : D < eta
  · have hb : c * Real.cosh D < c * Real.cosh eta :=
      hiff.mp hd
    simp only [if_pos hd, if_pos hb]
  · have hb : ¬ c * Real.cosh D < c * Real.cosh eta :=
      fun h => hd (hiff.mpr h)
    simp only [if_neg hd, if_neg hb]

end ChronosAnalytic

#print axioms ChronosAnalytic.physical_angular_strictMono
#print axioms ChronosAnalytic.physical_angular_image
#print axioms ChronosAnalytic.physical_angular_lintegral
#print axioms ChronosAnalytic.physical_angular_cutoff
