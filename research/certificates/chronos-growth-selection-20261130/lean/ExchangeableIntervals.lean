import Mathlib.MeasureTheory.Integral.DominatedConvergence
import Mathlib.MeasureTheory.Integral.DominatedConvergence

open Filter MeasureTheory
open scoped Topology

namespace Chronos.EventGrowthAudit

/-- Equal expected indicator masses with almost-sure eventual extinction
    must vanish. The finite-support and equal-marginal hypotheses are the
    interfaces to local finiteness and label exchangeability respectively. -/
theorem equal_marginal_eventual_zero
    {Ω : Type*} [MeasurableSpace Ω] (μ : Measure Ω)
    (X : ℕ → Ω → ℝ) (p : ℝ)
    (hmeas : ∀ n, AEStronglyMeasurable (X n) μ)
    (hint : Integrable (fun _ : Ω => (1 : ℝ)) μ)
    (hbound : ∀ n, ∀ᵐ ω ∂μ, ‖X n ω‖ ≤ (1 : ℝ))
    (hfinite : ∀ᵐ ω ∂μ, ∃ N : ℕ, ∀ n ≥ N, X n ω = 0)
    (hmarginal : ∀ n, (∫ ω, X n ω ∂μ) = p) : p = 0 := by
  have hlim : ∀ᵐ ω ∂μ, Tendsto (fun n => X n ω) atTop (𝓝 (0 : ℝ)) := by
    filter_upwards [hfinite] with ω hω
    obtain ⟨N, hN⟩ := hω
    have heq : (fun n : ℕ => X n ω) =ᶠ[atTop] (fun _ : ℕ => (0 : ℝ)) :=
      Filter.eventually_atTop.2 ⟨N, hN⟩
    exact tendsto_const_nhds.congr' heq.symm
  have hconv := tendsto_integral_of_dominated_convergence
    (μ := μ) (F := X) (f := fun _ : Ω => (0 : ℝ))
    (fun _ : Ω => (1 : ℝ)) hmeas hint hbound hlim
  have hp : Tendsto (fun _ : ℕ => p) atTop (𝓝 (0 : ℝ)) := by
    simpa only [hmarginal, integral_zero] using hconv
  exact tendsto_nhds_unique tendsto_const_nhds hp

#print axioms equal_marginal_eventual_zero
end Chronos.EventGrowthAudit
