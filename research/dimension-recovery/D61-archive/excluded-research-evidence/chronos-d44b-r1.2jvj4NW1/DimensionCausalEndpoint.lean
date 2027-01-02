import Mathlib.Analysis.Calculus.MeanValue
import Mathlib

set_option maxHeartbeats 2000000

namespace Chronos.DimensionCausalEndpoint

open Set

variable {E : Type*}
  [NormedAddCommGroup E]
  [NormedSpace ℝ E]

def speedBefore
    (c : ℝ) (p q : ℝ × E) : Prop :=
  p.1 < q.1 ∧
    ‖q.2 - p.2‖ < c * (q.1 - p.1)

def graphPoint
    (p q : ℝ × E)
    (f : ℝ → E) (t : ℝ) : ℝ × E :=
  ((1-t)*p.1 + t*q.1, f t)

def chartBefore
    (U : Set (ℝ × E))
    (T : (ℝ × E) → ℝ → E → Prop)
    (p q : ℝ × E) : Prop :=
  p.1 < q.1 ∧
    ∃ f v : ℝ → E,
      f 0 = p.2 ∧
      f 1 = q.2 ∧
      ContinuousOn v (Icc 0 1) ∧
      (∀ t ∈ Icc (0 : ℝ) 1,
        HasDerivWithinAt f (v t) (Icc 0 1) t) ∧
      (∀ t ∈ Icc (0 : ℝ) 1,
        graphPoint p q f t ∈ U ∧
        T (graphPoint p q f t)
          (q.1-p.1) (v t))

theorem strict_endpoint
    (f v : ℝ → E) (C : ℝ)
    (hv : ContinuousOn v (Icc 0 1))
    (hd : ∀ t ∈ Icc (0 : ℝ) 1,
      HasDerivWithinAt f (v t) (Icc 0 1) t)
    (hb : ∀ t ∈ Icc (0 : ℝ) 1,
      ‖v t‖ < C) :
    ‖f 1 - f 0‖ < C := by
  have hne : (Icc (0 : ℝ) 1).Nonempty := by
    exact ⟨0, by norm_num⟩
  obtain ⟨t, ht, hm⟩ :=
    isCompact_Icc.exists_isMaxOn hne hv.norm
  have hle : ‖f 1 - f 0‖ ≤ ‖v t‖ := by
    apply norm_image_sub_le_of_norm_deriv_le_segment_01' hd
    intro x hx
    exact hm (Ico_subset_Icc_self hx)
  exact hle.trans_lt (hb t ht)

theorem chartBefore_endpoints
    (U : Set (ℝ × E))
    (T : (ℝ × E) → ℝ → E → Prop)
    (p q : ℝ × E)
    (h : chartBefore U T p q) :
    p ∈ U ∧ q ∈ U := by
  rcases h with
    ⟨_, f, v, hf0, hf1, _, _, hp⟩
  constructor
  · have h0 := (hp 0 (by norm_num)).1
    simpa [graphPoint, hf0] using h0
  · have h1 := (hp 1 (by norm_num)).1
    simpa [graphPoint, hf1] using h1

theorem inner_endpoint
    (U : Set (ℝ × E))
    (T : (ℝ × E) → ℝ → E → Prop)
    (c : ℝ)
    (hU : Convex ℝ U)
    (hinner : ∀ z ∈ U, ∀ t : ℝ, ∀ v : E,
      0 < t → ‖v‖ < c*t → T z t v)
    (p q : ℝ × E)
    (hp : p ∈ U) (hq : q ∈ U)
    (h : speedBefore c p q) :
    chartBefore U T p q := by
  rcases h with ⟨htime, hspeed⟩
  let f : ℝ → E := fun t =>
    p.2 + t • (q.2-p.2)
  let v : ℝ → E := fun _ => q.2-p.2
  refine ⟨htime, f, v, ?_, ?_, ?_, ?_, ?_⟩
  · simp [f]
  · simp [f]
  · exact continuous_const.continuousOn
  · intro t ht
    have hd :=
      ((hasDerivAt_id t).smul_const
        (q.2-p.2)).const_add p.2
    simpa [f, v] using hd.hasDerivWithinAt
  · intro t ht
    have hs :
        (1-t) • p + t • q ∈ U :=
      hU hp hq
        (sub_nonneg.mpr ht.2)
        ht.1 (by ring)
    have he :
        graphPoint p q f t =
          (1-t) • p + t • q := by
      apply Prod.ext
      · rfl
      · change
          p.2 + t • (q.2-p.2) =
            (1-t) • p.2 + t • q.2
        rw [smul_sub, sub_smul, one_smul]
        abel
    have hz : graphPoint p q f t ∈ U := by
      rw [he]
      exact hs
    exact ⟨hz,
      hinner _ hz _ _
        (sub_pos.mpr htime) hspeed⟩

theorem outer_endpoint
    (U : Set (ℝ × E))
    (T : (ℝ × E) → ℝ → E → Prop)
    (c : ℝ)
    (houter : ∀ z ∈ U, ∀ t : ℝ, ∀ v : E,
      0 < t → T z t v → ‖v‖ < c*t)
    (p q : ℝ × E)
    (h : chartBefore U T p q) :
    speedBefore c p q := by
  rcases h with
    ⟨htime, f, v, hf0, hf1, hv, hd, hp⟩
  refine ⟨htime, ?_⟩
  have hb : ∀ t ∈ Icc (0 : ℝ) 1,
      ‖v t‖ < c*(q.1-p.1) := by
    intro t ht
    exact houter _ (hp t ht).1 _ _
      (sub_pos.mpr htime) (hp t ht).2
  have he := strict_endpoint f v _ hv hd hb
  simpa only [hf0, hf1] using he

theorem endpoint_sandwich
    (U : Set (ℝ × E))
    (T : (ℝ × E) → ℝ → E → Prop)
    (lo hi : ℝ)
    (hU : Convex ℝ U)
    (hinner : ∀ z ∈ U, ∀ t : ℝ, ∀ v : E,
      0 < t → ‖v‖ < lo*t → T z t v)
    (houter : ∀ z ∈ U, ∀ t : ℝ, ∀ v : E,
      0 < t → T z t v → ‖v‖ < hi*t)
    (p q : ℝ × E)
    (hp : p ∈ U) (hq : q ∈ U) :
    (speedBefore lo p q → chartBefore U T p q) ∧
    (chartBefore U T p q → speedBefore hi p q) := by
  exact ⟨
    inner_endpoint U T lo hU hinner p q hp hq,
    outer_endpoint U T hi houter p q⟩

def speedDiamond (c : ℝ) : Set (ℝ × E) :=
  {z |
    speedBefore c (0,0) z ∧
    speedBefore c z (1,0)}

def chartDiamond
    (U : Set (ℝ × E))
    (T : (ℝ × E) → ℝ → E → Prop) :
    Set (ℝ × E) :=
  {z |
    chartBefore U T (0,0) z ∧
    chartBefore U T z (1,0)}

theorem speedDiamond_membership
    (c : ℝ) (z : ℝ × E) :
    z ∈ speedDiamond c ↔
      0 < z.1 ∧ z.1 < 1 ∧
      ‖z.2‖ < c*z.1 ∧
      ‖z.2‖ < c*(1-z.1) := by
  change
    speedBefore c (0,0) z ∧
      speedBefore c z (1,0) ↔ _
  simp only [speedBefore, sub_zero, zero_sub, norm_neg]
  tauto

theorem speedDiamond_mono
    {a b : ℝ} (hab : a ≤ b) :
    (speedDiamond a : Set (ℝ × E)) ⊆
      speedDiamond b := by
  intro z hz
  rcases (speedDiamond_membership a z).mp hz with
    ⟨h0, h1, ha, hb⟩
  apply (speedDiamond_membership b z).mpr
  exact ⟨h0, h1,
    ha.trans_le
      (mul_le_mul_of_nonneg_right hab h0.le),
    hb.trans_le
      (mul_le_mul_of_nonneg_right hab
        (sub_nonneg.mpr h1.le))⟩

theorem diamond_sandwich
    (U : Set (ℝ × E))
    (T : (ℝ × E) → ℝ → E → Prop)
    (lo hi : ℝ)
    (hU : Convex ℝ U)
    (hp : (0,0) ∈ U)
    (hq : (1,0) ∈ U)
    (hcontain : speedDiamond lo ⊆ U)
    (hinner : ∀ z ∈ U, ∀ t : ℝ, ∀ v : E,
      0 < t → ‖v‖ < lo*t → T z t v)
    (houter : ∀ z ∈ U, ∀ t : ℝ, ∀ v : E,
      0 < t → T z t v → ‖v‖ < hi*t) :
    speedDiamond lo ⊆ chartDiamond U T ∧
    chartDiamond U T ⊆ speedDiamond hi := by
  constructor
  · intro z hz
    have h : z ∈ U := hcontain hz
    change
      speedBefore lo (0,0) z ∧
        speedBefore lo z (1,0) at hz
    change
      chartBefore U T (0,0) z ∧
        chartBefore U T z (1,0)
    exact ⟨
      inner_endpoint U T lo hU hinner
        (0,0) z hp h hz.1,
      inner_endpoint U T lo hU hinner
        z (1,0) h hq hz.2⟩
  · intro z hz
    change
      chartBefore U T (0,0) z ∧
        chartBefore U T z (1,0) at hz
    change
      speedBefore hi (0,0) z ∧
        speedBefore hi z (1,0)
    exact ⟨
      outer_endpoint U T hi houter (0,0) z hz.1,
      outer_endpoint U T hi houter z (1,0) hz.2⟩

#print axioms strict_endpoint
#print axioms chartBefore_endpoints
#print axioms inner_endpoint
#print axioms outer_endpoint
#print axioms endpoint_sandwich
#print axioms speedDiamond_membership
#print axioms speedDiamond_mono
#print axioms diamond_sandwich

end Chronos.DimensionCausalEndpoint
