import PhysicalMotifMeasure

open MeasureTheory Filter
open scoped BigOperators

namespace ChronosFinite

noncomputable section

set_option maxRecDepth 100000
set_option maxHeartbeats 4000000

theorem physical_encoded_relation_match
    (x : PhysicalSample)
    (i j : Nat)
    (hi : i < 4)
    (hj : j < 4) :
    precedes (physicalEventEncoding x) i j =
      physicalBoolRelation x i j := by

  exact four_event_relation_encoding_complete
    (physicalBoolRelation x)
    (physical_bool_irreflexive x)
    (physical_bool_asymmetric x)
    i j hi hj

theorem physical_permutation_labels_bounded
    (p : Perm4)
    (hp : p ∈ permutations4)
    (i : Nat) :
    probabilityLabel p i < 4 := by

  have h :
      permutations4.all
        (fun q =>
          decide
            (q.1 < 4 ∧ q.2.1 < 4 ∧
              q.2.2.1 < 4 ∧ q.2.2.2 < 4)) =
        true := by
    decide

  have hq :=
    (List.all_eq_true.mp h) p hp

  have hb :
      p.1 < 4 ∧ p.2.1 < 4 ∧
        p.2.2.1 < 4 ∧ p.2.2.2 < 4 :=
    of_decide_eq_true hq

  unfold probabilityLabel

  split <;> omega

private theorem motif_filter_congr
    (l : List Perm4)
    (f g : Perm4 → Bool)
    (h : ∀ p ∈ l, f p = g p) :
    l.filter f = l.filter g := by

  induction l with
  | nil =>
      rfl
  | cons p ps ih =>
      have hp := h p (by simp)
      have hs :=
        ih (fun q hq => h q (by simp [hq]))
      simp only [List.filter_cons, hp, hs]

theorem physical_motif_count_semantic
    (x : PhysicalSample)
    (edges : List (Nat × Nat)) :
    positiveMotifCount
        (physicalEventEncoding x) edges =
      (permutations4.filter fun p =>
        edges.all fun e =>
          physicalBoolRelation x
            (probabilityLabel p e.1)
            (probabilityLabel p e.2)).length := by

  unfold positiveMotifCount

  apply congrArg List.length
  apply motif_filter_congr

  intro p hp

  induction edges with
  | nil =>
      rfl
  | cons e es ih =>
      simp only [List.all_cons]
      rw [physical_encoded_relation_match
        x _ _
        (physical_permutation_labels_bounded p hp _)
        (physical_permutation_labels_bounded p hp _)]
      rw [ih]

def finalMotifEdges (i : Fin 13) :
    List (Nat × Nat) :=
  match i.val with
  | 0 => [(0,1)]
  | 1 => [(0,1),(0,2)]
  | 2 => [(0,2),(1,2)]
  | 3 => [(0,1),(0,2),(1,2)]
  | 4 => [(0,2),(0,3),(1,2)]
  | 5 => [(0,3),(1,3),(2,3)]
  | 6 => [(0,1),(0,2),(0,3),(1,2)]
  | 7 => [(0,2),(0,3),(1,2),(1,3)]
  | 8 => [(0,1),(0,3),(1,3),(2,3)]
  | 9 => [(0,1),(0,2),(0,3),(1,2),(1,3)]
  | 10 => [(0,1),(0,2),(0,3),(1,3),(2,3)]
  | 11 => [(0,2),(0,3),(1,2),(1,3),(2,3)]
  | _ => [(0,1),(0,2),(0,3),(1,2),(1,3),(2,3)]

def finalMotifCoefficient (i : Fin 13) : Int :=
  match i.val with
  | 0 => 240
  | 1 => 240
  | 2 => -480
  | 3 => 480
  | 4 => -384
  | 5 => 240
  | 6 => 384
  | 7 => 144
  | 8 => -96
  | 9 => -144
  | 10 => -144
  | 11 => -384
  | _ => 384

def physicalMotifExpectation
    (edges : List (Nat × Nat)) : ℝ :=
  ∫ x, physicalMotifFrequency edges x
    ∂physicalFourEventMeasure

theorem physical_motif_pointwise_decomposition
    (x : PhysicalSample) :
    (probabilityMotifNumerator
      (physicalEventEncoding x) : ℝ) / 2880 =
      ∑ i : Fin 13,
        ((finalMotifCoefficient i : ℝ) / 120) *
          physicalMotifFrequency (finalMotifEdges i) x := by

  simp [
    Fin.sum_univ_succ,
    probabilityMotifNumerator,
    finalMotifCoefficient,
    finalMotifEdges,
    physicalMotifFrequency] <;> ring

local instance :
    IsProbabilityMeasure physicalFourEventMeasure :=
  physical_sample_probability_measure

theorem physical_probability_motif_decomposition :
    physicalFourEventProbability =
      ∑ i : Fin 13,
        ((finalMotifCoefficient i : ℝ) / 120) *
          physicalMotifExpectation (finalMotifEdges i) := by

  rw [physical_four_event_expectation]

  calc
    _ =
        ∫ x, ∑ i : Fin 13,
          ((finalMotifCoefficient i : ℝ) / 120) *
            physicalMotifFrequency (finalMotifEdges i) x
          ∂physicalFourEventMeasure := by

      apply integral_congr_ae

      exact Filter.Eventually.of_forall
        physical_motif_pointwise_decomposition

    _ =
        ∑ i : Fin 13,
          ∫ x,
            ((finalMotifCoefficient i : ℝ) / 120) *
              physicalMotifFrequency (finalMotifEdges i) x
            ∂physicalFourEventMeasure := by

      apply integral_finset_sum
      intro i hi

      exact
        (physical_motif_integrable
          (finalMotifEdges i)).const_mul _

    _ = _ := by
      simp only [integral_const_mul,
        physicalMotifExpectation]

end

end ChronosFinite

#print axioms ChronosFinite.physical_encoded_relation_match
#print axioms ChronosFinite.physical_permutation_labels_bounded
#print axioms ChronosFinite.physical_motif_count_semantic
#print axioms ChronosFinite.physical_motif_pointwise_decomposition
#print axioms ChronosFinite.physical_probability_motif_decomposition

