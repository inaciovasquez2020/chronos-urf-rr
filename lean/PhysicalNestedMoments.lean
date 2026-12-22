import PhysicalSubdiamondTransport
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

theorem physical_subdiamond_future_poly
    (a b y : Event)
    (hs : subD a b ⊆ diamond)
    (hy : y ∈ subD a b) :
    uniform (subD y b) =
      ENNReal.ofReal
        (((b.1-y.1)^2-‖b.2-y.2‖^2)^2) := by
  have hsub : subD y b ⊆ diamond := by
    intro z hz
    apply hs
    exact
      ⟨physical_chronology_transitive
          a y z hy.1 hz.1,
        hz.2⟩
  rw [physical_subdiamond_uniform_apply y b hsub,
    physical_normalized_subdiamond_volume y b hy.2]

theorem physical_subdiamond_past_poly
    (a b y : Event)
    (hs : subD a b ⊆ diamond)
    (hy : y ∈ subD a b) :
    uniform (subD a y) =
      ENNReal.ofReal
        (((y.1-a.1)^2-‖y.2-a.2‖^2)^2) := by
  have hsub : subD a y ⊆ diamond := by
    intro z hz
    apply hs
    exact
      ⟨hz.1,
        physical_chronology_transitive
          z y b hz.2 hy.2⟩
  rw [physical_subdiamond_uniform_apply a y hsub,
    physical_normalized_subdiamond_volume a y hy.1]

theorem physical_subdiamond_past_measure_transport
    (a b : Event)
    (f : Event → Event)
    (hf : Measurable f)
    (hzero : f 0 = a)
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
    uniform (subD a (f p)) =
      uniform (subD a b) *
        uniform (subD 0 p) := by
  have hp' : f p ∈ subD a b := by
    change p ∈ f ⁻¹' subD a b
    rw [hpre]
    exact hp

  have hs : subD a (f p) ⊆ subD a b := by
    intro z hz
    exact
      ⟨hz.1,
        physical_chronology_transitive
          z (f p) b hz.2 hp'.2⟩

  have hm :
      MeasurableSet (subD a (f p)) :=
    (Chronos.MinkowskiDiamond.diamond_open
      a (f p)).measurableSet

  have he :
      f ⁻¹' subD a (f p) = subD 0 p := by
    ext z
    change
      (Chronos.MinkowskiDiamond.precedes
        a (f z) ∧
        Chronos.MinkowskiDiamond.precedes
          (f z) (f p)) ↔
      (Chronos.MinkowskiDiamond.precedes 0 z ∧
        Chronos.MinkowskiDiamond.precedes z p)
    rw [← hzero,hord,hord]

  calc
    uniform (subD a (f p)) =
      (uniform.restrict (subD a b))
        (subD a (f p)) := by
      rw [Measure.restrict_apply hm,
        Set.inter_eq_left.mpr hs]
    _ = _ := by
      rw [hμ,
        Measure.smul_apply,
        Measure.map_apply hf hm,
        he,
        smul_eq_mul]


theorem physical_subdiamond_future_power
    (a b : Event)
    (hab : Chronos.MinkowskiDiamond.precedes a b)
    (hs : subD a b ⊆ diamond)
    (s : ℕ) :
    (∫⁻ y in subD a b,
      (uniform (subD y b))^s ∂uniform) =
      (uniform (subD a b))^(s+1) *
        (∫⁻ y : Event, (futureMass y y)^s ∂uniform) := by

  obtain ⟨f,hf,hbij,hzero,htip,hord,hpre,hμ⟩ :=
    physical_subdiamond_restrict_transport
      a b hab hs

  let M : ℝ≥0∞ := uniform (subD a b)

  let G : Event → ℝ≥0∞ :=
    fun y => ENNReal.ofReal (((b.1-y.1)^2-‖b.2-y.2‖^2)^2)

  let K : Event → ℝ≥0∞ :=
    fun y => ENNReal.ofReal (((1-y.1)^2-‖y.2‖^2)^2)

  have hG : Measurable G := by
    unfold G
    fun_prop

  have hK : Measurable K := by
    unfold K
    fun_prop

  have hbaseSub :
      subD 0 tipE ⊆ diamond := by
    rw [← physical_generic_diamond_match]

  have hbase (y : Event) (hy : y ∈ diamond) :
      uniform (subD y tipE) = K y := by

    have hy' : y ∈ subD 0 tipE := by
      rw [← physical_generic_diamond_match]
      exact hy

    rw [physical_subdiamond_future_poly
      0 tipE y hbaseSub hy']

    unfold K
    simp [Chronos.MinkowskiDiamond.tip]

  have hscale :
      ∀ᵐ y ∂uniform,
        G (f y)^s = (M * K y)^s := by

    filter_upwards
      [physical_uniform_ae_diamond] with y hy

    have hy' : f y ∈ subD a b := by
      change y ∈ f ⁻¹' subD a b
      rw [hpre]
      exact hy

    have hlocal :
        G (f y) = uniform (subD (f y) b) :=
      (physical_subdiamond_future_poly
        a b (f y) hs hy').symm

    rw [hlocal,
      physical_subdiamond_future_measure_transport
        a b f hf htip hord hpre hμ y hy,
      hbase y hy]

  have hmoment :
      (∫⁻ y : Event, K y ^ s ∂uniform) =
        ∫⁻ y : Event, (futureMass y y)^s ∂uniform := by

    apply lintegral_congr_ae

    filter_upwards
      [physical_uniform_ae_diamond] with y hy

    unfold K

    rw [physical_single_future_polynomial y hy]

  calc
    _ =
        ∫⁻ y in subD a b, G y ^ s ∂uniform := by
      apply lintegral_congr_ae

      filter_upwards
        [ae_restrict_mem
          (Chronos.MinkowskiDiamond.diamond_open
            a b).measurableSet] with y hy

      rw [physical_subdiamond_future_poly
        a b y hs hy]

    _ = M *
        (∫⁻ y : Event, G (f y)^s ∂uniform) := by
      rw [hμ, lintegral_smul_measure,
        smul_eq_mul,
        lintegral_map (hG.pow_const s) hf]

    _ = M *
        (∫⁻ y : Event, (M * K y)^s ∂uniform) := by
      rw [lintegral_congr_ae hscale]

    _ = _ := by
      simp_rw [mul_pow]
      rw [lintegral_const_mul _
        (hK.pow_const s), hmoment,
        ← mul_assoc, ← pow_succ']


theorem physical_subdiamond_past_power
    (a b : Event)
    (hab : Chronos.MinkowskiDiamond.precedes a b)
    (hs : subD a b ⊆ diamond)
    (s : ℕ) :
    (∫⁻ y in subD a b,
      (uniform (subD a y))^s ∂uniform) =
      (uniform (subD a b))^(s+1) *
        (∫⁻ y : Event, (physicalPastMass y)^s ∂uniform) := by

  obtain ⟨f,hf,hbij,hzero,htip,hord,hpre,hμ⟩ :=
    physical_subdiamond_restrict_transport
      a b hab hs

  let M : ℝ≥0∞ := uniform (subD a b)

  let G : Event → ℝ≥0∞ :=
    fun y => ENNReal.ofReal (((y.1-a.1)^2-‖y.2-a.2‖^2)^2)

  let K : Event → ℝ≥0∞ :=
    fun y => ENNReal.ofReal ((y.1^2-‖y.2‖^2)^2)

  have hG : Measurable G := by
    unfold G
    fun_prop

  have hK : Measurable K := by
    unfold K
    fun_prop

  have hbaseSub :
      subD 0 tipE ⊆ diamond := by
    rw [← physical_generic_diamond_match]

  have hbase (y : Event) (hy : y ∈ diamond) :
      uniform (subD 0 y) = K y := by

    have hy' : y ∈ subD 0 tipE := by
      rw [← physical_generic_diamond_match]
      exact hy

    rw [physical_subdiamond_past_poly
      0 tipE y hbaseSub hy']

    unfold K
    simp [Chronos.MinkowskiDiamond.tip]

  have hscale :
      ∀ᵐ y ∂uniform,
        G (f y)^s = (M * K y)^s := by

    filter_upwards
      [physical_uniform_ae_diamond] with y hy

    have hy' : f y ∈ subD a b := by
      change y ∈ f ⁻¹' subD a b
      rw [hpre]
      exact hy

    have hlocal :
        G (f y) = uniform (subD a (f y)) :=
      (physical_subdiamond_past_poly
        a b (f y) hs hy').symm

    rw [hlocal,
      physical_subdiamond_past_measure_transport
        a b f hf hzero hord hpre hμ y hy,
      hbase y hy]

  have hmoment :
      (∫⁻ y : Event, K y ^ s ∂uniform) =
        ∫⁻ y : Event, (physicalPastMass y)^s ∂uniform := by

    apply lintegral_congr_ae

    filter_upwards
      [physical_uniform_ae_diamond] with y hy

    unfold K

    rw [physical_causal_past_polynomial y hy]

  calc
    _ =
        ∫⁻ y in subD a b, G y ^ s ∂uniform := by
      apply lintegral_congr_ae

      filter_upwards
        [ae_restrict_mem
          (Chronos.MinkowskiDiamond.diamond_open
            a b).measurableSet] with y hy

      rw [physical_subdiamond_past_poly
        a b y hs hy]

    _ = M *
        (∫⁻ y : Event, G (f y)^s ∂uniform) := by
      rw [hμ, lintegral_smul_measure,
        smul_eq_mul,
        lintegral_map (hG.pow_const s) hf]

    _ = M *
        (∫⁻ y : Event, (M * K y)^s ∂uniform) := by
      rw [lintegral_congr_ae hscale]

    _ = _ := by
      simp_rw [mul_pow]
      rw [lintegral_const_mul _
        (hK.pow_const s), hmoment,
        ← mul_assoc, ← pow_succ']


theorem physical_subdiamond_future_first_exact
    (a b : Event)
    (hab : Chronos.MinkowskiDiamond.precedes a b)
    (hs : subD a b ⊆ diamond) :
    (∫⁻ y in subD a b,
      (uniform (subD y b))^1 ∂uniform) =
      (uniform (subD a b))^2 *
        ENNReal.ofReal ((1 : ℝ)/20) := by
  rw [physical_subdiamond_future_power
    a b hab hs 1]
  simp only [pow_one, physical_future_first_exact]


theorem physical_subdiamond_future_second_exact
    (a b : Event)
    (hab : Chronos.MinkowskiDiamond.precedes a b)
    (hs : subD a b ⊆ diamond) :
    (∫⁻ y in subD a b,
      (uniform (subD y b))^2 ∂uniform) =
      (uniform (subD a b))^3 *
        ENNReal.ofReal ((1 : ℝ)/105) := by
  rw [physical_subdiamond_future_power
    a b hab hs 2]
  rw [physical_future_second_exact]


theorem physical_subdiamond_past_first_exact
    (a b : Event)
    (hab : Chronos.MinkowskiDiamond.precedes a b)
    (hs : subD a b ⊆ diamond) :
    (∫⁻ y in subD a b,
      (uniform (subD a y))^1 ∂uniform) =
      (uniform (subD a b))^2 *
        ENNReal.ofReal ((1 : ℝ)/20) := by
  rw [physical_subdiamond_past_power
    a b hab hs 1]
  have hm :
      (∫⁻ y : Event,
        (physicalPastMass y)^1 ∂uniform) =
        ENNReal.ofReal ((1 : ℝ)/20) := by
    simpa only [physicalPastFutureMoment,
      pow_zero, mul_one]
      using physical_past_first_exact
  rw [hm]


theorem physical_subdiamond_past_second_exact
    (a b : Event)
    (hab : Chronos.MinkowskiDiamond.precedes a b)
    (hs : subD a b ⊆ diamond) :
    (∫⁻ y in subD a b,
      (uniform (subD a y))^2 ∂uniform) =
      (uniform (subD a b))^3 *
        ENNReal.ofReal ((1 : ℝ)/105) := by
  rw [physical_subdiamond_past_power
    a b hab hs 2]
  have hm :
      (∫⁻ y : Event,
        (physicalPastMass y)^2 ∂uniform) =
        ENNReal.ofReal ((1 : ℝ)/105) := by
    simpa only [physicalPastFutureMoment,
      pow_zero, mul_one]
      using physical_past_second_exact
  rw [hm]


end
end ChronosFinite

#print axioms ChronosFinite.physical_subdiamond_future_poly
#print axioms ChronosFinite.physical_subdiamond_past_poly
#print axioms ChronosFinite.physical_subdiamond_past_measure_transport
#print axioms ChronosFinite.physical_subdiamond_future_power
#print axioms ChronosFinite.physical_subdiamond_past_power
#print axioms ChronosFinite.physical_subdiamond_future_first_exact
#print axioms ChronosFinite.physical_subdiamond_future_second_exact
#print axioms ChronosFinite.physical_subdiamond_past_first_exact
#print axioms ChronosFinite.physical_subdiamond_past_second_exact
