import Mathlib.MeasureTheory.Measure.Portmanteau

open MeasureTheory Set Filter
open scoped Topology ENNReal

noncomputable section

namespace Chronos.ContinuumCertificate

theorem closure_preimage_mem_of_continuousAt
    {X Y : Type*}
    [TopologicalSpace X] [TopologicalSpace Y]
    {f : X → Y} {C : Set Y} {x : X}
    (hC : IsClosed C) (hf : ContinuousAt f x)
    (hx : x ∈ closure (f ⁻¹' C)) :
    f x ∈ C := by
  by_contra hn
  have hnear : ∀ᶠ y in 𝓝 x, f y ∉ C :=
    hf (hC.isOpen_compl.mem_nhds hn)
  exact (mem_closure_iff_frequently.mp hx) hnear

theorem ae_continuous_closed_preimage_mass
    {X Y : Type*}
    [TopologicalSpace X] [TopologicalSpace Y]
    [MeasurableSpace X]
    (μ : Measure X) (f : X → Y)
    (hf : ∀ᵐ x ∂μ, ContinuousAt f x)
    (C : Set Y) (hC : IsClosed C) :
    μ (closure (f ⁻¹' C)) = μ (f ⁻¹' C) := by
  apply le_antisymm
  · apply measure_mono_ae
    filter_upwards [hf] with x hx
    intro h
    exact closure_preimage_mem_of_continuousAt hC hx h
  · exact measure_mono subset_closure

theorem ae_continuous_probability_map_tendsto
    {X Y : Type*}
    [TopologicalSpace X] [TopologicalSpace Y]
    [MeasurableSpace X] [MeasurableSpace Y]
    [OpensMeasurableSpace X] [OpensMeasurableSpace Y]
    [HasOuterApproxClosed X]
    {μ : ProbabilityMeasure X}
    {μs : ℕ → ProbabilityMeasure X}
    (hμ : Tendsto μs atTop (𝓝 μ))
    {f : X → Y} (hf : Measurable f)
    (hae : ∀ᵐ x ∂(μ : Measure X), ContinuousAt f x) :
    Tendsto
      (fun n => (μs n).map hf.aemeasurable)
      atTop
      (𝓝 (μ.map hf.aemeasurable)) := by
  apply MeasureTheory.tendsto_of_forall_isClosed_limsup_le'
  intro C hC
  simp_rw [ProbabilityMeasure.map_apply' _
    hf.aemeasurable hC.measurableSet]
  calc
    limsup (fun n => (μs n : Measure X) (f ⁻¹' C)) atTop
        ≤ limsup
          (fun n => (μs n : Measure X) (closure (f ⁻¹' C)))
          atTop := by
            exact limsup_le_limsup
              (Eventually.of_forall
                (fun n => measure_mono subset_closure))
              (by isBoundedDefault)
              (by isBoundedDefault)
    _ ≤ (μ : Measure X) (closure (f ⁻¹' C)) :=
      ProbabilityMeasure.limsup_measure_closed_le_of_tendsto
        hμ isClosed_closure
    _ = (μ : Measure X) (f ⁻¹' C) :=
      ae_continuous_closed_preimage_mass
        (μ : Measure X) f hae C hC

end Chronos.ContinuumCertificate

#print axioms Chronos.ContinuumCertificate.closure_preimage_mem_of_continuousAt
#print axioms Chronos.ContinuumCertificate.ae_continuous_closed_preimage_mass
#print axioms Chronos.ContinuumCertificate.ae_continuous_probability_map_tendsto
