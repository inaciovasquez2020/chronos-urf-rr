import MinkowskiAnchorGeometry
import Mathlib.MeasureTheory.Measure.Lebesgue.EqHaar
import Mathlib.Tactic.FieldSimp
import Mathlib.Tactic.Abel

open MeasureTheory
open scoped ENNReal

noncomputable section

namespace Chronos.ContinuumCertificate

def lorentzSquare (x : EventVector) : ℝ := lorentzPair x x

def timeAxis (s : ℝ) : EventVector := fun j => if j.val = 0 then s else 0

@[simp] private theorem timeAxis_zero_coord (s : ℝ) : timeAxis s 0 = s := rfl
@[simp] private theorem timeAxis_one_coord (s : ℝ) : timeAxis s 1 = 0 := rfl
@[simp] private theorem timeAxis_two_coord (s : ℝ) : timeAxis s 2 = 0 := rfl
@[simp] private theorem timeAxis_three_coord (s : ℝ) : timeAxis s 3 = 0 := rfl

private theorem lorentzSquare_neg (x : EventVector) : lorentzSquare (-x) = lorentzSquare x := by
  simp only [lorentzSquare, lorentzPair, Pi.neg_apply]
  ring

private theorem lorentzPair_neg_left (x y : EventVector) :
    lorentzPair (-x) y = -(lorentzPair x y) := by
  simp only [lorentzPair, Pi.neg_apply]
  ring

/-- The Lorentzian pairing of two future timelike vectors is positive.
The spatial estimate is the three-dimensional Lagrange identity. -/
theorem lorentzPair_pos_of_future {x y : EventVector}
    (hx : timelikeBefore 0 x) (hy : timelikeBefore 0 y) :
    0 < lorentzPair x y := by
  have hx0 : 0 < x 0 := by simpa only [Pi.zero_apply, sub_zero] using hx.1
  have hy0 : 0 < y 0 := by simpa only [Pi.zero_apply, sub_zero] using hy.1
  let X := (x 1)^2 + (x 2)^2 + (x 3)^2
  let Y := (y 1)^2 + (y 2)^2 + (y 3)^2
  let D := x 1*y 1 + x 2*y 2 + x 3*y 3
  have hx2 : X < (x 0)^2 := by
    have h := hx.2
    simp only [signedInterval, lorentzPair, sub_zero, ← pow_two] at h
    dsimp [X]
    linarith
  have hy2 : Y < (y 0)^2 := by
    have h := hy.2
    simp only [signedInterval, lorentzPair, sub_zero, ← pow_two] at h
    dsimp [Y]
    linarith
  have hyN : 0 ≤ Y := by dsimp [Y]; positivity
  have hcauchy : D^2 ≤ X*Y := by
    dsimp [D, X, Y]
    nlinarith [sq_nonneg (x 1*y 2-x 2*y 1), sq_nonneg (x 1*y 3-x 3*y 1),
      sq_nonneg (x 2*y 3-x 3*y 2)]
  have hprod : X*Y < (x 0)^2 * (y 0)^2 :=
    (mul_le_mul_of_nonneg_right hx2.le hyN).trans_lt
      (mul_lt_mul_of_pos_left hy2 (pow_pos hx0 _))
  have hD : D^2 < (x 0*y 0)^2 := by rw [mul_pow]; exact hcauchy.trans_lt hprod
  have hsign := sq_lt_sq.mp hD
  rw [abs_of_pos (mul_pos hx0 hy0)] at hsign
  have hstrict := (abs_lt.mp hsign).2
  simp only [lorentzPair]
  dsimp [D] at hstrict
  linarith

theorem timelikeBefore_trans {x y z : EventVector}
    (hxy : timelikeBefore x y) (hyz : timelikeBefore y z) :
    timelikeBefore x z := by
  have hx : timelikeBefore 0 (y-x) := by
    exact ⟨by simpa only [Pi.sub_apply, Pi.zero_apply, sub_zero] using hxy.1,
      by simpa only [signedInterval, sub_zero] using hxy.2⟩
  have hy : timelikeBefore 0 (z-y) := by
    exact ⟨by simpa only [Pi.sub_apply, Pi.zero_apply, sub_zero] using hyz.1,
      by simpa only [signedInterval, sub_zero] using hyz.2⟩
  have hsum : z-x = (y-x)+(z-y) := by abel
  have hp := lorentzPair_pos_of_future hx hy
  constructor
  · linarith [hxy.1, hyz.1]
  · change 0 < lorentzSquare (z-x)
    rw [hsum]
    have he : lorentzSquare ((y-x)+(z-y)) =
        lorentzSquare (y-x) + 2 * lorentzPair (y-x) (z-y) + lorentzSquare (z-y) := by
      simp only [lorentzSquare, lorentzPair, Pi.add_apply]
      ring
    rw [he]
    exact add_pos (add_pos hxy.2 (mul_pos (by norm_num) hp)) hyz.2

def flatInterval (x y : EventVector) : Set EventVector :=
  {z | timelikeBefore x z ∧ timelikeBefore z y}

theorem flatInterval_subset_flatDiamond {x y : EventVector}
    (hx : x ∈ flatDiamond) (hy : y ∈ flatDiamond) : flatInterval x y ⊆ flatDiamond := by
  intro z hz
  exact ⟨timelikeBefore_trans hx.1 hz.1, timelikeBefore_trans hz.2 hy.2⟩

/-- Lorentz reflection with a sign change. For a timelike normal v this
involution preserves both the quadratic form and time orientation. -/
def timelikeReflection (v : EventVector) : EventVector →ₗ[ℝ] EventVector where
  toFun x := (2 * lorentzPair x v / lorentzSquare v) • v - x
  map_add' x y := by
    funext i
    simp only [lorentzPair, Pi.sub_apply, Pi.smul_apply, smul_eq_mul, Pi.add_apply, div_eq_mul_inv]
    ring
  map_smul' c x := by
    funext i
    simp only [lorentzPair, Pi.sub_apply, Pi.smul_apply, smul_eq_mul, RingHom.id_apply, div_eq_mul_inv]
    ring

theorem timelikeReflection_pair (v x : EventVector) (hv : lorentzSquare v ≠ 0) :
    lorentzPair (timelikeReflection v x) v = lorentzPair x v := by
  have he (c : ℝ) : lorentzPair (c • v - x) v = c * lorentzSquare v - lorentzPair x v := by
    simp only [lorentzPair, lorentzSquare, Pi.sub_apply, Pi.smul_apply, smul_eq_mul]
    ring
  change lorentzPair ((2 * lorentzPair x v / lorentzSquare v) • v - x) v = _
  rw [he, div_mul_cancel₀ _ hv]
  ring

theorem timelikeReflection_square (v x : EventVector) (hv : lorentzSquare v ≠ 0) :
    lorentzSquare (timelikeReflection v x) = lorentzSquare x := by
  have he (c : ℝ) : lorentzSquare (c • v - x) =
      c^2 * lorentzSquare v - 2*c*lorentzPair x v + lorentzSquare x := by
    simp only [lorentzSquare, lorentzPair, Pi.sub_apply, Pi.smul_apply, smul_eq_mul]
    ring
  change lorentzSquare ((2 * lorentzPair x v / lorentzSquare v) • v - x) = _
  rw [he]
  field_simp
  ring

theorem timelikeReflection_involutive (v : EventVector) (hv : lorentzSquare v ≠ 0) :
    Function.Involutive (timelikeReflection v) := by
  intro x
  change (2 * lorentzPair (timelikeReflection v x) v / lorentzSquare v) • v -
    ((2 * lorentzPair x v / lorentzSquare v) • v - x) = x
  rw [timelikeReflection_pair v x hv, sub_sub_cancel]

private theorem future_iff_lorentzPair_pos (x v : EventVector) (hx : 0 < lorentzSquare x)
    (hv : timelikeBefore 0 v) : 0 < x 0 ↔ 0 < lorentzPair x v := by
  refine ⟨fun ht => lorentzPair_pos_of_future ⟨by simpa only [Pi.zero_apply, sub_zero] using ht,
    by simpa only [signedInterval, sub_zero] using hx⟩ hv, ?_⟩
  intro hp
  by_contra h
  have hx0 : x 0 ≠ 0 := by
    intro he
    simp only [lorentzSquare, lorentzPair, he, zero_mul, zero_sub] at hx
    nlinarith [sq_nonneg (x 1), sq_nonneg (x 2), sq_nonneg (x 3)]
  have hneg : x 0 < 0 := lt_of_le_of_ne (le_of_not_gt h) hx0
  have hnegx : timelikeBefore 0 (-x) := by
    constructor
    · simpa only [Pi.neg_apply, Pi.zero_apply, sub_zero] using neg_pos.mpr hneg
    · change 0 < lorentzSquare (-x - 0)
      simpa only [sub_zero, lorentzSquare_neg] using hx
  have hn := lorentzPair_pos_of_future hnegx hv
  rw [lorentzPair_neg_left] at hn
  linarith

theorem timelikeReflection_preserves_chronology (v : EventVector) (hv : timelikeBefore 0 v)
    (x y : EventVector) :
    timelikeBefore (timelikeReflection v x) (timelikeReflection v y) ↔ timelikeBefore x y := by
  have hvq : lorentzSquare v ≠ 0 := by
    have h : 0 < lorentzSquare v := by simpa only [signedInterval, sub_zero] using hv.2
    exact h.ne'
  let L := timelikeReflection v
  let z := y-x
  change 0 < (L y - L x) 0 ∧ 0 < lorentzSquare (L y - L x) ↔
    0 < z 0 ∧ 0 < lorentzSquare z
  rw [← map_sub]
  change 0 < (L z) 0 ∧ 0 < lorentzSquare (L z) ↔ 0 < z 0 ∧ 0 < lorentzSquare z
  have hs : lorentzSquare (L z) = lorentzSquare z := timelikeReflection_square v z hvq
  rw [hs]
  refine ⟨fun h => ⟨?_, h.2⟩, fun h => ⟨?_, h.2⟩⟩
  · apply (future_iff_lorentzPair_pos z v h.2 hv).2
    rw [← timelikeReflection_pair v z hvq]
    exact (future_iff_lorentzPair_pos (L z) v (hs.symm ▸ h.2) hv).1 h.1
  · apply (future_iff_lorentzPair_pos (L z) v (hs.symm ▸ h.2) hv).2
    rw [show L z = timelikeReflection v z from rfl, timelikeReflection_pair v z hvq]
    exact (future_iff_lorentzPair_pos z v h.2 hv).1 h.1

theorem timelikeReflection_measurePreserving (v : EventVector) (hv : lorentzSquare v ≠ 0) :
    MeasurePreserving (timelikeReflection v) (volume : Measure EventVector) volume := by
  let L := timelikeReflection v
  have hLL : L.comp L = LinearMap.id := by
    apply LinearMap.ext
    intro x
    exact timelikeReflection_involutive v hv x
  have hdet : (LinearMap.det L)^2 = 1 := by
    have he := congrArg LinearMap.det hLL
    simpa only [LinearMap.det_comp, LinearMap.det_id, pow_two] using he
  have hn : LinearMap.det L ≠ 0 := by
    intro h
    rw [h] at hdet
    norm_num at hdet
  have ha : |LinearMap.det L| = 1 := by
    have he := (sq_eq_sq_iff_abs_eq_abs (LinearMap.det L) (1 : ℝ)).1 (by simpa using hdet)
    simpa using he
  refine ⟨L.continuous_of_finiteDimensional.measurable, ?_⟩
  change Measure.map L (volume : Measure EventVector) = volume
  rw [Measure.map_linearMap_addHaar_eq_smul_addHaar _ hn, abs_inv, ha]
  simp

/-- A measured, time-oriented Lorentz involution sending a rest displacement
of duration sqrt(Q u) to any stipulated future timelike displacement u. -/
theorem exists_minkowski_rest_isometry (u : EventVector) (hu : timelikeBefore 0 u) :
    ∃ L : EventVector →ₗ[ℝ] EventVector,
      L (timeAxis (Real.sqrt (lorentzSquare u))) = u ∧
      Function.Involutive L ∧
      (∀ x y, timelikeBefore (L x) (L y) ↔ timelikeBefore x y) ∧
      MeasurePreserving L (volume : Measure EventVector) volume := by
  have hq : 0 < lorentzSquare u := by simpa only [signedInterval, sub_zero] using hu.2
  have ht : 0 < u 0 := by simpa only [Pi.zero_apply, sub_zero] using hu.1
  let τ := Real.sqrt (lorentzSquare u)
  have hτ : 0 < τ := Real.sqrt_pos.2 hq
  have hτ2 : τ^2 = lorentzSquare u := Real.sq_sqrt hq.le
  let w := timeAxis τ
  let v := u+w
  have hvq : lorentzSquare v = 2 * τ * (u 0 + τ) := by
    have he : lorentzSquare v = lorentzSquare u + 2*τ*u 0 + τ^2 := by
      simp only [lorentzSquare, lorentzPair, v, w, Pi.add_apply,
        timeAxis_zero_coord, timeAxis_one_coord, timeAxis_two_coord, timeAxis_three_coord]
      ring
    rw [he, ← hτ2]
    ring
  have hv0 : 0 < v 0 := by simpa [v, w] using add_pos ht hτ
  have hvpos : 0 < lorentzSquare v := by rw [hvq]; positivity
  have hv : timelikeBefore 0 v :=
    ⟨by simpa only [Pi.zero_apply, sub_zero] using hv0,
      by simpa only [signedInterval, sub_zero] using hvpos⟩
  have hp : lorentzPair w v = τ * (u 0 + τ) := by
    simp [lorentzPair, w, v]
  have hr : 2 * lorentzPair w v / lorentzSquare v = 1 := by
    rw [hp, hvq]
    have hn : 2 * τ * (u 0 + τ) ≠ 0 := by positivity
    rw [← mul_assoc, div_self hn]
  refine ⟨timelikeReflection v, ?_, timelikeReflection_involutive v hvpos.ne',
    timelikeReflection_preserves_chronology v hv, timelikeReflection_measurePreserving v hvpos.ne'⟩
  change (2 * lorentzPair w v / lorentzSquare v) • v - w = u
  rw [hr, one_smul, show v = u+w from rfl, add_sub_cancel_right]

end Chronos.ContinuumCertificate

#print axioms Chronos.ContinuumCertificate.lorentzPair_pos_of_future
#print axioms Chronos.ContinuumCertificate.timelikeBefore_trans
#print axioms Chronos.ContinuumCertificate.flatInterval_subset_flatDiamond
#print axioms Chronos.ContinuumCertificate.timelikeReflection_pair
#print axioms Chronos.ContinuumCertificate.timelikeReflection_square
#print axioms Chronos.ContinuumCertificate.timelikeReflection_involutive
#print axioms Chronos.ContinuumCertificate.timelikeReflection_preserves_chronology
#print axioms Chronos.ContinuumCertificate.timelikeReflection_measurePreserving
#print axioms Chronos.ContinuumCertificate.exists_minkowski_rest_isometry
