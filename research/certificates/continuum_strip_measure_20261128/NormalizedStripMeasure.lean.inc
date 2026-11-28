/-! Append after the verified continuum strip-area certificate.
    This step normalizes actual restricted product Lebesgue measure. -/

open MeasureTheory Set
open scoped ENNReal

namespace Chronos.CosmologyBridge.Continuum

def hiddenRectangle (a b : ℝ) : Set (ℝ × ℝ) :=
  Icc (-a) a ×ˢ Icc (-b) b

noncomputable def uniformHiddenPair (a b : ℝ) : Measure (ℝ × ℝ) :=
  (ENNReal.ofReal (4*a*b))⁻¹ •
    ((volume : Measure ℝ).prod volume).restrict (hiddenRectangle a b)

theorem hiddenRectangle_volume (a b : ℝ) (ha : 0 ≤ a) (hb : 0 ≤ b) :
    ((volume : Measure ℝ).prod volume) (hiddenRectangle a b) =
      ENNReal.ofReal (4*a*b) := by
  rw [hiddenRectangle, Measure.prod_prod, Real.volume_Icc, Real.volume_Icc,
    ← ENNReal.ofReal_mul (show 0 ≤ a - -a by linarith)]
  congr 1
  ring

theorem uniformHiddenPair_univ (a b : ℝ) (ha : 0 < a) (hb : 0 < b) :
    uniformHiddenPair a b Set.univ = 1 := by
  have h : 0 < 4*a*b := by positivity
  rw [uniformHiddenPair, Measure.smul_apply, smul_eq_mul,
    Measure.restrict_apply MeasurableSet.univ, Set.univ_inter,
    hiddenRectangle_volume a b ha.le hb.le]
  exact ENNReal.inv_mul_cancel (ENNReal.ofReal_ne_zero_iff.mpr h) ENNReal.ofReal_ne_top

theorem uniformHiddenPair_strip (a b d : ℝ)
    (ha : 0 < a) (hb : 0 < b) (hd : 0 ≤ d) :
    uniformHiddenPair a b (stripRegion a b d) =
      (ENNReal.ofReal (4*a*b))⁻¹ *
        ENNReal.ofReal (4*a*b - (max (a+b-d) 0)^2 +
          (max (|a-b|-d) 0)^2) := by
  have hs : stripRegion a b d ⊆ hiddenRectangle a b := by
    intro z hz
    change z.1 ∈ Icc (-a) a ∧ z.2 ∈ Icc (-b) b ∧ |z.1-z.2| ≤ d at hz
    exact ⟨hz.1, hz.2.1⟩
  rw [uniformHiddenPair, Measure.smul_apply, smul_eq_mul,
    Measure.restrict_apply (measurableSet_stripRegion a b d),
    Set.inter_eq_left.mpr hs, stripRegion_prod_volume_closed a b d ha.le hb.le hd]

#print axioms hiddenRectangle_volume
#print axioms uniformHiddenPair_univ
#print axioms uniformHiddenPair_strip

end Chronos.CosmologyBridge.Continuum
