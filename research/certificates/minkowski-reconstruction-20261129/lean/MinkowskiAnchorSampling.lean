import MinkowskiAnchorGeometry
import Mathlib.MeasureTheory.Measure.Lebesgue.Basic
import Mathlib.MeasureTheory.Measure.Prod
import Mathlib.MeasureTheory.Integral.Lebesgue.DominatedConvergence
import Mathlib.Topology.Instances.ENNReal.Lemmas

open Set MeasureTheory Filter
open scoped ENNReal Topology

noncomputable section

namespace Chronos.ContinuumCertificate

theorem flatDiamond_volume_pos : 0 < (volume : Measure EventVector) flatDiamond := by
  obtain ⟨a, ha⟩ := usableFrame_nonempty (Fin.elim0 : Fin 0 → EventVector) (fun i => Fin.elim0 i)
  exact isOpen_flatDiamond.measure_pos _ ⟨a 0, ha.1 0⟩

theorem flatDiamond_volume_lt_top : (volume : Measure EventVector) flatDiamond < ∞ := by
  apply lt_of_le_of_lt (measure_mono (t := Metric.ball (0 : EventVector) 2) ?_) measure_ball_lt_top
  intro x hx
  have h0 : 0 < x 0 := by simpa [timelikeBefore] using hx.1.1
  have h1 : x 0 < 1 := by
    have h := hx.2.1
    norm_num [futureTip] at h
    linarith
  have hq : 0 < (x 0)^2 - (x 1)^2 - (x 2)^2 - (x 3)^2 := by
    simpa only [signedInterval, lorentzPair, Pi.sub_apply, Pi.zero_apply, sub_zero, pow_two] using hx.1.2
  have ht : (x 0)^2 < 1 := by
    have h := (sq_lt_sq₀ h0.le (zero_le_one : (0 : ℝ) ≤ 1)).2 h1
    simpa using h
  have abs_lt_two_of_sq (u : ℝ) (hu : u^2 < 1) : |u| < (2 : ℝ) := by
    have h' : u^2 < (2 : ℝ)^2 := by linarith
    simpa using sq_lt_sq.mp h'
  rw [ball_pi _ (by norm_num : (0 : ℝ) < 2)]
  intro i _
  rw [Metric.mem_ball, Pi.zero_apply, Real.dist_eq, sub_zero]
  apply abs_lt_two_of_sq
  fin_cases i
  · exact ht
  · exact lt_trans (show (x 1)^2 < (x 0)^2 by linarith [sq_nonneg (x 2), sq_nonneg (x 3)]) ht
  · exact lt_trans (show (x 2)^2 < (x 0)^2 by linarith [sq_nonneg (x 1), sq_nonneg (x 3)]) ht
  · exact lt_trans (show (x 3)^2 < (x 0)^2 by linarith [sq_nonneg (x 1), sq_nonneg (x 2)]) ht

/-- Normalized four-dimensional Lebesgue measure on the unit diamond. -/
def diamondProbability : Measure EventVector :=
  ((volume : Measure EventVector) flatDiamond)⁻¹ • volume.restrict flatDiamond

instance diamondProbability_isProbabilityMeasure : IsProbabilityMeasure diamondProbability := by
  constructor
  rw [diamondProbability, Measure.smul_apply, smul_eq_mul, Measure.restrict_apply_univ]
  exact ENNReal.inv_mul_cancel flatDiamond_volume_pos.ne' flatDiamond_volume_lt_top.ne

theorem diamondProbability_apply_of_subset {A : Set EventVector} (hA : MeasurableSet A)
    (hsub : A ⊆ flatDiamond) :
    diamondProbability A = ((volume : Measure EventVector) flatDiamond)⁻¹ * volume A := by
  rw [diamondProbability, Measure.smul_apply, smul_eq_mul, Measure.restrict_apply hA,
    Set.inter_eq_left.mpr hsub]

theorem diamondProbability_diamond : diamondProbability flatDiamond = 1 := by
  rw [diamondProbability_apply_of_subset isOpen_flatDiamond.measurableSet Subset.rfl]
  exact ENNReal.inv_mul_cancel flatDiamond_volume_pos.ne' flatDiamond_volume_lt_top.ne

def diamondFrameLaw : Measure AnchorFrame := Measure.pi (fun _ : Fin 5 => diamondProbability)

instance diamondFrameLaw_isProbabilityMeasure : IsProbabilityMeasure diamondFrameLaw := by
  unfold diamondFrameLaw
  infer_instance

/-- A genuine IID block of five uniform diamond points qualifies with
strictly positive probability for every fixed finite tuple of interior targets. -/
theorem diamondFrameLaw_usableFrame_pos {k : ℕ} (targets : Fin k → EventVector)
    (htarget : ∀ i, targets i ∈ flatDiamond) :
    0 < diamondFrameLaw (usableFrame targets) := by
  obtain ⟨a, ha⟩ := usableFrame_nonempty targets htarget
  obtain ⟨ε, hε, hsub⟩ := Metric.isOpen_iff.mp (isOpen_usableFrame targets) a ha
  have hinside (i : Fin 5) : Metric.ball (a i) ε ⊆ flatDiamond := by
    intro y hy
    classical
    let b : AnchorFrame := Function.update a i y
    have hb : b ∈ Metric.ball a ε := by
      rw [ball_pi _ hε]
      intro j _
      by_cases hj : j = i
      · simpa [b, hj] using hy
      · simpa [b, Function.update_of_ne hj] using Metric.mem_ball_self (x := a j) hε
    have h := (hsub hb).1 i
    simpa [b] using h
  apply lt_of_lt_of_le _ (measure_mono hsub)
  rw [diamondFrameLaw, Measure.pi_ball _ a hε]
  refine pos_iff_ne_zero.mpr (Finset.prod_ne_zero_iff.mpr ?_)
  intro i _
  rw [diamondProbability_apply_of_subset Metric.isOpen_ball.measurableSet (hinside i)]
  exact (ENNReal.mul_pos (ENNReal.inv_pos.mpr flatDiamond_volume_lt_top.ne).ne'
    (Metric.isOpen_ball.measure_pos volume (Metric.nonempty_ball.2 hε)).ne').ne' 

/-- Product law of n independent blocks, each with five IID anchors. -/
def diamondTrials (n : ℕ) : Measure (Fin n → AnchorFrame) :=
  Measure.pi (fun _ : Fin n => diamondFrameLaw)

def noUsableTrial {k : ℕ} (targets : Fin k → EventVector) (n : ℕ) :
    Set (Fin n → AnchorFrame) :=
  univ.pi (fun _ : Fin n => (usableFrame targets)ᶜ)

theorem noUsableTrial_mass {k : ℕ} (targets : Fin k → EventVector) (n : ℕ) :
    diamondTrials n (noUsableTrial targets n) =
      (diamondFrameLaw (usableFrame targets)ᶜ) ^ n := by
  rw [diamondTrials, noUsableTrial, Measure.pi_pi, Finset.prod_const, Finset.card_univ, Fintype.card_fin]

theorem noUsableTrial_tendsto_zero {k : ℕ} (targets : Fin k → EventVector)
    (htarget : ∀ i, targets i ∈ flatDiamond) :
    Tendsto (fun n => diamondTrials n (noUsableTrial targets n)) atTop (𝓝 0) := by
  have hpos := diamondFrameLaw_usableFrame_pos targets htarget
  have hcomp : diamondFrameLaw (usableFrame targets)ᶜ < 1 := by
    rw [measure_compl (isOpen_usableFrame targets).measurableSet (measure_ne_top _ _), measure_univ]
    exact ENNReal.sub_lt_self ENNReal.one_ne_top one_ne_zero hpos.ne'
  simp only [noUsableTrial_mass]
  exact ENNReal.tendsto_pow_atTop_nhds_zero_of_lt_one hcomp

end Chronos.ContinuumCertificate

#print axioms Chronos.ContinuumCertificate.flatDiamond_volume_pos
#print axioms Chronos.ContinuumCertificate.flatDiamond_volume_lt_top
#print axioms Chronos.ContinuumCertificate.diamondProbability_isProbabilityMeasure
#print axioms Chronos.ContinuumCertificate.diamondProbability_apply_of_subset
#print axioms Chronos.ContinuumCertificate.diamondProbability_diamond
#print axioms Chronos.ContinuumCertificate.diamondFrameLaw_isProbabilityMeasure
#print axioms Chronos.ContinuumCertificate.diamondFrameLaw_usableFrame_pos
#print axioms Chronos.ContinuumCertificate.noUsableTrial_mass
#print axioms Chronos.ContinuumCertificate.noUsableTrial_tendsto_zero
