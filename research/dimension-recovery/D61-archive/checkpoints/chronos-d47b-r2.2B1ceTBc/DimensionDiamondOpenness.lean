import DimensionEndpointStability
import Mathlib.Topology.Maps.Proper.Basic
import Mathlib

set_option maxHeartbeats 3000000

namespace Chronos.DimensionDiamondOpenness

open Set
open Chronos.DimensionCausalEndpoint
open Chronos.DimensionEndpointStability

noncomputable section

section CompactProjection

variable {P J A : Type*}
  [TopologicalSpace P]
  [TopologicalSpace J]
  [TopologicalSpace A]
  [CompactSpace J]

theorem uniform_open_admissibility
    (F : P × J → A)
    (O : Set A)
    (hF : Continuous F)
    (hO : IsOpen O) :
    IsOpen {p : P | ∀ t : J, F (p,t) ∈ O} := by
  classical

  have hproj :
      IsClosedMap (Prod.fst : P × J → P) :=
    isClosedMap_fst_of_compactSpace

  have hclosed :
      IsClosed (F ⁻¹' Oᶜ) :=
    hO.isClosed_compl.preimage hF

  have hbad :
      IsClosed
        (Prod.fst '' (F ⁻¹' Oᶜ)) :=
    hproj _ hclosed

  have he :
      {p : P | ∀ t : J, F (p,t) ∈ O} =
        (Prod.fst '' (F ⁻¹' Oᶜ))ᶜ := by
    ext p
    change
      (∀ t : J, F (p,t) ∈ O) ↔
        ¬ ∃ x : P × J,
          F x ∉ O ∧ x.1 = p
    constructor
    · intro hp hb
      rcases hb with ⟨⟨q,t⟩, ht, hq⟩
      change q = p at hq
      subst q
      exact ht (hp t)
    · intro hp t
      by_contra ht
      exact hp ⟨(p,t), ht, rfl⟩

  rw [he]
  exact hbad.isOpen_compl

end CompactProjection

section EndpointGeometry

variable {E : Type*}
  [NormedAddCommGroup E]
  [NormedSpace ℝ E]

abbrev PathInterval :=
  ↥(Icc (0 : ℝ) 1)

abbrev EndpointPair (E : Type*) :=
  (ℝ × E) × (ℝ × E)

def admissibilityRegion
    (U : Set (ℝ × E))
    (T : (ℝ × E) → ℝ → E → Prop) :
    Set (EndpointPair E) :=
  {w | w.1 ∈ U ∧ T w.1 w.2.1 w.2.2}

def shiftedData
    (p q : ℝ × E)
    (f v : ℝ → E)
    (w : EndpointPair E × PathInterval) :
    EndpointPair E :=
  (graphPoint
      w.1.1 w.1.2
      (endpointShift p q w.1.1 w.1.2 f)
      (w.2 : ℝ),
    (w.1.2.1-w.1.1.1,
      velocityShift p q w.1.1 w.1.2 v
        (w.2 : ℝ)))

theorem shifted_data_continuous
    (p q : ℝ × E)
    (f v : ℝ → E)
    (hf : ContinuousOn f (Icc (0 : ℝ) 1))
    (hv : ContinuousOn v (Icc (0 : ℝ) 1)) :
    Continuous (shiftedData p q f v) := by

  have hfJ :
      Continuous
        (fun t : PathInterval => f (t : ℝ)) :=
    continuousOn_iff_continuous_restrict.mp hf

  have hvJ :
      Continuous
        (fun t : PathInterval => v (t : ℝ)) :=
    continuousOn_iff_continuous_restrict.mp hv

  have hf' :
      Continuous
        (fun w : EndpointPair E × PathInterval =>
          f (w.2 : ℝ)) :=
    hfJ.comp continuous_snd

  have hv' :
      Continuous
        (fun w : EndpointPair E × PathInterval =>
          v (w.2 : ℝ)) :=
    hvJ.comp continuous_snd

  have ht :
      Continuous
        (fun w : EndpointPair E × PathInterval =>
          (w.2 : ℝ)) :=
    continuous_subtype_val.comp continuous_snd

  have hp :
      Continuous
        (fun w : EndpointPair E × PathInterval =>
          w.1.1) :=
    continuous_fst.comp continuous_fst

  have hq :
      Continuous
        (fun w : EndpointPair E × PathInterval =>
          w.1.2) :=
    continuous_snd.comp continuous_fst

  have hpt :
      Continuous
        (fun w : EndpointPair E × PathInterval =>
          w.1.1.1) :=
    continuous_fst.comp hp

  have hqt :
      Continuous
        (fun w : EndpointPair E × PathInterval =>
          w.1.2.1) :=
    continuous_fst.comp hq

  have hpx :
      Continuous
        (fun w : EndpointPair E × PathInterval =>
          w.1.1.2) :=
    continuous_snd.comp hp

  have hqx :
      Continuous
        (fun w : EndpointPair E × PathInterval =>
          w.1.2.2) :=
    continuous_snd.comp hq

  have hdp :
      Continuous
        (fun w : EndpointPair E × PathInterval =>
          w.1.1.2-p.2) :=
    hpx.sub continuous_const

  have hdq :
      Continuous
        (fun w : EndpointPair E × PathInterval =>
          w.1.2.2-q.2) :=
    hqx.sub continuous_const

  have hdelta := hdq.sub hdp

  have hone :
      Continuous
        (fun w : EndpointPair E × PathInterval =>
          1-(w.2 : ℝ)) :=
    continuous_const.sub ht

  have htime :=
    (hone.mul hpt).add (ht.mul hqt)

  have hspace :=
    (hf'.add hdp).add (ht.smul hdelta)

  have hvelocity :=
    hv'.add hdelta

  have hduration :=
    hqt.sub hpt

  unfold shiftedData graphPoint
    endpointShift velocityShift

  exact
    (htime.prodMk hspace).prodMk
      (hduration.prodMk hvelocity)

theorem shifted_data_base
    (p q : ℝ × E)
    (f v : ℝ → E)
    (t : PathInterval) :
    shiftedData p q f v ((p,q),t) =
      (graphPoint p q f (t : ℝ),
        (q.1-p.1, v (t : ℝ))) := by
  simp [shiftedData, graphPoint,
    endpointShift, velocityShift]

theorem chart_before_open
    (U : Set (ℝ × E))
    (T : (ℝ × E) → ℝ → E → Prop)
    (hO : IsOpen (admissibilityRegion U T)) :
    IsOpen
      {r : EndpointPair E |
        chartBefore U T r.1 r.2} := by

  letI : CompactSpace PathInterval :=
    isCompact_iff_compactSpace.mp isCompact_Icc

  refine isOpen_iff_forall_mem_open.mpr ?_

  rintro ⟨p,q⟩ hr

  change chartBefore U T p q at hr

  rcases hr with
    ⟨htime, f, v, hf0, hf1, hv, hd, hsafe⟩

  have hf :
      ContinuousOn f (Icc (0 : ℝ) 1) :=
    admissible_path_continuous f v hd

  let S : Set (EndpointPair E) :=
    {r | ∀ t : PathInterval,
      shiftedData p q f v (r,t) ∈
        admissibilityRegion U T}

  let B : Set (EndpointPair E) :=
    {r | r.1.1 < r.2.1}

  have hS : IsOpen S :=
    uniform_open_admissibility
      (shiftedData p q f v)
      (admissibilityRegion U T)
      (shifted_data_continuous p q f v hf hv)
      hO

  have hB : IsOpen B :=
    isOpen_lt
      (continuous_fst.comp continuous_fst)
      (continuous_fst.comp continuous_snd)

  refine ⟨S ∩ B, ?_, hS.inter hB, ?_⟩

  · intro r hrs

    change chartBefore U T r.1 r.2

    have hnewtime : r.1.1 < r.2.1 :=
      hrs.2

    have hnewsafe :
        ∀ t : PathInterval,
          shiftedData p q f v (r,t) ∈
            admissibilityRegion U T :=
      hrs.1

    apply shifted_chart_before
      U T p q r.1 r.2 f v
      hf0 hf1 hv hd hnewtime

    intro t ht

    exact hnewsafe ⟨t,ht⟩

  · refine ⟨?_, htime⟩

    change ∀ t : PathInterval,
      shiftedData p q f v ((p,q),t) ∈
        admissibilityRegion U T

    intro t

    rw [shifted_data_base]

    exact hsafe (t : ℝ) t.property

theorem chart_diamond_open
    (U : Set (ℝ × E))
    (T : (ℝ × E) → ℝ → E → Prop)
    (hO : IsOpen (admissibilityRegion U T)) :
    IsOpen (chartDiamond U T) := by

  have hR := chart_before_open U T hO

  have hleft :
      Continuous
        (fun z : ℝ × E =>
          (((0,0),z) : EndpointPair E)) :=
    continuous_const.prodMk continuous_id

  have hright :
      Continuous
        (fun z : ℝ × E =>
          ((z,(1,0)) : EndpointPair E)) :=
    continuous_id.prodMk continuous_const

  exact
    (hR.preimage hleft).inter
      (hR.preimage hright)

theorem chart_diamond_measurable
    [MeasurableSpace E] [BorelSpace E]
    (U : Set (ℝ × E))
    (T : (ℝ × E) → ℝ → E → Prop)
    (hO : IsOpen (admissibilityRegion U T)) :
    MeasurableSet (chartDiamond U T) :=
  (chart_diamond_open U T hO).measurableSet

end EndpointGeometry
end
end Chronos.DimensionDiamondOpenness

#print axioms Chronos.DimensionDiamondOpenness.uniform_open_admissibility
#print axioms Chronos.DimensionDiamondOpenness.shifted_data_continuous
#print axioms Chronos.DimensionDiamondOpenness.shifted_data_base
#print axioms Chronos.DimensionDiamondOpenness.chart_before_open
#print axioms Chronos.DimensionDiamondOpenness.chart_diamond_open
#print axioms Chronos.DimensionDiamondOpenness.chart_diamond_measurable
