import DimensionReferenceProbabilityTransport
import DimensionTwoSidedShell

open Set MeasureTheory
open MeasureTheory.Measure
open scoped ENNReal

open Chronos.MinkowskiDiamond
open Chronos.MinkowskiProbability
open Chronos.GeneralPhysicalVolume (unitTip)
open Chronos.DimensionCausalEndpoint
open Chronos.DimensionPhysicalShell
open Chronos.DimensionTwoSidedShell
open Chronos.DimensionReferenceProbabilityTransport
open Chronos.DimensionNormalizedVolume
open Chronos.DimensionMoments

noncomputable section

set_option maxHeartbeats 3000000

namespace Chronos.DimensionReferenceShellBridge

variable {E : Type*}
variable [NormedAddCommGroup E]
variable [InnerProductSpace ℝ E]
variable [FiniteDimensional ℝ E]
variable [ProperSpace E]
variable [MeasurableSpace E]
variable [BorelSpace E]
variable [Nontrivial E]

theorem unit_reference_diamond :
    (speedDiamond 1 : Set (ℝ × E)) =
      (D : Set (ℝ × E)) := by

  ext z

  rw [speedDiamond_membership]

  simp only [
    D, diamond, precedes, unitTip,
    mem_setOf_eq,
    Prod.fst_zero, Prod.snd_zero,
    sub_zero, zero_sub, norm_neg,
    one_mul
  ]

  constructor

  · rintro ⟨h0, h1, h2, h3⟩
    exact ⟨h2, h3⟩

  · rintro ⟨h2, h3⟩

    refine ⟨?_, ?_, h2, h3⟩

    · linarith [norm_nonneg z.2]
    · linarith [norm_nonneg z.2]

variable (μ : Measure E) [μ.IsAddHaarMeasure]

theorem base_is_haar :
    (base μ).IsAddHaarMeasure := by

  change
    ((volume : Measure ℝ).prod μ).IsAddHaarMeasure

  infer_instance

theorem reference_event_law :
    referenceProbability (base μ) 1 =
      Chronos.GeneralDirectedMotifs.eventLaw μ := by

  rw [
    referenceProbability,
    unit_reference_diamond,
    eventLaw_normalized,
    normalizeMeasure,
    normalization,
    Measure.restrict_apply_univ
  ]

theorem reference_inner_shell_bound
    (m : ℕ)
    (hdim : Module.finrank ℝ E = m+1)
    (ρ : ℝ)
    (hρ0 : 0 ≤ ρ)
    (hρ1 : ρ ≤ 1) :

    (((referenceProbability (base μ) 1).prod
        (referenceProbability (base μ) 1))
      (pairTest 1 \ pairTest ρ)).toReal ≤

      (1 - ρ^(m+1)) *
        R ((m+2 : ℕ) : ℝ) := by

  rw [reference_event_law μ]

  exact physical_shell_R μ
    m hdim ρ hρ0 hρ1

theorem reference_outer_shell_bound
    (m : ℕ)
    (hdim : Module.finrank ℝ E = m+1)
    (ρ : ℝ)
    (hρ0 : 0 < ρ)
    (hρ1 : ρ ≤ 1) :

    (((referenceProbability (base μ) 1).prod
        (referenceProbability (base μ) 1))
      (pairTest ρ⁻¹ \ pairTest 1)).toReal ≤

      ((1 - ρ^(m+1)) / ρ^(m+1)) *
        R ((m+2 : ℕ) : ℝ) := by

  rw [reference_event_law μ]

  have h :=
    expanded_shell μ ρ hρ0 hρ1

  have hR :
      0 ≤ R ((m+2 : ℕ) : ℝ) :=
    (R_pos _ (by positivity)).le

  rw [
    comparability_mass μ m hdim,
    ENNReal.toReal_ofReal hR,
    hdim
  ] at h

  exact h

end Chronos.DimensionReferenceShellBridge

#print axioms Chronos.DimensionReferenceShellBridge.unit_reference_diamond
#print axioms Chronos.DimensionReferenceShellBridge.base_is_haar
#print axioms Chronos.DimensionReferenceShellBridge.reference_event_law
#print axioms Chronos.DimensionReferenceShellBridge.reference_inner_shell_bound
#print axioms Chronos.DimensionReferenceShellBridge.reference_outer_shell_bound
