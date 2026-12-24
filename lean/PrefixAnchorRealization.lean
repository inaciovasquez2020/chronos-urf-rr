import PrefixAnchorCertificate

namespace ChronosFinite.Perturbation

noncomputable section

theorem physical_precedes_iff
    (x : PhysicalSample) (i j : Fin 4) :
    precedes (physicalEventEncoding x) i.val j.val = true ↔
      physicalChronologicalBefore
        (physicalSampleLabel x i.val)
        (physicalSampleLabel x j.val) := by
  classical
  rw [physical_encoded_relation_match
    x i.val j.val i.isLt j.isLt]
  simp [physicalBoolRelation]

theorem physical_anchor_minimum_certificate
    (x : PhysicalSample) (a : Fin 4)
    (h : ∀ j : Fin 4, j ≠ a →
      physicalChronologicalBefore
        (physicalSampleLabel x a.val)
        (physicalSampleLabel x j.val)) :
    anchorMinimum (physicalEventEncoding x) a = true := by
  unfold anchorMinimum
  apply List.all_eq_true.mpr
  intro j hj
  by_cases he : j = a
  · simp [he]
  · simp only [if_neg he]
    exact (physical_precedes_iff x a j).mpr (h j he)

theorem physical_anchor_maximum_star_certificate
    (x : PhysicalSample) (a : Fin 4)
    (hbefore : ∀ i : Fin 4, i ≠ a →
      physicalChronologicalBefore
        (physicalSampleLabel x i.val)
        (physicalSampleLabel x a.val))
    (hother : ∀ i j : Fin 4, i ≠ j → j ≠ a →
      ¬ physicalChronologicalBefore
        (physicalSampleLabel x i.val)
        (physicalSampleLabel x j.val)) :
    anchorMaximumStar (physicalEventEncoding x) a = true := by
  unfold anchorMaximumStar
  apply List.all_eq_true.mpr
  intro i hi
  apply List.all_eq_true.mpr
  intro j hj
  by_cases hij : i = j
  · simp [hij]
  · simp only [if_neg hij]
    by_cases hja : j = a
    · subst j
      simp only [if_pos rfl]
      exact (physical_precedes_iff x i a).mpr
        (hbefore i hij)
    · simp only [if_neg hja]
      have hn :
          precedes (physicalEventEncoding x)
            i.val j.val ≠ true := by
        intro ht
        exact hother i j hij hja
          ((physical_precedes_iff x i j).mp ht)
      cases hb : precedes (physicalEventEncoding x)
        i.val j.val
      · rfl
      · exact (hn hb).elim

theorem physical_anchor_minimum_observable
    (x : PhysicalSample) (a : Fin 4)
    (h : ∀ j : Fin 4, j ≠ a →
      physicalChronologicalBefore
        (physicalSampleLabel x a.val)
        (physicalSampleLabel x j.val)) :
    physicalPrefixObservable x = 1 := by
  unfold physicalPrefixObservable
  exact anchor_minimum_probability
    (physicalEventEncoding x)
    (physical_encoding_bound x)
    (physical_encoding_strict x)
    a
    (physical_anchor_minimum_certificate x a h)

theorem physical_anchor_maximum_star_observable
    (x : PhysicalSample) (a : Fin 4)
    (hbefore : ∀ i : Fin 4, i ≠ a →
      physicalChronologicalBefore
        (physicalSampleLabel x i.val)
        (physicalSampleLabel x a.val))
    (hother : ∀ i j : Fin 4, i ≠ j → j ≠ a →
      ¬ physicalChronologicalBefore
        (physicalSampleLabel x i.val)
        (physicalSampleLabel x j.val)) :
    physicalPrefixObservable x = 0 := by
  unfold physicalPrefixObservable
  exact anchor_maximum_star_probability
    (physicalEventEncoding x)
    (physical_encoding_bound x)
    (physical_encoding_strict x)
    a
    (physical_anchor_maximum_star_certificate
      x a hbefore hother)

end

end ChronosFinite.Perturbation
