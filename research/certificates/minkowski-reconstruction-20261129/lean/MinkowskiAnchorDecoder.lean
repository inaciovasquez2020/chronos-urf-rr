import MinkowskiAnchorGeometry
import Mathlib.Analysis.Normed.Field.Lemmas

open scoped Matrix

noncomputable section

namespace Chronos.ContinuumCertificate

def frameDisplacements (a : AnchorFrame) : Fin 4 → EventVector :=
  fun i => a i.succ - a 0

def lorentzSignature : Matrix (Fin 4) (Fin 4) ℝ :=
  Matrix.diagonal (fun j : Fin 4 => if j.val = 0 then 1 else -1)

theorem frameGram_factorization (a : AnchorFrame) :
    observedGram signedInterval (frameDisplacements a) =
      frameMatrix a * lorentzSignature * (frameMatrix a)ᵀ := by
  ext i j
  rw [observed_gram_eq_pairing]
  simp [lorentzPair, lorentzSignature, Matrix.mul_apply,
    Matrix.transpose_apply, Fin.sum_univ_four, frameMatrix, frameDisplacements, Pi.sub_apply]
  ring

theorem frameGram_det (a : AnchorFrame) :
    (observedGram signedInterval (frameDisplacements a)).det = - (frameMatrix a).det ^ 2 := by
  have hJ : lorentzSignature.det = -1 := by
    rw [lorentzSignature, Matrix.det_diagonal, Fin.prod_univ_four]
    norm_num [Fin.val_natCast]
  rw [frameGram_factorization, Matrix.det_mul, Matrix.det_transpose, Matrix.det_mul, hJ]
  ring

theorem frameGram_det_ne_zero_iff (a : AnchorFrame) :
    (observedGram signedInterval (frameDisplacements a)).det ≠ 0 ↔ (frameMatrix a).det ≠ 0 := by
  rw [frameGram_det, neg_ne_zero]
  simp

theorem signedInterval_translate (x y p : EventVector) :
    signedInterval (x - p) (y - p) = signedInterval x y := by
  have h : (y - p) - (x - p) = y - x := by
    abel
  unfold signedInterval
  rw [h]

private theorem combination_eq_matrix (a : AnchorFrame) (c : EventVector) :
    anchorCombination (frameDisplacements a) c = (frameMatrix a)ᵀ.mulVec c := by
  funext j
  simp only [anchorCombination, Matrix.mulVec, dotProduct, Matrix.transpose_apply,
    frameDisplacements, frameMatrix, Pi.sub_apply]
  exact Finset.sum_congr rfl (fun _ _ => mul_comm _ _)

/-- Evaluate the signed quadratic form on the two recovered feature vectors. -/
def decodeSignedPair (v : Matrix (Fin 4) (Fin 4) ℝ × (EventVector × EventVector)) : ℝ :=
  let u := v.1⁻¹.mulVec v.2.2 - v.1⁻¹.mulVec v.2.1
  ∑ i : Fin 4, ∑ j : Fin 4, u i * v.1 i j * u j

/-- Exact timelike anchor inputs suffice to decode the signed interval between
arbitrary targets. The determinant condition is on the actual anchor frame. -/
theorem decodeSignedPair_correct (a : AnchorFrame) (x y : EventVector)
    (hframe : (frameMatrix a).det ≠ 0) (S : EventVector → EventVector → ℝ)
    (h0x : S 0 (x - a 0) = signedInterval 0 (x - a 0))
    (h0y : S 0 (y - a 0) = signedInterval 0 (y - a 0))
    (h0A : ∀ i, S 0 (frameDisplacements a i) = signedInterval 0 (frameDisplacements a i))
    (hAx : ∀ i, S (frameDisplacements a i) (x - a 0) =
      signedInterval (frameDisplacements a i) (x - a 0))
    (hAy : ∀ i, S (frameDisplacements a i) (y - a 0) =
      signedInterval (frameDisplacements a i) (y - a 0))
    (hAA : ∀ i j, S (frameDisplacements a i) (frameDisplacements a j) =
      signedInterval (frameDisplacements a i) (frameDisplacements a j)) :
    decodeSignedPair (observedGram S (frameDisplacements a),
      feature S (frameDisplacements a) (x - a 0),
      feature S (frameDisplacements a) (y - a 0)) = signedInterval x y := by
  let A := frameDisplacements a
  let D := (frameMatrix a)ᵀ
  let c := D⁻¹.mulVec (x - a 0)
  let d := D⁻¹.mulVec (y - a 0)
  have hD : IsUnit D.det := by rw [show D = (frameMatrix a)ᵀ from rfl, Matrix.det_transpose, isUnit_iff_ne_zero]; exact hframe
  have hG : IsUnit (observedGram signedInterval A).det :=
    isUnit_iff_ne_zero.mpr ((frameGram_det_ne_zero_iff a).2 hframe)
  have hc : anchorCombination A c = x - a 0 := by
    rw [combination_eq_matrix, ← show D = (frameMatrix a)ᵀ from rfl]
    unfold c
    simp [Matrix.mulVec_mulVec, Matrix.mul_nonsing_inv D hD]
  have hd : anchorCombination A d = y - a 0 := by
    rw [combination_eq_matrix, ← show D = (frameMatrix a)ᵀ from rfl]
    unfold d
    simp [Matrix.mulVec_mulVec, Matrix.mul_nonsing_inv D hD]
  have hcx := anchor_basis_recovery S A c hG (by simpa only [hc] using h0x)
    h0A (by simpa only [hc] using hAx) hAA
  have hdy := anchor_basis_recovery S A d hG (by simpa only [hd] using h0y)
    h0A (by simpa only [hd] using hAy) hAA
  rw [hc] at hcx
  rw [hd] at hdy
  have hgram : observedGram S A = observedGram signedInterval A := by
    ext i j
    simp only [observedGram, h0A, hAA, A]
  change decodeSignedPair (observedGram S A, feature S A (x - a 0), feature S A (y - a 0)) = _
  unfold decodeSignedPair
  dsimp only
  rw [hcx, hdy, hgram]
  simp only [Pi.sub_apply]
  rw [← anchor_signed_interval_formula A c d, hc, hd, signedInterval_translate]

private theorem continuousAt_sum_real {X ι : Type*} [TopologicalSpace X]
    (s : Finset ι) {x : X} {f : ι → X → ℝ}
    (hf : ∀ i ∈ s, ContinuousAt (f i) x) :
    ContinuousAt (fun y => ∑ i ∈ s, f i y) x := by
  exact tendsto_finset_sum s hf

/-- The signed decoder is continuous in the measured Gram matrix and the
two feature vectors wherever the matrix is invertible. -/
theorem decodeSignedPair_continuousAt
    (v : Matrix (Fin 4) (Fin 4) ℝ × (EventVector × EventVector)) (h : v.1.det ≠ 0) :
    ContinuousAt decodeSignedPair v := by
  let U := Matrix (Fin 4) (Fin 4) ℝ × (EventVector × EventVector)
  have hi : ContinuousAt (fun w : U => w.1⁻¹) v :=
    (continuousAt_matrix_inv v.1 (by
      simpa only [Ring.inverse_eq_inv'] using (continuousAt_inv₀ h))).comp
      continuous_fst.continuousAt
  have hEntry (i j : Fin 4) :
      ContinuousAt (fun w : U => w.1⁻¹ i j) v :=
    (continuous_apply_apply i j).continuousAt.comp hi
  have hu (i : Fin 4) :
      ContinuousAt (fun w : U => (w.1⁻¹.mulVec w.2.2 - w.1⁻¹.mulVec w.2.1) i) v := by
    simp only [Pi.sub_apply, Matrix.mulVec, dotProduct]
    apply ContinuousAt.sub
    · apply continuousAt_sum_real
      intro j _
      exact (hEntry i j).mul ((continuous_apply j).comp
        (continuous_snd.comp (continuous_snd : Continuous (Prod.snd : U → EventVector × EventVector)))).continuousAt
    · apply continuousAt_sum_real
      intro j _
      exact (hEntry i j).mul ((continuous_apply j).comp
        (continuous_fst.comp (continuous_snd : Continuous (Prod.snd : U → EventVector × EventVector)))).continuousAt
  unfold decodeSignedPair
  apply continuousAt_sum_real
  intro i _
  apply continuousAt_sum_real
  intro j _
  exact ((hu i).mul ((continuous_apply_apply i j).comp
    (continuous_fst : Continuous (Prod.fst : U → Matrix (Fin 4) (Fin 4) ℝ))).continuousAt).mul (hu j)

end Chronos.ContinuumCertificate

#print axioms Chronos.ContinuumCertificate.frameGram_factorization
#print axioms Chronos.ContinuumCertificate.frameGram_det
#print axioms Chronos.ContinuumCertificate.frameGram_det_ne_zero_iff
#print axioms Chronos.ContinuumCertificate.signedInterval_translate
#print axioms Chronos.ContinuumCertificate.decodeSignedPair_correct
#print axioms Chronos.ContinuumCertificate.decodeSignedPair_continuousAt
