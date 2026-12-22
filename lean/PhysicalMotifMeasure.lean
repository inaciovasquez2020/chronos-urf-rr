import PhysicalProbabilityAssembly

open MeasureTheory Set Filter
open scoped ENNReal
open Chronos.FourEvent

namespace ChronosFinite

noncomputable section

theorem physical_diamond_volume_nonzero :
    (volume : Measure Event) diamond ≠ 0 := by

  let S : Set Event :=
    Icc (1/4 : ℝ) (3/4) ×ˢ
      Metric.closedBall (0 : Space) (1/8)

  have hs : S ⊆ diamond := by
    intro x hx

    change
      x.1 ∈ Icc (1/4 : ℝ) (3/4) ∧
      x.2 ∈ Metric.closedBall (0 : Space) (1/8)
        at hx

    have hr : ‖x.2‖ ≤ 1/8 := by
      simpa [Metric.mem_closedBall, dist_zero_right]
        using hx.2

    change ‖x.2‖ < x.1 ∧ ‖x.2‖ < 1-x.1

    exact
      ⟨by linarith [hx.1.1],
       by linarith [hx.1.2]⟩

  have hvol :
      (volume : Measure Event) S =
        (volume : Measure ℝ) (Icc (1/4) (3/4)) *
        (volume : Measure Space)
          (Metric.closedBall (0 : Space) (1/8)) := by
    unfold S
    rw [Measure.volume_eq_prod, Measure.prod_prod]

  have h1 :
      (volume : Measure ℝ)
        (Icc (1/4) (3/4)) ≠ 0 := by
    rw [Real.volume_Icc]
    norm_num

  have h2 :
      (volume : Measure Space)
        (Metric.closedBall (0 : Space) (1/8)) ≠ 0 :=
    (Metric.measure_closedBall_pos
      (volume : Measure Space)
      (0 : Space)
      (by norm_num : (0 : ℝ) < 1/8)).ne'

  have hS :
      (volume : Measure Event) S ≠ 0 := by
    rw [hvol]
    exact mul_ne_zero h1 h2

  intro hz

  have hm :=
    measure_mono (μ := (volume : Measure Event)) hs

  rw [hz] at hm

  exact hS (le_antisymm hm (zero_le _))

theorem physical_diamond_volume_finite :
    (volume : Measure Event) diamond ≠ ∞ := by

  let K : Set Event :=
    Icc (0 : ℝ) 1 ×ˢ
      Metric.closedBall (0 : Space) 1

  have hs : diamond ⊆ K := by
    intro x hx

    change ‖x.2‖ < x.1 ∧ ‖x.2‖ < 1-x.1 at hx

    have hn := norm_nonneg x.2

    change
      x.1 ∈ Icc (0 : ℝ) 1 ∧
      x.2 ∈ Metric.closedBall (0 : Space) 1

    constructor
    · exact
        ⟨by linarith [hx.1],
         by linarith [hx.2]⟩
    · simp only [Metric.mem_closedBall, dist_zero_right]
      linarith [hx.1, hx.2]

  have hk : IsCompact K :=
    isCompact_Icc.prod (isCompact_closedBall _ _)

  exact
    (lt_of_le_of_lt
      (measure_mono hs)
      hk.measure_lt_top).ne

theorem physical_uniform_mass_one :
    uniform univ = 1 := by

  have h0 := physical_diamond_volume_nonzero
  have ht := physical_diamond_volume_finite

  unfold uniform

  rw [Measure.smul_apply,
    Measure.restrict_apply_univ,
    smul_eq_mul]

  calc
    _ = ((volume : Measure Event) diamond)⁻¹ *
          ((volume : Measure Event) diamond * 1) := by
      rw [mul_one]
    _ = 1 := ENNReal.inv_mul_cancel_left h0 ht

local instance physicalUniformProbability :
    IsProbabilityMeasure uniform :=
  ⟨physical_uniform_mass_one⟩

theorem physical_sample_probability_measure :
    IsProbabilityMeasure physicalFourEventMeasure := by
  unfold physicalFourEventMeasure
  infer_instance

local instance physicalSampleProbability :
    IsProbabilityMeasure physicalFourEventMeasure :=
  physical_sample_probability_measure

theorem physical_sample_label_measurable
    (i : Nat) :
    Measurable
      (fun x : PhysicalSample => physicalSampleLabel x i) := by

  cases i with
  | zero =>
      exact measurable_fst
  | succ i =>
      cases i with
      | zero =>
          change Measurable (fun x : PhysicalSample => x.2.1)
          fun_prop
      | succ i =>
          cases i with
          | zero =>
              change Measurable (fun x : PhysicalSample => x.2.2.1)
              fun_prop
          | succ i =>
              change Measurable (fun x : PhysicalSample => x.2.2.2)
              fun_prop

theorem physical_chronology_measurable
    (i j : Nat) :
    MeasurableSet
      {x : PhysicalSample |
        physicalChronologicalBefore
          (physicalSampleLabel x i)
          (physicalSampleLabel x j)} := by

  have hi := physical_sample_label_measurable i
  have hj := physical_sample_label_measurable j

  have hn :
      Measurable
        (fun x : PhysicalSample =>
          ‖(physicalSampleLabel x j).2 -
            (physicalSampleLabel x i).2‖) :=
    (hj.snd.sub hi.snd).norm

  have ht :
      Measurable
        (fun x : PhysicalSample =>
          (physicalSampleLabel x j).1 -
            (physicalSampleLabel x i).1) :=
    hj.fst.sub hi.fst

  exact measurableSet_lt hn ht

theorem physical_bool_measurable
    (i j : Nat) :
    Measurable
      (fun x : PhysicalSample =>
        physicalBoolRelation x i j) := by

  classical

  unfold physicalBoolRelation

  exact Measurable.ite
    (physical_chronology_measurable i j)
    measurable_const measurable_const

theorem physical_relation_digit_measurable
    (i j : Nat) :
    Measurable
      (fun x : PhysicalSample =>
        relationDigit (physicalBoolRelation x) i j) := by

  have hi :
      MeasurableSet
        {x : PhysicalSample |
          physicalBoolRelation x i j = true} :=
    (physical_bool_measurable i j)
      (measurableSet_singleton true)

  have hj :
      MeasurableSet
        {x : PhysicalSample |
          physicalBoolRelation x j i = true} :=
    (physical_bool_measurable j i)
      (measurableSet_singleton true)

  unfold relationDigit

  exact Measurable.ite hi measurable_const
    (Measurable.ite hj measurable_const measurable_const)

theorem physical_encoding_measurable :
    Measurable physicalEventEncoding := by

  have h0 := physical_relation_digit_measurable 0 1
  have h1 := physical_relation_digit_measurable 0 2
  have h2 := physical_relation_digit_measurable 0 3
  have h3 := physical_relation_digit_measurable 1 2
  have h4 := physical_relation_digit_measurable 1 3
  have h5 := physical_relation_digit_measurable 2 3

  unfold physicalEventEncoding encodeRelation encodeSix
  fun_prop

def physicalMotifFrequency
    (edges : List (Nat × Nat))
    (x : PhysicalSample) : ℝ :=
  (positiveMotifCount (physicalEventEncoding x) edges : ℝ) /
    24

theorem physical_motif_measurable
    (edges : List (Nat × Nat)) :
    Measurable (physicalMotifFrequency edges) := by

  have h :
      Measurable
        (fun n : Nat =>
          (positiveMotifCount n edges : ℝ) / 24) :=
    measurable_of_countable _

  exact h.comp physical_encoding_measurable

theorem physical_motif_frequency_bounds
    (edges : List (Nat × Nat))
    (x : PhysicalSample) :
    0 ≤ physicalMotifFrequency edges x ∧
      physicalMotifFrequency edges x ≤ 1 := by

  have hc :
      positiveMotifCount
        (physicalEventEncoding x) edges ≤ 24 := by

    unfold positiveMotifCount

    rw [← permutation_count]

    exact List.length_filter_le _ _

  constructor
  · unfold physicalMotifFrequency
    positivity
  · unfold physicalMotifFrequency
    apply (div_le_iff₀ (by norm_num : (0 : ℝ) < 24)).2
    norm_num
    exact_mod_cast hc

theorem physical_motif_integrable
    (edges : List (Nat × Nat)) :
    Integrable (physicalMotifFrequency edges)
      physicalFourEventMeasure := by

  apply Integrable.of_bound
    (physical_motif_measurable edges).aestronglyMeasurable
    1

  filter_upwards [] with x

  have hb := physical_motif_frequency_bounds edges x

  rw [Real.norm_eq_abs, abs_of_nonneg hb.1]

  exact hb.2

theorem physical_prefix_probability_measurable :
    Measurable
      (fun x : PhysicalSample =>
        finitePrefixProbability (physicalEventEncoding x)) := by

  have h : Measurable finitePrefixProbability :=
    measurable_of_countable _

  exact h.comp physical_encoding_measurable

theorem physical_prefix_probability_integrable :
    Integrable
      (fun x : PhysicalSample =>
        finitePrefixProbability (physicalEventEncoding x))
      physicalFourEventMeasure := by

  apply Integrable.of_bound
    physical_prefix_probability_measurable.aestronglyMeasurable
    24

  filter_upwards [] with x

  let n := physicalEventEncoding x

  have hv := physical_encoding_valid x

  have he :=
    strict_order_extension_positive n hv.1 hv.2

  have hc : prefixCount n ≤ 24 := by
    unfold prefixCount
    rw [← permutation_count]
    exact List.length_filter_le _ _

  have hcR : (prefixCount n : ℝ) ≤ 24 := by
    exact_mod_cast hc

  have heR : (1 : ℝ) ≤ (extensionCount n : ℝ) := by
    exact_mod_cast he

  change ‖finitePrefixProbability n‖ ≤ 24

  unfold finitePrefixProbability

  rw [Real.norm_eq_abs,
    abs_of_nonneg (by positivity)]

  apply (div_le_iff₀ (by positivity)).2

  nlinarith

end

end ChronosFinite

#print axioms ChronosFinite.physical_diamond_volume_nonzero
#print axioms ChronosFinite.physical_diamond_volume_finite
#print axioms ChronosFinite.physical_uniform_mass_one
#print axioms ChronosFinite.physical_sample_probability_measure
#print axioms ChronosFinite.physical_sample_label_measurable
#print axioms ChronosFinite.physical_chronology_measurable
#print axioms ChronosFinite.physical_bool_measurable
#print axioms ChronosFinite.physical_relation_digit_measurable
#print axioms ChronosFinite.physical_encoding_measurable
#print axioms ChronosFinite.physical_motif_measurable
#print axioms ChronosFinite.physical_motif_frequency_bounds
#print axioms ChronosFinite.physical_motif_integrable
#print axioms ChronosFinite.physical_prefix_probability_measurable
#print axioms ChronosFinite.physical_prefix_probability_integrable

