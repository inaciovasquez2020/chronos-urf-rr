import MinkowskiRestVolume
import MinkowskiRestIsometry

open Set MeasureTheory
open scoped ENNReal

noncomputable section

namespace Chronos.ContinuumCertificate

def restCoordinateEquiv : EventVector ≃ᵐ RestCoordinates :=
  (MeasurableEquiv.piFinSuccAbove (fun _ : Fin 4 => ℝ) 0).trans
    (MeasurableEquiv.prodCongr (MeasurableEquiv.refl ℝ) (MeasurableEquiv.toLp 2 (Fin 3 → ℝ)))

theorem restCoordinateEquiv_measurePreserving :
    MeasurePreserving restCoordinateEquiv (volume : Measure EventVector) volume := by
  exact ((MeasurePreserving.id (volume : Measure ℝ)).prod
    (PiLp.volume_preserving_toLp (Fin 3))).comp (volume_preserving_piFinSuccAbove _ 0)

theorem flatInterval_isOpen (x y : EventVector) : IsOpen (flatInterval x y) := by
  have hleft : Continuous (fun z : EventVector => (x,z)) := continuous_const.prodMk continuous_id
  have hright : Continuous (fun z : EventVector => (z,y)) := continuous_id.prodMk continuous_const
  exact (isOpen_timelikeBefore.preimage hleft).inter (isOpen_timelikeBefore.preimage hright)

private theorem norm_rest_spatial_sq (x : EventVector) :
    ‖(restCoordinateEquiv x).2‖^2 = (x 1)^2 + (x 2)^2 + (x 3)^2 := by
  rw [PiLp.norm_sq_eq_of_L2, Fin.sum_univ_three]
  change ‖x 1‖^2 + ‖x 2‖^2 + ‖x 3‖^2 = _
  simp only [Real.norm_eq_abs, sq_abs]

theorem restCoordinateEquiv_preimage_restDiamond (T : ℝ) :
    restCoordinateEquiv ⁻¹' restDiamond T = flatInterval 0 (timeAxis T) := by
  ext x
  change (‖(restCoordinateEquiv x).2‖ < x 0 ∧
    ‖(restCoordinateEquiv x).2‖ < T - x 0) ↔
      timelikeBefore (0 : EventVector) x ∧ timelikeBefore x (timeAxis T)
  let r := ‖(restCoordinateEquiv x).2‖
  have hr : 0 ≤ r := norm_nonneg _
  have hq₁ : signedInterval 0 x = (x 0)^2-r^2 := by
    rw [show r^2 = (x 1)^2+(x 2)^2+(x 3)^2 from norm_rest_spatial_sq x]
    simp only [signedInterval, lorentzPair, sub_zero]
    ring
  have hq₂ : signedInterval x (timeAxis T) = (T-x 0)^2-r^2 := by
    rw [show r^2 = (x 1)^2+(x 2)^2+(x 3)^2 from norm_rest_spatial_sq x]
    simp only [signedInterval, lorentzPair, Pi.sub_apply,
      show timeAxis T 0 = T from rfl, show timeAxis T 1 = 0 from rfl,
      show timeAxis T 2 = 0 from rfl, show timeAxis T 3 = 0 from rfl]
    ring
  have hiff (s : ℝ) : r < s ↔ 0 < s ∧ 0 < s^2-r^2 := by
    constructor
    · intro h
      exact ⟨hr.trans_lt h, sub_pos.mpr ((sq_lt_sq₀ hr (hr.trans h.le)).2 h)⟩
    · intro h
      exact (sq_lt_sq₀ hr h.1.le).1 (sub_pos.mp h.2)
  simp only [timelikeBefore, Pi.zero_apply, sub_zero, hq₁, hq₂, show timeAxis T 0 = T from rfl]
  exact and_congr (hiff _) (hiff _)

theorem flatInterval_restAxis_volume (T : ℝ) (hT : 0 < T) :
    (volume : Measure EventVector) (flatInterval 0 (timeAxis T)) =
      ENNReal.ofReal (Real.pi*T^4/24) := by
  rw [← restCoordinateEquiv_preimage_restDiamond,
    restCoordinateEquiv_measurePreserving.measure_preimage
      (restDiamond_isOpen T).measurableSet.nullMeasurableSet]
  exact restDiamond_volume T hT

private theorem timelikeBefore_add_left (p x y : EventVector) :
    timelikeBefore (p+x) (p+y) ↔ timelikeBefore x y := by
  have he : (p+y) - (p+x) = y-x := by abel
  constructor <;> intro h <;> constructor
  · simpa only [Pi.add_apply, add_sub_add_left_eq_sub] using h.1
  · simpa only [signedInterval, he] using h.2
  · simpa only [Pi.add_apply, add_sub_add_left_eq_sub] using h.1
  · simpa only [signedInterval, he] using h.2

/-- Exact Lebesgue calibration for every future timelike interval in the
coordinate convention used by the anchor sampling and decoder. -/
theorem flatInterval_volume (x y : EventVector) (hxy : timelikeBefore x y) :
    (volume : Measure EventVector) (flatInterval x y) =
      ENNReal.ofReal (Real.pi * (signedInterval x y)^2 / 24) := by
  let d := y-x
  have hd : timelikeBefore 0 d := by
    refine ⟨?_, ?_⟩
    · simpa only [d, Pi.sub_apply, Pi.zero_apply, sub_zero] using hxy.1
    · simpa only [d, signedInterval, sub_zero] using hxy.2
  let τ := Real.sqrt (lorentzSquare d)
  have hq : 0 < lorentzSquare d := hxy.2
  have hτ : 0 < τ := Real.sqrt_pos.2 hq
  obtain ⟨L, hLτ, _, hL, hLp⟩ := exists_minkowski_rest_isometry d hd
  let f : EventVector → EventVector := fun w => x + L w
  have hfp : MeasurePreserving f (volume : Measure EventVector) volume :=
    (measurePreserving_add_left volume x).comp hLp
  have hx : f 0 = x := by simp [f]
  have hy : f (timeAxis τ) = y := by
    dsimp [f]
    rw [show L (timeAxis τ) = d from hLτ]
    change x + (y - x) = y
    abel
  have hrel (a b : EventVector) : timelikeBefore (f a) (f b) ↔ timelikeBefore a b :=
    (timelikeBefore_add_left x (L a) (L b)).trans (hL a b)
  have hf : f ⁻¹' flatInterval x y = flatInterval 0 (timeAxis τ) := by
    ext z
    change (timelikeBefore x (f z) ∧ timelikeBefore (f z) y) ↔
      (timelikeBefore 0 z ∧ timelikeBefore z (timeAxis τ))
    rw [← hx, ← hy, hrel, hrel]
  rw [← hfp.measure_preimage (flatInterval_isOpen x y).measurableSet.nullMeasurableSet, hf,
    flatInterval_restAxis_volume τ hτ]
  have hτ2 : τ^2 = signedInterval x y := Real.sq_sqrt hq.le
  rw [show τ^4 = (τ^2)^2 by ring, hτ2]

theorem flatDiamond_volume_exact :
    (volume : Measure EventVector) flatDiamond = ENNReal.ofReal (Real.pi/24) := by
  change (volume : Measure EventVector) (flatInterval 0 (timeAxis 1)) = _
  rw [flatInterval_restAxis_volume 1 (by norm_num)]
  norm_num

/-- On a comparable pair of interior points, the square root of the
normalized interval mass is the positive signed squared proper interval. -/
theorem diamondProbability_interval_sqrt (x y : EventVector)
    (hx : x ∈ flatDiamond) (hy : y ∈ flatDiamond) (hxy : timelikeBefore x y) :
    Real.sqrt ((diamondProbability (flatInterval x y)).toReal) = signedInterval x y := by
  rw [diamondProbability_apply_of_subset (flatInterval_isOpen x y).measurableSet
      (flatInterval_subset_flatDiamond hx hy),
    flatDiamond_volume_exact, flatInterval_volume x y hxy, ENNReal.toReal_mul, ENNReal.toReal_inv,
    ENNReal.toReal_ofReal (by positivity : 0 ≤ Real.pi / 24),
    ENNReal.toReal_ofReal (by positivity : 0 ≤ Real.pi * (signedInterval x y)^2 / 24)]
  have he : (Real.pi/24)⁻¹ * (Real.pi * (signedInterval x y)^2/24) =
      (signedInterval x y)^2 := by field_simp [Real.pi_ne_zero]
  rw [he, Real.sqrt_sq hxy.2.le]

end Chronos.ContinuumCertificate

#print axioms Chronos.ContinuumCertificate.restCoordinateEquiv_measurePreserving
#print axioms Chronos.ContinuumCertificate.flatInterval_isOpen
#print axioms Chronos.ContinuumCertificate.restCoordinateEquiv_preimage_restDiamond
#print axioms Chronos.ContinuumCertificate.flatInterval_restAxis_volume
#print axioms Chronos.ContinuumCertificate.flatInterval_volume
#print axioms Chronos.ContinuumCertificate.flatDiamond_volume_exact
#print axioms Chronos.ContinuumCertificate.diamondProbability_interval_sqrt
