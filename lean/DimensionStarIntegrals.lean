import DimensionStarBound

open MeasureTheory
open scoped ENNReal

namespace Chronos.DimensionStarIntegrals

open Chronos.GeneralDirectedMotifs
open Chronos.GeneralPhysicalVolume
open Chronos.GeneralTimeReversal
open Chronos.DimensionStarBound

noncomputable section

variable {E : Type*}
variable [NormedAddCommGroup E]
variable [InnerProductSpace ℝ E]
variable [FiniteDimensional ℝ E]
variable [ProperSpace E]
variable [MeasurableSpace E]
variable [BorelSpace E]

abbrev Quad (E : Type*) :=
  (ℝ × E) × (ℝ × E) × (ℝ × E) × (ℝ × E)

def outStar (z : Quad E) : ℝ≥0∞ :=
  edgeIndicator (z.1,z.2.1) *
    (edgeIndicator (z.1,z.2.2.1) *
      edgeIndicator (z.1,z.2.2.2))

def inStar (z : Quad E) : ℝ≥0∞ :=
  edgeIndicator (z.2.1,z.1) *
    (edgeIndicator (z.2.2.1,z.1) *
      edgeIndicator (z.2.2.2,z.1))

def quadLaw (μ : Measure E) : Measure (Quad E) :=
  (eventLaw μ).prod
    ((eventLaw μ).prod
      ((eventLaw μ).prod (eventLaw μ)))

theorem outStar_measurable :
    Measurable (outStar (E := E)) := by
  unfold outStar
  exact
    (edgeIndicator_measurable.comp (by fun_prop)).mul
      ((edgeIndicator_measurable.comp (by fun_prop)).mul
        (edgeIndicator_measurable.comp (by fun_prop)))

theorem directed_outstar_two
    (μ : Measure E) [μ.IsAddHaarMeasure]
    (hdim : Module.finrank ℝ E = 1) :
    (∫⁻ z, outStar z ∂quadLaw μ) =
      ENNReal.ofReal ((1 : ℝ) / 16) := by
  letI : IsProbabilityMeasure (eventLaw μ) :=
    eventLaw_probability μ
  unfold quadLaw
  rw [lintegral_prod _
    (outStar_measurable (E := E)).aemeasurable]
  calc
    _ = ∫⁻ p, (futureMass μ p)^3 ∂eventLaw μ := by
      apply lintegral_congr
      intro p
      have hf : Measurable
          (fun z : ℝ × E => edgeIndicator (p,z)) :=
        edgeIndicator_measurable.comp
          (measurable_const.prodMk measurable_id)
      have hg : Measurable
          (fun z : (ℝ × E) × (ℝ × E) =>
            edgeIndicator (p,z.1) *
              edgeIndicator (p,z.2)) :=
        (hf.comp measurable_fst).mul
          (hf.comp measurable_snd)
      change
        (∫⁻ z : (ℝ × E) × (ℝ × E) × (ℝ × E),
          edgeIndicator (p,z.1) *
            (edgeIndicator (p,z.2.1) *
              edgeIndicator (p,z.2.2))
          ∂((eventLaw μ).prod
            ((eventLaw μ).prod (eventLaw μ)))) = _
      rw [lintegral_prod_mul
          hf.aemeasurable hg.aemeasurable,
        lintegral_prod_mul
          hf.aemeasurable hf.aemeasurable,
        leaf_integral μ p]
      simp only [pow_succ, pow_zero, one_mul, mul_assoc]
    _ = _ := physical_third_moment_two μ hdim

theorem directed_instar_two
    (μ : Measure E) [μ.IsAddHaarMeasure]
    (hdim : Module.finrank ℝ E = 1) :
    (∫⁻ z, inStar z ∂quadLaw μ) =
      ENNReal.ofReal ((1 : ℝ) / 16) := by
  letI : IsProbabilityMeasure (eventLaw μ) :=
    eventLaw_probability μ
  let g : Quad E → Quad E :=
    Prod.map reverseEvent
      (Prod.map reverseEvent
        (Prod.map reverseEvent reverseEvent))
  have hρ := reverse_preserving μ
  have hg : MeasurePreserving g (quadLaw μ) (quadLaw μ) :=
    hρ.prod (hρ.prod (hρ.prod hρ))
  have hi :
      (∫⁻ z, outStar z ∂Measure.map g (quadLaw μ)) =
        ∫⁻ z, outStar (g z) ∂quadLaw μ :=
    lintegral_map outStar_measurable hg.measurable
  rw [hg.map_eq] at hi
  calc
    _ = ∫⁻ z, outStar (g z) ∂quadLaw μ := by
      apply lintegral_congr
      intro z
      change
        edgeIndicator (z.2.1,z.1) *
          (edgeIndicator (z.2.2.1,z.1) *
            edgeIndicator (z.2.2.2,z.1)) =
        edgeIndicator
          (reverseEvent z.1,reverseEvent z.2.1) *
          (edgeIndicator
            (reverseEvent z.1,reverseEvent z.2.2.1) *
            edgeIndicator
              (reverseEvent z.1,reverseEvent z.2.2.2))
      simp only [reverse_edge]
    _ = ∫⁻ z, outStar z ∂quadLaw μ := hi.symm
    _ = _ := directed_outstar_two μ hdim

end
end Chronos.DimensionStarIntegrals

#print axioms Chronos.DimensionStarIntegrals.outStar_measurable
#print axioms Chronos.DimensionStarIntegrals.directed_outstar_two
#print axioms Chronos.DimensionStarIntegrals.directed_instar_two
