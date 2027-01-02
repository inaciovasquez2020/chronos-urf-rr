import DimensionMetricDensity
import Mathlib.Tactic

open scoped BigOperators InnerProductSpace

namespace Chronos.DimensionMetricCone

open Chronos.DimensionMetricDensity

noncomputable section

def innerSpeed (a : ℝ) : ℝ :=
  Real.sqrt ((1-a)/(1+a))

def outerSpeed (a : ℝ) : ℝ :=
  Real.sqrt ((1+a)/(1-a))

theorem inner_cone
    (a t r g : ℝ)
    (ha : 0 ≤ a) (ha1 : a < 1)
    (ht : 0 < t) (hr0 : 0 ≤ r)
    (hclose : |g-(r^2-t^2)| ≤ a*(r^2+t^2))
    (hr : r < innerSpeed a*t) :
    g < 0 := by

  have hp : 0 < 1+a := by linarith
  have hm : 0 < 1-a := by linarith

  have hspeed :
      (innerSpeed a)^2 = (1-a)/(1+a) := by
    unfold innerSpeed
    exact Real.sq_sqrt (div_nonneg hm.le hp.le)

  have hd := mul_pos
    (sub_pos.mpr hr)
    (by linarith only [hr, hr0] :
      0 < innerSpeed a*t+r)

  have hs : r^2 < (innerSpeed a*t)^2 := by
    nlinarith only [hd]

  have hh := mul_lt_mul_of_pos_left hs hp
  rw [mul_pow, hspeed] at hh

  have he :
      (1+a)*((1-a)/(1+a)*t^2) = (1-a)*t^2 := by
    field_simp [ne_of_gt hp] <;> ring

  rw [he] at hh

  have hu := (abs_le.mp hclose).2

  nlinarith only [hu, hh]

theorem outer_cone
    (a t r g : ℝ)
    (ha : 0 ≤ a) (ha1 : a < 1)
    (ht : 0 < t) (hr0 : 0 ≤ r)
    (hclose : |g-(r^2-t^2)| ≤ a*(r^2+t^2))
    (hg : g < 0) :
    r < outerSpeed a*t := by

  have hp : 0 < 1+a := by linarith
  have hm : 0 < 1-a := by linarith

  have hspeed :
      (outerSpeed a)^2 = (1+a)/(1-a) := by
    unfold outerSpeed
    exact Real.sq_sqrt (div_nonneg hp.le hm.le)

  have hl := (abs_le.mp hclose).1

  have hineq : (1-a)*r^2 < (1+a)*t^2 := by
    nlinarith only [hl, hg]

  have hs :
      r^2 < ((1+a)*t^2)/(1-a) :=
    (lt_div_iff₀ hm).2 (by nlinarith only [hineq])

  have he :
      ((1+a)*t^2)/(1-a) = (outerSpeed a*t)^2 := by
    rw [mul_pow, hspeed]
    ring

  rw [he] at hs

  have hrt : 0 ≤ outerSpeed a*t :=
    mul_nonneg (Real.sqrt_nonneg _) ht.le

  by_contra! hn

  have hmul := mul_le_mul hn hn hrt hr0

  nlinarith only [hmul, hs]

theorem cone_speed_ratio
    (a : ℝ) (ha : 0 ≤ a) (ha1 : a < 1) :
    innerSpeed a / outerSpeed a =
      (1-a)/(1+a) := by

  have hp : 0 < 1+a := by linarith
  have hm : 0 < 1-a := by linarith

  have hout : 0 < outerSpeed a := by
    unfold outerSpeed
    exact Real.sqrt_pos.2 (div_pos hp hm)

  have hprod : innerSpeed a * outerSpeed a = 1 := by
    unfold innerSpeed outerSpeed

    rw [← Real.sqrt_mul (div_nonneg hm.le hp.le)]

    have he :
        (1-a)/(1+a) * ((1+a)/(1-a)) = 1 := by
      field_simp [ne_of_gt hp, ne_of_gt hm]

    rw [he, Real.sqrt_one]

  have hq :
      innerSpeed a / outerSpeed a =
        (innerSpeed a)^2 := by

    apply (div_eq_iff (ne_of_gt hout)).2

    calc
      innerSpeed a =
          innerSpeed a * 1 := by ring
      _ = innerSpeed a *
          (innerSpeed a * outerSpeed a) := by
        rw [hprod]
      _ = _ := by ring

  rw [hq, innerSpeed,
    Real.sq_sqrt (div_nonneg hm.le hp.le)]

def spatialRadius {n : ℕ}
    (v : Vec (n+1)) : ℝ :=
  Real.sqrt (∑ i : Fin n, (v i.succ)^2)

theorem euclidean_norm_decomposition
    {n : ℕ} (v : Vec (n+1)) :
    ‖v‖^2 = (v 0)^2 + (spatialRadius v)^2 := by

  have hs :
      0 ≤ ∑ i : Fin n, (v i.succ)^2 :=
    Finset.sum_nonneg fun i hi => sq_nonneg _

  rw [EuclideanSpace.real_norm_sq_eq,
    Fin.sum_univ_succ, spatialRadius,
    Real.sq_sqrt hs]

theorem reference_quadratic
    {n : ℕ} (v : Vec (n+1)) :
    ⟪v, referenceReflection v⟫_ℝ =
      (spatialRadius v)^2 - (v 0)^2 := by

  rw [PiLp.inner_apply, Fin.sum_univ_succ]

  have hzero :
      ⟪v 0, (referenceReflection v) 0⟫_ℝ =
        -(v 0)^2 := by

    change ⟪v 0, -v 0⟫_ℝ = -(v 0)^2

    rw [inner_neg_right, real_inner_self_eq_norm_sq,
      Real.norm_eq_abs, sq_abs]

  have hsum :
      (∑ i : Fin n,
        ⟪v i.succ, (referenceReflection v) i.succ⟫_ℝ) =
      ∑ i : Fin n, (v i.succ)^2 := by

    apply Finset.sum_congr rfl
    intro i hi

    change
      ⟪v i.succ,
        if i.succ.val = 0 then -v i.succ
        else v i.succ⟫_ℝ =
      (v i.succ)^2

    simp only [Fin.val_succ, Nat.succ_ne_zero,
      if_false, real_inner_self_eq_norm_sq,
      Real.norm_eq_abs, sq_abs]

  have hs :
      0 ≤ ∑ i : Fin n, (v i.succ)^2 :=
    Finset.sum_nonneg fun i hi => sq_nonneg _

  rw [hzero, hsum, spatialRadius, Real.sq_sqrt hs]

  ring

def quadraticForm
    {d : ℕ} (A : MetricMatrix d)
    (v : Vec d) : ℝ :=
  ⟪v, matrixAction A v⟫_ℝ

theorem quadratic_perturbation
    {d : ℕ}
    (A : MetricMatrix d)
    (a : ℝ)
    (hpert : ∀ v : Vec d,
      ‖matrixAction A v - referenceReflection v‖ ≤
        a*‖v‖)
    (v : Vec d) :
    |quadraticForm A v -
      ⟪v, referenceReflection v⟫_ℝ| ≤ a*‖v‖^2 := by

  unfold quadraticForm

  rw [← inner_sub_right]

  calc
    |⟪v, matrixAction A v -
        referenceReflection v⟫_ℝ| ≤
      ‖v‖ * ‖matrixAction A v - referenceReflection v‖ :=
      abs_real_inner_le_norm _ _
    _ ≤ ‖v‖ * (a*‖v‖) :=
      mul_le_mul_of_nonneg_left (hpert v) (norm_nonneg v)
    _ = _ := by ring

theorem matrix_tangent_cone_sandwich
    {n : ℕ}
    (A : MetricMatrix (n+1))
    (a : ℝ) (ha : 0 ≤ a) (ha1 : a < 1)
    (hpert : ∀ v : Vec (n+1),
      ‖matrixAction A v - referenceReflection v‖ ≤
        a*‖v‖)
    (v : Vec (n+1))
    (ht : 0 < v 0) :
    (spatialRadius v < innerSpeed a*(v 0) →
      quadraticForm A v < 0)
    ∧
    (quadraticForm A v < 0 →
      spatialRadius v < outerSpeed a*(v 0)) := by

  have h := quadratic_perturbation A a hpert v

  rw [reference_quadratic, euclidean_norm_decomposition]
    at h

  have hr : 0 ≤ spatialRadius v := Real.sqrt_nonneg _

  have hclose :
      |quadraticForm A v -
        ((spatialRadius v)^2-(v 0)^2)| ≤
        a*((spatialRadius v)^2+(v 0)^2) := by

    simpa only [add_comm ((v 0)^2) ((spatialRadius v)^2)]
      using h

  exact ⟨
    inner_cone a (v 0) (spatialRadius v)
      (quadraticForm A v) ha ha1 ht hr hclose,
    outer_cone a (v 0) (spatialRadius v)
      (quadraticForm A v) ha ha1 ht hr hclose⟩

end
end Chronos.DimensionMetricCone

#print axioms Chronos.DimensionMetricCone.inner_cone
#print axioms Chronos.DimensionMetricCone.outer_cone
#print axioms Chronos.DimensionMetricCone.cone_speed_ratio
#print axioms Chronos.DimensionMetricCone.euclidean_norm_decomposition
#print axioms Chronos.DimensionMetricCone.reference_quadratic
#print axioms Chronos.DimensionMetricCone.quadratic_perturbation
#print axioms Chronos.DimensionMetricCone.matrix_tangent_cone_sandwich
