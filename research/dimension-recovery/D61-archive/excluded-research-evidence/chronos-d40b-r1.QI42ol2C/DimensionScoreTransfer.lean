import DimensionTwoSidedShell
import DimensionMarginals
import PhysicalExpectation
import Mathlib.Tactic

noncomputable section

open MeasureTheory Set
open scoped ENNReal BigOperators

namespace Chronos.DimensionScoreTransfer

open Chronos.DimensionBridge
open Chronos.DimensionFinite
open Chronos.DimensionEncoding
open Chronos.DimensionMarginals
open Chronos.PhysicalFourEvent
open Chronos.PhysicalExpectation
open Chronos.GeneralDirectedMotifs

theorem prefix_le_extension (r : Rel) :
    prefixCount r ≤ extensionCount r := by
  unfold prefixCount extensionCount
  have he :
      orders.filter (fun p => compatible r p && r p.a p.b) =
        (orders.filter (compatible r)).filter
          (fun p => r p.a p.b) := by
    simp [List.filter_filter,Bool.and_comm]
  rw [he]
  exact List.length_filter_le _ _

theorem front_bounds (k : Code) :
    0 ≤ front k ∧ front k ≤ 1 := by
  unfold front
  constructor
  · positivity
  · by_cases he : extensionCount (decode k.val) = 0
    · simp [he]
    · have hp :
          0 < (extensionCount (decode k.val) : ℝ) := by
        exact_mod_cast Nat.pos_of_ne_zero he
      apply (div_le_iff₀ hp).2
      rw [one_mul]
      exact_mod_cast prefix_le_extension (decode k.val)

theorem finite_score_integrable
    {Ω : Type*} [MeasurableSpace Ω]
    (m : Measure Ω) [IsFiniteMeasure m]
    (c : Ω → Code) (hc : Measurable c) :
    Integrable (fun x => front (c x)) m := by
  apply (integrable_const (1 : ℝ)).mono'
    ((measurable_of_countable front).comp hc).aestronglyMeasurable
  filter_upwards [] with x
  change ‖front (c x)‖ ≤ 1
  rw [Real.norm_eq_abs,abs_of_nonneg (front_bounds (c x)).1]
  exact (front_bounds (c x)).2

theorem real_union_le
    {Ω : Type*} [MeasurableSpace Ω]
    (m : Measure Ω) [IsFiniteMeasure m]
    (A B : Set Ω) :
    (m (A ∪ B)).toReal ≤ (m A).toReal + (m B).toReal := by
  have ha : m A ≠ ⊤ := measure_ne_top _ _
  have hb : m B ≠ ⊤ := measure_ne_top _ _
  have ht : m A + m B ≠ ⊤ :=
    ENNReal.add_ne_top.mpr ⟨ha,hb⟩
  have h := ENNReal.toReal_mono ht
    (measure_union_le (μ := m) A B)
  rw [ENNReal.toReal_add ha hb] at h
  exact h

variable {E : Type*}
    [NormedAddCommGroup E]
    [InnerProductSpace ℝ E]
    [FiniteDimensional ℝ E]
    [ProperSpace E]
    [MeasurableSpace E]
    [BorelSpace E]

def liftPair (S : Set ((ℝ × E) × (ℝ × E)))
    (i j : Fin 4) : Set (Sample E) :=
  (fun x : Sample E => (x i,x j)) ⁻¹' S

def badSet (S : Set ((ℝ × E) × (ℝ × E))) :
    Set (Sample E) :=
  ((((liftPair S 0 1 ∪ liftPair S 0 2) ∪
      liftPair S 0 3) ∪ liftPair S 1 2) ∪
      liftPair S 1 3) ∪ liftPair S 2 3

theorem liftPair_measurable
    (S : Set ((ℝ × E) × (ℝ × E)))
    (hS : MeasurableSet S) (i j : Fin 4) :
    MeasurableSet (liftPair S i j) := by
  exact ((measurable_pi_apply i).prodMk
    (measurable_pi_apply j)) hS

theorem badSet_measurable
    (S : Set ((ℝ × E) × (ℝ × E)))
    (hS : MeasurableSet S) :
    MeasurableSet (badSet S) := by
  have hm := liftPair_measurable S hS
  exact (((((hm 0 1).union (hm 0 2)).union
    (hm 0 3)).union (hm 1 2)).union (hm 1 3)).union (hm 2 3)

theorem liftPair_mass
    (ν : Measure (ℝ × E)) [IsProbabilityMeasure ν]
    (S : Set ((ℝ × E) × (ℝ × E)))
    (hS : MeasurableSet S)
    (i j : Fin 4) (hij : i ≠ j) :
    (Measure.pi (fun _ : Fin 4 => ν)) (liftPair S i j) =
      (ν.prod ν) S := by
  exact (pair_marginal ν i j hij).measure_preimage
    hS.nullMeasurableSet

theorem badSet_mass
    (ν : Measure (ℝ × E)) [IsProbabilityMeasure ν]
    (S : Set ((ℝ × E) × (ℝ × E)))
    (hS : MeasurableSet S) :
    ((Measure.pi (fun _ : Fin 4 => ν)) (badSet S)).toReal ≤
      6 * ((ν.prod ν) S).toReal := by
  let m := Measure.pi (fun _ : Fin 4 => ν)
  letI : IsProbabilityMeasure m := by
    constructor
    unfold m
    rw [Measure.pi_univ]
    simp
  let A := liftPair S 0 1
  let B := liftPair S 0 2
  let C := liftPair S 0 3
  let D := liftPair S 1 2
  let F := liftPair S 1 3
  let G := liftPair S 2 3
  have hm (i j : Fin 4) (hij : i ≠ j) :
      (m (liftPair S i j)).toReal = ((ν.prod ν) S).toReal :=
    congrArg ENNReal.toReal (liftPair_mass ν S hS i j hij)
  have hA : (m A).toReal = ((ν.prod ν) S).toReal :=
    hm 0 1 (by decide)
  have hB : (m B).toReal = ((ν.prod ν) S).toReal :=
    hm 0 2 (by decide)
  have hC : (m C).toReal = ((ν.prod ν) S).toReal :=
    hm 0 3 (by decide)
  have hD : (m D).toReal = ((ν.prod ν) S).toReal :=
    hm 1 2 (by decide)
  have hF : (m F).toReal = ((ν.prod ν) S).toReal :=
    hm 1 3 (by decide)
  have hG : (m G).toReal = ((ν.prod ν) S).toReal :=
    hm 2 3 (by decide)
  have h₁ := real_union_le m A B
  have h₂ := real_union_le m (A ∪ B) C
  have h₃ := real_union_le m ((A ∪ B) ∪ C) D
  have h₄ := real_union_le m (((A ∪ B) ∪ C) ∪ D) F
  have h₅ := real_union_le m ((((A ∪ B) ∪ C) ∪ D) ∪ F) G
  change (m (((((A ∪ B) ∪ C) ∪ D) ∪ F) ∪ G)).toReal ≤ _
  linarith only [h₁,h₂,h₃,h₄,h₅,hA,hB,hC,hD,hF,hG]

theorem pointwise_score_transfer
    (S : Set ((ℝ × E) × (ℝ × E)))
    (r : Sample E → Rel)
    (hgap : ∀ x (i j : Fin 4), i < j →
      (x i,x j) ∉ S →
      directedDigit (r x) i.val j.val =
        directedDigit (physicalRel x) i.val j.val)
    (x : Sample E) :
    |front (encode (r x)) - front (physicalCode x)| ≤
      (badSet S).indicator (fun _ : Sample E => (1 : ℝ)) x := by
  classical
  by_cases hb : x ∈ badSet S
  · rw [Set.indicator_of_mem hb]
    have ha := front_bounds (encode (r x))
    have hd := front_bounds (physicalCode x)
    apply abs_le.mpr
    constructor <;> linarith [ha.1,ha.2,hd.1,hd.2]
  · have h01 := hgap x 0 1 (by decide)
      (by intro h; exact hb (by simp [badSet,liftPair,h]))
    have h02 := hgap x 0 2 (by decide)
      (by intro h; exact hb (by simp [badSet,liftPair,h]))
    have h03 := hgap x 0 3 (by decide)
      (by intro h; exact hb (by simp [badSet,liftPair,h]))
    have h12 := hgap x 1 2 (by decide)
      (by intro h; exact hb (by simp [badSet,liftPair,h]))
    have h13 := hgap x 1 3 (by decide)
      (by intro h; exact hb (by simp [badSet,liftPair,h]))
    have h23 := hgap x 2 3 (by decide)
      (by intro h; exact hb (by simp [badSet,liftPair,h]))
    have he : encode (r x) = physicalCode x := by
      apply Fin.ext
      simp only [physicalCode,encode]
      change directedDigit (r x) 0 1 =
        directedDigit (physicalRel x) 0 1 at h01
      change directedDigit (r x) 0 2 =
        directedDigit (physicalRel x) 0 2 at h02
      change directedDigit (r x) 0 3 =
        directedDigit (physicalRel x) 0 3 at h03
      change directedDigit (r x) 1 2 =
        directedDigit (physicalRel x) 1 2 at h12
      change directedDigit (r x) 1 3 =
        directedDigit (physicalRel x) 1 3 at h13
      change directedDigit (r x) 2 3 =
        directedDigit (physicalRel x) 2 3 at h23
      rw [h01,h02,h03,h12,h13,h23]
    simp [Set.indicator_of_notMem hb,he]

theorem score_stability
    (ν : Measure (ℝ × E)) [IsProbabilityMeasure ν]
    (S : Set ((ℝ × E) × (ℝ × E)))
    (hS : MeasurableSet S)
    (r : Sample E → Rel)
    (hr : Measurable (fun x => encode (r x)))
    (hgap : ∀ x (i j : Fin 4), i < j →
      (x i,x j) ∉ S →
      directedDigit (r x) i.val j.val =
        directedDigit (physicalRel x) i.val j.val) :
    |(∫ x : Sample E, front (encode (r x))
        ∂Measure.pi (fun _ : Fin 4 => ν)) -
      (∫ x : Sample E, front (physicalCode x)
        ∂Measure.pi (fun _ : Fin 4 => ν))| ≤
        6 * ((ν.prod ν) S).toReal := by
  let m := Measure.pi (fun _ : Fin 4 => ν)
  letI : IsProbabilityMeasure m := by
    constructor
    unfold m
    rw [Measure.pi_univ]
    simp
  let f : Sample E → ℝ := fun x => front (encode (r x))
  let g : Sample E → ℝ := fun x => front (physicalCode x)
  have hf : Integrable f m :=
    finite_score_integrable m (fun x => encode (r x)) hr
  have hg : Integrable g m :=
    finite_score_integrable m physicalCode physicalCode_measurable
  have hi :
      Integrable ((badSet S).indicator
        (fun _ : Sample E => (1 : ℝ))) m :=
    (integrable_const (1 : ℝ)).indicator
      (badSet_measurable S hS)
  have hd :
      Integrable (fun x => |f x-g x|) m := by
    simpa only [Real.norm_eq_abs] using (hf.sub hg).norm
  change |(∫ x, f x ∂m) - (∫ x, g x ∂m)| ≤ _
  rw [← integral_sub hf hg]
  calc
    _ ≤ ∫ x, |f x-g x| ∂m := by
      simpa only [Real.norm_eq_abs] using
        norm_integral_le_integral_norm
          (μ := m) (fun x => f x-g x)
    _ ≤ ∫ x, (badSet S).indicator
        (fun _ : Sample E => (1 : ℝ)) x ∂m :=
      integral_mono hd hi (pointwise_score_transfer S r hgap)
    _ = (m (badSet S)).toReal := by
      rw [integral_indicator_const (1 : ℝ) (badSet_measurable S hS)]
      simp [Measure.real]
    _ ≤ _ := badSet_mass ν S hS

theorem physical_score_stability
    (μ : Measure E) [μ.IsAddHaarMeasure]
    (S : Set ((ℝ × E) × (ℝ × E)))
    (hS : MeasurableSet S)
    (r : Sample E → Rel)
    (hr : Measurable (fun x => encode (r x)))
    (hgap : ∀ x (i j : Fin 4), i < j →
      (x i,x j) ∉ S →
      directedDigit (r x) i.val j.val =
        directedDigit (physicalRel x) i.val j.val) :
    |(∫ x : Sample E, front (encode (r x)) ∂sampleLaw μ) -
        expectation (physicalFiniteLaw μ) front| ≤
      6 * (((eventLaw μ).prod (eventLaw μ)) S).toReal := by
  letI : IsProbabilityMeasure (eventLaw μ) :=
    eventLaw_probability μ
  have h := score_stability (eventLaw μ) S hS r hr hgap
  change
    |(∫ x : Sample E, front (encode (r x)) ∂sampleLaw μ) -
      (∫ x : Sample E, front (physicalCode x) ∂sampleLaw μ)| ≤ _ at h
  rw [physical_expectation μ front] at h
  exact h

end Chronos.DimensionScoreTransfer

#print axioms Chronos.DimensionScoreTransfer.prefix_le_extension
#print axioms Chronos.DimensionScoreTransfer.front_bounds
#print axioms Chronos.DimensionScoreTransfer.finite_score_integrable
#print axioms Chronos.DimensionScoreTransfer.real_union_le
#print axioms Chronos.DimensionScoreTransfer.liftPair_measurable
#print axioms Chronos.DimensionScoreTransfer.badSet_measurable
#print axioms Chronos.DimensionScoreTransfer.liftPair_mass
#print axioms Chronos.DimensionScoreTransfer.badSet_mass
#print axioms Chronos.DimensionScoreTransfer.pointwise_score_transfer
#print axioms Chronos.DimensionScoreTransfer.score_stability
#print axioms Chronos.DimensionScoreTransfer.physical_score_stability
