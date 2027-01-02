import DimensionStrictShell
import DimensionPhysicalTail

noncomputable section

open MeasureTheory Set
open scoped ENNReal

namespace Chronos.DimensionPhysicalShell

open Chronos.MinkowskiDiamond
open Chronos.MinkowskiProbability
open Chronos.GeometricTransport
open Chronos.GeneralDirectedMotifs
open Chronos.GeneralPhysicalVolume (unitTip)
open Chronos.DimensionDiamondContraction (radius)
open Chronos.DimensionStrictShell
open Chronos.DimensionMoments (R)

variable {E : Type*}
    [NormedAddCommGroup E]
    [InnerProductSpace ℝ E]
    [FiniteDimensional ℝ E]
    [ProperSpace E]
    [MeasurableSpace E]
    [BorelSpace E]
    [Nontrivial E]

def shuffle (z : (ℝ × E) × (ℝ × E)) :
    (ℝ × ℝ) × (E × E) :=
  ((z.1.1,z.2.1),(z.1.2,z.2.2))

def pairTest (c : ℝ) :
    Set ((ℝ × E) × (ℝ × E)) :=
  {z | ‖z.2.2-z.1.2‖ < c * |z.2.1-z.1.1|}

def base (μ : Measure E) : Measure (ℝ × E) :=
  (volume : Measure ℝ).prod μ

def D : Set (ℝ × E) :=
  diamond (0 : ℝ × E) unitTip

def normalization (μ : Measure E) : ℝ≥0∞ :=
  (base μ D)⁻¹

theorem pairTest_measurable (c : ℝ) :
    MeasurableSet (pairTest (E := E) c) := by
  unfold pairTest
  exact measurableSet_lt (by fun_prop) (by fun_prop)

theorem shuffle_preimage (c : ℝ) :
    shuffle ⁻¹' strictRegion (E := E) c =
      pairTest c ∩ (D ×ˢ D) := by
  ext z
  simp only [shuffle, strictRegion, radius, pairTest,
    D, diamond, precedes, unitTip, mem_preimage,
    mem_setOf_eq, mem_inter_iff, mem_prod,
    Prod.fst_zero, Prod.snd_zero, sub_zero, zero_sub,
    norm_neg, lt_min_iff]
  tauto

variable (μ : Measure E) [μ.IsAddHaarMeasure]

theorem shuffle_preserving :
    MeasurePreserving (shuffle (E := E))
      ((base μ).prod (base μ))
      (((volume : Measure ℝ).prod volume).prod (μ.prod μ)) := by
  let ν : Measure ℝ := volume
  have h₁ := measurePreserving_prodAssoc ν μ (ν.prod μ)
  have h₂ := (MeasurePreserving.id ν).prod
    (measurePreserving_prodAssoc μ ν μ).symm
  have hs :
      MeasurePreserving (Prod.swap : E × ℝ → ℝ × E)
        (μ.prod ν) (ν.prod μ) :=
    Measure.measurePreserving_swap
  have h₃ := (MeasurePreserving.id ν).prod
    (hs.prod (MeasurePreserving.id μ))
  have h₄ := (MeasurePreserving.id ν).prod
    (measurePreserving_prodAssoc ν μ μ)
  have h₅ := (measurePreserving_prodAssoc
    ν ν (μ.prod μ)).symm
  exact h₅.comp (h₄.comp (h₃.comp (h₂.comp h₁)))

theorem eventLaw_normalized :
    eventLaw μ = normalization μ • (base μ).restrict D := by
  unfold eventLaw uniform normalized normalization base D
  simp

theorem event_pair_formula (c : ℝ) :
    ((eventLaw μ).prod (eventLaw μ)) (pairTest c) =
      (normalization μ * normalization μ) *
        (((volume : Measure ℝ).prod volume).prod
          (μ.prod μ)) (strictRegion c) := by
  letI : SFinite (base μ) := by
    change SFinite ((volume : Measure ℝ).prod μ)
    infer_instance
  letI : SFinite ((base μ).restrict (D : Set (ℝ × E))) := by
    infer_instance
  letI : SFinite (normalization μ • (base μ).restrict D) := by
    rw [← eventLaw_normalized μ]
    letI : IsProbabilityMeasure (eventLaw μ) :=
      eventLaw_probability μ
    infer_instance
  rw [eventLaw_normalized, Measure.prod_smul_left,
      Measure.prod_smul_right, smul_smul,
      Measure.smul_apply, smul_eq_mul,
      Measure.prod_restrict,
      Measure.restrict_apply (pairTest_measurable c),
      ← shuffle_preimage c]
  rw [(shuffle_preserving μ).measure_preimage
    (strictRegion_measurable c).nullMeasurableSet]

theorem physical_pair_contraction
    (ρ : ℝ) (h₀ : 0 ≤ ρ) (h₁ : ρ ≤ 1) :
    ENNReal.ofReal (ρ ^ Module.finrank ℝ E) *
      ((eventLaw μ).prod (eventLaw μ)) (pairTest 1) ≤
        ((eventLaw μ).prod (eventLaw μ)) (pairTest ρ) := by
  rw [event_pair_formula μ 1,event_pair_formula μ ρ]
  have h := strict_diamond_contraction μ
    ((volume : Measure ℝ).prod volume) ρ h₀ h₁
  calc
    _ = (normalization μ * normalization μ) *
        (ENNReal.ofReal (ρ ^ Module.finrank ℝ E) *
          (((volume : Measure ℝ).prod volume).prod
            (μ.prod μ)) (strictRegion 1)) := by
      ac_rfl
    _ ≤ _ := mul_le_mul_left' h _

theorem pairTest_subset
    (ρ : ℝ) (h₁ : ρ ≤ 1) :
    pairTest (E := E) ρ ⊆ pairTest 1 := by
  intro z hz
  change ‖z.2.2-z.1.2‖ < ρ * |z.2.1-z.1.1| at hz
  change ‖z.2.2-z.1.2‖ < 1 * |z.2.1-z.1.1|
  exact hz.trans_le
    (mul_le_mul_of_nonneg_right h₁ (abs_nonneg _))

theorem physical_shell_real
    (ρ : ℝ) (h₀ : 0 ≤ ρ) (h₁ : ρ ≤ 1) :
    (((eventLaw μ).prod (eventLaw μ))
      (pairTest 1 \ pairTest ρ)).toReal ≤
      (1 - ρ ^ Module.finrank ℝ E) *
      (((eventLaw μ).prod (eventLaw μ)) (pairTest 1)).toReal := by
  letI : IsProbabilityMeasure (eventLaw μ) :=
    eventLaw_probability μ
  let ν := (eventLaw μ).prod (eventLaw μ)
  have hc := physical_pair_contraction μ ρ h₀ h₁
  have hs := pairTest_subset (E := E) ρ h₁
  have he := measure_diff_add_inter
    (μ := ν) (pairTest (E := E) 1)
      (pairTest_measurable ρ)
  rw [Set.inter_eq_right.mpr hs] at he
  have h :
      ν (pairTest 1 \ pairTest ρ) +
        ENNReal.ofReal (ρ ^ Module.finrank ℝ E) *
          ν (pairTest 1) ≤ ν (pairTest 1) :=
    (add_le_add (le_refl _) hc).trans_eq he
  have hfin₁ :
      ν (pairTest (E := E) 1 \ pairTest ρ) ≠ ⊤ :=
    measure_ne_top _ _
  have hfin₂ :
      ENNReal.ofReal (ρ ^ Module.finrank ℝ E) *
        ν (pairTest 1) ≠ ⊤ :=
    ENNReal.mul_ne_top ENNReal.ofReal_ne_top (measure_ne_top _ _)
  have hr := ENNReal.toReal_mono (measure_ne_top ν _) h
  rw [ENNReal.toReal_add hfin₁ hfin₂,
      ENNReal.toReal_mul,
      ENNReal.toReal_ofReal (pow_nonneg h₀ _)] at hr
  change
    (ν (pairTest 1 \ pairTest ρ)).toReal ≤
      (1 - ρ ^ Module.finrank ℝ E) *
      (ν (pairTest 1)).toReal
  linarith only [hr]

end Chronos.DimensionPhysicalShell

#print axioms Chronos.DimensionPhysicalShell.pairTest_measurable
#print axioms Chronos.DimensionPhysicalShell.shuffle_preimage
#print axioms Chronos.DimensionPhysicalShell.shuffle_preserving
#print axioms Chronos.DimensionPhysicalShell.eventLaw_normalized
#print axioms Chronos.DimensionPhysicalShell.event_pair_formula
#print axioms Chronos.DimensionPhysicalShell.physical_pair_contraction
#print axioms Chronos.DimensionPhysicalShell.pairTest_subset
#print axioms Chronos.DimensionPhysicalShell.physical_shell_real
