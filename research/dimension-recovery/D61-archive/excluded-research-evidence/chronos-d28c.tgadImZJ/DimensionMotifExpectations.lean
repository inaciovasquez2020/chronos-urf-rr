import DimensionMarginals
import PhysicalEventExpectation
import Mathlib.Tactic

open MeasureTheory Set
open scoped ENNReal BigOperators

namespace Chronos.DimensionMotifExpectations

open Chronos.DimensionFinite
open Chronos.DimensionBridge
open Chronos.DimensionMoments
open Chronos.PhysicalFourEvent
open Chronos.PhysicalEventExpectation
open Chronos.GeneralDirectedMotifs
open Chronos.GeneralTimeReversal
open Chronos.DimensionMarginals

noncomputable section

variable {E : Type*}
variable [NormedAddCommGroup E]
variable [InnerProductSpace ℝ E]
variable [FiniteDimensional ℝ E]
variable [ProperSpace E]
variable [MeasurableSpace E]
variable [BorelSpace E]

def edgeTest (i j : Fin 4) (c : Code) : Bool :=
  decode c.val i.val j.val

def bothTest (i j a b : Fin 4) (c : Code) : Bool :=
  edgeTest i j c && edgeTest a b c

def mark (q : Code → Bool) (c : Code) : ℝ≥0∞ :=
  if q c = true then 1 else 0

def score (q : Code → Bool) (c : Code) : ℝ :=
  if q c = true then 1 else 0

theorem slot_coe (i : Fin 4) :
    slot i.val = i := by
  apply Fin.ext
  exact Nat.mod_eq_of_lt i.isLt

theorem mark_transport
    (μ : Measure E) [μ.IsAddHaarMeasure]
    (q : Code → Bool) :
    (∫⁻ x : Sample E,
      mark q (physicalCode x) ∂sampleLaw μ).toReal =
      expectation (physicalFiniteLaw μ) (score q) := by

  let A : Set (Sample E) :=
    {x | q (physicalCode x) = true}

  have hA : MeasurableSet A :=
    physicalCode_measurable
      ((Set.toFinite {k : Code | q k = true}).measurableSet)

  have he :
      (fun x : Sample E => mark q (physicalCode x)) =
      A.indicator (fun _ : Sample E => (1 : ℝ≥0∞)) := by
    funext x
    by_cases h : q (physicalCode x) = true <;>
      simp [mark, A, h, Set.indicator_apply]

  rw [he, lintegral_indicator hA, lintegral_const,
      one_mul, Measure.restrict_apply_univ]

  exact physical_event_probability μ q

theorem mark_marginal
    (μ : Measure E) [μ.IsAddHaarMeasure]
    {Y : Type*} [MeasurableSpace Y]
    (ν : Measure Y)
    (f : Sample E → Y)
    (hp : MeasurePreserving f (sampleLaw μ) ν)
    (q : Code → Bool)
    (g : Y → ℝ≥0∞)
    (hg : Measurable g)
    (he : ∀ x, mark q (physicalCode x) = g (f x)) :
    expectation (physicalFiniteLaw μ) (score q) =
      (∫⁻ y, g y ∂ν).toReal := by

  calc
    _ = (∫⁻ x : Sample E,
        mark q (physicalCode x) ∂sampleLaw μ).toReal :=
      (mark_transport μ q).symm
    _ = (∫⁻ x : Sample E,
        g (f x) ∂sampleLaw μ).toReal := by
          congr 1
          exact lintegral_congr he
    _ = _ := by
      rw [preserving_lintegral
        (sampleLaw μ) ν f hp g hg]

theorem edge_mark
    (x : Sample E) (i j : Fin 4) :
    mark (edgeTest i j) (physicalCode x) =
      edgeIndicator (x i, x j) := by
  classical
  unfold mark edgeTest
  rw [physicalCode_decode x i.val j.val i.isLt j.isLt]
  simp [physicalRel, slot_coe, edgeIndicator]

theorem mark_and
    (q r : Code → Bool) (c : Code) :
    mark (fun t => q t && r t) c =
      mark q c * mark r c := by
  cases hq : q c <;> cases hr : r c <;>
    simp [mark, hq, hr]

theorem pair_mark
    (x : Sample E) (i j a b : Fin 4) :
    mark (bothTest i j a b) (physicalCode x) =
      edgeIndicator (x i, x j) *
        edgeIndicator (x a, x b) := by

  change
    mark (fun c => edgeTest i j c && edgeTest a b c)
      (physicalCode x) = _

  rw [mark_and, edge_mark, edge_mark]

theorem edge_expectation
    (μ : Measure E) [μ.IsAddHaarMeasure]
    (n : ℕ) (hdim : Module.finrank ℝ E = n+1)
    (i j : Fin 4) (hij : i ≠ j) :
    expectation (physicalFiniteLaw μ)
      (score (edgeTest i j)) =
      R ((n+2 : ℕ) : ℝ) / 2 := by

  letI : IsProbabilityMeasure (eventLaw μ) :=
    eventLaw_probability μ

  have hp := pair_marginal (eventLaw μ) i j hij

  have h := mark_marginal μ
    ((eventLaw μ).prod (eventLaw μ))
    (fun x => (x i, x j)) hp
    (edgeTest i j) edgeIndicator
    edgeIndicator_measurable
    (fun x => edge_mark x i j)

  rw [directed_edge_exact μ n hdim,
      ENNReal.toReal_ofReal
        (div_nonneg (R_pos _ (by positivity)).le
          (by norm_num))] at h

  exact h

theorem outfork_expectation
    (μ : Measure E) [μ.IsAddHaarMeasure]
    (n : ℕ) (hdim : Module.finrank ℝ E = n+1)
    (i j k : Fin 4)
    (hij : i ≠ j) (hik : i ≠ k) (hjk : j ≠ k) :
    expectation (physicalFiniteLaw μ)
      (score (bothTest i j i k)) =
      M ((n+2 : ℕ) : ℝ) := by

  letI : IsProbabilityMeasure (eventLaw μ) :=
    eventLaw_probability μ

  have hp := triple_marginal
    (eventLaw μ) i j k hij hik hjk

  have hg : Measurable
      (fun z : (ℝ × E) × (ℝ × E) × (ℝ × E) =>
        edgeIndicator (z.1,z.2.1) *
          edgeIndicator (z.1,z.2.2)) :=
    (edgeIndicator_measurable.comp (by fun_prop)).mul
      (edgeIndicator_measurable.comp (by fun_prop))

  have h := mark_marginal μ
    ((eventLaw μ).prod
      ((eventLaw μ).prod (eventLaw μ)))
    (fun x => (x i,x j,x k)) hp
    (bothTest i j i k)
    _ hg
    (fun x => pair_mark x i j i k)

  rw [directed_outfork_exact μ n hdim,
      ENNReal.toReal_ofReal
        (M_pos _ (by positivity)).le] at h

  exact h

theorem infork_expectation
    (μ : Measure E) [μ.IsAddHaarMeasure]
    (n : ℕ) (hdim : Module.finrank ℝ E = n+1)
    (i j k : Fin 4)
    (hij : i ≠ j) (hik : i ≠ k) (hjk : j ≠ k) :
    expectation (physicalFiniteLaw μ)
      (score (bothTest j i k i)) =
      M ((n+2 : ℕ) : ℝ) := by

  letI : IsProbabilityMeasure (eventLaw μ) :=
    eventLaw_probability μ

  have hp := triple_marginal
    (eventLaw μ) i j k hij hik hjk

  have hg : Measurable
      (fun z : (ℝ × E) × (ℝ × E) × (ℝ × E) =>
        edgeIndicator (z.2.1,z.1) *
          edgeIndicator (z.2.2,z.1)) :=
    (edgeIndicator_measurable.comp (by fun_prop)).mul
      (edgeIndicator_measurable.comp (by fun_prop))

  have h := mark_marginal μ
    ((eventLaw μ).prod
      ((eventLaw μ).prod (eventLaw μ)))
    (fun x => (x i,x j,x k)) hp
    (bothTest j i k i)
    _ hg
    (fun x => pair_mark x j i k i)

  rw [directed_infork_exact μ n hdim,
      ENNReal.toReal_ofReal
        (M_pos _ (by positivity)).le] at h

  exact h

theorem disjoint_expectation
    (μ : Measure E) [μ.IsAddHaarMeasure]
    (n : ℕ) (hdim : Module.finrank ℝ E = n+1)
    (i j k l : Fin 4)
    (hij : i ≠ j) (hik : i ≠ k) (hil : i ≠ l)
    (hjk : j ≠ k) (hjl : j ≠ l) (hkl : k ≠ l) :
    expectation (physicalFiniteLaw μ)
      (score (bothTest i j k l)) =
      (R ((n+2 : ℕ) : ℝ) / 2)^2 := by

  letI : IsProbabilityMeasure (eventLaw μ) :=
    eventLaw_probability μ

  have hp := paired_quadruple_marginal
    (eventLaw μ) i j k l hij hik hil hjk hjl hkl

  have hg : Measurable
      (fun z : ((ℝ × E) × (ℝ × E)) ×
        ((ℝ × E) × (ℝ × E)) =>
        edgeIndicator z.1 * edgeIndicator z.2) :=
    (edgeIndicator_measurable.comp measurable_fst).mul
      (edgeIndicator_measurable.comp measurable_snd)

  have h := mark_marginal μ
    (((eventLaw μ).prod (eventLaw μ)).prod
      ((eventLaw μ).prod (eventLaw μ)))
    (fun x => ((x i,x j),(x k,x l))) hp
    (bothTest i j k l)
    _ hg
    (fun x => pair_mark x i j k l)

  rw [directed_disjoint_exact μ n hdim,
      ENNReal.toReal_pow,
      ENNReal.toReal_ofReal
        (div_nonneg (R_pos _ (by positivity)).le
          (by norm_num))] at h

  exact h

end
end Chronos.DimensionMotifExpectations

#print axioms Chronos.DimensionMotifExpectations.slot_coe
#print axioms Chronos.DimensionMotifExpectations.mark_transport
#print axioms Chronos.DimensionMotifExpectations.mark_marginal
#print axioms Chronos.DimensionMotifExpectations.edge_mark
#print axioms Chronos.DimensionMotifExpectations.mark_and
#print axioms Chronos.DimensionMotifExpectations.pair_mark
#print axioms Chronos.DimensionMotifExpectations.edge_expectation
#print axioms Chronos.DimensionMotifExpectations.outfork_expectation
#print axioms Chronos.DimensionMotifExpectations.infork_expectation
#print axioms Chronos.DimensionMotifExpectations.disjoint_expectation
