import DimensionMarginals
import DimensionScoreTransfer
import Mathlib.Tactic

open MeasureTheory
open scoped ENNReal

namespace Chronos.DimensionMeasureDominance

noncomputable section

variable {X : Type*} [MeasurableSpace X]

abbrev FourLaw (ν : Measure X) :
    Measure (Fin 4 → X) :=
  Measure.pi (fun _ : Fin 4 => ν)

def pack4 (x : Fin 4 → X) :
    (X × X) × (X × X) :=
  ((x 0, x 1), (x 2, x 3))

def unpack4 (z : (X × X) × (X × X))
    (i : Fin 4) : X :=
  if i = 0 then z.1.1
  else if i = 1 then z.1.2
  else if i = 2 then z.2.1
  else z.2.2

theorem product_mono_local
    (ν η : Measure X)
    [SFinite ν] [SFinite η]
    (h : ν ≤ η) :
    ν.prod ν ≤ η.prod η := by
  apply Measure.le_iff.mpr
  intro s hs
  rw [Measure.prod_apply hs, Measure.prod_apply hs]
  exact lintegral_mono' h (fun x => h _)

theorem pair_domination
    (ν η : Measure X)
    [IsProbabilityMeasure ν]
    [IsProbabilityMeasure η]
    (c : ℝ≥0∞)
    (h : ν ≤ c • η) :
    ν.prod ν ≤ c ^ 2 • (η.prod η) := by
  calc
    ν.prod ν ≤ (c • η).prod (c • η) :=
      product_mono_local ν (c • η) h
    _ = c ^ 2 • (η.prod η) := by
      rw [Measure.prod_smul_left,
        Measure.prod_smul_right, smul_smul, pow_two]

theorem unpack4_measurable :
    Measurable (unpack4 (X := X)) := by
  apply measurable_pi_lambda
  intro i
  fin_cases i
  · change Measurable
      (fun z : (X × X) × (X × X) => z.1.1)
    exact measurable_fst.comp measurable_fst
  · change Measurable
      (fun z : (X × X) × (X × X) => z.1.2)
    exact measurable_snd.comp measurable_fst
  · change Measurable
      (fun z : (X × X) × (X × X) => z.2.1)
    exact measurable_fst.comp measurable_snd
  · change Measurable
      (fun z : (X × X) × (X × X) => z.2.2)
    exact measurable_snd.comp measurable_snd

theorem unpack_pack (x : Fin 4 → X) :
    unpack4 (pack4 x) = x := by
  funext i
  fin_cases i <;> rfl

theorem four_pushforward
    (ν : Measure X) [IsProbabilityMeasure ν] :
    Measure.map unpack4
        ((ν.prod ν).prod (ν.prod ν)) =
      FourLaw ν := by
  have hp : MeasurePreserving
      (pack4 (X := X))
      (FourLaw ν)
      ((ν.prod ν).prod (ν.prod ν)) := by
    exact Chronos.DimensionMarginals.paired_quadruple_marginal
      ν (0 : Fin 4) 1 2 3
      (by decide) (by decide) (by decide)
      (by decide) (by decide) (by decide)
  rw [← hp.map_eq,
    Measure.map_map unpack4_measurable hp.measurable]
  have he : unpack4 ∘ pack4 = (id : (Fin 4 → X) → _) := by
    funext x
    exact unpack_pack x
  rw [he, Measure.map_id]

theorem four_domination
    (ν η : Measure X)
    [IsProbabilityMeasure ν]
    [IsProbabilityMeasure η]
    (c : ℝ≥0∞)
    (h : ν ≤ c • η) :
    FourLaw ν ≤ c ^ 4 • FourLaw η := by
  have h2 := pair_domination ν η c h
  have h4 := pair_domination
    (ν.prod ν) (η.prod η) (c ^ 2) h2
  have he : (c ^ 2) ^ 2 = c ^ 4 := by ring
  rw [he] at h4
  have hm := Measure.map_mono h4
    (unpack4_measurable (X := X))
  rw [Measure.map_smul,
    four_pushforward ν, four_pushforward η] at hm
  exact hm

theorem pair_real_domination
    (ν η : Measure X)
    [IsProbabilityMeasure ν]
    [IsProbabilityMeasure η]
    (k : ℝ) (hk : 0 ≤ k)
    (h : ν ≤ ENNReal.ofReal k • η)
    (S : Set (X × X)) :
    ((ν.prod ν) S).toReal ≤
      k ^ 2 * ((η.prod η) S).toReal := by
  have hm := pair_domination ν η
    (ENNReal.ofReal k) h
  rw [← ENNReal.ofReal_pow hk] at hm
  have hs := hm S
  rw [Measure.smul_apply, smul_eq_mul] at hs
  have htop :
      ENNReal.ofReal (k ^ 2) *
        (η.prod η) S ≠ ⊤ :=
    ENNReal.mul_ne_top ENNReal.ofReal_ne_top
      (measure_ne_top (η.prod η) S)
  have hr := ENNReal.toReal_mono htop hs
  rw [ENNReal.toReal_mul,
    ENNReal.toReal_ofReal (sq_nonneg k)] at hr
  exact hr

theorem four_integral_domination
    (ν η : Measure X)
    [IsProbabilityMeasure ν]
    [IsProbabilityMeasure η]
    (k : ℝ) (hk : 0 ≤ k)
    (h : ν ≤ ENNReal.ofReal k • η)
    (f : (Fin 4 → X) → ℝ)
    (hf : Measurable f)
    (h0 : ∀ x, 0 ≤ f x)
    (h1 : ∀ x, f x ≤ 1) :
    (∫ x, f x ∂FourLaw ν) ≤
      k ^ 4 * (∫ x, f x ∂FourLaw η) := by
  have hm := four_domination ν η
    (ENNReal.ofReal k) h
  rw [← ENNReal.ofReal_pow hk] at hm

  let m : Measure (Fin 4 → X) :=
    ENNReal.ofReal (k ^ 4) • FourLaw η

  letI : IsFiniteMeasure m := by
    constructor
    dsimp [m]
    rw [Measure.smul_apply, smul_eq_mul,
      measure_univ, mul_one]
    exact ENNReal.ofReal_lt_top

  have hi : Integrable f m := by
    apply (integrable_const (1 : ℝ)).mono'
      hf.aestronglyMeasurable
    filter_upwards [] with x
    rw [Real.norm_eq_abs, abs_of_nonneg (h0 x)]
    exact h1 x

  have hn : 0 ≤ᵐ[m] f :=
    Filter.Eventually.of_forall h0

  have hm' : FourLaw ν ≤ m := hm

  have hh := integral_mono_measure hm' hn hi
  change (∫ x, f x ∂FourLaw ν) ≤
    (∫ x, f x ∂(ENNReal.ofReal (k ^ 4) • FourLaw η))
      at hh

  rw [integral_smul_measure,
    ENNReal.toReal_ofReal (pow_nonneg hk 4),
    smul_eq_mul] at hh

  exact hh

end
end Chronos.DimensionMeasureDominance

#print axioms Chronos.DimensionMeasureDominance.product_mono_local
#print axioms Chronos.DimensionMeasureDominance.pair_domination
#print axioms Chronos.DimensionMeasureDominance.unpack4_measurable
#print axioms Chronos.DimensionMeasureDominance.unpack_pack
#print axioms Chronos.DimensionMeasureDominance.four_pushforward
#print axioms Chronos.DimensionMeasureDominance.four_domination
#print axioms Chronos.DimensionMeasureDominance.pair_real_domination
#print axioms Chronos.DimensionMeasureDominance.four_integral_domination
