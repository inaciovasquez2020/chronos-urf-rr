import MinkowskiIntervalCalibration
import MinkowskiAnchorDecoder
import FinitePosetInterval

open Set MeasureTheory
open scoped Matrix

noncomputable section

namespace Chronos.ContinuumCertificate

abbrev AnchorVolumeData (k : ℕ) := (Fin 5 → Fin 5 → ℝ) × (Fin 5 → Fin k → ℝ)

def anchorRead (g : Fin 5 → Fin 5 → ℝ) (i j : Fin 5) : ℝ :=
  Real.sqrt (max (g i j) (g j i))

def targetRead {k : ℕ} (g : Fin 5 → Fin k → ℝ) (i : Fin 5) (j : Fin k) : ℝ :=
  Real.sqrt (g i j)

def volumeGram {k : ℕ} (V : AnchorVolumeData k) : Matrix (Fin 4) (Fin 4) ℝ :=
  fun i j =>
    (anchorRead V.1 0 i.succ + anchorRead V.1 0 j.succ - anchorRead V.1 i.succ j.succ) / 2

def volumeFeatures {k : ℕ} (V : AnchorVolumeData k) (x : Fin k) : EventVector :=
  fun i => (targetRead V.2 0 x + anchorRead V.1 0 i.succ - targetRead V.2 i.succ x)/2

def observedSignedMatrix {k : ℕ} (V : AnchorVolumeData k) : Fin k → Fin k → ℝ :=
  fun i j => decodeSignedPair (volumeGram V, volumeFeatures V i, volumeFeatures V j)

def directedIntervalReading (x y : EventVector) : ℝ :=
  (diamondProbability (flatInterval x y)).toReal

def geometricAnchorVolumes {k : ℕ} (a : AnchorFrame) (x : Fin k → EventVector) :
    AnchorVolumeData k :=
  (fun i j => directedIntervalReading (a i) (a j),
    fun i j => directedIntervalReading (a i) (x j))

private theorem timelikeBefore_irrefl (x : EventVector) : ¬timelikeBefore x x :=
  fun hx => by simpa only [sub_self, lt_self_iff_false] using hx.1

private theorem directedIntervalReading_eq_zero {x y : EventVector} (h : ¬timelikeBefore x y) :
    directedIntervalReading x y = 0 := by
  have he : flatInterval x y = ∅ := by
    apply Set.eq_empty_iff_forall_notMem.2
    intro z hz
    exact h (timelikeBefore_trans hz.1 hz.2)
  simp [directedIntervalReading, he]

private theorem signedInterval_comm (x y : EventVector) : signedInterval x y = signedInterval y x := by
  simp only [signedInterval, lorentzPair, Pi.sub_apply]
  ring

private theorem read_comparable {x y : EventVector} (hx : x ∈ flatDiamond) (hy : y ∈ flatDiamond)
    (h : timelikeBefore x y) :
    Real.sqrt (max (directedIntervalReading x y) (directedIntervalReading y x)) =
      signedInterval x y := by
  have hnot : ¬timelikeBefore y x := fun h' => timelikeBefore_irrefl x (timelikeBefore_trans h h')
  have h0 : 0 ≤ directedIntervalReading x y := ENNReal.toReal_nonneg
  rw [directedIntervalReading_eq_zero hnot, max_eq_left h0]
  exact diamondProbability_interval_sqrt x y hx hy h

theorem anchorRead_eq_signedInterval {k : ℕ} (x : Fin k → EventVector) (a : AnchorFrame)
    (ha : a ∈ usableFrame x) (i j : Fin 5) :
    anchorRead (geometricAnchorVolumes a x).1 i j = signedInterval (a i) (a j) := by
  change Real.sqrt (max (directedIntervalReading (a i) (a j))
    (directedIntervalReading (a j) (a i))) = _
  rcases lt_trichotomy i j with hj | rfl | hj
  · exact read_comparable (ha.1 i) (ha.1 j) (ha.2.1 i j hj)
  · rw [directedIntervalReading_eq_zero (timelikeBefore_irrefl _), max_self, Real.sqrt_zero]
    simp [signedInterval, lorentzPair]
  · rw [max_comm, signedInterval_comm]
    exact read_comparable (ha.1 j) (ha.1 i) (ha.2.1 j i hj)

theorem targetRead_eq_signedInterval {k : ℕ} (x : Fin k → EventVector) (a : AnchorFrame)
    (ha : a ∈ usableFrame x) (hx : ∀ j, x j ∈ flatDiamond) (i : Fin 5) (j : Fin k) :
    targetRead (geometricAnchorVolumes a x).2 i j = signedInterval (a i) (x j) :=
  diamondProbability_interval_sqrt (a i) (x j) (ha.1 i) (hx j) (ha.2.2.1 i j)

theorem volumeGram_geometric {k : ℕ} (x : Fin k → EventVector) (a : AnchorFrame)
    (ha : a ∈ usableFrame x) :
    volumeGram (geometricAnchorVolumes a x) = observedGram signedInterval (frameDisplacements a) := by
  ext i j
  simp only [volumeGram, anchorRead_eq_signedInterval x a ha, observedGram, frameDisplacements]
  rw [← show (a 0) - a 0 = 0 from sub_self _, signedInterval_translate,
    signedInterval_translate, signedInterval_translate]

theorem volumeFeatures_geometric {k : ℕ} (x : Fin k → EventVector) (a : AnchorFrame)
    (ha : a ∈ usableFrame x) (hx : ∀ j, x j ∈ flatDiamond) (j : Fin k) :
    volumeFeatures (geometricAnchorVolumes a x) j =
      feature signedInterval (frameDisplacements a) (x j - a 0) := by
  funext i
  simp only [volumeFeatures, anchorRead_eq_signedInterval x a ha,
    targetRead_eq_signedInterval x a ha hx, feature, frameDisplacements]
  rw [← show (a 0) - a 0 = 0 from sub_self _, signedInterval_translate,
    signedInterval_translate, signedInterval_translate]

/-- All signed target-target intervals, including spacelike intervals, are
recovered exactly from the actual normalized directed interval masses. -/
theorem observedSignedMatrix_correct {k : ℕ} (x : Fin k → EventVector) (a : AnchorFrame)
    (ha : a ∈ usableFrame x) (hx : ∀ j, x j ∈ flatDiamond) (i j : Fin k) :
    observedSignedMatrix (geometricAnchorVolumes a x) i j = signedInterval (x i) (x j) := by
  unfold observedSignedMatrix
  rw [volumeGram_geometric x a ha, volumeFeatures_geometric x a ha hx,
    volumeFeatures_geometric x a ha hx]
  exact decodeSignedPair_correct a (x i) (x j) ha.2.2.2 signedInterval
    rfl rfl (fun _ => rfl) (fun _ => rfl) (fun _ => rfl) (fun _ _ => rfl)

theorem volumeGram_continuous (k : ℕ) :
    Continuous (volumeGram : AnchorVolumeData k → _) := by
  have hr (i j : Fin 5) : Continuous (fun V : AnchorVolumeData k => anchorRead V.1 i j) :=
    Real.continuous_sqrt.comp
      (((continuous_apply_apply i j).comp continuous_fst).max
        ((continuous_apply_apply j i).comp continuous_fst))
  exact continuous_pi fun i => continuous_pi fun j =>
    (((hr 0 i.succ).add (hr 0 j.succ)).sub (hr i.succ j.succ)).div_const _

theorem volumeFeatures_continuous {k : ℕ} (j : Fin k) :
    Continuous (fun V : AnchorVolumeData k => volumeFeatures V j) := by
  have hr (i : Fin 5) : Continuous (fun V : AnchorVolumeData k => targetRead V.2 i j) :=
    Real.continuous_sqrt.comp ((continuous_apply_apply i j).comp continuous_snd)
  have hrA (i : Fin 5) : Continuous (fun V : AnchorVolumeData k => anchorRead V.1 0 i) :=
    Real.continuous_sqrt.comp
      (((continuous_apply_apply (0 : Fin 5) i).comp continuous_fst).max
        ((continuous_apply_apply i (0 : Fin 5)).comp continuous_fst))
  exact continuous_pi fun i =>
    (((hr 0).add (hrA i.succ)).sub (hr i.succ)).div_const _

theorem observedSignedMatrix_continuousAt {k : ℕ} (V : AnchorVolumeData k)
    (hv : (volumeGram V).det ≠ 0) :
    ContinuousAt observedSignedMatrix V := by
  refine continuousAt_pi.2 fun i => continuousAt_pi.2 fun j => ?_
  have h := (volumeGram_continuous k).prodMk
    ((volumeFeatures_continuous i).prodMk (volumeFeatures_continuous j))
  exact (decodeSignedPair_continuousAt _ hv).comp h.continuousAt

/-- This is the actual interval-mass observable used by the Priority A law. -/
theorem sqrt_intervalMass_of_timelike {m : ℕ} (x : Fin m → EventVector) (p : EndpointPair m)
    (hx : ∀ i, x i ∈ flatDiamond) (hp : timelikeBefore (x p.val.1) (x p.val.2)) :
    Real.sqrt (intervalMass diamondProbability (fun z => timelikeBefore z.1 z.2) x p) =
      signedInterval (x p.val.1) (x p.val.2) := by
  rw [intervalMass_eq_measure _ _ isOpen_timelikeBefore.measurableSet]
  exact diamondProbability_interval_sqrt _ _ (hx _) (hx _) hp

end Chronos.ContinuumCertificate

#print axioms Chronos.ContinuumCertificate.anchorRead_eq_signedInterval
#print axioms Chronos.ContinuumCertificate.targetRead_eq_signedInterval
#print axioms Chronos.ContinuumCertificate.volumeGram_geometric
#print axioms Chronos.ContinuumCertificate.volumeFeatures_geometric
#print axioms Chronos.ContinuumCertificate.observedSignedMatrix_correct
#print axioms Chronos.ContinuumCertificate.volumeGram_continuous
#print axioms Chronos.ContinuumCertificate.volumeFeatures_continuous
#print axioms Chronos.ContinuumCertificate.observedSignedMatrix_continuousAt
#print axioms Chronos.ContinuumCertificate.sqrt_intervalMass_of_timelike
