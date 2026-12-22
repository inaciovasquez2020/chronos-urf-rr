import PhysicalMotifDecomposition

open MeasureTheory Filter
open Chronos.FourEvent

namespace ChronosFinite

noncomputable section

set_option maxRecDepth 100000
set_option maxHeartbeats 4000000

local instance :
    IsProbabilityMeasure uniform :=
  ⟨physical_uniform_mass_one⟩

local instance :
    IsProbabilityMeasure physicalFourEventMeasure :=
  physical_sample_probability_measure

def physicalSwap01 (x : PhysicalSample) :
    PhysicalSample :=
  (x.2.1, x.1, x.2.2)

def physicalSwap12 (x : PhysicalSample) :
    PhysicalSample :=
  (x.1, x.2.2.1, x.2.1, x.2.2.2)

def physicalSwap23 (x : PhysicalSample) :
    PhysicalSample :=
  (x.1, x.2.1, x.2.2.2, x.2.2.1)

theorem physical_swap01_preserving :
    MeasurePreserving physicalSwap01
      physicalFourEventMeasure
      physicalFourEventMeasure := by

  let μ := uniform
  let τ := μ.prod μ

  have ha :=
    measurePreserving_prodAssoc μ μ τ

  have hs :=
    Measure.measurePreserving_swap
      (μ := μ) (ν := μ)

  have hb :=
    hs.prod (MeasurePreserving.id τ)

  exact ha.comp (hb.comp ha.symm)

theorem physical_swap12_preserving :
    MeasurePreserving physicalSwap12
      physicalFourEventMeasure
      physicalFourEventMeasure := by

  let μ := uniform

  have ha :=
    measurePreserving_prodAssoc μ μ μ

  have hs :=
    Measure.measurePreserving_swap
      (μ := μ) (ν := μ)

  have hb :=
    hs.prod (MeasurePreserving.id μ)

  have hc :=
    ha.comp (hb.comp ha.symm)

  exact (MeasurePreserving.id μ).prod hc

theorem physical_swap23_preserving :
    MeasurePreserving physicalSwap23
      physicalFourEventMeasure
      physicalFourEventMeasure := by

  let μ := uniform

  have hs :=
    Measure.measurePreserving_swap
      (μ := μ) (ν := μ)

  exact
    (MeasurePreserving.id μ).prod
      ((MeasurePreserving.id μ).prod hs)

def physicalSamplePermute
    (p : Perm4) (x : PhysicalSample) :
    PhysicalSample :=
  (physicalSampleLabel x p.1,
   physicalSampleLabel x p.2.1,
   physicalSampleLabel x p.2.2.1,
   physicalSampleLabel x p.2.2.2)

theorem physical_permutation_preserving
    (p : Perm4)
    (hp : p ∈ permutations4) :
    MeasurePreserving (physicalSamplePermute p)
      physicalFourEventMeasure
      physicalFourEventMeasure := by

  simp only [permutations4,
    List.mem_cons, List.not_mem_nil, or_false] at hp

  rcases hp with rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl
  · exact (MeasurePreserving.id physicalFourEventMeasure)
  · exact (physical_swap23_preserving.comp (MeasurePreserving.id physicalFourEventMeasure))
  · exact (physical_swap12_preserving.comp (MeasurePreserving.id physicalFourEventMeasure))
  · exact (physical_swap23_preserving.comp (physical_swap12_preserving.comp (MeasurePreserving.id physicalFourEventMeasure)))
  · exact (physical_swap12_preserving.comp (physical_swap23_preserving.comp (MeasurePreserving.id physicalFourEventMeasure)))
  · exact (physical_swap12_preserving.comp (physical_swap23_preserving.comp (physical_swap12_preserving.comp (MeasurePreserving.id physicalFourEventMeasure))))
  · exact (physical_swap01_preserving.comp (MeasurePreserving.id physicalFourEventMeasure))
  · exact (physical_swap23_preserving.comp (physical_swap01_preserving.comp (MeasurePreserving.id physicalFourEventMeasure)))
  · exact (physical_swap12_preserving.comp (physical_swap01_preserving.comp (MeasurePreserving.id physicalFourEventMeasure)))
  · exact (physical_swap23_preserving.comp (physical_swap12_preserving.comp (physical_swap01_preserving.comp (MeasurePreserving.id physicalFourEventMeasure))))
  · exact (physical_swap12_preserving.comp (physical_swap23_preserving.comp (physical_swap01_preserving.comp (MeasurePreserving.id physicalFourEventMeasure))))
  · exact (physical_swap12_preserving.comp (physical_swap23_preserving.comp (physical_swap12_preserving.comp (physical_swap01_preserving.comp (MeasurePreserving.id physicalFourEventMeasure)))))
  · exact (physical_swap01_preserving.comp (physical_swap12_preserving.comp (MeasurePreserving.id physicalFourEventMeasure)))
  · exact (physical_swap23_preserving.comp (physical_swap01_preserving.comp (physical_swap12_preserving.comp (MeasurePreserving.id physicalFourEventMeasure))))
  · exact (physical_swap01_preserving.comp (physical_swap12_preserving.comp (physical_swap01_preserving.comp (MeasurePreserving.id physicalFourEventMeasure))))
  · exact (physical_swap23_preserving.comp (physical_swap01_preserving.comp (physical_swap12_preserving.comp (physical_swap01_preserving.comp (MeasurePreserving.id physicalFourEventMeasure)))))
  · exact (physical_swap12_preserving.comp (physical_swap23_preserving.comp (physical_swap01_preserving.comp (physical_swap12_preserving.comp (MeasurePreserving.id physicalFourEventMeasure)))))
  · exact (physical_swap12_preserving.comp (physical_swap23_preserving.comp (physical_swap01_preserving.comp (physical_swap12_preserving.comp (physical_swap01_preserving.comp (MeasurePreserving.id physicalFourEventMeasure))))))
  · exact (physical_swap01_preserving.comp (physical_swap12_preserving.comp (physical_swap23_preserving.comp (MeasurePreserving.id physicalFourEventMeasure))))
  · exact (physical_swap01_preserving.comp (physical_swap12_preserving.comp (physical_swap23_preserving.comp (physical_swap12_preserving.comp (MeasurePreserving.id physicalFourEventMeasure)))))
  · exact (physical_swap01_preserving.comp (physical_swap12_preserving.comp (physical_swap23_preserving.comp (physical_swap01_preserving.comp (MeasurePreserving.id physicalFourEventMeasure)))))
  · exact (physical_swap01_preserving.comp (physical_swap12_preserving.comp (physical_swap23_preserving.comp (physical_swap12_preserving.comp (physical_swap01_preserving.comp (MeasurePreserving.id physicalFourEventMeasure))))))
  · exact (physical_swap01_preserving.comp (physical_swap12_preserving.comp (physical_swap23_preserving.comp (physical_swap01_preserving.comp (physical_swap12_preserving.comp (MeasurePreserving.id physicalFourEventMeasure))))))
  · exact (physical_swap01_preserving.comp (physical_swap12_preserving.comp (physical_swap23_preserving.comp (physical_swap01_preserving.comp (physical_swap12_preserving.comp (physical_swap01_preserving.comp (MeasurePreserving.id physicalFourEventMeasure)))))))

theorem physical_sample_permute_label
    (p : Perm4)
    (x : PhysicalSample)
    (i : Nat) :
    physicalSampleLabel
        (physicalSamplePermute p x) i =
      physicalSampleLabel x (probabilityLabel p i) := by

  cases i with
  | zero => rfl
  | succ i =>
      cases i with
      | zero => rfl
      | succ i =>
          cases i with
          | zero => rfl
          | succ i => rfl

def physicalLabeledMotif
    (edges : List (Nat × Nat))
    (x : PhysicalSample) : ℝ :=
  if edges.all
      (fun e => physicalBoolRelation x e.1 e.2)
  then 1 else 0

theorem physical_motif_test_measurable
    (edges : List (Nat × Nat)) :
    MeasurableSet
      {x : PhysicalSample |
        edges.all
          (fun e => physicalBoolRelation x e.1 e.2)
          = true} := by

  induction edges with
  | nil =>
      simp
  | cons e es ih =>

      have he :
          MeasurableSet
            {x : PhysicalSample |
              physicalBoolRelation x e.1 e.2 = true} :=
        (physical_bool_measurable e.1 e.2)
          (measurableSet_singleton true)

      simpa only [List.all_cons, Bool.and_eq_true]
        using he.inter ih

theorem physical_labeled_motif_measurable
    (edges : List (Nat × Nat)) :
    Measurable (physicalLabeledMotif edges) := by

  unfold physicalLabeledMotif

  exact Measurable.ite
    (physical_motif_test_measurable edges)
    measurable_const measurable_const

theorem physical_permuted_motif_test
    (edges : List (Nat × Nat))
    (p : Perm4)
    (x : PhysicalSample) :
    edges.all
      (fun e =>
        physicalBoolRelation
          (physicalSamplePermute p x) e.1 e.2) =
      edges.all
        (fun e =>
          physicalBoolRelation x
            (probabilityLabel p e.1)
            (probabilityLabel p e.2)) := by

  induction edges with
  | nil => rfl
  | cons e es ih =>
      have hprop :
          physicalChronologicalBefore
            (physicalSampleLabel (physicalSamplePermute p x) e.1)
            (physicalSampleLabel (physicalSamplePermute p x) e.2) ↔
          physicalChronologicalBefore
            (physicalSampleLabel x (probabilityLabel p e.1))
            (physicalSampleLabel x (probabilityLabel p e.2)) := by
        rw [physical_sample_permute_label,
          physical_sample_permute_label]

      have hh :
          physicalBoolRelation
            (physicalSamplePermute p x) e.1 e.2 =
          physicalBoolRelation x
            (probabilityLabel p e.1)
            (probabilityLabel p e.2) := by

        classical

        by_cases h :
          physicalChronologicalBefore
            (physicalSampleLabel (physicalSamplePermute p x) e.1)
            (physicalSampleLabel (physicalSamplePermute p x) e.2)

        · have hr := hprop.mp h
          simp [physicalBoolRelation, h, hr]

        · have hr :
              ¬ physicalChronologicalBefore
                (physicalSampleLabel x (probabilityLabel p e.1))
                (physicalSampleLabel x (probabilityLabel p e.2)) :=
            fun hr => h (hprop.mpr hr)
          simp [physicalBoolRelation, h, hr]

      simp only [List.all_cons, hh, ih]

def physicalLabeledExpectation
    (edges : List (Nat × Nat)) : ℝ :=
  ∫ x, physicalLabeledMotif edges x
    ∂physicalFourEventMeasure

theorem physical_permutation_integral
    (edges : List (Nat × Nat))
    (p : Perm4)
    (hp : p ∈ permutations4) :
    (∫ x,
      physicalLabeledMotif edges
        (physicalSamplePermute p x)
      ∂physicalFourEventMeasure) =
        physicalLabeledExpectation edges := by

  have h :=
    physical_permutation_preserving p hp

  have hm :
      AEStronglyMeasurable
        (physicalLabeledMotif edges)
        (Measure.map
          (physicalSamplePermute p)
          physicalFourEventMeasure) :=
    (physical_labeled_motif_measurable edges).aestronglyMeasurable

  unfold physicalLabeledExpectation

  calc
    _ = ∫ x, physicalLabeledMotif edges x
        ∂Measure.map
          (physicalSamplePermute p)
          physicalFourEventMeasure :=
      (integral_map h.measurable.aemeasurable hm).symm

    _ = _ := by rw [h.map_eq]

theorem physical_motif_filter_sum
    (l : List Perm4)
    (edges : List (Nat × Nat))
    (x : PhysicalSample) :
    ((l.filter fun p =>
      edges.all fun e =>
        physicalBoolRelation x
          (probabilityLabel p e.1)
          (probabilityLabel p e.2)).length : ℝ) =
      (l.map fun p =>
        physicalLabeledMotif edges
          (physicalSamplePermute p x)).sum := by

  induction l with
  | nil => simp
  | cons p ps ih =>

      have h := physical_permuted_motif_test edges p x

      cases he :
        edges.all
          (fun e =>
            physicalBoolRelation x
              (probabilityLabel p e.1)
              (probabilityLabel p e.2)) <;>

        simp [List.filter_cons, he,
          physicalLabeledMotif, h, ih] <;> ring

theorem physical_motif_list_integral
    (l : List Perm4)
    (edges : List (Nat × Nat))
    (hl : ∀ p ∈ l, p ∈ permutations4) :
    Integrable
      (fun x =>
        (l.map fun p =>
          physicalLabeledMotif edges
            (physicalSamplePermute p x)).sum)
      physicalFourEventMeasure ∧
    (∫ x,
      (l.map fun p =>
        physicalLabeledMotif edges
          (physicalSamplePermute p x)).sum
        ∂physicalFourEventMeasure) =
      (l.length : ℝ) *
        physicalLabeledExpectation edges := by

  induction l with
  | nil =>
      simp
  | cons p ps ih =>

      have hp := hl p (by simp)

      have ht :=
        ih (fun q hq => hl q (by simp [hq]))

      have hm :=
        (physical_permutation_preserving p hp).measurable

      have hi :
          Integrable
            (fun x =>
              physicalLabeledMotif edges
                (physicalSamplePermute p x))
            physicalFourEventMeasure := by

        apply Integrable.of_bound
          ((physical_labeled_motif_measurable edges).comp hm).aestronglyMeasurable
          1

        filter_upwards [] with x

        simp only [Function.comp_apply, physicalLabeledMotif]

        split <;> simp

      constructor

      · simpa only [List.map_cons, List.sum_cons]
          using hi.add ht.1

      · simp only [List.map_cons, List.sum_cons,
          List.length_cons, Nat.cast_succ]

        rw [integral_add hi ht.1,
          physical_permutation_integral edges p hp,
          ht.2]

        ring

theorem physical_motif_exchangeability
    (edges : List (Nat × Nat)) :
    physicalMotifExpectation edges =
      physicalLabeledExpectation edges := by

  unfold physicalMotifExpectation

  calc
    _ =
        ∫ x,
          (permutations4.map fun p =>
            physicalLabeledMotif edges
              (physicalSamplePermute p x)).sum / 24
          ∂physicalFourEventMeasure := by

      apply integral_congr_ae
      filter_upwards [] with x

      unfold physicalMotifFrequency

      rw [physical_motif_count_semantic,
        physical_motif_filter_sum]

    _ = (1 / 24 : ℝ) *
        ∫ x,
          (permutations4.map fun p =>
            physicalLabeledMotif edges
              (physicalSamplePermute p x)).sum
          ∂physicalFourEventMeasure := by

      rw [← integral_const_mul]
      apply integral_congr_ae
      filter_upwards [] with x
      ring

    _ = _ := by

      rw [(physical_motif_list_integral
        permutations4 edges
        (fun p hp => hp)).2,
        permutation_count]

      norm_num <;> ring

end

end ChronosFinite

#print axioms ChronosFinite.physical_swap01_preserving
#print axioms ChronosFinite.physical_swap12_preserving
#print axioms ChronosFinite.physical_swap23_preserving
#print axioms ChronosFinite.physical_permutation_preserving
#print axioms ChronosFinite.physical_sample_permute_label
#print axioms ChronosFinite.physical_motif_test_measurable
#print axioms ChronosFinite.physical_labeled_motif_measurable
#print axioms ChronosFinite.physical_permuted_motif_test
#print axioms ChronosFinite.physical_permutation_integral
#print axioms ChronosFinite.physical_motif_filter_sum
#print axioms ChronosFinite.physical_motif_list_integral
#print axioms ChronosFinite.physical_motif_exchangeability

