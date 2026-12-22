import Chronos.Analytic.KernelDomain

open MeasureTheory Set Filter
open scoped BigOperators Topology

namespace ChronosAnalytic

theorem unitInterval_ae_open :
    ∀ᵐ x ∂unitIntervalMeasure,
      x ∈ Ioo (0 : ℝ) 1 := by
  unfold unitIntervalMeasure
  rw [← restrict_Ioo_eq_restrict_Ioc]
  exact ae_restrict_mem measurableSet_Ioo

theorem unitSquare_ae_open :
    ∀ᵐ z ∂unitSquareMeasure,
      z ∈ (Ioo (0 : ℝ) 1 ×ˢ Ioo (0 : ℝ) 1) := by
  letI : SFinite unitIntervalMeasure := by
    unfold unitIntervalMeasure
    infer_instance
  unfold unitSquareMeasure
  apply (Measure.ae_prod_mem_iff_ae_ae_mem
    (measurableSet_Ioo.prod measurableSet_Ioo)).2
  filter_upwards [unitInterval_ae_open] with x hx
  filter_upwards [unitInterval_ae_open] with y hy
  exact ⟨hx, hy⟩

end ChronosAnalytic

#print axioms ChronosAnalytic.unitInterval_ae_open
#print axioms ChronosAnalytic.unitSquare_ae_open
