import FinitePosetInterval

open MeasureTheory Set
open scoped ENNReal BigOperators Classical

noncomputable section

namespace Chronos.ContinuumCertificate

theorem endpointPair_card (m : ℕ) : Fintype.card (EndpointPair m) = m * (m - 1) := by
  let s := (Finset.univ : Finset (Fin m)).offDiag
  have e : EndpointPair m ≃ ↥s := Equiv.subtypeEquivRight (fun p => by simp [s])
  rw [Fintype.card_congr e, Fintype.card_coe]
  simp [s, Finset.offDiag_card, Nat.mul_sub_left_distrib]

theorem openIntervalCount_le_card_sub_two {α : Type*} [Fintype α] [PartialOrder α]
    (a b : α) : openIntervalCount a b ≤ Fintype.card α - 2 := by
  by_cases hab : a = b
  · subst b
    have hempty : ((Finset.univ : Finset α).filter (fun z => a < z ∧ z < a)) = ∅ := by
      ext z
      constructor
      · intro hz
        have h := (Finset.mem_filter.mp hz).2
        exact (lt_asymm h.1 h.2).elim
      · simp
    simp [openIntervalCount, hempty]
  · let s := (Finset.univ : Finset α).filter (fun z => a < z ∧ z < b)
    have ha : a ∉ s := by simp [s]
    have hb : b ∉ insert a s := by simp [s, Ne.symm hab]
    have h := Finset.card_le_univ (insert b (insert a s))
    rw [Finset.card_insert_of_notMem hb, Finset.card_insert_of_notMem ha] at h
    change s.card ≤ Fintype.card α - 2
    omega

theorem openInterval_normalization_le {α : Type*} [Fintype α] [PartialOrder α]
    (hN : 2 < Fintype.card α) (a b : α) :
    |(openIntervalCount a b : ℝ) / (Fintype.card α : ℝ) -
      (openIntervalCount a b : ℝ) / ((Fintype.card α : ℝ) - 2)| ≤
      2 / (Fintype.card α : ℝ) := by
  let N : ℝ := Fintype.card α
  let k : ℝ := openIntervalCount a b
  change |k / N - k / (N - 2)| ≤ 2 / N
  have hN' : 2 < N := by
    dsimp [N]
    exact_mod_cast hN
  have hN0 : 0 < N := by linarith
  have hN2 : 0 < N - 2 := by linarith
  have hk0 : 0 ≤ k := by positivity
  have hk : k ≤ N - 2 := by
    have h := openIntervalCount_le_card_sub_two a b
    have hcast : k ≤ ((Fintype.card α - 2 : ℕ) : ℝ) := by
      dsimp [k]
      exact_mod_cast h
    simpa only [Nat.cast_sub (Nat.le_of_lt hN), Nat.cast_ofNat] using hcast
  have hdiff : k / N - k / (N - 2) = -(2 * k / (N * (N - 2))) := by
    field_simp
    <;> ring
  rw [hdiff, abs_neg, abs_of_nonneg (div_nonneg (by positivity) (by positivity))]
  calc
    _ ≤ 2 * (N - 2) / (N * (N - 2)) := by gcongr
    _ = _ := by field_simp

theorem finite_poset_normalized_interval_coupling {α β : Type*}
    [MeasurableSpace α] [MeasurableSingletonClass α] [Fintype α] [Nonempty α]
    [PartialOrder α] [MeasurableSpace β] (ζ : Measure β) [IsProbabilityMeasure ζ]
    (S : β × β → Prop) (hS : MeasurableSet {z | S z})
    (hN : 2 < Fintype.card α) (m r : ℕ) (hr : 0 < r) (t : ℝ) (ht : 0 < t) :
    let R := fun q : α × α => q.1 < q.2
    ∃ Γ : Measure (Sample α m r × Sample β m r),
      Measure.map Prod.fst Γ = sampleLaw uniformVertex m r ∧
      Measure.map Prod.snd Γ = sampleLaw ζ m r ∧
      Γ {w | orderPattern R w.1 ≠ orderPattern S w.2 ∨
        ∃ p : EndpointPair m, 2 * t + 2 / (Fintype.card α : ℝ) <
          |(openIntervalCount (w.1.1 p.val.1) (w.1.1 p.val.2) : ℝ) /
              ((Fintype.card α : ℝ) - 2) - intervalMass ζ S w.2.1 p|} ≤
        ENNReal.ofReal ((∑ i : OrderPattern m r,
          |(sampleLaw uniformVertex m r {x | orderPattern R x = i}).toReal -
           (sampleLaw ζ m r {y | orderPattern S y = i}).toReal|) / 2) +
        ((m * (m - 1) : ℕ) : ℝ≥0∞) * ENNReal.ofReal (1 / (2 * (r : ℝ) * t ^ 2)) := by
  obtain ⟨Γ, h₁, h₂, hbound⟩ :=
    finite_poset_iid_interval_coupling (α := α) ζ S hS m r hr t ht
  rw [endpointPair_card] at hbound
  refine ⟨Γ, h₁, h₂, (measure_mono ?_).trans hbound⟩
  rintro w (hmismatch | ⟨p, hp⟩)
  · exact Or.inl hmismatch
  · right
    refine ⟨p, ?_⟩
    let K : ℝ := openIntervalCount (w.1.1 p.val.1) (w.1.1 p.val.2)
    let N : ℝ := Fintype.card α
    let v := intervalMass ζ S w.2.1 p
    change 2 * t + 2 / N < |K / (N - 2) - v| at hp
    change 2 * t < |K / N - v|
    have hnorm : |K / (N - 2) - K / N| ≤ 2 / N := by
      rw [abs_sub_comm]
      exact openInterval_normalization_le hN _ _
    have htri : |K / (N - 2) - v| ≤ |K / (N - 2) - K / N| + |K / N - v| :=
      abs_sub_le _ _ _
    linarith

end Chronos.ContinuumCertificate

#print axioms Chronos.ContinuumCertificate.endpointPair_card
#print axioms Chronos.ContinuumCertificate.openIntervalCount_le_card_sub_two
#print axioms Chronos.ContinuumCertificate.openInterval_normalization_le
#print axioms Chronos.ContinuumCertificate.finite_poset_normalized_interval_coupling
