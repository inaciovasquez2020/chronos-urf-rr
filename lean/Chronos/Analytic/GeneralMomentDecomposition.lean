import Chronos.Analytic.GeneralMomentIntegrability

open MeasureTheory Set Filter
open scoped BigOperators Topology

namespace ChronosAnalytic

theorem moment_finite_decomposition (N : ℕ) :
    baseIntegral = partialValue N + momentIntegral N := by
  let f : ℝ → ℝ := fun q =>
    ∑ j ∈ Finset.range N,
      -(q ^ (2 * j + 1) * Real.log q)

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
          ih.add (logMonomial_integrable (2 * N + 1) (by omega))

  have hm :
      IntervalIntegrable (momentKernel N) volume 0 1 :=
    momentKernel_intervalIntegrable N

  have hk :
      IntervalIntegrable baseKernel volume 0 1 := by
    rw [← momentKernel_zero]
    exact momentKernel_intervalIntegrable 0

  have hpoint (q : ℝ) (hq : q ∈ Ioo (0 : ℝ) 1) :
      baseKernel q = f q + momentKernel N q := by
    simpa [baseKernel, f, momentKernel] using
      finite_geometric_remainder N q hq.1 hq.2

  have hlo :=
    intervalIntegral.integral_mono_on_of_le_Ioo
      h01 hk (hf.add hm)
      (fun q hq => le_of_eq (hpoint q hq))

  have hhi :=
    intervalIntegral.integral_mono_on_of_le_Ioo
      h01 (hf.add hm) hk
      (fun q hq => le_of_eq (hpoint q hq).symm)

  have hfval :
      (∫ q in (0 : ℝ)..1, f q) = partialValue N := by
    unfold f partialValue
    rw [intervalIntegral.integral_finset_sum]
    · apply Finset.sum_congr rfl
      intro j hj
      rw [logMonomial_integral (2 * j + 1) (by omega)]
      push_cast
      congr 1
      ring
    · intro j hj
      exact logMonomial_integrable (2 * j + 1) (by omega)

  rw [intervalIntegral.integral_add hf hm, hfval] at hlo hhi
  unfold baseIntegral momentIntegral
  exact le_antisymm hlo hhi

end ChronosAnalytic

#print axioms ChronosAnalytic.moment_finite_decomposition
