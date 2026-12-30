import DimensionStarIntegrals

open MeasureTheory
open scoped ENNReal

namespace Chronos.DimensionStarExpectations

open Chronos.DimensionFinite
open Chronos.DimensionBridge
open Chronos.DimensionMarginals
open Chronos.DimensionMotifExpectations
open Chronos.DimensionStarIntegrals
open Chronos.GeneralDirectedMotifs
open Chronos.GeneralPhysicalVolume
open Chronos.PhysicalFourEvent

noncomputable section

variable {E : Type*}
variable [NormedAddCommGroup E]
variable [InnerProductSpace ℝ E]
variable [FiniteDimensional ℝ E]
variable [ProperSpace E]
variable [MeasurableSpace E]
variable [BorelSpace E]

def outTest (i j k l : Fin 4) (c : Code) : Bool :=
  edgeTest i j c &&
    (edgeTest i k c && edgeTest i l c)

def inTest (i j k l : Fin 4) (c : Code) : Bool :=
  edgeTest j i c &&
    (edgeTest k i c && edgeTest l i c)

theorem outstar_mark
    (x : Sample E) (i j k l : Fin 4) :
    mark (outTest i j k l) (physicalCode x) =
      outStar (x i, x j, x k, x l) := by
  unfold outTest outStar
  rw [mark_and, mark_and,
      edge_mark, edge_mark, edge_mark]

theorem instar_mark
    (x : Sample E) (i j k l : Fin 4) :
    mark (inTest i j k l) (physicalCode x) =
      inStar (x i, x j, x k, x l) := by
  unfold inTest inStar
  rw [mark_and, mark_and,
      edge_mark, edge_mark, edge_mark]

theorem inStar_measurable :
    Measurable (inStar (E := E)) := by
  unfold inStar
  exact
    (edgeIndicator_measurable.comp (by fun_prop)).mul
      ((edgeIndicator_measurable.comp (by fun_prop)).mul
        (edgeIndicator_measurable.comp (by fun_prop)))

theorem outstar_expectation_two
    (μ : Measure E) [μ.IsAddHaarMeasure]
    (hdim : Module.finrank ℝ E = 1)
    (i j k l : Fin 4)
    (hij : i ≠ j) (hik : i ≠ k)
    (hil : i ≠ l) (hjk : j ≠ k)
    (hjl : j ≠ l) (hkl : k ≠ l) :
    expectation (physicalFiniteLaw μ)
      (score (outTest i j k l)) = (1 : ℝ) / 16 := by
  letI : IsProbabilityMeasure (eventLaw μ) :=
    eventLaw_probability μ
  have hp := quadruple_marginal
    (eventLaw μ) i j k l hij hik hil hjk hjl hkl
  have h := mark_marginal μ
    (quadLaw μ)
    (fun x : Sample E => (x i, x j, x k, x l))
    hp (outTest i j k l)
    outStar outStar_measurable
    (fun x => outstar_mark x i j k l)
  rw [directed_outstar_two μ hdim,
      ENNReal.toReal_ofReal (by norm_num)] at h
  exact h

theorem instar_expectation_two
    (μ : Measure E) [μ.IsAddHaarMeasure]
    (hdim : Module.finrank ℝ E = 1)
    (i j k l : Fin 4)
    (hij : i ≠ j) (hik : i ≠ k)
    (hil : i ≠ l) (hjk : j ≠ k)
    (hjl : j ≠ l) (hkl : k ≠ l) :
    expectation (physicalFiniteLaw μ)
      (score (inTest i j k l)) = (1 : ℝ) / 16 := by
  letI : IsProbabilityMeasure (eventLaw μ) :=
    eventLaw_probability μ
  have hp := quadruple_marginal
    (eventLaw μ) i j k l hij hik hil hjk hjl hkl
  have h := mark_marginal μ
    (quadLaw μ)
    (fun x : Sample E => (x i, x j, x k, x l))
    hp (inTest i j k l)
    inStar inStar_measurable
    (fun x => instar_mark x i j k l)
  rw [directed_instar_two μ hdim,
      ENNReal.toReal_ofReal (by norm_num)] at h
  exact h

end
end Chronos.DimensionStarExpectations

#print axioms Chronos.DimensionStarExpectations.outstar_mark
#print axioms Chronos.DimensionStarExpectations.instar_mark
#print axioms Chronos.DimensionStarExpectations.inStar_measurable
#print axioms Chronos.DimensionStarExpectations.outstar_expectation_two
#print axioms Chronos.DimensionStarExpectations.instar_expectation_two
