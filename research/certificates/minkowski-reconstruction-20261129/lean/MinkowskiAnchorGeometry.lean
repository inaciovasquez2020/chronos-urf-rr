import AnchorReconstructionLight
import Mathlib.Topology.Instances.Matrix
import Mathlib.Analysis.Normed.Group.Basic
import Mathlib.Topology.MetricSpace.Pseudo.Pi
import Mathlib.Topology.Algebra.Ring.Real
import Mathlib.LinearAlgebra.Matrix.Block
import Mathlib.Tactic.FinCases
import Mathlib.Tactic.Linarith
import Mathlib.Tactic.Positivity

open Set
open scoped Matrix

noncomputable section

namespace Chronos.ContinuumCertificate

/-- Chronological precedence in 4D Minkowski coordinates, with signature (+---). -/
def timelikeBefore (x y : EventVector) : Prop :=
  0 < y 0 - x 0 ∧ 0 < signedInterval x y

def futureTip : EventVector := fun j => if j.val = 0 then 1 else 0

/-- The open diamond of tip duration one with past tip zero. -/
def flatDiamond : Set EventVector := {x | timelikeBefore 0 x ∧ timelikeBefore x futureTip}

abbrev AnchorFrame := Fin 5 → EventVector

/-- Rows are the four displacements from the zeroth anchor. -/
def frameMatrix (a : AnchorFrame) : Matrix (Fin 4) (Fin 4) ℝ :=
  fun i j => a i.succ j - a 0 j

/-- The first three clauses concern chronology and the last one is affine regularity. -/
def usableFrame {k : ℕ} (targets : Fin k → EventVector) : Set AnchorFrame :=
  {a | (∀ i, a i ∈ flatDiamond) ∧
    (∀ i j : Fin 5, i < j → timelikeBefore (a i) (a j)) ∧
    (∀ i j, timelikeBefore (a i) (targets j)) ∧ (frameMatrix a).det ≠ 0}

theorem isOpen_timelikeBefore : IsOpen {xy : EventVector × EventVector |
    timelikeBefore xy.1 xy.2} := by
  have hd (i : Fin 4) : Continuous (fun xy : EventVector × EventVector => xy.2 i - xy.1 i) :=
    ((continuous_apply i).comp continuous_snd).sub ((continuous_apply i).comp continuous_fst)
  have hq : Continuous (fun xy : EventVector × EventVector => signedInterval xy.1 xy.2) :=
    (((hd 0).mul (hd 0)).sub ((hd 1).mul (hd 1))).sub
      ((hd 2).mul (hd 2)) |>.sub ((hd 3).mul (hd 3))
  exact (isOpen_lt continuous_const (hd 0)).inter (isOpen_lt continuous_const hq)

private theorem isOpen_timelikeBefore_comp {X : Type*} [TopologicalSpace X]
    {f g : X → EventVector} (hf : Continuous f) (hg : Continuous g) :
    IsOpen {x | timelikeBefore (f x) (g x)} :=
  isOpen_timelikeBefore.preimage (hf.prodMk hg)

theorem isOpen_flatDiamond : IsOpen flatDiamond := by
  have ha : Continuous (fun x : EventVector => ((0 : EventVector), x)) := by fun_prop
  have hb : Continuous (fun x : EventVector => (x, futureTip)) := by fun_prop
  exact (isOpen_timelikeBefore.preimage ha).inter (isOpen_timelikeBefore.preimage hb)

theorem frameMatrix_continuous : Continuous frameMatrix := by
  unfold frameMatrix
  exact continuous_pi fun i => continuous_pi fun j =>
    (continuous_apply_apply i.succ j).sub (continuous_apply_apply (0 : Fin 5) j)

theorem isOpen_usableFrame {k : ℕ} (targets : Fin k → EventVector) :
    IsOpen (usableFrame targets) := by
  have hdia : IsOpen (⋂ i : Fin 5, {a : AnchorFrame | a i ∈ flatDiamond}) :=
    isOpen_iInter_of_finite fun i => isOpen_flatDiamond.preimage (continuous_apply i)
  have hchain : IsOpen (⋂ i : Fin 5, ⋂ j : Fin 5,
      {a : AnchorFrame | i < j → timelikeBefore (a i) (a j)}) := by
    apply isOpen_iInter_of_finite
    intro i
    apply isOpen_iInter_of_finite
    intro j
    by_cases hij : i < j
    · simpa only [hij, true_implies] using
        isOpen_timelikeBefore_comp (continuous_apply i) (continuous_apply j)
    · simp [hij]
  have htar : IsOpen (⋂ i : Fin 5, ⋂ j : Fin k,
      {a : AnchorFrame | timelikeBefore (a i) (targets j)}) :=
    isOpen_iInter_of_finite fun i => isOpen_iInter_of_finite fun j =>
      isOpen_timelikeBefore_comp (continuous_apply i) (g := fun _ => targets j) continuous_const
  have hdet : IsOpen {a : AnchorFrame | (frameMatrix a).det ≠ 0} :=
    (isClosed_eq (frameMatrix_continuous.matrix_det) continuous_const).isOpen_compl
  convert hdia.inter (hchain.inter (htar.inter hdet)) using 1
  ext a
  simp [usableFrame]

theorem timelikeBefore_smul {c : ℝ} (hc : 0 < c) {x y : EventVector}
    (h : timelikeBefore x y) : timelikeBefore (c • x) (c • y) := by
  constructor
  · simpa only [Pi.smul_apply, smul_eq_mul, mul_sub] using mul_pos hc h.1
  · have hl : signedInterval (c • x) (c • y) = c^2 * signedInterval x y := by
      simp only [signedInterval, lorentzPair, Pi.sub_apply, Pi.smul_apply, smul_eq_mul]
      ring
    rw [hl]
    exact mul_pos (pow_pos hc _) h.2

private def template (i : Fin 5) (j : Fin 4) : ℝ :=
  if j.val = 0 then 2 * ((i.val : ℝ) + 1) else if i.val = j.val + 1 then 1 else 0

private theorem template_after_zero (i : Fin 5) : timelikeBefore 0 (template i) := by
  fin_cases i <;> norm_num [template, timelikeBefore, signedInterval, lorentzPair, Pi.sub_apply]

private theorem template_chain (i j : Fin 5) : i < j → timelikeBefore (template i) (template j) := by
  fin_cases i <;> fin_cases j <;>
    norm_num [Fin.lt_def, template, timelikeBefore, signedInterval, lorentzPair, Pi.sub_apply]

private theorem template_det : (frameMatrix template).det = 2 := by
  have h : (frameMatrix template).BlockTriangular (OrderDual.toDual : Fin 4 → (Fin 4)ᵒᵈ) := by
    intro i j
    change i < j → _
    fin_cases i <;> fin_cases j <;> norm_num [Fin.lt_def, frameMatrix, template]
  rw [Matrix.det_of_lowerTriangular _ h, Fin.prod_univ_four]
  norm_num [frameMatrix, template]

/-- Every finite collection of interior targets has a nondegenerate timelike
five-anchor frame in its common chronological past, inside the same diamond. -/
theorem usableFrame_nonempty {k : ℕ} (targets : Fin k → EventVector)
    (htarget : ∀ i, targets i ∈ flatDiamond) : (usableFrame targets).Nonempty := by
  let U : Set EventVector := {x | timelikeBefore x futureTip ∧ ∀ i, timelikeBefore x (targets i)}
  have hopen : IsOpen U := by
    have htip : IsOpen {x : EventVector | timelikeBefore x futureTip} :=
      isOpen_timelikeBefore_comp continuous_id continuous_const
    have hi : IsOpen (⋂ i : Fin k, {x : EventVector | timelikeBefore x (targets i)}) :=
      isOpen_iInter_of_finite fun i =>
        isOpen_timelikeBefore_comp continuous_id (g := fun _ => targets i) continuous_const
    convert htip.inter hi using 1
    ext x
    simp [U]
  have hzero : (0 : EventVector) ∈ U := by
    refine ⟨?_, fun i => (htarget i).1⟩
    norm_num [futureTip, timelikeBefore, signedInterval, lorentzPair, Pi.sub_apply]
  let W : Set ℝ := ⋂ i : Fin 5, (fun c : ℝ => c • template i) ⁻¹' U
  have hW : IsOpen W := isOpen_iInter_of_finite fun i => hopen.preimage (continuous_pi fun j => by
    change Continuous (fun c : ℝ => c * template i j)
    exact continuous_id.mul continuous_const)
  have hW0 : (0 : ℝ) ∈ W := by simpa [W] using hzero
  obtain ⟨δ, hδ, hball⟩ := Metric.isOpen_iff.mp hW 0 hW0
  let c := δ / 2
  have hc : 0 < c := by dsimp [c]; positivity
  have hcw : c ∈ W := hball (by
    rw [Metric.mem_ball, Real.dist_eq, sub_zero, abs_of_pos hc]
    dsimp [c]
    linarith)
  have hcU (i : Fin 5) : c • template i ∈ U := Set.mem_iInter.mp hcw i
  let a : AnchorFrame := fun i => c • template i
  have hM : frameMatrix a = c • frameMatrix template := by
    ext i j
    simp only [frameMatrix, a, Matrix.smul_apply, Pi.smul_apply, smul_eq_mul, mul_sub]
  refine ⟨a, ?_, ?_, ?_, ?_⟩
  · intro i
    exact ⟨by simpa only [smul_zero] using timelikeBefore_smul hc (template_after_zero i),
      (hcU i).1⟩
  · intro i j hij
    exact timelikeBefore_smul hc (template_chain i j hij)
  · intro i j
    exact (hcU i).2 j
  · rw [hM, Matrix.det_smul, template_det, Fintype.card_fin]
    positivity

end Chronos.ContinuumCertificate

#print axioms Chronos.ContinuumCertificate.isOpen_timelikeBefore
#print axioms Chronos.ContinuumCertificate.isOpen_flatDiamond
#print axioms Chronos.ContinuumCertificate.frameMatrix_continuous
#print axioms Chronos.ContinuumCertificate.isOpen_usableFrame
#print axioms Chronos.ContinuumCertificate.timelikeBefore_smul
#print axioms Chronos.ContinuumCertificate.usableFrame_nonempty
