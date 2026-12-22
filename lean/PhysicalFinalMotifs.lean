import PhysicalNExact
import PhysicalNestedMotifExact
import PhysicalElementaryMotifs
import PhysicalBipartiteExact
import Mathlib.Tactic

open MeasureTheory Set
open scoped ENNReal

namespace ChronosFinite

noncomputable section

set_option maxHeartbeats 8000000

private theorem final_labeled_nonnegative
    (edges : List (ℕ × ℕ)) :
    0 ≤ physicalLabeledExpectation edges := by
  unfold physicalLabeledExpectation
  apply integral_nonneg
  intro x
  unfold physicalLabeledMotif
  split <;> norm_num

private theorem final_real_transport
    (edges : List (ℕ × ℕ))
    (r : ℝ)
    (hr : 0 ≤ r)
    (h :
      ENNReal.ofReal (physicalLabeledExpectation edges) =
        ENNReal.ofReal r) :
    physicalLabeledExpectation edges = r := by
  have he := congrArg ENNReal.toReal h
  rwa [ENNReal.toReal_ofReal
    (final_labeled_nonnegative edges),
    ENNReal.toReal_ofReal hr] at he

private theorem final_rel_true
    (x : PhysicalSample)
    (i j : ℕ) :
    physicalBoolRelation x i j = true ↔
      physicalChronologicalBefore
        (physicalSampleLabel x i)
        (physicalSampleLabel x j) := by
  classical
  by_cases h :
      physicalChronologicalBefore
        (physicalSampleLabel x i)
        (physicalSampleLabel x j)
  · simp [physicalBoolRelation,h]
  · simp [physicalBoolRelation,h]

private theorem final_rel_trans
    (x : PhysicalSample)
    (i j k : ℕ)
    (hij : physicalChronologicalBefore
      (physicalSampleLabel x i)
      (physicalSampleLabel x j))
    (hjk : physicalChronologicalBefore
      (physicalSampleLabel x j)
      (physicalSampleLabel x k)) :
    physicalChronologicalBefore
      (physicalSampleLabel x i)
      (physicalSampleLabel x k) :=
  physical_chronology_transitive _ _ _ hij hjk

private theorem final_labeled_congr
    (E F : List (ℕ × ℕ))
    (h : ∀ x : PhysicalSample,
      ((E.all fun e =>
        physicalBoolRelation x e.1 e.2) = true) ↔
      ((F.all fun e =>
        physicalBoolRelation x e.1 e.2) = true)) :
    physicalLabeledExpectation E =
      physicalLabeledExpectation F := by
  classical
  unfold physicalLabeledExpectation
  apply integral_congr_ae
  filter_upwards [] with x
  unfold physicalLabeledMotif
  by_cases hx :
      (E.all fun e =>
        physicalBoolRelation x e.1 e.2) = true
  · have hy := (h x).mp hx
    simp only [if_pos hx,if_pos hy]
  · have hy :
        ¬ ((F.all fun e =>
          physicalBoolRelation x e.1 e.2) = true) :=
      fun hF => hx ((h x).mpr hF)
    simp only [if_neg hx,if_neg hy]

theorem physical_final_motif_0 :
    physicalMotifExpectation
      (finalMotifEdges (0 : Fin 13)) =
        (1 : ℝ)/20 := by
  rw [physical_motif_exchangeability]
  change physicalLabeledExpectation [(0,1)] = (1 : ℝ)/20
  have hs :
      physicalLabeledExpectation (centeredStarEdges .outgoing .idle .idle) = (1 : ℝ)/20 := by
    apply final_real_transport _ _ (by positivity)
    exact physical_centered_edge_exact
  have hm : physicalLabeledExpectation [(0,1)] = (1 : ℝ)/20 := by
    exact hs
  exact hm

theorem physical_final_motif_1 :
    physicalMotifExpectation
      (finalMotifEdges (1 : Fin 13)) =
        (1 : ℝ)/105 := by
  rw [physical_motif_exchangeability]
  change physicalLabeledExpectation [(0,1),(0,2)] = (1 : ℝ)/105
  have hs :
      physicalLabeledExpectation (centeredStarEdges .outgoing .outgoing .idle) = (1 : ℝ)/105 := by
    apply final_real_transport _ _ (by positivity)
    exact physical_centered_outfork_exact
  have hm : physicalLabeledExpectation [(0,1),(0,2)] = (1 : ℝ)/105 := by
    exact hs
  exact hm

theorem physical_final_motif_2 :
    physicalMotifExpectation
      (finalMotifEdges (2 : Fin 13)) =
        (1 : ℝ)/105 := by
  rw [physical_motif_exchangeability]
  change physicalLabeledExpectation [(0,2),(1,2)] = (1 : ℝ)/105
  have hs :
      physicalLabeledExpectation (centeredStarEdges .incoming .incoming .idle) = (1 : ℝ)/105 := by
    apply final_real_transport _ _ (by positivity)
    exact physical_centered_infork_exact
  have hm : physicalLabeledExpectation [(0,2),(1,2)] = (1 : ℝ)/105 := by
    have hr := physical_labeled_expectation_relabel
      (centeredStarEdges .incoming .incoming .idle) (2,0,1,3) (by decide)
    change physicalLabeledExpectation [(0,2),(1,2)] =
      physicalLabeledExpectation (centeredStarEdges .incoming .incoming .idle) at hr
    exact hr.trans hs
  exact hm

theorem physical_final_motif_3 :
    physicalMotifExpectation
      (finalMotifEdges (3 : Fin 13)) =
        (1 : ℝ)/2100 := by
  rw [physical_motif_exchangeability]
  change physicalLabeledExpectation [(0,1),(0,2),(1,2)] = (1 : ℝ)/2100
  have hs :
      physicalLabeledExpectation (centeredStarEdges .incoming .outgoing .idle) = (1 : ℝ)/2100 := by
    apply final_real_transport _ _ (by positivity)
    exact physical_centered_chain_exact
  have hm : physicalLabeledExpectation [(0,1),(1,2)] = (1 : ℝ)/2100 := by
    have hr := physical_labeled_expectation_relabel
      (centeredStarEdges .incoming .outgoing .idle) (1,0,2,3) (by decide)
    change physicalLabeledExpectation [(0,1),(1,2)] =
      physicalLabeledExpectation (centeredStarEdges .incoming .outgoing .idle) at hr
    exact hr.trans hs
  calc
    _ = physicalLabeledExpectation [(0,1),(1,2)] := by
      apply final_labeled_congr
      intro x
      simp only [List.all_cons,List.all_nil,
        Bool.and_true,Bool.and_eq_true,final_rel_true]
      constructor
      · rintro ⟨h0,h1,h2⟩
        exact ⟨h0,h2⟩
      · rintro ⟨h0,h1⟩
        exact ⟨h0,(final_rel_trans x 0 1 2 h0 h1),h1⟩
    _ = _ := hm

theorem physical_final_motif_4 :
    physicalMotifExpectation
      (finalMotifEdges (4 : Fin 13)) =
        (953 : ℝ)/705600 := by
  rw [physical_motif_exchangeability]
  change physicalLabeledExpectation [(0,2),(0,3),(1,2)] = (953 : ℝ)/705600
  have hs :
      physicalLabeledExpectation (physicalNEdges) = (953 : ℝ)/705600 := by
    exact physical_n_motif_exact
  have hm : physicalLabeledExpectation [(0,2),(0,3),(1,2)] = (953 : ℝ)/705600 := by
    exact hs
  exact hm

theorem physical_final_motif_5 :
    physicalMotifExpectation
      (finalMotifEdges (5 : Fin 13)) =
        (1 : ℝ)/336 := by
  rw [physical_motif_exchangeability]
  change physicalLabeledExpectation [(0,3),(1,3),(2,3)] = (1 : ℝ)/336
  have hs :
      physicalLabeledExpectation (centeredStarEdges .incoming .incoming .incoming) = (1 : ℝ)/336 := by
    apply final_real_transport _ _ (by positivity)
    exact physical_centered_instar_exact
  have hm : physicalLabeledExpectation [(0,3),(1,3),(2,3)] = (1 : ℝ)/336 := by
    have hr := physical_labeled_expectation_relabel
      (centeredStarEdges .incoming .incoming .incoming) (3,0,1,2) (by decide)
    change physicalLabeledExpectation [(0,3),(1,3),(2,3)] =
      physicalLabeledExpectation (centeredStarEdges .incoming .incoming .incoming) at hr
    exact hr.trans hs
  exact hm

theorem physical_final_motif_6 :
    physicalMotifExpectation
      (finalMotifEdges (6 : Fin 13)) =
        (1 : ℝ)/6720 := by
  rw [physical_motif_exchangeability]
  change physicalLabeledExpectation [(0,1),(0,2),(0,3),(1,2)] = (1 : ℝ)/6720
  have hs :
      physicalLabeledExpectation (anchoredEdges .outgoing .futureLeft .futureRight) = (1 : ℝ)/6720 := by
    apply final_real_transport _ _ (by positivity)
    exact physical_nested_outbranch_exact
  have hm : physicalLabeledExpectation [(0,1),(0,3),(1,2)] = (1 : ℝ)/6720 := by
    have hr := physical_labeled_expectation_relabel
      (anchoredEdges .outgoing .futureLeft .futureRight) (0,1,3,2) (by decide)
    change physicalLabeledExpectation [(0,1),(0,3),(1,2)] =
      physicalLabeledExpectation (anchoredEdges .outgoing .futureLeft .futureRight) at hr
    exact hr.trans hs
  calc
    _ = physicalLabeledExpectation [(0,1),(0,3),(1,2)] := by
      apply final_labeled_congr
      intro x
      simp only [List.all_cons,List.all_nil,
        Bool.and_true,Bool.and_eq_true,final_rel_true]
      constructor
      · rintro ⟨h0,h1,h2,h3⟩
        exact ⟨h0,h2,h3⟩
      · rintro ⟨h0,h1,h2⟩
        exact ⟨h0,(final_rel_trans x 0 1 2 h0 h2),h1,h2⟩
    _ = _ := hm

theorem physical_final_motif_7 :
    physicalMotifExpectation
      (finalMotifEdges (7 : Fin 13)) =
        (80*Real.pi^2/21-552689/14700) := by
  rw [physical_motif_exchangeability]
  change physicalLabeledExpectation [(0,2),(0,3),(1,2),(1,3)] = (80*Real.pi^2/21-552689/14700)
  have hs :
      physicalLabeledExpectation (physicalBipartiteEdges) = (80*Real.pi^2/21-552689/14700) := by
    exact physical_bipartite_exact
  have hm : physicalLabeledExpectation [(0,2),(0,3),(1,2),(1,3)] = (80*Real.pi^2/21-552689/14700) := by
    exact hs
  exact hm

theorem physical_final_motif_8 :
    physicalMotifExpectation
      (finalMotifEdges (8 : Fin 13)) =
        (1 : ℝ)/6720 := by
  rw [physical_motif_exchangeability]
  change physicalLabeledExpectation [(0,1),(0,3),(1,3),(2,3)] = (1 : ℝ)/6720
  have hs :
      physicalLabeledExpectation (anchoredEdges .incoming .pastLeft .pastRight) = (1 : ℝ)/6720 := by
    apply final_real_transport _ _ (by positivity)
    exact physical_nested_inbranch_exact
  have hm : physicalLabeledExpectation [(1,3),(2,3),(0,1)] = (1 : ℝ)/6720 := by
    have hr := physical_labeled_expectation_relabel
      (anchoredEdges .incoming .pastLeft .pastRight) (3,1,2,0) (by decide)
    change physicalLabeledExpectation [(1,3),(2,3),(0,1)] =
      physicalLabeledExpectation (anchoredEdges .incoming .pastLeft .pastRight) at hr
    exact hr.trans hs
  calc
    _ = physicalLabeledExpectation [(1,3),(2,3),(0,1)] := by
      apply final_labeled_congr
      intro x
      simp only [List.all_cons,List.all_nil,
        Bool.and_true,Bool.and_eq_true,final_rel_true]
      constructor
      · rintro ⟨h0,h1,h2,h3⟩
        exact ⟨h2,h3,h0⟩
      · rintro ⟨h0,h1,h2⟩
        exact ⟨h2,(final_rel_trans x 0 1 3 h2 h0),h0,h1⟩
    _ = _ := hm

theorem physical_final_motif_9 :
    physicalMotifExpectation
      (finalMotifEdges (9 : Fin 13)) =
        (1 : ℝ)/35280 := by
  rw [physical_motif_exchangeability]
  change physicalLabeledExpectation [(0,1),(0,2),(0,3),(1,2),(1,3)] = (1 : ℝ)/35280
  have hs :
      physicalLabeledExpectation (anchoredEdges .outgoing .futureRight .futureRight) = (1 : ℝ)/35280 := by
    apply final_real_transport _ _ (by positivity)
    exact physical_nested_outfork_exact
  have hm : physicalLabeledExpectation [(0,1),(1,2),(1,3)] = (1 : ℝ)/35280 := by
    exact hs
  calc
    _ = physicalLabeledExpectation [(0,1),(1,2),(1,3)] := by
      apply final_labeled_congr
      intro x
      simp only [List.all_cons,List.all_nil,
        Bool.and_true,Bool.and_eq_true,final_rel_true]
      constructor
      · rintro ⟨h0,h1,h2,h3,h4⟩
        exact ⟨h0,h3,h4⟩
      · rintro ⟨h0,h1,h2⟩
        exact ⟨h0,(final_rel_trans x 0 1 2 h0 h1),(final_rel_trans x 0 1 3 h0 h2),h1,h2⟩
    _ = _ := hm

theorem physical_final_motif_10 :
    physicalMotifExpectation
      (finalMotifEdges (10 : Fin 13)) =
        (1 : ℝ)/35280 := by
  rw [physical_motif_exchangeability]
  change physicalLabeledExpectation [(0,1),(0,2),(0,3),(1,3),(2,3)] = (1 : ℝ)/35280
  have hs :
      physicalLabeledExpectation (anchoredEdges .outgoing .between .between) = (1 : ℝ)/35280 := by
    apply final_real_transport _ _ (by positivity)
    exact physical_nested_diamond_exact
  have hm : physicalLabeledExpectation [(0,3),(0,1),(1,3),(0,2),(2,3)] = (1 : ℝ)/35280 := by
    have hr := physical_labeled_expectation_relabel
      (anchoredEdges .outgoing .between .between) (0,3,1,2) (by decide)
    change physicalLabeledExpectation [(0,3),(0,1),(1,3),(0,2),(2,3)] =
      physicalLabeledExpectation (anchoredEdges .outgoing .between .between) at hr
    exact hr.trans hs
  calc
    _ = physicalLabeledExpectation [(0,3),(0,1),(1,3),(0,2),(2,3)] := by
      apply final_labeled_congr
      intro x
      simp only [List.all_cons,List.all_nil,
        Bool.and_true,Bool.and_eq_true,final_rel_true]
      constructor
      · rintro ⟨h0,h1,h2,h3,h4⟩
        exact ⟨h2,h0,h3,h1,h4⟩
      · rintro ⟨h0,h1,h2,h3,h4⟩
        exact ⟨h1,h3,h0,h2,h4⟩
    _ = _ := hm

theorem physical_final_motif_11 :
    physicalMotifExpectation
      (finalMotifEdges (11 : Fin 13)) =
        (1 : ℝ)/35280 := by
  rw [physical_motif_exchangeability]
  change physicalLabeledExpectation [(0,2),(0,3),(1,2),(1,3),(2,3)] = (1 : ℝ)/35280
  have hs :
      physicalLabeledExpectation (anchoredEdges .incoming .pastRight .pastRight) = (1 : ℝ)/35280 := by
    apply final_real_transport _ _ (by positivity)
    exact physical_nested_infork_exact
  have hm : physicalLabeledExpectation [(2,3),(0,2),(1,2)] = (1 : ℝ)/35280 := by
    have hr := physical_labeled_expectation_relabel
      (anchoredEdges .incoming .pastRight .pastRight) (3,2,0,1) (by decide)
    change physicalLabeledExpectation [(2,3),(0,2),(1,2)] =
      physicalLabeledExpectation (anchoredEdges .incoming .pastRight .pastRight) at hr
    exact hr.trans hs
  calc
    _ = physicalLabeledExpectation [(2,3),(0,2),(1,2)] := by
      apply final_labeled_congr
      intro x
      simp only [List.all_cons,List.all_nil,
        Bool.and_true,Bool.and_eq_true,final_rel_true]
      constructor
      · rintro ⟨h0,h1,h2,h3,h4⟩
        exact ⟨h4,h0,h2⟩
      · rintro ⟨h0,h1,h2⟩
        exact ⟨h1,(final_rel_trans x 0 2 3 h1 h0),h2,(final_rel_trans x 1 2 3 h2 h0),h0⟩
    _ = _ := hm

theorem physical_final_motif_12 :
    physicalMotifExpectation
      (finalMotifEdges (12 : Fin 13)) =
        (1 : ℝ)/705600 := by
  rw [physical_motif_exchangeability]
  change physicalLabeledExpectation [(0,1),(0,2),(0,3),(1,2),(1,3),(2,3)] = (1 : ℝ)/705600
  have hs :
      physicalLabeledExpectation (anchoredEdges .outgoing .pastLeft .futureRight) = (1 : ℝ)/705600 := by
    apply final_real_transport _ _ (by positivity)
    exact physical_nested_chain4_exact
  have hm : physicalLabeledExpectation [(1,2),(0,1),(2,3)] = (1 : ℝ)/705600 := by
    have hr := physical_labeled_expectation_relabel
      (anchoredEdges .outgoing .pastLeft .futureRight) (1,2,0,3) (by decide)
    change physicalLabeledExpectation [(1,2),(0,1),(2,3)] =
      physicalLabeledExpectation (anchoredEdges .outgoing .pastLeft .futureRight) at hr
    exact hr.trans hs
  calc
    _ = physicalLabeledExpectation [(1,2),(0,1),(2,3)] := by
      apply final_labeled_congr
      intro x
      simp only [List.all_cons,List.all_nil,
        Bool.and_true,Bool.and_eq_true,final_rel_true]
      constructor
      · rintro ⟨h0,h1,h2,h3,h4,h5⟩
        exact ⟨h3,h0,h5⟩
      · rintro ⟨h0,h1,h2⟩
        exact ⟨h1,(final_rel_trans x 0 1 2 h1 h0),(final_rel_trans x 0 2 3 (final_rel_trans x 0 1 2 h1 h0) h2),h0,(final_rel_trans x 1 2 3 h0 h2),h2⟩
    _ = _ := hm

end
end ChronosFinite

#print axioms ChronosFinite.physical_final_motif_0
#print axioms ChronosFinite.physical_final_motif_1
#print axioms ChronosFinite.physical_final_motif_2
#print axioms ChronosFinite.physical_final_motif_3
#print axioms ChronosFinite.physical_final_motif_4
#print axioms ChronosFinite.physical_final_motif_5
#print axioms ChronosFinite.physical_final_motif_6
#print axioms ChronosFinite.physical_final_motif_7
#print axioms ChronosFinite.physical_final_motif_8
#print axioms ChronosFinite.physical_final_motif_9
#print axioms ChronosFinite.physical_final_motif_10
#print axioms ChronosFinite.physical_final_motif_11
#print axioms ChronosFinite.physical_final_motif_12
