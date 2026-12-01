import Mathlib.Data.Fintype.Option
import Mathlib.Data.Fintype.Basic
import Mathlib.Data.Fintype.Card
import Mathlib.Algebra.BigOperators.Ring.Finset
import Mathlib.Tactic.Ring
import Mathlib.Data.Real.Archimedean
import Mathlib.Tactic.Linarith
import Mathlib.Tactic.NormNum

namespace Chronos.GrowthRigidity

noncomputable section

set_option maxHeartbeats 400000

/-- Extract the local diamond obstruction from
the antichain and chain probability tables. -/
theorem diamondConstraint
    (p s ex c0 c1 c2 : ℝ)
    (hA : ex + s = p)
    (hC : c1 + c2 = p)
    (hNorm : c0 + c1 + c2 = 1)
    (hDiamond : (1-p)*ex = p*c0) :
    (1-p)*s = 0 := by
  have hx : ex = p-s := by
    linarith only [hA]
  have hc : c0 = 1-p := by
    linarith only [hC, hNorm]
  rw [hx, hc] at hDiamond
  nlinarith only [hDiamond]

/-- Positive empty and double-selection probabilities
are incompatible with the exact diamond constraint. -/
theorem fullSupportImpossible
    (p s : ℝ)
    (hp : p < 1)
    (hs : 0 < s) :
    (1-p)*s ≠ 0 := by
  exact ne_of_gt (mul_pos (sub_pos.mpr hp) hs)

/-- A probability atom records a weight and an
integer-valued selected population. -/
abbrev Atom := ℝ × ℕ

def mass : List Atom → ℝ
  | [] => 0
  | a :: xs => a.1 + mass xs

def firstMoment : List Atom → ℝ
  | [] => 0
  | a :: xs =>
      a.1 * (a.2 : ℝ) + firstMoment xs

def secondMoment : List Atom → ℝ
  | [] => 0
  | a :: xs =>
      a.1 * (a.2 : ℝ)^2 + secondMoment xs

/-- Nonnegative weighted centered square,
proved directly by induction over probability atoms. -/
theorem centeredMoment_nonneg
    (c : ℝ) (xs : List Atom) :
    (∀ a ∈ xs, 0 ≤ a.1) →
    0 ≤ secondMoment xs -
      2*c*firstMoment xs + c^2*mass xs := by
  induction xs with
  | nil =>
    intro _
    simp [mass, firstMoment, secondMoment]
  | cons a xs ih =>
    intro h
    have hw : 0 ≤ a.1 := h a (by simp)
    have ht : ∀ z ∈ xs, 0 ≤ z.1 := by
      intro z hz
      exact h z (by simp [hz])
    have htail := ih ht
    have hhead :=
      mul_nonneg hw (sq_nonneg ((a.2 : ℝ)-c))
    simp only [mass, firstMoment, secondMoment]
    nlinarith only [htail, hhead]

/-- Explicit finite probability distribution
with exchangeable antichain moment identities. -/
def MomentLaw (n : ℕ) (p s : ℝ) : Prop :=
  ∃ xs : List Atom,
    (∀ a ∈ xs, 0 ≤ a.1) ∧
    mass xs = 1 ∧
    firstMoment xs = (n : ℝ)*p ∧
    secondMoment xs =
      (n : ℝ)*p + (n : ℝ)*((n : ℝ)-1)*s

/-- Exact finite-population bound derived
from nonnegative weighted variance. -/
theorem finiteAntichainBound
    (n : ℕ) (p s : ℝ)
    (hn : 0 < n)
    (hLaw : MomentLaw n p s) :
    (n : ℝ)*(p^2-s) ≤ p-s := by
  obtain ⟨xs, hw, hm, hf, hq⟩ := hLaw
  have hv :=
    centeredMoment_nonneg ((n : ℝ)*p) xs hw
  rw [hm, hf, hq] at hv
  have hnR : (0 : ℝ) < (n : ℝ) :=
    Nat.cast_pos.mpr hn
  apply le_of_not_gt
  intro hb
  have hpositive :=
    mul_pos hnR (sub_pos.mpr hb)
  nlinarith only [hv, hpositive]

/-- Arbitrarily large antichain populations
force the pair inclusion probability above p squared. -/
theorem antichainPairLower
    (p s : ℝ)
    (laws : ∀ n : ℕ, MomentLaw n p s) :
    p^2 ≤ s := by
  apply le_of_not_gt
  intro h
  have hd : 0 < p^2-s := sub_pos.mpr h
  obtain ⟨n, hn⟩ :=
    exists_nat_gt (max 0 ((p-s)/(p^2-s)))
  have hnR : (0 : ℝ) < (n : ℝ) :=
    lt_of_le_of_lt (le_max_left _ _) hn
  have hnNat : 0 < n :=
    Nat.cast_pos.mp hnR
  have hratio : (p-s)/(p^2-s) < (n : ℝ) :=
    lt_of_le_of_lt (le_max_right _ _) hn
  have hstrict : p-s < (n : ℝ)*(p^2-s) :=
    (div_lt_iff₀ hd).mp hratio
  exact (not_lt_of_ge
    (finiteAntichainBound n p s hnNat (laws n)))
      hstrict

/-- Quantitative minimum covariance defect. -/
theorem covarianceDefectLower
    (p s : ℝ)
    (hp : p ≤ 1)
    (laws : ∀ n : ℕ, MomentLaw n p s) :
    p^2*(1-p) ≤ (1-p)*s := by
  calc
    p^2*(1-p) = (1-p)*p^2 := mul_comm _ _
    _ ≤ (1-p)*s :=
      mul_le_mul_of_nonneg_left
        (antichainPairLower p s laws)
        (sub_nonneg.mpr hp)

/-- The root-selection dichotomy follows from
the actual local probability-table equations
and the unrestricted family of finite moment laws. -/
theorem rootDichotomy
    (p s ex c0 c1 c2 : ℝ)
    (hA : ex + s = p)
    (hC : c1 + c2 = p)
    (hNorm : c0 + c1 + c2 = 1)
    (hDiamond : (1-p)*ex = p*c0)
    (laws : ∀ n : ℕ, MomentLaw n p s) :
    p = 0 ∨ p = 1 := by
  have hzero :=
    diamondConstraint p s ex c0 c1 c2
      hA hC hNorm hDiamond
  rcases mul_eq_zero.mp hzero with hp | hs
  · exact Or.inr (by linarith only [hp])
  · left
    have hlower := antichainPairLower p s laws
    rw [hs] at hlower
    have hsq : p*p = 0 := by
      apply le_antisymm
      · simpa [pow_two] using hlower
      · exact mul_self_nonneg p
    rcases mul_eq_zero.mp hsq with h | h
    · exact h
    · exact h

#print axioms diamondConstraint
#print axioms fullSupportImpossible
#print axioms centeredMoment_nonneg
#print axioms finiteAntichainBound
#print axioms antichainPairLower
#print axioms covarianceDefectLower
#print axioms rootDichotomy

end

end Chronos.GrowthRigidity

namespace Chronos.KernelBridge

open scoped BigOperators

noncomputable section

set_option maxHeartbeats 400000

/-- Finite probability distributions represented
by weighted Boolean configurations. -/
abbrev Weighted (α : Type) :=
  List (ℝ × (α → Bool))

def expectation {Ω : Type} :
    List (ℝ × Ω) → (Ω → ℝ) → ℝ
  | [], _ => 0
  | a :: xs, f =>
      a.1 * f a.2 + expectation xs f

def bit (b : Bool) : ℝ :=
  if b = true then 1 else 0

private theorem bit_square (b : Bool) :
    bit b * bit b = bit b := by
  cases b <;> norm_num [bit]

private theorem bit_le_one (b : Bool) :
    bit b ≤ 1 := by
  cases b <;> norm_num [bit]

/-- Expectation commutes with finite sums. -/
private theorem expectation_sum
    {Ω ι : Type}
    (xs : List (ℝ × Ω))
    (S : Finset ι)
    (f : ι → Ω → ℝ) :
    expectation xs (fun w => ∑ i ∈ S, f i w) =
      ∑ i ∈ S, expectation xs (f i) := by
  induction xs with
  | nil =>
    simp [expectation]
  | cons a xs ih =>
    simp only [
      expectation, ih,
      Finset.mul_sum, Finset.sum_add_distrib]

private theorem expectation_mono
    {Ω : Type}
    (xs : List (ℝ × Ω))
    (hw : ∀ a ∈ xs, 0 ≤ a.1)
    (f g : Ω → ℝ)
    (hfg : ∀ w, f w ≤ g w) :
    expectation xs f ≤ expectation xs g := by
  induction xs with
  | nil =>
    simp [expectation]
  | cons a xs ih =>
    have ha : 0 ≤ a.1 := hw a (by simp)
    have ht : ∀ z ∈ xs, 0 ≤ z.1 := by
      intro z hz
      exact hw z (by simp [hz])
    exact add_le_add
      (mul_le_mul_of_nonneg_left (hfg a.2) ha)
      (ih ht)

def population {n : ℕ}
    (w : Fin n → Bool) : ℕ :=
  (Finset.univ.filter
    (fun i => w i = true)).card

private theorem population_eq_sum
    {n : ℕ} (w : Fin n → Bool) :
    (population w : ℝ) =
      ∑ i : Fin n, bit (w i) := by
  exact
    (Finset.sum_boole
      (R := ℝ)
      (fun i : Fin n => w i = true)
      Finset.univ).symm

def populationAtoms {n : ℕ}
    (xs : Weighted (Fin n)) :
    List GrowthRigidity.Atom :=
  xs.map (fun a => (a.1, population a.2))

private theorem populationAtoms_mass
    {n : ℕ} (xs : Weighted (Fin n)) :
    GrowthRigidity.mass (populationAtoms xs) =
      expectation xs (fun _ => 1) := by
  induction xs with
  | nil => rfl
  | cons a xs ih =>
    change
      a.1 + GrowthRigidity.mass (populationAtoms xs) =
        a.1 * 1 + expectation xs (fun _ => 1)
    rw [ih, mul_one]

private theorem populationAtoms_first
    {n : ℕ} (xs : Weighted (Fin n)) :
    GrowthRigidity.firstMoment (populationAtoms xs) =
      expectation xs (fun w => (population w : ℝ)) := by
  induction xs with
  | nil => rfl
  | cons a xs ih =>
    change
      a.1 * (population a.2 : ℝ) +
        GrowthRigidity.firstMoment (populationAtoms xs) =
      a.1 * (population a.2 : ℝ) +
        expectation xs (fun w => (population w : ℝ))
    rw [ih]

private theorem populationAtoms_second
    {n : ℕ} (xs : Weighted (Fin n)) :
    GrowthRigidity.secondMoment (populationAtoms xs) =
      expectation xs
        (fun w => (population w : ℝ)^2) := by
  induction xs with
  | nil => rfl
  | cons a xs ih =>
    change
      a.1 * (population a.2 : ℝ)^2 +
        GrowthRigidity.secondMoment (populationAtoms xs) =
      a.1 * (population a.2 : ℝ)^2 +
        expectation xs
          (fun w => (population w : ℝ)^2)
    rw [ih]

/-- Convert actual finite configuration probabilities
and their coordinate marginals into the previously
verified moment-law representation. -/
theorem momentsOfMarginals
    (n : ℕ) (p s : ℝ)
    (xs : Weighted (Fin n))
    (hw : ∀ a ∈ xs, 0 ≤ a.1)
    (hm : expectation xs (fun _ => 1) = 1)
    (hsingle : ∀ i : Fin n,
      expectation xs (fun w => bit (w i)) = p)
    (hpair : ∀ i j : Fin n, i ≠ j →
      expectation xs
        (fun w => bit (w i) * bit (w j)) = s) :
    GrowthRigidity.MomentLaw n p s := by
  refine ⟨populationAtoms xs, ?_, ?_, ?_, ?_⟩
  · intro a ha
    change a ∈ xs.map
      (fun z => (z.1, population z.2)) at ha
    obtain ⟨z, hz, rfl⟩ := List.mem_map.mp ha
    exact hw z hz
  · rw [populationAtoms_mass, hm]
  · rw [populationAtoms_first]
    have hf :
        (fun w : Fin n → Bool => (population w : ℝ)) =
        (fun w => ∑ i : Fin n, bit (w i)) := by
      funext w
      exact population_eq_sum w
    rw [hf]
    calc
      _ = ∑ i : Fin n,
          expectation xs (fun w => bit (w i)) :=
        expectation_sum xs Finset.univ
          (fun i w => bit (w i))
      _ = (n : ℝ)*p := by
        simp [hsingle, nsmul_eq_mul]
  · rw [populationAtoms_second]
    have hf :
        (fun w : Fin n → Bool => (population w : ℝ)^2) =
        (fun w => ∑ i : Fin n, ∑ j : Fin n,
          bit (w i) * bit (w j)) := by
      funext w
      rw [population_eq_sum, pow_two, Finset.sum_mul_sum]
    rw [hf]
    calc
      _ = ∑ i : Fin n, expectation xs
          (fun w => ∑ j : Fin n,
            bit (w i) * bit (w j)) :=
        expectation_sum xs Finset.univ
          (fun i w => ∑ j : Fin n,
            bit (w i) * bit (w j))
      _ = ∑ i : Fin n, ∑ j : Fin n,
          expectation xs
            (fun w => bit (w i) * bit (w j)) := by
        apply Finset.sum_congr rfl
        intro i hi
        exact expectation_sum xs Finset.univ
          (fun j w => bit (w i) * bit (w j))
      _ = ∑ i : Fin n, ∑ j : Fin n,
          (if j = i then p else s) := by
        apply Finset.sum_congr rfl
        intro i hi
        apply Finset.sum_congr rfl
        intro j hj
        by_cases h : j = i
        · subst j
          rw [if_pos rfl]
          have he :
              (fun w : Fin n → Bool =>
                bit (w i) * bit (w i)) =
              (fun w => bit (w i)) := by
            funext w
            exact bit_square (w i)
          rw [he, hsingle]
        · rw [if_neg h]
          exact hpair i j (Ne.symm h)
      _ = (n : ℝ)*p +
          (n : ℝ)*((n : ℝ)-1)*s := by
        have row (i : Fin n) :
            (∑ j : Fin n, if j = i then p else s) =
              (n : ℝ)*s + (p-s) := by
          calc
            _ = ∑ j : Fin n,
                (s + if j = i then p-s else 0) := by
              apply Finset.sum_congr rfl
              intro j hj
              by_cases h : j = i
              · simp only [if_pos h]
                ring
              · simp [h]
            _ = _ := by
              simp [Finset.sum_add_distrib, nsmul_eq_mul]
        simp_rw [row]
        simp only [
          Finset.sum_const,
          Finset.card_univ,
          Fintype.card_fin,
          nsmul_eq_mul]
        ring

/-- Explicit partial-order axioms for a relation.
This avoids imposing any embedding geometry. -/
def IsPosetRelation {α : Type}
    (R : α → α → Prop) : Prop :=
  (∀ x, R x x) ∧
  (∀ x y, R x y → R y x → x = y) ∧
  (∀ x y z, R x y → R y z → R x z)

/-- Order-preserving and reflecting injection
whose image is downward closed. -/
def IsDownsetEmbedding {α β : Type}
    (R : α → α → Prop)
    (S : β → β → Prop)
    (e : α → β) : Prop :=
  Function.Injective e ∧
  (∀ x y, R x y ↔ S (e x) (e y)) ∧
  (∀ z x, S z (e x) → ∃ y, e y = z)

def eqOrder (α : Type) : α → α → Prop :=
  fun x y => x = y

private theorem eqOrder_valid (α : Type) :
    IsPosetRelation (eqOrder α) := by
  refine ⟨?_, ?_, ?_⟩
  · intro x
    rfl
  · intro x y hxy _
    exact hxy
  · intro x y z hxy hyz
    exact hxy.trans hyz

private theorem antichain_embedding
    {α β : Type}
    (e : α → β)
    (he : Function.Injective e) :
    IsDownsetEmbedding (eqOrder α) (eqOrder β) e := by
  refine ⟨he, ?_, ?_⟩
  · intro x y
    change x = y ↔ e x = e y
    exact ⟨congrArg e, fun h => he h⟩
  · intro z x hz
    exact ⟨x, hz.symm⟩

/-- Classical finite precursor kernel.

Only nonnegative, normalized distributions supported
on order ideals are admitted.

Projectivity is exact equality of all real-valued
test expectations under downward-closed restriction.

These are hypotheses defining the model class,
not conclusions about physical dynamics. -/
structure PrecursorKernel where
  law : (α : Type) → (α → α → Prop) → Weighted α

  nonnegative :
    ∀ (α : Type) [Fintype α]
      (R : α → α → Prop),
      IsPosetRelation R →
      ∀ a ∈ law α R, 0 ≤ a.1

  normalized :
    ∀ (α : Type) [Fintype α]
      (R : α → α → Prop),
      IsPosetRelation R →
      expectation (law α R) (fun _ => 1) = 1

  idealSupport :
    ∀ (α : Type) [Fintype α]
      (R : α → α → Prop),
      IsPosetRelation R →
      ∀ a ∈ law α R, 0 < a.1 →
      ∀ x y, R x y →
        a.2 y = true → a.2 x = true

  projectivity :
    ∀ (α β : Type) [Fintype α] [Fintype β]
      (R : α → α → Prop)
      (S : β → β → Prop)
      (e : α → β),
      IsPosetRelation R →
      IsPosetRelation S →
      IsDownsetEmbedding R S e →
      ∀ f : (α → Bool) → ℝ,
        expectation (law β S)
          (fun w => f (w ∘ e)) =
        expectation (law α R) f

def singletonRate (K : PrecursorKernel) : ℝ :=
  expectation (K.law Unit (eqOrder Unit))
    (fun w => bit (w ()))

def pairRate (K : PrecursorKernel) : ℝ :=
  expectation (K.law Bool (eqOrder Bool))
    (fun w => bit (w false) * bit (w true))

/-- Every antichain coordinate has the same inclusion
probability, derived from actual restriction. -/
theorem singletonMarginal
    (K : PrecursorKernel)
    (n : ℕ) (i : Fin n) :
    expectation
      (K.law (Fin n) (eqOrder (Fin n)))
      (fun w => bit (w i)) =
      singletonRate K := by
  let e : Unit → Fin n := fun _ => i
  have he : Function.Injective e := by
    intro x y _
    cases x
    cases y
    rfl
  exact K.projectivity
    Unit (Fin n)
    (eqOrder Unit) (eqOrder (Fin n))
    e
    (eqOrder_valid Unit)
    (eqOrder_valid (Fin n))
    (antichain_embedding e he)
    (fun w => bit (w ()))

/-- Every ordered pair of distinct antichain coordinates
has the same joint inclusion probability. -/
theorem pairMarginal
    (K : PrecursorKernel)
    (n : ℕ) (i j : Fin n)
    (hij : i ≠ j) :
    expectation
      (K.law (Fin n) (eqOrder (Fin n)))
      (fun w => bit (w i) * bit (w j)) =
      pairRate K := by
  let e : Bool → Fin n :=
    fun b => if b = true then j else i
  have he : Function.Injective e := by
    intro a b hab
    cases a <;> cases b
    · rfl
    · exact False.elim
        (hij (by simpa [e] using hab))
    · exact False.elim
        (hij (by simpa [e] using hab.symm))
    · rfl
  exact K.projectivity
    Bool (Fin n)
    (eqOrder Bool) (eqOrder (Fin n))
    e
    (eqOrder_valid Bool)
    (eqOrder_valid (Fin n))
    (antichain_embedding e he)
    (fun w => bit (w false) * bit (w true))

/-- The moment laws are now consequences of actual
finite precursor distributions and projectivity. -/
theorem kernelMomentLaw
    (K : PrecursorKernel) (n : ℕ) :
    GrowthRigidity.MomentLaw n
      (singletonRate K) (pairRate K) := by
  exact momentsOfMarginals
    n (singletonRate K) (pairRate K)
    (K.law (Fin n) (eqOrder (Fin n)))
    (K.nonnegative
      (Fin n) (eqOrder (Fin n))
      (eqOrder_valid (Fin n)))
    (K.normalized
      (Fin n) (eqOrder (Fin n))
      (eqOrder_valid (Fin n)))
    (singletonMarginal K n)
    (pairMarginal K n)

/-- Quantitative obstruction derived from the actual
projective probability kernel, without assuming
either antichain moments or p ≤ 1 separately. -/
theorem kernelCovarianceDefectLower
    (K : PrecursorKernel) :
    (singletonRate K)^2*(1-singletonRate K) ≤
      (1-singletonRate K)*pairRate K := by
  have hp : singletonRate K ≤ 1 := by
    unfold singletonRate
    calc
      _ ≤ expectation
          (K.law Unit (eqOrder Unit))
          (fun _ => 1) :=
        expectation_mono _
          (K.nonnegative
            Unit (eqOrder Unit) (eqOrder_valid Unit))
          _ _
          (fun w => bit_le_one (w ()))
      _ = 1 :=
        K.normalized
          Unit (eqOrder Unit) (eqOrder_valid Unit)
  exact GrowthRigidity.covarianceDefectLower
    (singletonRate K) (pairRate K) hp
    (kernelMomentLaw K)

#print axioms momentsOfMarginals
#print axioms singletonMarginal
#print axioms pairMarginal
#print axioms kernelMomentLaw
#print axioms kernelCovarianceDefectLower

end

end Chronos.KernelBridge

namespace Chronos.KernelBridge

noncomputable section

set_option maxHeartbeats 400000

/-- Indicator of an exact configuration outcome. -/
def outcome {α : Type}
    (w A : α → Bool) : ℝ := by
  classical
  exact if w = A then 1 else 0

/-- Actual probability of an exact precursor. -/
def transition
    (K : PrecursorKernel)
    {α : Type}
    (R : α → α → Prop)
    (A : α → Bool) : ℝ :=
  expectation (K.law α R)
    (fun w => outcome w A)

/-- A one-event extension with an explicitly
specified precursor and downward-closed old domain. -/
def IsBirthExtension
    {α β : Type}
    (R : α → α → Prop)
    (S : β → β → Prop)
    (e : α → β)
    (v : β)
    (A : α → Bool) : Prop :=
  IsDownsetEmbedding R S e ∧
  (∀ x, e x ≠ v) ∧
  (∀ y, y = v ∨ ∃ x, e x = y) ∧
  (∀ x, S (e x) v ↔ A x = true)

/-- A precursor lifted to an extended domain,
excluding the newly born distinction. -/
def IsLift
    {α β : Type}
    (e : α → β)
    (v : β)
    (A : α → Bool)
    (B : β → Bool) : Prop :=
  (∀ x, B (e x) = A x) ∧ B v = false

/-- Local covariance under interchange of two
incomparable births, defined using exact transitions
and actual finite poset extensions. -/
def LocalDiamondCovariant
    (K : PrecursorKernel) : Prop :=
  ∀ (α β : Type) [Fintype α] [Fintype β]
    (R : α → α → Prop)
    (S T : β → β → Prop)
    (e : α → β)
    (v : β)
    (A B : α → Bool)
    (A' B' : β → Bool),
    IsPosetRelation R →
    IsPosetRelation S →
    IsPosetRelation T →
    IsBirthExtension R S e v A →
    IsBirthExtension R T e v B →
    IsLift e v A A' →
    IsLift e v B B' →
    transition K R A * transition K S B' =
      transition K R B * transition K T A'

private theorem expectation_add_local
    {Ω : Type}
    (xs : List (ℝ × Ω))
    (f g : Ω → ℝ) :
    expectation xs (fun w => f w + g w) =
      expectation xs f + expectation xs g := by
  induction xs with
  | nil =>
    simp [expectation]
  | cons a xs ih =>
    simp only [expectation, ih]
    ring

/-- Expectations agree when observables agree
on every positive-weight configuration. -/
private theorem expectation_support_congr
    {Ω : Type}
    (xs : List (ℝ × Ω))
    (f g : Ω → ℝ) :
    (∀ a ∈ xs, 0 ≤ a.1) →
    (∀ a ∈ xs, 0 < a.1 → f a.2 = g a.2) →
    expectation xs f = expectation xs g := by
  induction xs with
  | nil =>
    intro _ _
    rfl
  | cons a xs ih =>
    intro hw hfg
    have ht : ∀ z ∈ xs, 0 ≤ z.1 := by
      intro z hz
      exact hw z (by simp [hz])
    have hg :
        ∀ z ∈ xs, 0 < z.1 → f z.2 = g z.2 := by
      intro z hz hp
      exact hfg z (by simp [hz]) hp
    simp only [expectation]
    rw [ih ht hg]
    by_cases hz : a.1 = 0
    · simp [hz]
    · have hp : 0 < a.1 :=
        lt_of_le_of_ne (hw a (by simp)) (Ne.symm hz)
      rw [hfg a (by simp) hp]

private def pairConfig (a b : Bool) : Bool → Bool
  | false => a
  | true => b

private theorem outcome_unit
    (w : Unit → Bool) (b : Bool) :
    outcome w (fun _ => b) =
      (if w () = b then 1 else 0) := by
  classical
  have h : w = (fun _ => b) ↔ w () = b := by
    constructor
    · intro he
      exact congrFun he ()
    · intro he
      funext x
      cases x
      exact he
  simp only [outcome, h]

private theorem outcome_pair
    (w : Bool → Bool) (a b : Bool) :
    outcome w (pairConfig a b) =
      (if w false = a ∧ w true = b
       then 1 else 0) := by
  classical
  have h :
      w = pairConfig a b ↔
        w false = a ∧ w true = b := by
    constructor
    · intro he
      exact ⟨congrFun he false, congrFun he true⟩
    · intro he
      funext x
      cases x
      · exact he.1
      · exact he.2
  simp only [outcome, h]

/-- Two-element chain with false as its bottom. -/
def chainOrder (x y : Bool) : Prop :=
  x = false ∨ y = true

private theorem chainOrder_valid :
    IsPosetRelation chainOrder := by
  refine ⟨?_, ?_, ?_⟩
  · intro x
    cases x <;> simp [chainOrder]
  · intro x y hxy hyx
    cases x <;> cases y <;> simp_all [chainOrder]
  · intro x y z hxy hyz
    cases x <;> cases y <;> cases z <;>
      simp_all [chainOrder]

private def bottomEmbed : Unit → Bool :=
  fun _ => false

private theorem bottomInjective :
    Function.Injective bottomEmbed := by
  intro x y _
  cases x
  cases y
  rfl

private theorem bottom_chain_embedding :
    IsDownsetEmbedding
      (eqOrder Unit) chainOrder bottomEmbed := by
  refine ⟨bottomInjective, ?_, ?_⟩
  · intro x y
    cases x
    cases y
    simp [eqOrder, chainOrder, bottomEmbed]
  · intro z x hz
    have hz' : z = false := by
      simpa [chainOrder, bottomEmbed] using hz
    exact ⟨(), hz'.symm⟩

/-- Singleton extended by an independent birth. -/
private theorem birthEmpty :
    IsBirthExtension
      (eqOrder Unit)
      (eqOrder Bool)
      bottomEmbed true
      (fun _ => false) := by
  refine ⟨antichain_embedding
    bottomEmbed bottomInjective, ?_, ?_, ?_⟩
  · intro x
    simp [bottomEmbed]
  · intro y
    cases y
    · exact Or.inr ⟨(), rfl⟩
    · exact Or.inl rfl
  · intro x
    simp [eqOrder, bottomEmbed]

/-- Singleton extended by a dependent birth. -/
private theorem birthFull :
    IsBirthExtension
      (eqOrder Unit)
      chainOrder
      bottomEmbed true
      (fun _ => true) := by
  refine ⟨bottom_chain_embedding, ?_, ?_, ?_⟩
  · intro x
    simp [bottomEmbed]
  · intro y
    cases y
    · exact Or.inr ⟨(), rfl⟩
    · exact Or.inl rfl
  · intro x
    simp [chainOrder, bottomEmbed]

private theorem unitFull
    (K : PrecursorKernel) :
    transition K (eqOrder Unit) (fun _ => true) =
      singletonRate K := by
  unfold transition singletonRate
  apply congrArg
    (expectation (K.law Unit (eqOrder Unit)))
  funext w
  rw [outcome_unit]
  cases h : w () <;> norm_num [h, bit]

private theorem unitEmpty
    (K : PrecursorKernel) :
    transition K (eqOrder Unit) (fun _ => false) =
      1 - singletonRate K := by
  have h :
      transition K (eqOrder Unit) (fun _ => false) +
        singletonRate K =
      expectation
        (K.law Unit (eqOrder Unit))
        (fun _ => 1) := by
    unfold transition singletonRate
    rw [← expectation_add_local]
    apply congrArg
      (expectation (K.law Unit (eqOrder Unit)))
    funext w
    rw [outcome_unit]
    cases hw : w () <;> norm_num [hw, bit]
  rw [K.normalized
    Unit (eqOrder Unit) (eqOrder_valid Unit)] at h
  linarith only [h]

/-- Pair probability table obtained from actual
antichain restriction, with no independence premise. -/
private theorem antichainExclusive
    (K : PrecursorKernel) :
    transition K (eqOrder Bool)
      (pairConfig true false) +
      pairRate K = singletonRate K := by
  have hm :
      expectation (K.law Bool (eqOrder Bool))
        (fun w => bit (w false)) =
      singletonRate K :=
    K.projectivity
      Unit Bool
      (eqOrder Unit) (eqOrder Bool)
      bottomEmbed
      (eqOrder_valid Unit) (eqOrder_valid Bool)
      (antichain_embedding bottomEmbed bottomInjective)
      (fun w => bit (w ()))
  unfold transition pairRate
  rw [← hm, ← expectation_add_local]
  apply congrArg
    (expectation (K.law Bool (eqOrder Bool)))
  funext w
  rw [outcome_pair]
  cases h0 : w false <;> cases h1 : w true <;>
    norm_num [h0, h1, bit]

/-- Empty-chain probability derived using
the actual downward-closed support condition. -/
private theorem chainEmpty
    (K : PrecursorKernel) :
    transition K chainOrder
      (pairConfig false false) =
      1 - singletonRate K := by
  have hm :
      expectation (K.law Bool chainOrder)
        (fun w => bit (w false)) =
      singletonRate K :=
    K.projectivity
      Unit Bool
      (eqOrder Unit) chainOrder
      bottomEmbed
      (eqOrder_valid Unit) chainOrder_valid
      bottom_chain_embedding
      (fun w => bit (w ()))
  have he :
      transition K chainOrder
        (pairConfig false false) +
      expectation (K.law Bool chainOrder)
        (fun w => bit (w false)) =
      expectation (K.law Bool chainOrder)
        (fun _ => 1) := by
    unfold transition
    rw [← expectation_add_local]
    apply expectation_support_congr
    · exact K.nonnegative
        Bool chainOrder chainOrder_valid
    · intro a ha hp
      rw [outcome_pair]
      have hh :
          a.2 true = true → a.2 false = true :=
        K.idealSupport
          Bool chainOrder chainOrder_valid
          a ha hp false true (by simp [chainOrder])
      cases h0 : a.2 false <;>
        cases h1 : a.2 true
      · norm_num [h0, h1, bit]
      · have hf := hh h1
        simp [h0] at hf
      · norm_num [h0, h1, bit]
      · norm_num [h0, h1, bit]
  rw [hm, K.normalized
    Bool chainOrder chainOrder_valid] at he
  linarith only [he]

/-- Difference between the probabilities of
the two actual birth histories of the same
three-event partial order. -/
def localDiamondDefect
    (K : PrecursorKernel) : ℝ :=
  transition K (eqOrder Unit) (fun _ => true) *
    transition K chainOrder
      (pairConfig false false) -
  transition K (eqOrder Unit) (fun _ => false) *
    transition K (eqOrder Bool)
      (pairConfig true false)

/-- Exact covariance defect derived from the kernel,
rather than assumed probability-table equations. -/
theorem localDiamondDefectExact
    (K : PrecursorKernel) :
    localDiamondDefect K =
      (1 - singletonRate K) * pairRate K := by
  have he := antichainExclusive K
  have hx :
      transition K (eqOrder Bool)
        (pairConfig true false) =
      singletonRate K - pairRate K := by
    linarith only [he]
  unfold localDiamondDefect
  rw [unitFull, chainEmpty, unitEmpty, hx]
  ring

/-- Actual local covariance forces the defect to zero. -/
theorem kernelDiamondConstraint
    (K : PrecursorKernel)
    (hCov : LocalDiamondCovariant K) :
    (1 - singletonRate K) * pairRate K = 0 := by
  have hA :
      IsLift bottomEmbed true
        (fun _ => false)
        (pairConfig false false) :=
    ⟨fun _ => rfl, rfl⟩
  have hB :
      IsLift bottomEmbed true
        (fun _ => true)
        (pairConfig true false) :=
    ⟨fun _ => rfl, rfl⟩
  have hd :=
    hCov Unit Bool
      (eqOrder Unit)
      (eqOrder Bool) chainOrder
      bottomEmbed true
      (fun _ => false)
      (fun _ => true)
      (pairConfig false false)
      (pairConfig true false)
      (eqOrder_valid Unit)
      (eqOrder_valid Bool)
      chainOrder_valid
      birthEmpty birthFull hA hB
  have hz : localDiamondDefect K = 0 := by
    unfold localDiamondDefect
    linarith only [hd]
  rw [localDiamondDefectExact] at hz
  exact hz

/-- Root-selection rigidity from the actual
projective precursor kernel and local covariance. -/
theorem kernelRootDichotomy
    (K : PrecursorKernel)
    (hCov : LocalDiamondCovariant K) :
    singletonRate K = 0 ∨ singletonRate K = 1 := by
  have hz := kernelDiamondConstraint K hCov
  rcases mul_eq_zero.mp hz with hp | hs
  · exact Or.inr (by linarith only [hp])
  · left
    have hlower :=
      GrowthRigidity.antichainPairLower
        (singletonRate K) (pairRate K)
        (kernelMomentLaw K)
    rw [hs] at hlower
    have hsq :
        singletonRate K * singletonRate K = 0 := by
      apply le_antisymm
      · simpa [pow_two] using hlower
      · exact mul_self_nonneg _
    rcases mul_eq_zero.mp hsq with h | h
    · exact h
    · exact h

/-- Every minimal distinction in every finite
poset has the universal singleton inclusion rate. -/
theorem kernelMinimalMarginal
    (K : PrecursorKernel)
    (α : Type) [Fintype α]
    (R : α → α → Prop)
    (hR : IsPosetRelation R)
    (m : α)
    (hmin : ∀ x, R x m → x = m) :
    expectation (K.law α R)
      (fun w => bit (w m)) =
      singletonRate K := by
  let e : Unit → α := fun _ => m
  have he :
      IsDownsetEmbedding (eqOrder Unit) R e := by
    refine ⟨?_, ?_, ?_⟩
    · intro x y _
      cases x
      cases y
      rfl
    · intro x y
      cases x
      cases y
      exact ⟨fun _ => hR.1 m, fun _ => rfl⟩
    · intro z x hz
      exact ⟨(), (hmin z hz).symm⟩
  exact K.projectivity
    Unit α
    (eqOrder Unit) R e
    (eqOrder_valid Unit) hR he
    (fun w => bit (w ()))

#print axioms localDiamondDefectExact
#print axioms kernelDiamondConstraint
#print axioms kernelRootDichotomy
#print axioms kernelMinimalMarginal

end

end Chronos.KernelBridge

namespace Chronos.KernelBridge

noncomputable section

set_option maxHeartbeats 600000

private theorem expectation_nonneg_root
    {Ω : Type}
    (xs : List (ℝ × Ω))
    (f : Ω → ℝ)
    (hf : ∀ w, 0 ≤ f w) :
    (∀ a ∈ xs, 0 ≤ a.1) →
    0 ≤ expectation xs f := by
  induction xs with
  | nil =>
    intro _
    exact le_rfl
  | cons a xs ih =>
    intro hw
    have ht : ∀ z ∈ xs, 0 ≤ z.1 := by
      intro z hz
      exact hw z (by simp [hz])
    exact add_nonneg
      (mul_nonneg (hw a (by simp)) (hf a.2))
      (ih ht)

/-- A nonnegative observable with zero expectation
vanishes on every positive-weight configuration. -/
private theorem expectation_zero_support_root
    {Ω : Type}
    (xs : List (ℝ × Ω))
    (f : Ω → ℝ)
    (hf : ∀ w, 0 ≤ f w) :
    (∀ a ∈ xs, 0 ≤ a.1) →
    expectation xs f = 0 →
    ∀ a ∈ xs, 0 < a.1 → f a.2 = 0 := by
  induction xs with
  | nil =>
    intro _ _ a ha _
    simp at ha
  | cons a xs ih =>
    intro hw hz
    have ht : ∀ z ∈ xs, 0 ≤ z.1 := by
      intro z hz
      exact hw z (by simp [hz])
    have hh :
        0 ≤ a.1 * f a.2 :=
      mul_nonneg (hw a (by simp)) (hf a.2)
    have htail :=
      expectation_nonneg_root xs f hf ht
    change a.1 * f a.2 + expectation xs f = 0 at hz
    have hzHead : a.1 * f a.2 = 0 := by
      linarith only [hh, htail, hz]
    have hzTail : expectation xs f = 0 := by
      linarith only [hh, htail, hz]
    intro b hb hp
    rcases List.mem_cons.mp hb with he | hb
    · subst b
      rcases mul_eq_zero.mp hzHead with h | h
      · exact False.elim ((ne_of_gt hp) h)
      · exact h
    · exact ih ht hzTail b hb hp

/-- Adjoin one universal bottom distinction. -/
def rootOrder {α : Type}
    (R : α → α → Prop) :
    Option α → Option α → Prop
  | none, _ => True
  | some _, none => False
  | some x, some y => R x y

private theorem rootOrder_valid
    {α : Type}
    (R : α → α → Prop)
    (hR : IsPosetRelation R) :
    IsPosetRelation (rootOrder R) := by
  refine ⟨?_, ?_, ?_⟩
  · intro x
    cases x with
    | none => trivial
    | some x => exact hR.1 x
  · intro x y hxy hyx
    cases x <;> cases y
    · rfl
    · exact False.elim hyx
    · exact False.elim hxy
    · exact congrArg some
        (hR.2.1 _ _ hxy hyx)
  · intro x y z hxy hyz
    cases x <;> cases y <;> cases z <;>
      first
      | exact True.intro
      | exact False.elim hxy
      | exact False.elim hyz
      | exact hR.2.2 _ _ _ hxy hyz

/-- Extend a map while fixing the universal root. -/
def rootMap {α β : Type}
    (e : α → β) : Option α → Option β
  | none => none
  | some x => some (e x)

/-- Adjoining a bottom preserves downset embeddings. -/
theorem rootEmbedding
    {α β : Type}
    (R : α → α → Prop)
    (S : β → β → Prop)
    (e : α → β)
    (h : IsDownsetEmbedding R S e) :
    IsDownsetEmbedding
      (rootOrder R) (rootOrder S) (rootMap e) := by
  refine ⟨?_, ?_, ?_⟩
  · intro x y he
    cases x with
    | none =>
      cases y with
      | none => rfl
      | some y => cases he
    | some x =>
      cases y with
      | none => cases he
      | some y =>
        exact congrArg some
          (h.1 (Option.some.inj he))
  · intro x y
    cases x with
    | none => cases y <;> rfl
    | some x =>
      cases y with
      | none => rfl
      | some y => exact h.2.1 x y
  · intro z x hz
    cases z with
    | none => exact ⟨none, rfl⟩
    | some z =>
      cases x with
      | none => exact False.elim hz
      | some x =>
        obtain ⟨y, hy⟩ := h.2.2 z x hz
        exact ⟨some y, congrArg some hy⟩

/-- Erase the distinguished bottom coordinate. -/
def eraseRootConfig
    {α : Type}
    (w : Option α → Bool) : α → Bool :=
  fun x => w (some x)

/-- Extend a precursor by including the bottom. -/
def liftRootConfig
    {α : Type}
    (w : α → Bool) : Option α → Bool
  | none => true
  | some x => w x

/-- If the universal singleton rate is one,
every positive-weight configuration contains
the adjoined universal bottom. -/
theorem rootIncluded
    (K : PrecursorKernel)
    (hp : singletonRate K = 1)
    (α : Type) [Fintype α]
    (R : α → α → Prop)
    (hR : IsPosetRelation R)
    (a : ℝ × (Option α → Bool))
    (ha : a ∈ K.law (Option α) (rootOrder R))
    (hw : 0 < a.1) :
    a.2 none = true := by
  have hroot := rootOrder_valid R hR
  have hmin :
      ∀ x : Option α,
        rootOrder R x none → x = none := by
    intro x hx
    cases x with
    | none => rfl
    | some x => exact False.elim hx
  have hm :=
    kernelMinimalMarginal K
      (Option α) (rootOrder R)
      hroot none hmin
  rw [hp] at hm
  have hsum :
      expectation (K.law (Option α) (rootOrder R))
        (fun w => bit (w none)) +
      expectation (K.law (Option α) (rootOrder R))
        (fun w => bit (!(w none))) =
      expectation (K.law (Option α) (rootOrder R))
        (fun _ => 1) := by
    rw [← expectation_add_local]
    apply congrArg
      (expectation (K.law (Option α) (rootOrder R)))
    funext w
    cases h : w none <;> norm_num [h, bit]
  rw [hm, K.normalized
    (Option α) (rootOrder R) hroot] at hsum
  have hz :
      expectation (K.law (Option α) (rootOrder R))
        (fun w => bit (!(w none))) = 0 := by
    linarith only [hsum]
  have hf :
      ∀ w : Option α → Bool,
        0 ≤ bit (!(w none)) := by
    intro w
    cases h : w none <;> norm_num [h, bit]
  have hh :=
    expectation_zero_support_root
      (K.law (Option α) (rootOrder R))
      (fun w => bit (!(w none)))
      hf
      (K.nonnegative
        (Option α) (rootOrder R) hroot)
      hz a ha hw
  cases hn : a.2 none with
  | false => norm_num [hn, bit] at hh
  | true => rfl

private theorem expectation_map_root
    {Ω Ξ : Type}
    (xs : List (ℝ × Ω))
    (g : Ω → Ξ)
    (f : Ξ → ℝ) :
    expectation
      (xs.map (fun a => (a.1, g a.2))) f =
    expectation xs (fun w => f (g w)) := by
  induction xs with
  | nil => rfl
  | cons a xs ih =>
    simp only [List.map_cons, expectation, ih]

/-- Root removal defines a normalized, projective
precursor kernel. No singleton-rate hypothesis is
needed until covariance is considered. -/
def reducedKernel
    (K : PrecursorKernel) : PrecursorKernel where
  law := fun α R =>
    (K.law (Option α) (rootOrder R)).map
      (fun a => (a.1, eraseRootConfig a.2))

  nonnegative := by
    intro α inst R hR a ha
    change a ∈
      (K.law (Option α) (rootOrder R)).map
        (fun z => (z.1, eraseRootConfig z.2)) at ha
    obtain ⟨z, hz, rfl⟩ := List.mem_map.mp ha
    exact K.nonnegative
      (Option α) (rootOrder R)
      (rootOrder_valid R hR) z hz

  normalized := by
    intro α inst R hR
    change expectation
      ((K.law (Option α) (rootOrder R)).map
        (fun z => (z.1, eraseRootConfig z.2)))
      (fun _ => 1) = 1
    rw [expectation_map_root]
    exact K.normalized
      (Option α) (rootOrder R)
      (rootOrder_valid R hR)

  idealSupport := by
    intro α inst R hR a ha hp x y hxy hy
    change a ∈
      (K.law (Option α) (rootOrder R)).map
        (fun z => (z.1, eraseRootConfig z.2)) at ha
    obtain ⟨z, hz, rfl⟩ := List.mem_map.mp ha
    exact K.idealSupport
      (Option α) (rootOrder R)
      (rootOrder_valid R hR)
      z hz hp (some x) (some y) hxy hy

  projectivity := by
    intro α β ia ib R S e hR hS he f
    change expectation
      ((K.law (Option β) (rootOrder S)).map
        (fun z => (z.1, eraseRootConfig z.2)))
      (fun w => f (w ∘ e)) =
      expectation
        ((K.law (Option α) (rootOrder R)).map
          (fun z => (z.1, eraseRootConfig z.2))) f
    rw [expectation_map_root, expectation_map_root]
    exact K.projectivity
      (Option α) (Option β)
      (rootOrder R) (rootOrder S)
      (rootMap e)
      (rootOrder_valid R hR)
      (rootOrder_valid S hS)
      (rootEmbedding R S e he)
      (fun w => f (eraseRootConfig w))

/-- When the bottom is included almost surely,
reduced transition probabilities equal the
original probabilities with the root included. -/
theorem reducedTransition
    (K : PrecursorKernel)
    (hp : singletonRate K = 1)
    {α : Type} [Fintype α]
    (R : α → α → Prop)
    (hR : IsPosetRelation R)
    (A : α → Bool) :
    transition (reducedKernel K) R A =
    transition K (rootOrder R) (liftRootConfig A) := by
  classical
  change expectation
    ((K.law (Option α) (rootOrder R)).map
      (fun z => (z.1, eraseRootConfig z.2)))
    (fun w => outcome w A) =
    expectation
      (K.law (Option α) (rootOrder R))
      (fun w => outcome w (liftRootConfig A))
  rw [expectation_map_root]
  apply expectation_support_congr
  · exact K.nonnegative
      (Option α) (rootOrder R)
      (rootOrder_valid R hR)
  · intro a ha hw
    have hb := rootIncluded K hp α R hR a ha hw
    have he :
        eraseRootConfig a.2 = A ↔
          a.2 = liftRootConfig A := by
      constructor
      · intro h
        funext x
        cases x with
        | none => exact hb
        | some x => exact congrFun h x
      · intro h
        funext x
        exact congrFun h (some x)
    by_cases hEq : a.2 = liftRootConfig A
    · have hErase := he.mpr hEq
      simp only [outcome, if_pos hErase, if_pos hEq]
    · have hErase : eraseRootConfig a.2 ≠ A :=
        fun h => hEq (he.mp h)
      simp only [outcome, if_neg hErase, if_neg hEq]

private theorem rootBirthExtension
    {α β : Type}
    (R : α → α → Prop)
    (S : β → β → Prop)
    (e : α → β)
    (v : β)
    (A : α → Bool)
    (h : IsBirthExtension R S e v A) :
    IsBirthExtension
      (rootOrder R) (rootOrder S)
      (rootMap e) (some v) (liftRootConfig A) := by
  refine ⟨rootEmbedding R S e h.1, ?_, ?_, ?_⟩
  · intro x hx
    cases x with
    | none => cases hx
    | some x =>
      exact h.2.1 x (Option.some.inj hx)
  · intro y
    cases y with
    | none => exact Or.inr ⟨none, rfl⟩
    | some y =>
      rcases h.2.2.1 y with hy | ⟨x, hx⟩
      · exact Or.inl (congrArg some hy)
      · exact Or.inr ⟨some x, congrArg some hx⟩
  · intro x
    cases x with
    | none => simp [rootMap, rootOrder, liftRootConfig]
    | some x => exact h.2.2.2 x

private theorem rootLift
    {α β : Type}
    (e : α → β)
    (v : β)
    (A : α → Bool)
    (B : β → Bool)
    (h : IsLift e v A B) :
    IsLift (rootMap e) (some v)
      (liftRootConfig A) (liftRootConfig B) := by
  constructor
  · intro x
    cases x with
    | none => rfl
    | some x => exact h.1 x
  · exact h.2

/-- Universal-root removal preserves
the complete local birth covariance condition. -/
theorem reducedKernelCovariant
    (K : PrecursorKernel)
    (hp : singletonRate K = 1)
    (hCov : LocalDiamondCovariant K) :
    LocalDiamondCovariant (reducedKernel K) := by
  intro α β ia ib R S T e v A B A' B'
    hR hS hT hSA hTB hA hB
  rw [
    reducedTransition K hp R hR A,
    reducedTransition K hp S hS B',
    reducedTransition K hp R hR B,
    reducedTransition K hp T hT A']
  exact hCov
    (Option α) (Option β)
    (rootOrder R) (rootOrder S) (rootOrder T)
    (rootMap e) (some v)
    (liftRootConfig A) (liftRootConfig B)
    (liftRootConfig A') (liftRootConfig B')
    (rootOrder_valid R hR)
    (rootOrder_valid S hS)
    (rootOrder_valid T hT)
    (rootBirthExtension R S e v A hSA)
    (rootBirthExtension R T e v B hTB)
    (rootLift e v A A' hA)
    (rootLift e v B B' hB)

/-- Explicit deterministic kernels selecting either
the empty configuration or the full configuration.

Both supply nonvacuity witnesses for the model. -/
def constantKernel
    (b : Bool) : PrecursorKernel where
  law := fun α _ =>
    [(1, fun _ : α => b)]

  nonnegative := by
    intro α inst R hR a ha
    change a ∈ [(1, fun _ : α => b)] at ha
    have he : a = (1, fun _ : α => b) := by
      simpa using ha
    rw [he]
    norm_num

  normalized := by
    intro α inst R hR
    change (1 : ℝ) * 1 + 0 = 1
    norm_num

  idealSupport := by
    intro α inst R hR a ha hp x y hxy hy
    change a ∈ [(1, fun _ : α => b)] at ha
    have he : a = (1, fun _ : α => b) := by
      simpa using ha
    subst a
    exact hy

  projectivity := by
    intro α β ia ib R S e hR hS he f
    rfl

private theorem constantTransition
    (b : Bool)
    {α : Type}
    (R : α → α → Prop)
    (A : α → Bool) :
    transition (constantKernel b) R A =
      outcome (fun _ => b) A := by
  change (1 : ℝ) * outcome (fun _ => b) A + 0 =
    outcome (fun _ => b) A
  ring

/-- Both deterministic endpoint kernels satisfy
the actual general local covariance condition. -/
theorem constantKernelCovariant
    (b : Bool) :
    LocalDiamondCovariant (constantKernel b) := by
  classical
  intro α β ia ib R S T e v A B A' B'
    hR hS hT hSA hTB hA hB
  cases b with
  | false =>
    have lift_match
        (C : α → Bool)
        (C' : β → Bool)
        (h : IsLift e v C C') :
        (fun _ : α => false) = C ↔
          (fun _ : β => false) = C' := by
      constructor
      · intro hC
        funext y
        rcases hSA.2.2.1 y with hy | ⟨x, hx⟩
        · subst y
          exact h.2.symm
        · rw [← hx]
          exact (congrFun hC x).trans (h.1 x).symm
      · intro hC'
        funext x
        exact (congrFun hC' (e x)).trans (h.1 x)
    simp only [
      constantTransition,
      outcome,
      ← lift_match A A' hA,
      ← lift_match B B' hB,
      mul_comm] <;>
      by_cases ha : (fun _ : α => false) = A <;>
      by_cases hb : (fun _ : α => false) = B <;>
      simp [ha, hb]
  | true =>
    have ha : (fun _ : β => true) ≠ A' := by
      intro he
      have hc : true = false :=
        (congrFun he v).trans hA.2
      cases hc
    have hb : (fun _ : β => true) ≠ B' := by
      intro he
      have hc : true = false :=
        (congrFun he v).trans hB.2
      cases hc
    simp [constantTransition, outcome, ha, hb]

/-- Both allowed singleton rates are attained
by explicit covariant projective kernels. -/
theorem constantKernelRate
    (b : Bool) :
    singletonRate (constantKernel b) = bit b := by
  change (1 : ℝ) * bit b + 0 = bit b
  ring

#print axioms rootIncluded
#print axioms rootEmbedding
#print axioms reducedTransition
#print axioms reducedKernelCovariant
#print axioms constantKernelCovariant
#print axioms constantKernelRate

end

end Chronos.KernelBridge

namespace Chronos.KernelBridge

noncomputable section

set_option maxHeartbeats 800000

private theorem expectation_zero_history
    {Ω : Type} (xs : List (ℝ × Ω)) :
    expectation xs (fun _ => 0) = 0 := by
  induction xs with
  | nil => rfl
  | cons a xs ih =>
    simp [expectation, ih]

private theorem positiveTransitionAtom
    (K : PrecursorKernel)
    {α : Type} [Fintype α]
    (R : α → α → Prop)
    (hR : IsPosetRelation R)
    (A : α → Bool)
    (hp : 0 < transition K R A) :
    ∃ a ∈ K.law α R, 0 < a.1 ∧ a.2 = A := by
  classical
  by_contra h
  have hz : transition K R A = 0 := by
    unfold transition
    calc
      _ = expectation (K.law α R)
          (fun _ => 0) := by
        apply expectation_support_congr
        · exact K.nonnegative α R hR
        · intro a ha hw
          have hne : a.2 ≠ A := by
            intro he
            exact h ⟨a, ha, hw, he⟩
          simp [outcome, hne]
      _ = 0 := expectation_zero_history _
  exact (ne_of_gt hp) hz

theorem positiveTransitionMinimalBit
    (K : PrecursorKernel)
    {α : Type} [Fintype α]
    (R : α → α → Prop)
    (hR : IsPosetRelation R)
    (A : α → Bool)
    (hpos : 0 < transition K R A)
    (m : α)
    (hmin : ∀ x, R x m → x = m)
    (b : Bool)
    (hp : singletonRate K = bit b) :
    A m = b := by
  obtain ⟨a, ha, hw, he⟩ :=
    positiveTransitionAtom K R hR A hpos
  have hm :=
    kernelMinimalMarginal K α R hR m hmin
  cases b with
  | false =>
    have hz :
        expectation (K.law α R)
          (fun w => bit (w m)) = 0 := by
      rw [hm, hp]
      norm_num [bit]
    have hf : ∀ w : α → Bool, 0 ≤ bit (w m) := by
      intro w
      cases h : w m <;> norm_num [bit, h]
    have hh :=
      expectation_zero_support_root
        (K.law α R)
        (fun w => bit (w m))
        hf (K.nonnegative α R hR)
        hz a ha hw
    change bit (a.2 m) = 0 at hh
    rw [he] at hh
    cases h : A m <;> simp [bit, h] at hh ⊢
  | true =>
    have hm1 :
        expectation (K.law α R)
          (fun w => bit (w m)) = 1 := by
      rw [hm, hp]
      norm_num [bit]
    have hsum :
        expectation (K.law α R)
          (fun w => bit (w m)) +
        expectation (K.law α R)
          (fun w => bit (!(w m))) =
        expectation (K.law α R)
          (fun _ => 1) := by
      rw [← expectation_add_local]
      apply congrArg (expectation (K.law α R))
      funext w
      cases h : w m <;> norm_num [bit, h]
    rw [hm1, K.normalized α R hR] at hsum
    have hz :
        expectation (K.law α R)
          (fun w => bit (!(w m))) = 0 := by
      linarith only [hsum]
    have hf :
        ∀ w : α → Bool, 0 ≤ bit (!(w m)) := by
      intro w
      cases h : w m <;> norm_num [bit, h]
    have hh :=
      expectation_zero_support_root
        (K.law α R)
        (fun w => bit (!(w m)))
        hf (K.nonnegative α R hR)
        hz a ha hw
    change bit (!(a.2 m)) = 0 at hh
    rw [he] at hh
    cases h : A m <;> simp [bit, h] at hh ⊢

/-- Nested event domains with the oldest event
at the outermost coordinate. -/
def BirthDomain : ℕ → Type
  | 0 => Fin 0
  | n+1 => Option (BirthDomain n)

private def birthDomainFinite :
    (n : ℕ) → Fintype (BirthDomain n)
  | 0 => inferInstanceAs (Fintype (Fin 0))
  | n+1 => by
    letI : Fintype (BirthDomain n) :=
      birthDomainFinite n
    exact inferInstanceAs
      (Fintype (Option (BirthDomain n)))

instance birthDomainFintype (n : ℕ) :
    Fintype (BirthDomain n) :=
  birthDomainFinite n

def oldEmbed :
    (n : ℕ) → BirthDomain n → BirthDomain (n+1)
  | 0 => fun x => Fin.elim0 x
  | n+1 => rootMap (oldEmbed n)

def newest : (n : ℕ) → BirthDomain (n+1)
  | 0 => none
  | n+1 => some (newest n)

/-- Actual histories formed by positive-probability
one-event extensions. -/
def BirthHistory (K : PrecursorKernel) :
    (n : ℕ) →
    (BirthDomain n → BirthDomain n → Prop) → Prop
  | 0, R => IsPosetRelation R
  | n+1, S =>
    IsPosetRelation S ∧
    ∃ (R : BirthDomain n → BirthDomain n → Prop)
      (A : BirthDomain n → Bool),
      BirthHistory K n R ∧
      IsBirthExtension R S (oldEmbed n) (newest n) A ∧
      0 < transition K R A

private theorem history_valid
    (K : PrecursorKernel)
    (n : ℕ)
    (R : BirthDomain n → BirthDomain n → Prop)
    (h : BirthHistory K n R) :
    IsPosetRelation R := by
  cases n with
  | zero => exact h
  | succ n => exact h.1

private theorem emptyBirthAntichain
    {α β : Type}
    (S : β → β → Prop)
    (hS : IsPosetRelation S)
    (e : α → β)
    (v : β)
    (A : α → Bool)
    (hb : IsBirthExtension (eqOrder α) S e v A)
    (hA : ∀ x, A x = false) :
    S = eqOrder β := by
  funext x y
  apply propext
  constructor
  · intro hxy
    rcases hb.2.2.1 x with hx | ⟨a, ha⟩
    · rcases hb.2.2.1 y with hy | ⟨b, hb'⟩
      · exact hx.trans hy.symm
      · rw [hx, ← hb'] at hxy
        obtain ⟨c, hc⟩ := hb.1.2.2 v b hxy
        exact False.elim (hb.2.1 c hc)
    · rcases hb.2.2.1 y with hy | ⟨b, hb'⟩
      · rw [← ha, hy] at hxy
        have ht := (hb.2.2.2 a).mp hxy
        rw [hA a] at ht
        cases ht
      · rw [← ha, ← hb'] at hxy
        have he : a = b :=
          (hb.1.2.1 a b).mpr hxy
        exact ha.symm.trans
          ((congrArg e he).trans hb')
  · intro he
    change x = y at he
    subst y
    exact hS.1 x

theorem zeroRateAntichain
    (K : PrecursorKernel)
    (hp : singletonRate K = 0) :
    ∀ n (R : BirthDomain n → BirthDomain n → Prop),
      BirthHistory K n R →
      R = eqOrder (BirthDomain n) := by
  intro n
  induction n with
  | zero =>
    intro R h
    funext x
    exact Fin.elim0 x
  | succ n ih =>
    intro S h
    obtain ⟨hS, R, A, hR, hB, hpos⟩ := h
    have he := ih R hR
    subst R
    have hA : ∀ x, A x = false := by
      intro x
      exact positiveTransitionMinimalBit
        K (eqOrder (BirthDomain n))
        (eqOrder_valid _) A hpos x
        (fun _ hx => hx)
        false (by simpa [bit] using hp)
    exact emptyBirthAntichain
      S hS (oldEmbed n) (newest n) A hB hA

theorem rootedBirthStrip
    {α β : Type}
    (R : α → α → Prop)
    (S : Option β → Option β → Prop)
    (hS : IsPosetRelation S)
    (e : α → β)
    (v : β)
    (A : Option α → Bool)
    (hb :
      IsBirthExtension (rootOrder R) S
        (rootMap e) (some v) A)
    (hA : A none = true) :
    S = rootOrder
        (fun x y : β => S (some x) (some y)) ∧
    IsBirthExtension R
      (fun x y : β => S (some x) (some y))
      e v (eraseRootConfig A) := by
  have bottom (y : β) : S none (some y) := by
    rcases hb.2.2.1 (some y) with hy | ⟨x, hx⟩
    · rw [hy]
      exact (hb.2.2.2 none).mpr hA
    · cases x with
      | none => cases hx
      | some x =>
        have hh :=
          (hb.1.2.1 none (some x)).mp
            (show rootOrder R none (some x) from trivial)
        change S none (some (e x)) at hh
        change some (e x) = some y at hx
        rw [← hx]
        exact hh
  constructor
  · funext x y
    apply propext
    cases x with
    | none =>
      cases y with
      | none =>
        exact ⟨fun _ => True.intro,
          fun _ => hS.1 none⟩
      | some y =>
        exact ⟨fun _ => True.intro,
          fun _ => bottom y⟩
    | some x =>
      cases y with
      | none =>
        constructor
        · intro hx
          have he : some x = (none : Option β) :=
            hS.2.1 _ _ hx (bottom x)
          cases he
        · intro hx
          exact False.elim hx
      | some y => rfl
  · refine ⟨⟨?_, ?_, ?_⟩, ?_, ?_, ?_⟩
    · intro x y he
      apply Option.some.inj
      exact hb.1.1
        (show rootMap e (some x) =
          rootMap e (some y) from congrArg some he)
    · intro x y
      exact hb.1.2.1 (some x) (some y)
    · intro z x hz
      obtain ⟨y, hy⟩ :=
        hb.1.2.2 (some z) (some x) hz
      cases y with
      | none => cases hy
      | some y =>
        exact ⟨y, Option.some.inj hy⟩
    · intro x hx
      exact hb.2.1 (some x) (congrArg some hx)
    · intro y
      rcases hb.2.2.1 (some y) with hy | ⟨x, hx⟩
      · exact Or.inl (Option.some.inj hy)
      · cases x with
        | none => cases hx
        | some x =>
          exact Or.inr ⟨x, Option.some.inj hx⟩
    · intro x
      exact hb.2.2.2 (some x)

theorem historyStrip
    (K : PrecursorKernel)
    (hp : singletonRate K = 1) :
    ∀ n
      (S : BirthDomain (n+1) →
        BirthDomain (n+1) → Prop),
      BirthHistory K (n+1) S →
      ∃ T : BirthDomain n → BirthDomain n → Prop,
        BirthHistory (reducedKernel K) n T ∧
        S = rootOrder T := by
  intro n
  induction n with
  | zero =>
    intro S h
    have hS := history_valid K 1 S h
    refine ⟨eqOrder (BirthDomain 0), ?_, ?_⟩
    · exact eqOrder_valid _
    · funext x y
      apply propext
      cases x with
      | none =>
        cases y with
        | none =>
          exact ⟨fun _ => True.intro,
            fun _ => hS.1 none⟩
        | some y => exact Fin.elim0 y
      | some x => exact Fin.elim0 x
  | succ n ih =>
    intro S h
    obtain ⟨hS, R, A, hR, hB, hpos⟩ := h
    obtain ⟨U, hU, he⟩ := ih R hR
    subst R
    have hUr := history_valid (reducedKernel K) n U hU
    have hmin :
        ∀ x : Option (BirthDomain n),
          rootOrder U x none → x = none := by
      intro x hx
      cases x with
      | none => rfl
      | some x => exact False.elim hx
    have hA : A none = true :=
      positiveTransitionMinimalBit
        K (rootOrder U)
        (rootOrder_valid U hUr)
        A hpos none hmin true
        (by simpa [bit] using hp)
    obtain ⟨hRoot, hBirth⟩ :=
      rootedBirthStrip U S hS
        (oldEmbed n) (newest n) A hB hA
    let T : BirthDomain (n+1) →
        BirthDomain (n+1) → Prop :=
      fun x y => S (some x) (some y)
    have hT : IsPosetRelation T := by
      refine ⟨?_, ?_, ?_⟩
      · intro x
        exact hS.1 (some x)
      · intro x y hxy hyx
        exact Option.some.inj
          (hS.2.1 _ _ hxy hyx)
      · intro x y z hxy hyz
        exact hS.2.2 _ _ _ hxy hyz
    have hLift :
        liftRootConfig (eraseRootConfig A) = A := by
      funext x
      cases x with
      | none => exact hA.symm
      | some x => rfl
    have hReduced :
        0 < transition (reducedKernel K)
          U (eraseRootConfig A) := by
      rw [reducedTransition K hp U hUr, hLift]
      exact hpos
    refine ⟨T, ?_, hRoot⟩
    exact ⟨hT, U, eraseRootConfig A,
      hU, hBirth, hReduced⟩

/-- A chain prefix followed by an antichain. -/
def cutoffOrder :
    (n h : ℕ) →
    BirthDomain n → BirthDomain n → Prop
  | 0, _ => eqOrder (BirthDomain 0)
  | n+1, 0 => eqOrder (BirthDomain (n+1))
  | n+1, h+1 => rootOrder (cutoffOrder n h)

noncomputable def cutoffIndex :
    ℕ → PrecursorKernel → ℕ
  | 0, _ => 0
  | n+1, K => by
    classical
    exact if singletonRate K = 0 then 0
      else cutoffIndex n (reducedKernel K) + 1

theorem cutoffIndex_le
    (n : ℕ) (K : PrecursorKernel) :
    cutoffIndex n K ≤ n := by
  induction n generalizing K with
  | zero => simp [cutoffIndex]
  | succ n ih =>
    classical
    by_cases h : singletonRate K = 0
    · simp [cutoffIndex, h]
    · simp only [cutoffIndex, if_neg h]
      exact Nat.succ_le_succ (ih (reducedKernel K))

theorem cutoffIndexPrefix
    (m n : ℕ)
    (hmn : m ≤ n)
    (K : PrecursorKernel) :
    cutoffIndex m K =
      min m (cutoffIndex n K) := by
  induction n generalizing m K with
  | zero =>
    have he : m = 0 := Nat.eq_zero_of_le_zero hmn
    subst m
    simp [cutoffIndex]
  | succ n ih =>
    cases m with
    | zero => simp [cutoffIndex]
    | succ m =>
      classical
      by_cases h : singletonRate K = 0
      · simp [cutoffIndex, h]
      · simp only [cutoffIndex, if_neg h]
        have he :=
          ih m (Nat.le_of_succ_le_succ hmn)
            (reducedKernel K)
        rw [he]
        by_cases hc :
            m ≤ cutoffIndex n (reducedKernel K)
        · rw [Nat.min_eq_left hc]
          exact (Nat.min_eq_left
            (Nat.succ_le_succ hc)).symm
        · have hc' :
            cutoffIndex n (reducedKernel K) ≤ m :=
              Nat.le_of_lt (Nat.lt_of_not_ge hc)
          rw [Nat.min_eq_right hc']
          exact (Nat.min_eq_right
            (Nat.succ_le_succ hc')).symm

theorem reachableCutoff :
    ∀ n (K : PrecursorKernel),
      LocalDiamondCovariant K →
      ∀ R : BirthDomain n → BirthDomain n → Prop,
        BirthHistory K n R →
        R = cutoffOrder n (cutoffIndex n K) := by
  intro n
  induction n with
  | zero =>
    intro K hCov R h
    funext x
    exact Fin.elim0 x
  | succ n ih =>
    intro K hCov S h
    classical
    rcases kernelRootDichotomy K hCov with hp | hp
    · have he := zeroRateAntichain K hp (n+1) S h
      simpa [cutoffIndex, hp, cutoffOrder] using he
    · obtain ⟨T, hT, hS⟩ := historyStrip K hp n S h
      have he :=
        ih (reducedKernel K)
          (reducedKernelCovariant K hp hCov)
          T hT
      rw [hS, he]
      simp [cutoffIndex, hp, cutoffOrder]

theorem fixedCutoff
    (K : PrecursorKernel) :
    (∃ h : ℕ, ∀ n,
      cutoffIndex n K = min n h) ∨
    (∀ n, cutoffIndex n K = n) := by
  classical
  by_cases h :
      ∃ n, cutoffIndex n K < n
  · obtain ⟨n, hn⟩ := h
    left
    refine ⟨cutoffIndex n K, ?_⟩
    intro m
    by_cases hm : m ≤ n
    · exact cutoffIndexPrefix m n hm K
    · have hnm : n ≤ m :=
        Nat.le_of_lt (Nat.lt_of_not_ge hm)
      have hh := cutoffIndexPrefix n m hnm K
      have hc : cutoffIndex m K < n := by
        by_contra hc
        have hl : n ≤ cutoffIndex m K :=
          Nat.le_of_not_gt hc
        rw [Nat.min_eq_left hl] at hh
        exact (ne_of_lt hn) hh
      rw [Nat.min_eq_right (Nat.le_of_lt hc)] at hh
      have hle : cutoffIndex n K ≤ m :=
        Nat.le_trans (Nat.le_of_lt hn) hnm
      rw [Nat.min_eq_right hle]
      exact hh.symm
  · right
    intro n
    apply le_antisymm (cutoffIndex_le n K)
    apply Nat.le_of_not_gt
    intro hn
    exact h ⟨n, hn⟩

/-- Final population-independent classification
of actual positive-probability birth histories. -/
theorem reachableFixedCutoff
    (K : PrecursorKernel)
    (hCov : LocalDiamondCovariant K) :
    (∃ h : ℕ, ∀ n
      (R : BirthDomain n → BirthDomain n → Prop),
        BirthHistory K n R →
        R = cutoffOrder n (min n h)) ∨
    (∀ n
      (R : BirthDomain n → BirthDomain n → Prop),
        BirthHistory K n R →
        R = cutoffOrder n n) := by
  rcases fixedCutoff K with ⟨h, hh⟩ | hh
  · left
    refine ⟨h, ?_⟩
    intro n R hR
    have he := reachableCutoff n K hCov R hR
    rw [hh n] at he
    exact he
  · right
    intro n R hR
    have he := reachableCutoff n K hCov R hR
    rw [hh n] at he
    exact he

#print axioms positiveTransitionMinimalBit
#print axioms zeroRateAntichain
#print axioms rootedBirthStrip
#print axioms historyStrip
#print axioms cutoffIndex_le
#print axioms cutoffIndexPrefix
#print axioms reachableCutoff
#print axioms fixedCutoff
#print axioms reachableFixedCutoff

end

end Chronos.KernelBridge

namespace Chronos.KernelBridge

noncomputable section

set_option maxHeartbeats 800000

/-- Actual finite histories on arbitrary event domains. -/
def GeneralBirthHistory (K : PrecursorKernel) :
    ℕ → (β : Type) → (β → β → Prop) → Prop
  | 0, β, S =>
    IsPosetRelation S ∧ (∀ x : β, False)
  | n+1, β, S =>
    IsPosetRelation S ∧
    ∃ (α : Type) (_i : Fintype α)
      (R : α → α → Prop)
      (e : α → β) (v : β)
      (A : α → Bool),
      GeneralBirthHistory K n α R ∧
      IsBirthExtension R S e v A ∧
      0 < transition K R A

private theorem generalHistoryValid
    (K : PrecursorKernel)
    (n : ℕ) (α : Type)
    (R : α → α → Prop)
    (h : GeneralBirthHistory K n α R) :
    IsPosetRelation R := by
  cases n <;> exact h.1

private theorem pullbackValid
    {α β : Type}
    (f : α ≃ β)
    (S : β → β → Prop)
    (hS : IsPosetRelation S) :
    IsPosetRelation (fun x y => S (f x) (f y)) := by
  refine ⟨?_, ?_, ?_⟩
  · intro x
    exact hS.1 (f x)
  · intro x y hxy hyx
    exact f.injective (hS.2.1 _ _ hxy hyx)
  · intro x y z hxy hyz
    exact hS.2.2 _ _ _ hxy hyz

/-- Projectivity under bijections supplies
exact transition invariance under relabeling. -/
private theorem transitionPullback
    (K : PrecursorKernel)
    {α β : Type}
    [Fintype α] [Fintype β]
    (f : α ≃ β)
    (S : β → β → Prop)
    (hS : IsPosetRelation S)
    (A : β → Bool) :
    transition K
      (fun x y => S (f x) (f y))
      (A ∘ f) =
    transition K S A := by
  classical
  let R : α → α → Prop :=
    fun x y => S (f x) (f y)
  have he :
      IsDownsetEmbedding R S f := by
    refine ⟨f.injective, ?_, ?_⟩
    · intro x y
      rfl
    · intro z x _
      exact f.surjective z
  have hp :=
    K.projectivity α β R S f
      (pullbackValid f S hS) hS he
      (fun w => outcome w (A ∘ f))
  change transition K R (A ∘ f) =
    transition K S A
  unfold transition
  calc
    _ = expectation (K.law β S)
        (fun w => outcome (w ∘ f) (A ∘ f)) :=
      hp.symm
    _ = _ := by
      apply congrArg (expectation (K.law β S))
      funext w
      by_cases hw : w = A
      · have hc : w ∘ f = A ∘ f :=
          congrArg (fun g : β → Bool => g ∘ f) hw
        simp only [outcome, if_pos hc, if_pos hw]
      · have hc : w ∘ f ≠ A ∘ f := by
          intro hh
          apply hw
          funext y
          obtain ⟨x, hx⟩ := f.surjective y
          rw [← hx]
          exact congrFun hh x
        simp only [outcome, if_neg hc, if_neg hw]

/-- Canonical old-domain embedding and newest-event
coordinate form a disjoint exhaustive partition. -/
private theorem canonicalPartition :
    ∀ n,
      Function.Injective (oldEmbed n) ∧
      (∀ x, oldEmbed n x ≠ newest n) ∧
      (∀ y : BirthDomain (n+1),
        y = newest n ∨
          ∃ x, oldEmbed n x = y) := by
  intro n
  induction n with
  | zero =>
    refine ⟨?_, ?_, ?_⟩
    · intro x
      exact Fin.elim0 x
    · intro x
      exact Fin.elim0 x
    · intro y
      cases y with
      | none => exact Or.inl rfl
      | some x => exact Fin.elim0 x
  | succ n ih =>
    refine ⟨?_, ?_, ?_⟩
    · intro x y h
      cases x with
      | none =>
        cases y with
        | none => rfl
        | some y => cases h
      | some x =>
        cases y with
        | none => cases h
        | some y =>
          exact congrArg some
            (ih.1 (Option.some.inj h))
    · intro x h
      cases x with
      | none => cases h
      | some x =>
        exact ih.2.1 x (Option.some.inj h)
    · intro y
      cases y with
      | none =>
        exact Or.inr ⟨none, rfl⟩
      | some y =>
        rcases ih.2.2 y with hy | ⟨x, hx⟩
        · exact Or.inl (congrArg some hy)
        · exact Or.inr ⟨some x, congrArg some hx⟩

private def appendEventMap
    {α β : Type}
    (e : α → β) (v : β) :
    Option α → β
  | none => v
  | some x => e x

private theorem appendEventBijective
    {α β : Type}
    (e : α → β) (v : β)
    (hi : Function.Injective e)
    (hn : ∀ x, e x ≠ v)
    (hc : ∀ y, y = v ∨ ∃ x, e x = y) :
    Function.Bijective (appendEventMap e v) := by
  constructor
  · intro x y h
    cases x with
    | none =>
      cases y with
      | none => rfl
      | some y =>
        exact False.elim (hn y h.symm)
    | some x =>
      cases y with
      | none =>
        exact False.elim (hn x h)
      | some y =>
        exact congrArg some (hi h)
  · intro y
    rcases hc y with hy | ⟨x, hx⟩
    · exact ⟨none, hy.symm⟩
    · exact ⟨some x, hx⟩

private def appendEventEquiv
    {α β : Type}
    (e : α → β) (v : β)
    (hi : Function.Injective e)
    (hn : ∀ x, e x ≠ v)
    (hc : ∀ y, y = v ∨ ∃ x, e x = y) :
    Option α ≃ β :=
  Equiv.ofBijective
    (appendEventMap e v)
    (appendEventBijective e v hi hn hc)

/-- Every actual finite labeled history can be
transported to the verified canonical birth domain. -/
theorem generalHistoryRelabel
    (K : PrecursorKernel) :
    ∀ (n : ℕ) (β : Type) [Fintype β]
      (S : β → β → Prop),
      GeneralBirthHistory K n β S →
      ∃ f : BirthDomain n ≃ β,
        BirthHistory K n
          (fun x y => S (f x) (f y)) := by
  intro n
  induction n with
  | zero =>
    intro β inst S h
    have hS : IsPosetRelation S := h.1
    have he : ∀ x : β, False := h.2
    let g : BirthDomain 0 → β :=
      fun x => Fin.elim0 x
    have hg : Function.Bijective g := by
      constructor
      · intro x
        exact Fin.elim0 x
      · intro y
        exact False.elim (he y)
    let f := Equiv.ofBijective g hg
    exact ⟨f, pullbackValid f S hS⟩
  | succ n ih =>
    intro β inst S h
    obtain ⟨hS, α, ia, R, e, v, A,
      hR, hb, hp⟩ := h
    letI : Fintype α := ia
    obtain ⟨f, hf⟩ := ih α R hR
    let C : BirthDomain n →
        BirthDomain n → Prop :=
      fun x y => R (f x) (f y)
    have hc := canonicalPartition n
    let c : Option (BirthDomain n) ≃
        BirthDomain (n+1) :=
      appendEventEquiv
        (oldEmbed n) (newest n)
        hc.1 hc.2.1 hc.2.2
    have hei : Function.Injective (e ∘ f) :=
      fun _ _ h => f.injective (hb.1.1 h)
    have hen : ∀ x, (e ∘ f) x ≠ v :=
      fun x => hb.2.1 (f x)
    have hec :
        ∀ y, y = v ∨
          ∃ x, (e ∘ f) x = y := by
      intro y
      rcases hb.2.2.1 y with hy | ⟨a, ha⟩
      · exact Or.inl hy
      · obtain ⟨x, hx⟩ := f.surjective a
        exact Or.inr ⟨x,
          (congrArg e hx).trans ha⟩
    let d : Option (BirthDomain n) ≃ β :=
      appendEventEquiv (e ∘ f) v hei hen hec
    let g : BirthDomain (n+1) ≃ β :=
      c.symm.trans d
    have hg (x : BirthDomain n) :
        g (oldEmbed n x) = e (f x) := by
      change d (c.symm (oldEmbed n x)) =
        e (f x)
      have hcx : c (some x) = oldEmbed n x := rfl
      rw [← hcx, c.symm_apply_apply]
      rfl
    have hgv : g (newest n) = v := by
      change d (c.symm (newest n)) = v
      have hcn : c none = newest n := rfl
      rw [← hcn, c.symm_apply_apply]
      rfl
    let D : BirthDomain (n+1) →
        BirthDomain (n+1) → Prop :=
      fun x y => S (g x) (g y)
    have hBirth :
        IsBirthExtension C D
          (oldEmbed n) (newest n) (A ∘ f) := by
      refine ⟨⟨hc.1, ?_, ?_⟩,
        hc.2.1, hc.2.2, ?_⟩
      · intro x y
        change R (f x) (f y) ↔
          S (g (oldEmbed n x)) (g (oldEmbed n y))
        rw [hg, hg]
        exact hb.1.2.1 (f x) (f y)
      · intro z x hz
        change S (g z) (g (oldEmbed n x)) at hz
        rw [hg] at hz
        obtain ⟨a, ha⟩ :=
          hb.1.2.2 (g z) (f x) hz
        obtain ⟨y, hy⟩ := f.surjective a
        refine ⟨y, g.injective ?_⟩
        rw [hg, hy]
        exact ha
      · intro x
        change S (g (oldEmbed n x))
          (g (newest n)) ↔ A (f x) = true
        rw [hg, hgv]
        exact hb.2.2.2 (f x)
    have hTrans :
        0 < transition K C (A ∘ f) := by
      change 0 < transition K
        (fun x y => R (f x) (f y)) (A ∘ f)
      rw [transitionPullback K f R
        (generalHistoryValid K n α R hR) A]
      exact hp
    refine ⟨g, ?_⟩
    change BirthHistory K (n+1) D
    exact ⟨pullbackValid g S hS,
      C, A ∘ f, hf, hBirth, hTrans⟩

/-- Every strict lower endpoint in a cutoff order
is comparable to every distinction. -/
theorem cutoffLowerComparable :
    ∀ n h
      (x y z : BirthDomain n),
      cutoffOrder n h x y →
      ¬ cutoffOrder n h y x →
      cutoffOrder n h x z ∨
        cutoffOrder n h z x := by
  intro n
  induction n with
  | zero =>
    intro h x
    exact Fin.elim0 x
  | succ n ih =>
    intro h x y z hxy hyx
    cases h with
    | zero =>
      have he : x = y := hxy
      exact False.elim (hyx he.symm)
    | succ h =>
      cases x with
      | none =>
        exact Or.inl True.intro
      | some x =>
        cases y with
        | none => exact False.elim hxy
        | some y =>
          cases z with
          | none => exact Or.inr True.intro
          | some z =>
            exact ih h x y z hxy hyx

/-- Actual canonical histories forbid an edge
together with a causally isolated third event. -/
theorem canonicalHistoryNoIsolatedEdge
    (K : PrecursorKernel)
    (hCov : LocalDiamondCovariant K)
    (n : ℕ)
    (R : BirthDomain n → BirthDomain n → Prop)
    (hR : BirthHistory K n R)
    (x y z : BirthDomain n)
    (hxy : R x y)
    (hyx : ¬ R y x) :
    R x z ∨ R z x := by
  have he := reachableCutoff n K hCov R hR
  subst R
  exact cutoffLowerComparable
    n (cutoffIndex n K) x y z hxy hyx

/-- The same obstruction holds for arbitrary
finite event domains and all positive histories. -/
theorem generalHistoryNoIsolatedEdge
    (K : PrecursorKernel)
    (hCov : LocalDiamondCovariant K)
    (n : ℕ) (β : Type) [Fintype β]
    (S : β → β → Prop)
    (hS : GeneralBirthHistory K n β S)
    (x y z : β)
    (hxy : S x y)
    (hyx : ¬ S y x) :
    S x z ∨ S z x := by
  obtain ⟨f, hf⟩ :=
    generalHistoryRelabel K n β S hS
  obtain ⟨a, rfl⟩ := f.surjective x
  obtain ⟨b, rfl⟩ := f.surjective y
  obtain ⟨c, rfl⟩ := f.surjective z
  exact canonicalHistoryNoIsolatedEdge K hCov n
    (fun x y => S (f x) (f y))
    hf a b c hxy hyx

#print axioms generalHistoryRelabel
#print axioms cutoffLowerComparable
#print axioms canonicalHistoryNoIsolatedEdge
#print axioms generalHistoryNoIsolatedEdge

end

end Chronos.KernelBridge
