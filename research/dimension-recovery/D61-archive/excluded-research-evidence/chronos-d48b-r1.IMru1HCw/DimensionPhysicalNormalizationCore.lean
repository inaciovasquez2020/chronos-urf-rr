import DimensionPhysicalMeasureCore
import Mathlib.MeasureTheory.Measure.Typeclasses.Probability

open Set MeasureTheory
open scoped ENNReal

noncomputable section

namespace Chronos.DimensionPhysicalNormalizationCore

variable {X : Type*} [MeasurableSpace X]

theorem mass_positive_finite_of_bounds
    (ν : Measure X)
    (m lo hi : ℝ≥0∞)
    (hm0 : 0 < m)
    (hmT : m < ⊤)
    (hlo : 0 < lo)
    (hhi : hi < ⊤)
    (hb :
      lo * m ≤ ν univ ∧
      ν univ ≤ hi * m) :
    0 < ν univ ∧ ν univ < ⊤ := by

  have hne : lo * m ≠ 0 :=
    mul_ne_zero (ne_of_gt hlo) (ne_of_gt hm0)

  have hpos : 0 < lo * m :=
    lt_of_le_of_ne (zero_le _) hne.symm

  have hfin : hi * m < ⊤ :=
    ENNReal.mul_lt_top hhi hmT

  exact ⟨
    lt_of_lt_of_le hpos hb.1,
    lt_of_le_of_lt hb.2 hfin
  ⟩

def normalizeMeasure (ν : Measure X) : Measure X :=
  (ν univ)⁻¹ • ν

theorem normalizeMeasure_apply
    (ν : Measure X)
    (A : Set X) :
    normalizeMeasure ν A =
      (ν univ)⁻¹ * ν A := by
  rw [normalizeMeasure,
    Measure.smul_apply, smul_eq_mul]

theorem normalizeMeasure_probability
    (ν : Measure X)
    (h0 : 0 < ν univ)
    (hT : ν univ < ⊤) :
    IsProbabilityMeasure (normalizeMeasure ν) := by

  rw [isProbabilityMeasure_iff,
    normalizeMeasure_apply]

  simpa only [one_div] using
    (ENNReal.div_mul_cancel
      (a := ν univ)
      (b := 1)
      (ne_of_gt h0)
      (ne_of_lt hT))

end Chronos.DimensionPhysicalNormalizationCore

#print axioms Chronos.DimensionPhysicalNormalizationCore.mass_positive_finite_of_bounds
#print axioms Chronos.DimensionPhysicalNormalizationCore.normalizeMeasure_apply
#print axioms Chronos.DimensionPhysicalNormalizationCore.normalizeMeasure_probability
