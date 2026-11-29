import Mathlib.LinearAlgebra.Matrix.NonsingularInverse
import Mathlib.Algebra.BigOperators.Fin
import Mathlib.Data.Real.Basic
import Mathlib.Tactic.Ring
import Mathlib.Tactic.NormNum

open scoped Matrix
noncomputable section
namespace Chronos.ContinuumCertificate

abbrev EventVector := Fin 4 → ℝ

def lorentzPair (x y : EventVector) : ℝ :=
  x 0*y 0 - x 1*y 1 - x 2*y 2 - x 3*y 3

def signedInterval (x y : EventVector) : ℝ := lorentzPair (y-x) (y-x)

def feature (S : EventVector → EventVector → ℝ) (A : Fin 4 → EventVector)
    (x : EventVector) : EventVector :=
  fun i => (S 0 x + S 0 (A i) - S (A i) x)/2

def observedGram (S : EventVector → EventVector → ℝ) (A : Fin 4 → EventVector) :
    Matrix (Fin 4) (Fin 4) ℝ :=
  fun i j => (S 0 (A i) + S 0 (A j) - S (A i) (A j))/2

def anchorRows (A : Fin 4 → EventVector) : Matrix (Fin 4) (Fin 4) ℝ :=
  fun i j => if j = 0 then A i j else - A i j

theorem lorentz_polarization (u v : EventVector) :
    (signedInterval 0 u + signedInterval 0 v - signedInterval u v)/2 =
      lorentzPair u v := by
  simp only [signedInterval, lorentzPair, Pi.sub_apply, Pi.zero_apply, sub_zero]
  ring

theorem feature_eq_anchor_readback (A : Fin 4 → EventVector) (x : EventVector) :
    feature signedInterval A x = (anchorRows A).mulVec x := by
  funext i
  change (signedInterval 0 x + signedInterval 0 (A i) - signedInterval (A i) x)/2 = _
  rw [add_comm (signedInterval 0 x), lorentz_polarization]
  simp [anchorRows, Matrix.mulVec, dotProduct, Fin.sum_univ_four, lorentzPair]; ring

theorem observed_gram_eq_pairing (A : Fin 4 → EventVector) (i j : Fin 4) :
    observedGram signedInterval A i j = lorentzPair (A i) (A j) :=
  lorentz_polarization (A i) (A j)

/-- Nondegenerate anchor readback determines every event's displacement.
    Equality to the five observed anchor intervals is stated explicitly; no
    spacelike target-target interval is an input to the decoder. -/
theorem anchor_recover_displacement (S : EventVector → EventVector → ℝ)
    (A : Fin 4 → EventVector) (x : EventVector)
    (hdet : IsUnit (anchorRows A).det)
    (h0x : S 0 x = signedInterval 0 x)
    (h0A : ∀ i, S 0 (A i) = signedInterval 0 (A i))
    (hAx : ∀ i, S (A i) x = signedInterval (A i) x) :
    ((anchorRows A)⁻¹).mulVec (feature S A x) = x := by
  have hf : feature S A x = feature signedInterval A x := by
    funext i
    simp only [feature,h0x,h0A,hAx]
  rw [hf, feature_eq_anchor_readback, Matrix.mulVec_mulVec,
      Matrix.nonsing_inv_mul _ hdet, Matrix.one_mulVec]

/-- Exact inverse Gram computation in an anchor basis, once the relational
    feature identity b=G*c has been established. -/
theorem gram_coordinate_recovery (G : Matrix (Fin 4) (Fin 4) ℝ)
    (hdet : IsUnit G.det) (c b : EventVector) (hb : b = G.mulVec c) :
    (G⁻¹).mulVec b = c := by
  rw [hb, Matrix.mulVec_mulVec, Matrix.nonsing_inv_mul _ hdet, Matrix.one_mulVec]

/-- Coordinate uniqueness from the measured features, not a choice of inverse. -/
theorem gram_coordinate_unique (G : Matrix (Fin 4) (Fin 4) ℝ)
    (hdet : IsUnit G.det) (c d : EventVector) (h : G.mulVec c = G.mulVec d) : c = d := by
  calc
    c = (G⁻¹).mulVec (G.mulVec c) := (gram_coordinate_recovery G hdet c _ rfl).symm
    _ = (G⁻¹).mulVec (G.mulVec d) := congrArg (fun b => (G⁻¹).mulVec b) h
    _ = d := gram_coordinate_recovery G hdet d _ rfl

/-- Coefficients in the four-anchor displacement basis. -/
def anchorCombination (A : Fin 4 → EventVector) (c : EventVector) : EventVector :=
  fun j => ∑ i : Fin 4, c i * A i j

/-- Derive the feature equation from actual interval measurements, rather
    than supplying b=G*c as an unexplained assumption. -/
theorem anchor_feature_of_combination (A : Fin 4 → EventVector) (c : EventVector) :
    feature signedInterval A (anchorCombination A c) =
      (observedGram signedInterval A).mulVec c := by
  funext i
  change (signedInterval 0 (anchorCombination A c) + signedInterval 0 (A i) -
    signedInterval (A i) (anchorCombination A c))/2 = _
  rw [add_comm (signedInterval 0 (anchorCombination A c)), lorentz_polarization]
  simp only [Matrix.mulVec, dotProduct, observed_gram_eq_pairing,
    anchorCombination, lorentzPair, Fin.sum_univ_four]
  ring

/-- The exact Gram inverse recovers the anchor-basis coefficients from
    the intervals to the origin and the four other anchors. -/
theorem anchor_basis_recovery (S : EventVector → EventVector → ℝ)
    (A : Fin 4 → EventVector) (c : EventVector)
    (hdet : IsUnit (observedGram signedInterval A).det)
    (h0x : S 0 (anchorCombination A c) = signedInterval 0 (anchorCombination A c))
    (h0A : ∀ i, S 0 (A i) = signedInterval 0 (A i))
    (hAx : ∀ i, S (A i) (anchorCombination A c) =
       signedInterval (A i) (anchorCombination A c))
    (hAA : ∀ i j, S (A i) (A j) = signedInterval (A i) (A j)) :
    ((observedGram S A)⁻¹).mulVec (feature S A (anchorCombination A c)) = c := by
  have hG : observedGram S A = observedGram signedInterval A := by
    ext i j
    simp only [observedGram,h0A,hAA]
  have hf : feature S A (anchorCombination A c) =
      feature signedInterval A (anchorCombination A c) := by
    funext i
    simp only [feature,h0x,h0A,hAx]
  rw [hG,hf,anchor_feature_of_combination]
  exact gram_coordinate_recovery _ hdet c _ rfl

/-- The full signed squared interval, including spacelike pairs, is the
    quadratic form of the recovered coefficient displacement. -/
theorem anchor_signed_interval_formula (A : Fin 4 → EventVector) (c d : EventVector) :
    signedInterval (anchorCombination A c) (anchorCombination A d) =
      ∑ i : Fin 4, ∑ j : Fin 4,
        (d i-c i) * observedGram signedInterval A i j * (d j-c j) := by
  simp only [signedInterval, lorentzPair, Pi.sub_apply, anchorCombination,
    observed_gram_eq_pairing, Fin.sum_univ_four]
  ring

end Chronos.ContinuumCertificate

#print axioms Chronos.ContinuumCertificate.lorentz_polarization
#print axioms Chronos.ContinuumCertificate.feature_eq_anchor_readback
#print axioms Chronos.ContinuumCertificate.observed_gram_eq_pairing
#print axioms Chronos.ContinuumCertificate.anchor_recover_displacement
#print axioms Chronos.ContinuumCertificate.gram_coordinate_recovery
#print axioms Chronos.ContinuumCertificate.gram_coordinate_unique

#print axioms Chronos.ContinuumCertificate.anchor_feature_of_combination
#print axioms Chronos.ContinuumCertificate.anchor_basis_recovery
#print axioms Chronos.ContinuumCertificate.anchor_signed_interval_formula
