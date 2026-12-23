import GeneralTimeReversal
import FinitePushforward
import Mathlib.MeasureTheory.Constructions.Pi
import Mathlib.Tactic

open MeasureTheory Set
open scoped ENNReal BigOperators

namespace Chronos.PhysicalFourEvent

open Chronos.MinkowskiDiamond
open Chronos.GeneralDirectedMotifs
open Chronos.DimensionFinite
open Chronos.DimensionBridge
open Chronos.DimensionEncoding
open Chronos.FinitePushforward

noncomputable section

variable {E : Type*}
variable [NormedAddCommGroup E]
variable [InnerProductSpace ℝ E]
variable [FiniteDimensional ℝ E]
variable [ProperSpace E]
variable [MeasurableSpace E]
variable [BorelSpace E]

abbrev Sample (E : Type*) :=
  Fin 4 → ℝ × E

def slot (i : ℕ) : Fin 4 :=
  ⟨i % 4, Nat.mod_lt i (by decide)⟩

theorem causal_irrefl (p : ℝ × E) :
    ¬ precedes p p := by
  simp [precedes]

theorem causal_trans
    {p q r : ℝ × E}
    (h₁ : precedes p q)
    (h₂ : precedes q r) :
    precedes p r := by
  unfold precedes at *
  have he :
      r.2 - p.2 =
        (r.2 - q.2) + (q.2 - p.2) := by
    abel
  have hn :
      ‖r.2 - p.2‖ ≤
        ‖r.2 - q.2‖ + ‖q.2 - p.2‖ := by
    rw [he]
    exact norm_add_le _ _
  linarith

def physicalRel (x : Sample E) : Rel := by
  classical
  exact fun i j =>
    decide (precedes (x (slot i)) (x (slot j)))

theorem physicalRel_diagonal
    (x : Sample E) (i : ℕ) :
    physicalRel x i i = false := by
  classical
  simp [physicalRel, precedes]

theorem physicalRel_asymmetric
    (x : Sample E) (i j : ℕ)
    (h : physicalRel x i j = true) :
    physicalRel x j i = false := by
  classical
  have h₁ :
      precedes (x (slot i)) (x (slot j)) := by
    simpa [physicalRel] using h
  have h₂ :
      ¬ precedes (x (slot j)) (x (slot i)) := by
    intro hq
    exact causal_irrefl _
      (causal_trans h₁ hq)
  simp [physicalRel, h₂]

theorem physicalRel_transitive
    (x : Sample E) (i j k : ℕ)
    (hij : physicalRel x i j = true)
    (hjk : physicalRel x j k = true) :
    physicalRel x i k = true := by
  classical
  have h₁ :
      precedes (x (slot i)) (x (slot j)) := by
    simpa [physicalRel] using hij
  have h₂ :
      precedes (x (slot j)) (x (slot k)) := by
    simpa [physicalRel] using hjk
  simpa [physicalRel] using
    causal_trans h₁ h₂

theorem physicalRel_measurable
    (i j : ℕ) :
    MeasurableSet
      {x : Sample E | physicalRel x i j = true} := by
  classical
  have hi :
      Measurable
        (fun x : Sample E => x (slot i)) :=
    measurable_pi_apply _
  have hj :
      Measurable
        (fun x : Sample E => x (slot j)) :=
    measurable_pi_apply _

  have hs :
      MeasurableSet
        {x : Sample E |
          precedes (x (slot i)) (x (slot j))} := by
    unfold precedes
    exact measurableSet_lt
      (hj.snd.sub hi.snd).norm
      (hj.fst.sub hi.fst)

  simpa [physicalRel] using hs

def physicalCode (x : Sample E) : Code :=
  encode (physicalRel x)

theorem physicalCode_decode
    (x : Sample E) (i j : ℕ)
    (hi : i < 4) (hj : j < 4) :
    decode (physicalCode x).val i j =
      physicalRel x i j := by
  unfold physicalCode
  exact decode_encode
    (physicalRel x)
    (fun i _ => physicalRel_diagonal x i)
    (fun i j _ _ =>
      physicalRel_asymmetric x i j)
    i j hi hj

theorem physicalCode_valid
    (x : Sample E) :
    valid (decode (physicalCode x).val) = true := by
  unfold physicalCode
  exact encode_valid
    (physicalRel x)
    (fun i _ => physicalRel_diagonal x i)
    (fun i j _ _ =>
      physicalRel_asymmetric x i j)
    (fun i j k _ _ _ =>
      physicalRel_transitive x i j k)

theorem physicalCode_measurable :
    Measurable (physicalCode (E := E)) := by
  unfold physicalCode
  exact encode_measurable
    (physicalRel (E := E))
    (physicalRel_measurable (E := E))

def sampleLaw (μ : Measure E) :
    Measure (Sample E) :=
  Measure.pi
    (fun _ : Fin 4 => eventLaw μ)

theorem sampleLaw_probability
    (μ : Measure E) [μ.IsAddHaarMeasure] :
    IsProbabilityMeasure (sampleLaw μ) := by
  letI : IsProbabilityMeasure (eventLaw μ) :=
    eventLaw_probability μ
  constructor
  unfold sampleLaw
  rw [Measure.pi_univ]
  simp

def physicalFiniteLaw
    (μ : Measure E) [μ.IsAddHaarMeasure] :
    Law := by
  letI : IsProbabilityMeasure (sampleLaw μ) :=
    sampleLaw_probability μ
  exact pushforwardLaw
    (sampleLaw μ)
    (physicalCode (E := E))
    physicalCode_measurable
    physicalCode_valid

theorem physicalFiniteLaw_weight
    (μ : Measure E) [μ.IsAddHaarMeasure]
    (k : Code) :
    (physicalFiniteLaw μ).weight k =
      ((sampleLaw μ)
        (physicalCode ⁻¹' {k})).toReal := rfl

#print axioms causal_irrefl
#print axioms causal_trans
#print axioms physicalRel_diagonal
#print axioms physicalRel_asymmetric
#print axioms physicalRel_transitive
#print axioms physicalRel_measurable
#print axioms physicalCode_decode
#print axioms physicalCode_valid
#print axioms physicalCode_measurable
#print axioms sampleLaw_probability
#print axioms physicalFiniteLaw
#print axioms physicalFiniteLaw_weight

end
end Chronos.PhysicalFourEvent
