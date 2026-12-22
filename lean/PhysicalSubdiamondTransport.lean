import PhysicalElementaryMotifs
import LorentzBase
import Mathlib.Tactic

open MeasureTheory Set
open scoped ENNReal

namespace ChronosFinite

open Chronos.FourEvent

noncomputable section

set_option maxHeartbeats 8000000

local notation "subD" =>
  Chronos.MinkowskiDiamond.diamond

local notation "tipE" =>
  (Chronos.MinkowskiDiamond.tip : Event)

theorem physical_subdiamond_uniform_apply
    (a b : Event)
    (hs : subD a b ⊆ diamond) :
    uniform (subD a b) =
      ((volume : Measure Event) diamond)⁻¹ *
        volume (subD a b) := by
  have hm : MeasurableSet (subD a b) :=
    (Chronos.MinkowskiDiamond.diamond_open
      a b).measurableSet
  unfold uniform
  rw [Measure.smul_apply,
    Measure.restrict_apply hm,
    Set.inter_eq_left.mpr hs,
    smul_eq_mul]

theorem physical_subdiamond_restrict_transport
    (a b : Event)
    (hab : Chronos.MinkowskiDiamond.precedes a b)
    (hs : subD a b ⊆ diamond) :
    ∃ f : Event → Event,
      Measurable f ∧
      Function.Bijective f ∧
      f 0 = a ∧
      f tipE = b ∧
      (∀ p q,
        Chronos.MinkowskiDiamond.precedes
          (f p) (f q) ↔
        Chronos.MinkowskiDiamond.precedes p q) ∧
      f ⁻¹' subD a b = diamond ∧
      uniform.restrict (subD a b) =
        uniform (subD a b) • uniform.map f := by
  letI : (volume : Measure Event).IsAddHaarMeasure := by
    change ((volume : Measure ℝ).prod
      (volume : Measure Space)).IsAddHaarMeasure
    infer_instance

  obtain ⟨f,hf,hbij,hzero,htip,hord,hpre,hmap⟩ :=
    Chronos.MinkowskiDiamond.diamond_transport
      (volume : Measure Event) a b hab

  have hbase :
      Chronos.GeometricTransport.normalized
        ((volume : Measure Event).restrict
          (subD 0 tipE)) = uniform := by
    rw [← physical_generic_diamond_match]
    unfold Chronos.GeometricTransport.normalized uniform
    rw [Measure.restrict_apply_univ]

  rw [hbase] at hmap

  have hpre' : f ⁻¹' subD a b = diamond := by
    rw [hpre,
      ← physical_generic_diamond_match]

  refine ⟨f,hf,hbij,hzero,htip,hord,hpre',?_⟩

  have hm : MeasurableSet (subD a b) :=
    (Chronos.MinkowskiDiamond.diamond_open
      a b).measurableSet

  have hr :
      uniform.restrict (subD a b) =
      ((volume : Measure Event) diamond)⁻¹ •
        (volume : Measure Event).restrict
          (subD a b) := by
    ext U hU
    simp only [uniform,
      Measure.restrict_apply hU,
      Measure.smul_apply,
      Measure.restrict_apply (hU.inter hm),
      smul_eq_mul]
    rw [Set.inter_assoc,
      Set.inter_eq_left.mpr hs]

  have hv :
      0 < (volume : Measure Event) (subD a b) ∧
      (volume : Measure Event) (subD a b) < ∞ :=
    Chronos.MinkowskiProbability.diamond_volume_bounds
      (volume : Measure Event) a b hab

  have hv0 :
      (volume : Measure Event) (subD a b) ≠ 0 :=
    hv.1.ne'

  have hvt :
      (volume : Measure Event) (subD a b) ≠ ∞ :=
    hv.2.ne

  rw [hr,
    physical_subdiamond_uniform_apply a b hs,
    hmap]

  unfold Chronos.GeometricTransport.normalized

  rw [Measure.restrict_apply_univ,
    smul_smul,
    mul_assoc,
    ENNReal.mul_inv_cancel hv0 hvt,
    mul_one]

theorem physical_subdiamond_future_measure_transport
    (a b : Event)
    (f : Event → Event)
    (hf : Measurable f)
    (htip : f tipE = b)
    (hord : ∀ p q,
      Chronos.MinkowskiDiamond.precedes
        (f p) (f q) ↔
      Chronos.MinkowskiDiamond.precedes p q)
    (hpre : f ⁻¹' subD a b = diamond)
    (hμ :
      uniform.restrict (subD a b) =
        uniform (subD a b) • uniform.map f)
    (p : Event)
    (hp : p ∈ diamond) :
    uniform (subD (f p) b) =
      uniform (subD a b) *
        uniform (subD p tipE) := by
  have hp' : f p ∈ subD a b := by
    change p ∈ f ⁻¹' subD a b
    rw [hpre]
    exact hp

  have hs :
      subD (f p) b ⊆ subD a b := by
    intro z hz
    change
      Chronos.MinkowskiDiamond.precedes a z ∧
      Chronos.MinkowskiDiamond.precedes z b
    exact
      ⟨physical_chronology_transitive a (f p) z hp'.1 hz.1,
        hz.2⟩

  have hm :
      MeasurableSet (subD (f p) b) :=
    (Chronos.MinkowskiDiamond.diamond_open
      (f p) b).measurableSet

  have he :
      f ⁻¹' subD (f p) b =
        subD p tipE := by
    ext z
    change
      (Chronos.MinkowskiDiamond.precedes
        (f p) (f z) ∧
        Chronos.MinkowskiDiamond.precedes
          (f z) b) ↔
      (Chronos.MinkowskiDiamond.precedes p z ∧
        Chronos.MinkowskiDiamond.precedes z tipE)
    rw [← htip,hord,hord]

  calc
    uniform (subD (f p) b) =
      (uniform.restrict (subD a b))
        (subD (f p) b) := by
      rw [Measure.restrict_apply hm,
        Set.inter_eq_left.mpr hs]
    _ = _ := by
      rw [hμ,
        Measure.smul_apply,
        Measure.map_apply hf hm,
        he,
        smul_eq_mul]

end
end ChronosFinite

#print axioms ChronosFinite.physical_subdiamond_uniform_apply
#print axioms ChronosFinite.physical_subdiamond_restrict_transport
#print axioms ChronosFinite.physical_subdiamond_future_measure_transport
