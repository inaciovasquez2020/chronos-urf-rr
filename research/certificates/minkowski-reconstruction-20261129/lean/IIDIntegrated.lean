import IntegratedBound
import IIDProbeMoments
import Mathlib.Tactic.Linarith
import Mathlib.Tactic.Ring

open MeasureTheory Set
open scoped ENNReal BigOperators
noncomputable section
namespace Chronos.ContinuumCertificate

/-- The with-replacement version of the complete finite-pattern probe bound.
The input laws really are products of endpoint laws and iid probe laws.
Matching observation patterns must determine each sampled probe observable.
The only analytic hypothesis on the observables is their stated measurability. -/
theorem iid_integrated_pattern_bound {α β γ η ι κ : Type*}
    [MeasurableSpace α] [MeasurableSpace β] [MeasurableSpace γ] [MeasurableSpace η]
    [Fintype ι] [DecidableEq ι] [Fintype κ]
    (μ : Measure α) (ν : Measure β) (ξ : Measure γ) (ζ : Measure η)
    [IsProbabilityMeasure μ] [IsProbabilityMeasure ν]
    [IsProbabilityMeasure ξ] [IsProbabilityMeasure ζ]
    (r : ℕ) (hr : 0 < r) (t : ℝ) (ht : 0 < t)
    (A : ι → Set (α × (Fin r → β))) (B : ι → Set (γ × (Fin r → η)))
    (D : Set ((α × (Fin r → β)) × (γ × (Fin r → η))))
    (hAm : ∀ i, MeasurableSet (A i)) (hBm : ∀ i, MeasurableSet (B i))
    (hAd : Pairwise (fun i j => Disjoint (A i) (A j)))
    (hBd : Pairwise (fun i j => Disjoint (B i) (B j)))
    (hAu : (⋃ i, A i) = univ) (hBu : (⋃ i, B i) = univ)
    (hDsame : ∀ i, D ⊆ (A i ×ˢ B i)ᶜ)
    (hDdiff : ∀ i j, i ≠ j → A i ×ˢ B j ⊆ D)
    (g : κ → α × β → ℝ) (h : κ → γ × η → ℝ)
    (hgm : ∀ k, Measurable (g k)) (hhm : ∀ k, Measurable (h k))
    (hgb : ∀ k z, g k z ∈ Set.Icc (0 : ℝ) 1)
    (hhb : ∀ k z, h k z ∈ Set.Icc (0 : ℝ) 1)
    (hmatch : ∀ x y k i, (x,y) ∉ D → g k (x.1,x.2 i) = h k (y.1,y.2 i))
    (hgerr : ∀ k, Measurable (fun x : α × (Fin r → β) => ENNReal.ofReal
      (((∑ i, g k (x.1,x.2 i))/(r : ℝ) - ∫ z, g k (x.1,z) ∂ν)^2)))
    (hherr : ∀ k, Measurable (fun y : γ × (Fin r → η) => ENNReal.ofReal
      (((∑ i, h k (y.1,y.2 i))/(r : ℝ) - ∫ z, h k (y.1,z) ∂ζ)^2))) :
    let P := μ.prod (Measure.pi (fun _ : Fin r => ν))
    let Q := ξ.prod (Measure.pi (fun _ : Fin r => ζ))
    ∃ Γ : Measure ((α × (Fin r → β)) × (γ × (Fin r → η))),
      Measure.map Prod.fst Γ = P ∧ Measure.map Prod.snd Γ = Q ∧
      Γ {w | w ∈ D ∨ ∃ k, 2*t <
        |(∫ z, g k (w.1.1,z) ∂ν) - ∫ z, h k (w.2.1,z) ∂ζ|} ≤
        ENNReal.ofReal ((∑ i, |(P (A i)).toReal-(Q (B i)).toReal|)/2) +
        (Fintype.card κ : ℝ≥0∞)*ENNReal.ofReal (1/(2*(r : ℝ)*t^2)) := by
  dsimp only
  let v := fun (x : α × (Fin r → β)) k => ∫ z, g k (x.1,z) ∂ν
  let u := fun (y : γ × (Fin r → η)) k => ∫ z, h k (y.1,z) ∂ζ
  let e := fun (x : α × (Fin r → β)) k => (∑ i, g k (x.1,x.2 i))/(r : ℝ) - v x k
  let f := fun (y : γ × (Fin r → η)) k => (∑ i, h k (y.1,y.2 i))/(r : ℝ) - u y k
  have hrR : (0 : ℝ) < r := by exact_mod_cast hr
  have hb : ∀ x y k, (x,y) ∉ D → |v x k-u y k| ≤ 0+|e x k|+|f y k| := by
    intro x y k hd
    have he : (∑ i, g k (x.1,x.2 i)) = ∑ i, h k (y.1,y.2 i) :=
      Finset.sum_congr rfl (fun i _ => hmatch x y k i hd)
    have hdif : v x k-u y k = f y k-e x k := by dsimp [e,f]; rw [he]; ring
    rw [hdif, zero_add, abs_sub_comm, sub_eq_add_neg]
    simpa only [abs_neg] using abs_add_le (e x k) (-(f y k))
  obtain ⟨Γ,hfst,hsnd,hbound⟩ := integrated_pattern_probe_bound
    (μ.prod (Measure.pi (fun _ : Fin r => ν))) (ξ.prod (Measure.pi (fun _ : Fin r => ζ)))
    A B D hAm hBm hAd hBd hAu hBu hDsame hDdiff v e u f 0 t (r : ℝ) ht hrR hb hgerr hherr
    (fun k => conditional_iid_probe_moment μ ν r hr (g k) (hgm k) (hgb k) (hgerr k))
    (fun k => conditional_iid_probe_moment ξ ζ r hr (h k) (hhm k) (hhb k) (hherr k))
  exact ⟨Γ,hfst,hsnd,by simpa only [add_zero,v,u] using hbound⟩

end Chronos.ContinuumCertificate
#print axioms Chronos.ContinuumCertificate.iid_integrated_pattern_bound
