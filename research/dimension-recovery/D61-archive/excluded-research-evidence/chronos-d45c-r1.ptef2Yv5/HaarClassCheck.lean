import Mathlib.MeasureTheory.Measure.Lebesgue.EqHaar
import Mathlib

open MeasureTheory

#check MeasureTheory.Measure.IsAddHaarMeasure

example (μ : Measure ℝ)
    [MeasureTheory.Measure.IsAddHaarMeasure μ] :
    MeasureTheory.Measure.IsAddHaarMeasure μ :=
  inferInstance

#check MeasureTheory.Measure.addHaar_preimage_linearMap
