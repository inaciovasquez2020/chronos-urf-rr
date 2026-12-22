import Chronos.Analytic.BaselClosure

open MeasureTheory Set Filter
open scoped BigOperators Topology

namespace ChronosAnalytic

noncomputable def momentKernel
    (N : ℕ) (q : ℝ) : ℝ :=
  -(q ^ (2 * N + 1) * Real.log q) /
    (1 - q^2)

noncomputable def momentIntegral (N : ℕ) : ℝ :=
  ∫ q in (0 : ℝ)..1, momentKernel N q

theorem momentKernel_zero :
    momentKernel 0 = baseKernel := by
  funext q
  simp [momentKernel, baseKernel]

theorem momentKernel_intervalIntegrable (N : ℕ) :
    IntervalIntegrable (momentKernel N) volume 0 1 := by
  have h01 : (0 : ℝ) ≤ 1 := by norm_num
  rw [intervalIntegrable_iff_integrableOn_Ioc_of_le h01]

  have hc :
      IntegrableOn
        (fun q : ℝ => q ^ (2 * N))
        (Ioc (0 : ℝ) 1) := by
    exact
      (intervalIntegrable_iff_integrableOn_Ioc_of_le
        h01).mp
        ((continuous_id.pow (2 * N)).intervalIntegrable 0 1)

  apply hc.mono'
  · unfold momentKernel
    have hn :
        Measurable
          (fun q : ℝ =>
            -(q ^ (2 * N + 1) * Real.log q)) :=
      ((continuous_id.pow (2 * N + 1)).measurable.mul
        Real.measurable_log).neg
    have hd :
        Measurable (fun q : ℝ => 1 - q^2) :=
      (continuous_const.sub
        (continuous_id.pow 2)).measurable
    exact (hn.div hd).aestronglyMeasurable
  · filter_upwards
      [ae_restrict_mem
        (μ := volume) measurableSet_Ioc] with q hq
    rcases lt_or_eq_of_le hq.2 with hlt | heq
    · have hb :=
        finite_remainder_bound N q hq.1 hlt
      have hh :
          0 ≤ momentKernel N q ∧
          momentKernel N q ≤ q ^ (2 * N) := by
        simpa [momentKernel] using hb
      simpa [Real.norm_eq_abs, abs_of_nonneg hh.1]
        using hh.2
    · subst q
      simp [momentKernel]

end ChronosAnalytic

#print axioms ChronosAnalytic.momentKernel_zero
#print axioms ChronosAnalytic.momentKernel_intervalIntegrable
