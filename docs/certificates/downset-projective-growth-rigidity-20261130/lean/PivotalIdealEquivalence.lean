import Mathlib.Data.Fintype.Card
import Mathlib.Data.Fintype.Sum

namespace Chronos.ReverseSelection

universe u

variable {α : Type u} [PartialOrder α]

set_option maxHeartbeats 400000

/-- Downward-closed predicates on an induced subposet.
The domain predicate specifies the underlying subposet. -/
def IdealOn (D : α → Prop) :=
  {p : α → Prop //
    (∀ x, p x → D x) ∧
    (∀ x y, D x → x ≤ y → p y → p x)}

/-- The induced subposet obtained by deleting the pivot. -/
def Deleted (b : α) (x : α) : Prop :=
  x ≠ b

/-- The induced subposet transverse to the pivot. -/
def Transverse (b : α) (x : α) : Prop :=
  ¬ x ≤ b ∧ ¬ b ≤ x

private theorem ideal_ext {D : α → Prop}
    {I J : IdealOn D}
    (h : ∀ x, I.1 x ↔ J.1 x) :
    I = J := by
  apply Subtype.ext
  funext x
  exact propext (h x)

/-- Restriction to the deleted subposet. -/
def erasePivot (b : α)
    (I : IdealOn (fun _ : α => True)) :
    IdealOn (Deleted b) :=
  ⟨fun x => I.1 x ∧ Deleted b x, by
    constructor
    · intro x hx
      exact hx.2
    · intro x y hx hxy hy
      exact ⟨I.2.2 x y trivial hxy hy.1, hx⟩⟩

/-- Restriction to the transverse subposet. -/
def restrictTransverse (b : α)
    (I : IdealOn (fun _ : α => True)) :
    IdealOn (Transverse b) :=
  ⟨fun x => I.1 x ∧ Transverse b x, by
    constructor
    · intro x hx
      exact hx.2
    · intro x y hx hxy hy
      exact ⟨I.2.2 x y trivial hxy hy.1, hx⟩⟩

/-- Canonical extension by downward closure. -/
def canonicalExtension (b : α)
    (J : IdealOn (Deleted b)) :
    IdealOn (fun _ : α => True) :=
  ⟨fun x => ∃ y, J.1 y ∧ x ≤ y, by
    constructor
    · intro x hx
      trivial
    · intro x y hx hxy hy
      obtain ⟨z, hz, hyz⟩ := hy
      exact ⟨z, hz, le_trans hxy hyz⟩⟩

/-- Exceptional extension: the principal ideal of b
together with a transverse ideal. -/
def exceptionalExtension (b : α)
    (A : IdealOn (Transverse b)) :
    IdealOn (fun _ : α => True) :=
  ⟨fun x => x ≤ b ∨ A.1 x, by
    constructor
    · intro x hx
      trivial
    · intro x y hx hxy hy
      rcases hy with hyb | hyA
      · exact Or.inl (le_trans hxy hyb)
      · by_cases hxb : x ≤ b
        · exact Or.inl hxb
        · have hnot : ¬ b ≤ x := by
            intro hbx
            exact (A.2.1 y hyA).2
              (le_trans hbx hxy)
          exact Or.inr
            (A.2.2 x y ⟨hxb, hnot⟩ hxy hyA)⟩

/-- The pivot belongs to I but no strict successor
of the pivot belongs to I. -/
def Exceptional (b : α)
    (I : IdealOn (fun _ : α => True)) : Prop :=
  I.1 b ∧
    ¬ ∃ y, Deleted b y ∧ I.1 y ∧ b ≤ y

/-- Classify an ideal by its canonical or exceptional
representation. -/
noncomputable def classifyIdeal (b : α)
    (I : IdealOn (fun _ : α => True)) :
    IdealOn (Deleted b) ⊕ IdealOn (Transverse b) := by
  classical
  exact if Exceptional b I then
    Sum.inr (restrictTransverse b I)
  else
    Sum.inl (erasePivot b I)

/-- Reconstruct an ideal from either class. -/
def reconstructIdeal (b : α) :
    IdealOn (Deleted b) ⊕ IdealOn (Transverse b) →
      IdealOn (fun _ : α => True)
  | Sum.inl J => canonicalExtension b J
  | Sum.inr A => exceptionalExtension b A

/-- Actual order-ideal equivalence.

No finiteness, dimension, metric, embedding,
probability law, or cardinality identity is assumed. -/
noncomputable def pivotalIdealEquiv (b : α) :
    IdealOn (fun _ : α => True) ≃
      (IdealOn (Deleted b) ⊕ IdealOn (Transverse b)) where
  toFun := classifyIdeal b
  invFun := reconstructIdeal b
  left_inv := by
    classical
    intro I
    by_cases h : Exceptional b I
    · change reconstructIdeal b (classifyIdeal b I) = I
      simp only [classifyIdeal, if_pos h, reconstructIdeal]
      apply ideal_ext
      intro x
      change
        (x ≤ b ∨ (I.1 x ∧ Transverse b x)) ↔ I.1 x
      constructor
      · intro hx
        rcases hx with hxb | hxT
        · exact I.2.2 x b trivial hxb h.1
        · exact hxT.1
      · intro hx
        by_cases hxb : x ≤ b
        · exact Or.inl hxb
        · have hne : Deleted b x := by
            intro he
            subst x
            exact hxb le_rfl
          have hnot : ¬ b ≤ x := by
            intro hbx
            exact h.2 ⟨x, hne, hx, hbx⟩
          exact Or.inr ⟨hx, hxb, hnot⟩
    · change reconstructIdeal b (classifyIdeal b I) = I
      simp only [classifyIdeal, if_neg h, reconstructIdeal]
      apply ideal_ext
      intro x
      change
        (∃ y, (I.1 y ∧ Deleted b y) ∧ x ≤ y) ↔ I.1 x
      constructor
      · intro hx
        obtain ⟨y, hy, hxy⟩ := hx
        exact I.2.2 x y trivial hxy hy.1
      · intro hx
        by_cases hxb : x = b
        · subst x
          by_cases hU :
              ∃ y, Deleted b y ∧ I.1 y ∧ b ≤ y
          · obtain ⟨y, hy, hyI, hby⟩ := hU
            exact ⟨y, ⟨hyI, hy⟩, hby⟩
          · exact False.elim (h ⟨hx, hU⟩)
        · exact ⟨x, ⟨hx, hxb⟩, le_rfl⟩
  right_inv := by
    classical
    intro s
    cases s with
    | inl J =>
      change classifyIdeal b (canonicalExtension b J) =
        Sum.inl J
      have h : ¬ Exceptional b (canonicalExtension b J) := by
        intro he
        obtain ⟨y, hy, hby⟩ := he.1
        exact he.2
          ⟨y, J.2.1 y hy, ⟨y, hy, le_rfl⟩, hby⟩
      have hJ : erasePivot b (canonicalExtension b J) = J := by
        apply ideal_ext
        intro x
        change
          ((∃ y, J.1 y ∧ x ≤ y) ∧ Deleted b x) ↔ J.1 x
        constructor
        · intro hx
          obtain ⟨⟨y, hy, hxy⟩, hxD⟩ := hx
          exact J.2.2 x y hxD hxy hy
        · intro hx
          exact ⟨⟨x, hx, le_rfl⟩, J.2.1 x hx⟩
      simp only [classifyIdeal, if_neg h, hJ]
    | inr A =>
      change classifyIdeal b (exceptionalExtension b A) =
        Sum.inr A
      have h : Exceptional b (exceptionalExtension b A) := by
        constructor
        · exact Or.inl le_rfl
        · intro hU
          obtain ⟨y, hy, hyI, hby⟩ := hU
          change y ≤ b ∨ A.1 y at hyI
          rcases hyI with hyb | hyA
          · exact hy (le_antisymm hyb hby)
          · exact (A.2.1 y hyA).2 hby
      have hA :
          restrictTransverse b (exceptionalExtension b A) = A := by
        apply ideal_ext
        intro x
        change
          ((x ≤ b ∨ A.1 x) ∧ Transverse b x) ↔ A.1 x
        constructor
        · intro hx
          rcases hx.1 with hxb | hxA
          · exact False.elim (hx.2.1 hxb)
          · exact hxA
        · intro hx
          exact ⟨Or.inr hx, A.2.1 x hx⟩
      simp only [classifyIdeal, if_pos h, hA]

/-- Pivotal deletion count derived from the actual
structural equivalence. -/
theorem pivotalIdealCard (b : α)
    [Fintype (IdealOn (fun _ : α => True))]
    [Fintype (IdealOn (Deleted b))]
    [Fintype (IdealOn (Transverse b))] :
    Fintype.card (IdealOn (fun _ : α => True)) =
      Fintype.card (IdealOn (Deleted b)) +
      Fintype.card (IdealOn (Transverse b)) := by
  calc
    _ = Fintype.card
        (IdealOn (Deleted b) ⊕ IdealOn (Transverse b)) :=
      Fintype.card_congr (pivotalIdealEquiv b)
    _ = _ := Fintype.card_sum

#print axioms pivotalIdealEquiv
#print axioms pivotalIdealCard

end Chronos.ReverseSelection
