import Chronos.Analytic.FiniteRemainder
import Mathlib.NumberTheory.ZetaValues
import Mathlib.Analysis.SpecialFunctions.Integrals.Basic

open MeasureTheory Set Filter
open scoped BigOperators Topology

namespace ChronosAnalytic

noncomputable def baseKernel (q : ℝ) : ℝ :=
  -(q * Real.log q) / (1 - q^2)

noncomputable def baseIntegral : ℝ :=
  ∫ q in (0 : ℝ)..1, baseKernel q

noncomputable def partialValue (N : ℕ) : ℝ :=
  ∑ j ∈ Finset.range N,
    1 / ((2 : ℝ) * (j + 1))^2

-- Obligation 1: integrated finite remainder.

theorem integrated_remainder_bound (N : ℕ) :
    0 ≤ baseIntegral - partialValue N ∧
    baseIntegral - partialValue N ≤
      1 / ((2 : ℝ) * N + 1) := by
  let f : ℝ → ℝ := fun q =>
    ∑ j ∈ Finset.range N,
      -(q ^ (2*j+1) * Real.log q)
  let g : ℝ → ℝ := fun q => q ^ (2*N)

  have h01 : (0 : ℝ) ≤ 1 := by norm_num

  have hf : IntervalIntegrable f volume 0 1 := by
    unfold f
    induction N with
    | zero =>
        simpa using
          (continuous_const :
            Continuous (fun _ : ℝ => (0 : ℝ))).intervalIntegrable 0 1
    | succ N ih =>
        simpa only [Finset.sum_range_succ] using
          ih.add (logMonomial_integrable (2*N+1) (by omega))

  have hg : IntervalIntegrable g volume 0 1 :=
    (continuous_id.pow (2*N)).intervalIntegrable 0 1

  have hk : IntervalIntegrable baseKernel volume 0 1 := by
    rw [intervalIntegrable_iff_integrableOn_Ioc_of_le h01]
    have hc : IntegrableOn (fun _ : ℝ => (1 : ℝ))
        (Ioc (0 : ℝ) 1) := by
      exact (intervalIntegrable_iff_integrableOn_Ioc_of_le
        h01).mp (continuous_const.intervalIntegrable 0 1)
    apply hc.mono'
    · unfold baseKernel
      have hn : Measurable
          (fun q : ℝ => -(q * Real.log q)) :=
        Real.continuous_mul_log.neg.measurable
      have hd : Measurable
          (fun q : ℝ => 1 - q^2) :=
        (continuous_const.sub (continuous_id.pow 2)).measurable
      exact (hn.div hd).aestronglyMeasurable
    · filter_upwards [ae_restrict_mem
        (μ := volume) measurableSet_Ioc] with q hq
      have hpos : 0 < q := hq.1
      rcases lt_or_eq_of_le hq.2 with hlt | heq
      · have hb := finite_remainder_bound 0 q hpos hlt
        have hh : 0 ≤ baseKernel q ∧
            baseKernel q ≤ 1 := by
          simpa [baseKernel] using hb
        simpa [Real.norm_eq_abs, abs_of_nonneg hh.1]
          using hh.2
      · subst q
        simp [baseKernel]

  have hpoint (q : ℝ) (hq : q ∈ Ioo (0 : ℝ) 1) :
      f q ≤ baseKernel q ∧
      baseKernel q ≤ f q + g q := by
    have he := finite_geometric_remainder N q hq.1 hq.2
    have hb := finite_remainder_bound N q hq.1 hq.2
    change baseKernel q = f q +
      -(q ^ (2*N+1) * Real.log q) / (1-q^2) at he
    have hb0 := hb.1
    have hb1 :
        -(q ^ (2*N+1) * Real.log q) /
          (1-q^2) ≤ g q := hb.2
    constructor
    · linarith [hb0]
    · linarith [hb1]

  have hlo :=
    intervalIntegral.integral_mono_on_of_le_Ioo
      h01 hf hk (fun q hq => (hpoint q hq).1)

  have hhi :=
    intervalIntegral.integral_mono_on_of_le_Ioo
      h01 hk (hf.add hg) (fun q hq => (hpoint q hq).2)

  have hfval :
      (∫ q in (0 : ℝ)..1, f q) = partialValue N := by
    unfold f partialValue
    rw [intervalIntegral.integral_finset_sum]
    · apply Finset.sum_congr rfl
      intro j hj
      rw [logMonomial_integral (2*j+1) (by omega)]
      push_cast
      congr 1
      ring
    · intro j hj
      exact logMonomial_integrable (2*j+1) (by omega)

  have hgval :
      (∫ q in (0 : ℝ)..1, g q) =
        1 / ((2 : ℝ)*N+1) := by
    unfold g
    rw [integral_pow]
    push_cast
    simp

  rw [intervalIntegral.integral_add hf hg,
      hfval, hgval] at hhi
  rw [hfval] at hlo
  unfold baseIntegral
  constructor <;> linarith

-- Obligation 2: transfer the verified Basel sum.

theorem base_integral_exact :
    baseIntegral = Real.pi^2 / 24 := by
  have hz := hasSum_zeta_two
  have hs :
      HasSum
        (fun j : ℕ => 1 / ((j : ℝ)+1)^2)
        (Real.pi^2 / 6) := by
    have h := (hasSum_nat_add_iff' 1).2 hz
    simpa using h

  have hp :
      Tendsto partialValue atTop
        (𝓝 (Real.pi^2 / 24)) := by
    have hscaled :
        HasSum
          (fun j : ℕ =>
            (1/4 : ℝ) * (1 / ((j : ℝ)+1)^2))
          ((1/4 : ℝ) * (Real.pi^2 / 6)) :=
      hs.mul_left (1/4 : ℝ)
    have h := hscaled.tendsto_sum_nat
    have he :
        partialValue = fun N =>
          ∑ j ∈ Finset.range N,
            (1/4 : ℝ) * (1 / ((j : ℝ)+1)^2) := by
      funext N
      unfold partialValue
      apply Finset.sum_congr rfl
      intro j hj
      have hj0 : (j : ℝ)+1 ≠ 0 := by positivity
      push_cast
      field_simp [hj0]
      <;> ring
    rw [he]
    convert h using 1 <;> ring

  have hn :
      Tendsto (fun N : ℕ => (2 : ℝ)*N+1)
        atTop atTop := by
    apply tendsto_atTop_mono
      (f := fun N : ℕ => (N : ℝ))
    · intro N
      have hN : 0 ≤ (N : ℝ) := by positivity
      linarith
    · exact tendsto_natCast_atTop_atTop

  have hr :
      Tendsto (fun N : ℕ => 1 / ((2 : ℝ)*N+1))
        atTop (𝓝 0) := by
    simpa [one_div] using
      tendsto_inv_atTop_zero.comp hn

  have hu :
      Tendsto
        (fun N => partialValue N +
          1 / ((2 : ℝ)*N+1))
        atTop (𝓝 (Real.pi^2 / 24)) := by
    simpa using hp.add hr

  have hc :
      Tendsto (fun _ : ℕ => baseIntegral)
        atTop (𝓝 (Real.pi^2 / 24)) := by
    apply tendsto_of_tendsto_of_tendsto_of_le_of_le hp hu
    · intro N
      have h := (integrated_remainder_bound N).1
      linarith
    · intro N
      have h := (integrated_remainder_bound N).2
      linarith

  exact tendsto_nhds_unique tendsto_const_nhds hc

end ChronosAnalytic

#print axioms ChronosAnalytic.integrated_remainder_bound
#print axioms ChronosAnalytic.base_integral_exact
