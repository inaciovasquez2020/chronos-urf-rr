import PatternWeights
import MeasureLifting
import MeasureProbeTail
import Mathlib.MeasureTheory.Integral.Lebesgue.Map

open MeasureTheory Set
open scoped ENNReal BigOperators
noncomputable section
namespace Chronos.ContinuumCertificate

/-- The finite-pattern coupling plus the actual marginal lift supplies the
joint error bound on the product of the original sampling spaces.
The centered moments are on the ORIGINAL laws, not on an assumed coupling. -/
theorem integrated_pattern_probe_bound {α β ι κ : Type*}
    [MeasurableSpace α] [MeasurableSpace β] [Fintype ι] [DecidableEq ι] [Fintype κ]
    (μ : Measure α) (ν : Measure β) [IsProbabilityMeasure μ] [IsProbabilityMeasure ν]
    (A : ι → Set α) (B : ι → Set β) (D : Set (α × β))
    (hAm : ∀ i, MeasurableSet (A i)) (hBm : ∀ i, MeasurableSet (B i))
    (hAd : Pairwise (fun i j => Disjoint (A i) (A j)))
    (hBd : Pairwise (fun i j => Disjoint (B i) (B j)))
    (hAu : (⋃ i, A i) = univ) (hBu : (⋃ i, B i) = univ)
    (hDsame : ∀ i, D ⊆ (A i ×ˢ B i)ᶜ)
    (hDdiff : ∀ i j, i ≠ j → A i ×ˢ B j ⊆ D)
    (v e : α → κ → ℝ) (u f : β → κ → ℝ) (bias t r : ℝ)
    (ht : 0 < t) (hr : 0 < r)
    (hbridge : ∀ x y k, (x,y) ∉ D → |v x k-u y k| ≤ bias+|e x k|+|f y k|)
    (hme : ∀ k, Measurable (fun x => ENNReal.ofReal ((e x k)^2)))
    (hmf : ∀ k, Measurable (fun y => ENNReal.ofReal ((f y k)^2)))
    (hve : ∀ k, (∫⁻ x, ENNReal.ofReal ((e x k)^2) ∂μ) ≤ ENNReal.ofReal (1/(4*r)))
    (hvf : ∀ k, (∫⁻ y, ENNReal.ofReal ((f y k)^2) ∂ν) ≤ ENNReal.ofReal (1/(4*r))) :
    ∃ Γ : Measure (α × β), Measure.map Prod.fst Γ = μ ∧ Measure.map Prod.snd Γ = ν ∧
      Γ {z | z ∈ D ∨ ∃ k, 2*t+bias < |v z.1 k-u z.2 k|} ≤
        ENNReal.ofReal ((∑ i, |(μ (A i)).toReal-(ν (B i)).toReal|)/2) +
        (Fintype.card κ : ℝ≥0∞)*ENNReal.ofReal (1/(2*r*t^2)) := by
  have hp : (∑ i, μ (A i)) = 1 := by rw [partition_mass_sum μ A hAm hAd hAu, measure_univ]
  have hq : (∑ i, ν (B i)) = 1 := by rw [partition_mass_sum ν B hBm hBd hBu, measure_univ]
  obtain ⟨W, hrow, hcol, hoff⟩ := ennreal_maximal_pattern_coupling (fun i => μ (A i)) (fun i => ν (B i)) hp hq
  obtain ⟨Γ, hfst, hsnd, hD⟩ := finite_partition_measure_lift μ ν A B D W
    hAm hBm hAd hBd hAu hBu hrow hcol hDsame hDdiff
  refine ⟨Γ,hfst,hsnd,?_⟩
  rw [hoff] at hD
  apply joint_measure_probe_tail Γ D (fun z k => v z.1 k) (fun z k => u z.2 k)
    (fun z k => e z.1 k) (fun z k => f z.2 k) bias t r _ ht hr hD.le
  · intro z k hz
    exact hbridge z.1 z.2 k hz
  · intro k
    exact ((hme k).comp measurable_fst).aemeasurable
  · intro k
    exact ((hmf k).comp measurable_snd).aemeasurable
  · intro k
    have he := lintegral_map (μ := Γ) (hme k) measurable_fst
    rw [hfst] at he
    rw [← he]
    exact hve k
  · intro k
    have hf := lintegral_map (μ := Γ) (hmf k) measurable_snd
    rw [hsnd] at hf
    rw [← hf]
    exact hvf k

end Chronos.ContinuumCertificate
#print axioms Chronos.ContinuumCertificate.integrated_pattern_probe_bound
