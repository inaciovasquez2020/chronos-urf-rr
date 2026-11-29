import MinkowskiAnchorSampling
import Mathlib.MeasureTheory.Measure.Lebesgue.EqHaar
import Mathlib.LinearAlgebra.AffineSpace.AffineSubspace.Defs

open Set MeasureTheory Filter
open scoped ENNReal Matrix

noncomputable section

namespace Chronos.ContinuumCertificate

def displacementMinor {d n : ℕ} (p : Fin d → ℝ) (coord : Fin n → Fin d)
    (a : Fin n → Fin d → ℝ) : Matrix (Fin n) (Fin n) ℝ :=
  fun i j => a i (coord j) - p (coord j)

private theorem displacementMinor_continuous {d n : ℕ} (coord : Fin n → Fin d) :
    Continuous (fun w : (Fin d → ℝ) × (Fin n → Fin d → ℝ) =>
      displacementMinor w.1 coord w.2) := by
  exact continuous_pi fun i => continuous_pi fun j =>
    ((continuous_apply_apply i (coord j)).comp continuous_snd).sub
      ((continuous_apply (coord j)).comp continuous_fst)

private theorem projectedFrame_fiber_ae {d n : ℕ} (ν : Measure (Fin d → ℝ))
    (hac : ν ≪ (volume : Measure (Fin d → ℝ))) (p : Fin d → ℝ)
    (coord : Fin (n + 1) → Fin d) (hcoord : Function.Injective coord)
    (tail : Fin n → Fin d → ℝ)
    (hminor : (displacementMinor p (coord ∘ Fin.succ) tail).det ≠ 0) :
    ∀ᵐ x ∂ν, (displacementMinor p coord ((0 : Fin (n + 1)).insertNth x tail)).det ≠ 0 := by
  let C (j : Fin (n + 1)) : ℝ :=
    (-1 : ℝ)^j.val * (displacementMinor p (coord ∘ j.succAbove) tail).det
  have hC : C 0 ≠ 0 := by simpa [C, Fin.succAbove_zero] using hminor
  let L : (Fin d → ℝ) →ₗ[ℝ] ℝ :=
    ∑ j : Fin (n + 1), C j • LinearMap.proj (coord j)
  have hL (x : Fin d → ℝ) : L x = ∑ j : Fin (n + 1), C j * x (coord j) := by
    simp [L, LinearMap.sum_apply, smul_eq_mul]
  have hdet (x : Fin d → ℝ) :
      (displacementMinor p coord ((0 : Fin (n + 1)).insertNth x tail)).det = L (x-p) := by
    rw [Matrix.det_succ_row_zero, hL]
    apply Finset.sum_congr rfl
    intro j _
    have hsub :
        (displacementMinor p coord ((0 : Fin (n + 1)).insertNth x tail)).submatrix
            Fin.succ j.succAbove = displacementMinor p (coord ∘ j.succAbove) tail := by
      ext i k
      simp only [displacementMinor, Matrix.submatrix_apply, Function.comp_apply,
        Fin.insertNth_zero', Fin.cons_succ]
    rw [hsub]
    simp [C, displacementMinor, Pi.sub_apply]
    ring
  have hLnonzero : L (Pi.single (coord 0) 1) ≠ 0 := by
    rw [hL, Finset.sum_eq_single_of_mem 0 (Finset.mem_univ _) (fun j _ hj => by
      have hij := fun hij => hj (hcoord hij)
      simp [Pi.single_eq_of_ne hij])]
    simpa using hC
  let A := AffineSubspace.mk' p L.ker
  have hA : A ≠ ⊤ := by
    intro hA'
    have ht : L.ker = ⊤ := by
      simpa only [A, AffineSubspace.direction_mk', AffineSubspace.direction_top] using
        congrArg AffineSubspace.direction hA'
    have hm : Pi.single (coord 0) 1 ∈ L.ker := by rw [ht]; trivial
    exact hLnonzero (LinearMap.mem_ker.mp hm)
  apply ae_iff.mpr
  apply hac
  refine measure_mono_null ?_ (Measure.addHaar_affineSubspace volume A hA)
  intro x hx
  change (x - p) ∈ L.ker
  rw [LinearMap.mem_ker, ← hdet]
  exact not_ne_iff.mp hx

/-- Conditional on any base point, absolutely continuous IID points have a
nonsingular displacement minor in any fixed list of distinct coordinates. -/
theorem iid_displacementMinor_ae {d : ℕ} (ν : Measure (Fin d → ℝ))
    [IsFiniteMeasure ν] (hac : ν ≪ (volume : Measure (Fin d → ℝ))) (p : Fin d → ℝ) :
    ∀ {n : ℕ} (coord : Fin n → Fin d), Function.Injective coord →
      ∀ᵐ a : Fin n → Fin d → ℝ ∂(Measure.pi fun _ : Fin n => ν),
        (displacementMinor p coord a).det ≠ 0 := by
  intro n
  induction n with
  | zero =>
    intro coord _
    exact ae_of_all _ (fun _ => by simp)
  | succ n ih =>
    intro coord hcoord
    let e := MeasurableEquiv.piFinSuccAbove (fun _ : Fin (n + 1) => Fin d → ℝ) 0
    let tailLaw := Measure.pi (fun _ : Fin n => ν)
    let P := Measure.pi (fun _ : Fin (n + 1) => ν)
    let q : (Fin d → ℝ) × (Fin n → Fin d → ℝ) → Prop :=
      fun w => (displacementMinor p coord (e.symm w)).det ≠ 0
    have hmeas : MeasurableSet {w | q w} := by
      have hd := ((displacementMinor_continuous coord).comp
        (by fun_prop : Continuous (fun a : Fin (n + 1) → Fin d → ℝ => (p, a)))).matrix_det
      exact ((isClosed_eq hd continuous_const).isOpen_compl.measurableSet).preimage e.symm.measurable
    have htail : ∀ᵐ a ∂tailLaw, ∀ᵐ x ∂ν, q (x,a) := by
      have h := ih (coord ∘ Fin.succ) (hcoord.comp (Fin.succ_injective n))
      filter_upwards [h] with a ha
      exact projectedFrame_fiber_ae ν hac p coord hcoord a ha
    have hj : ∀ᵐ w ∂ν.prod tailLaw, q w :=
      (Measure.ae_prod_iff_ae_ae hmeas).2 ((Measure.ae_ae_comm hmeas).2 htail)
    have he : MeasurePreserving e P (ν.prod tailLaw) :=
      measurePreserving_piFinSuccAbove (fun _ : Fin (n + 1) => ν) 0
    filter_upwards [he.quasiMeasurePreserving.ae hj] with a ha
    simpa [q, e.symm_apply_apply] using ha

theorem diamondProbability_absolutelyContinuous : diamondProbability ≪ (volume : Measure EventVector) := by
  intro A hA
  have hle : (volume : Measure EventVector).restrict flatDiamond A ≤ volume A :=
    Measure.restrict_le_self A
  have hzero : (volume : Measure EventVector).restrict flatDiamond A = 0 :=
    nonpos_iff_eq_zero.mp (hle.trans_eq hA)
  rw [diamondProbability, Measure.smul_apply, hzero, smul_zero]

/-- Almost every IID five-point frame from the actual normalized diamond
measure is affinely nondegenerate. -/
theorem diamondFrameLaw_ae_frameMatrix_det_ne_zero :
    ∀ᵐ a ∂diamondFrameLaw, (frameMatrix a).det ≠ 0 := by
  let μ := diamondProbability
  let V := Measure.pi (fun _ : Fin 4 => μ)
  let e := MeasurableEquiv.piFinSuccAbove (fun _ : Fin 5 => EventVector) 0
  have hset : MeasurableSet {w : EventVector × (Fin 4 → EventVector) |
      (displacementMinor w.1 id w.2).det ≠ 0} :=
    (isClosed_eq (displacementMinor_continuous (id : Fin 4 → Fin 4)).matrix_det
      continuous_const).isOpen_compl.measurableSet
  have hprod : ∀ᵐ w : EventVector × (Fin 4 → EventVector) ∂μ.prod V,
      (displacementMinor w.1 id w.2).det ≠ 0 :=
    (Measure.ae_prod_iff_ae_ae hset).2 (ae_of_all _ fun p =>
      iid_displacementMinor_ae μ diamondProbability_absolutelyContinuous p id fun _ _ h => h)
  have he : MeasurePreserving e diamondFrameLaw (μ.prod V) :=
    measurePreserving_piFinSuccAbove (fun _ : Fin 5 => μ) 0
  filter_upwards [he.quasiMeasurePreserving.ae hprod] with a ha
  exact ha

end Chronos.ContinuumCertificate

#print axioms Chronos.ContinuumCertificate.iid_displacementMinor_ae
#print axioms Chronos.ContinuumCertificate.diamondProbability_absolutelyContinuous
#print axioms Chronos.ContinuumCertificate.diamondFrameLaw_ae_frameMatrix_det_ne_zero
