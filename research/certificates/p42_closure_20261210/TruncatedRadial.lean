import ScaleTail
open MeasureTheory Set Chronos.NullCoordinates
open scoped ENNReal
namespace Chronos.FourEvent
noncomputable section
def radialSlice (s d eta : ℝ) (p : Plane) : ℝ≥0∞ :=
  if 0 < p.1 ∧ p.1 < (s+d)/2 ∧ 0 < p.2 ∧ p.2 < (s-d)/2 ∧
      |p.1-p.2| < eta ∧ eta < p.1+p.2 then
    ENNReal.ofReal (Real.sinh p.1 * Real.sinh p.2) else 0

theorem radialSlice_change (s d eta : ℝ) :
    (∫⁻ p : Plane, radialSlice s d eta p) =
      ENNReal.ofReal (1/2) * ∫⁻ q : Plane,
        if |q.2| < eta ∧ eta < q.1 ∧ q.1 < s-|q.2-d| then
          ENNReal.ofReal ((Real.cosh q.1-Real.cosh q.2)/2) else 0 := by
  have habs : Measurable (fun p : Plane => |p.1 - p.2|) :=
    (continuous_abs.comp (continuous_fst.sub continuous_snd)).measurable
  rw [sumDiff_lintegral (radialSlice s d eta) (by
    unfold radialSlice
    apply Measurable.ite
    · exact (measurableSet_lt (f := fun _ : Plane => (0:ℝ)) measurable_const measurable_fst).inter
        ((measurableSet_lt measurable_fst (g := fun _ : Plane => (s+d)/2) measurable_const).inter
        ((measurableSet_lt (f := fun _ : Plane => (0:ℝ)) measurable_const measurable_snd).inter
        ((measurableSet_lt measurable_snd (g := fun _ : Plane => (s-d)/2) measurable_const).inter
        ((measurableSet_lt habs (g := fun _ : Plane => eta) measurable_const).inter
        (measurableSet_lt (f := fun _ : Plane => eta) measurable_const (measurable_fst.add measurable_snd))))))
    · fun_prop
    · exact measurable_const)]
  congr 1
  apply lintegral_congr
  rintro ⟨u,v⟩
  let x := (u+v)/2
  let z := (u-v)/2
  have hp : x+z = u := by dsimp [x,z]; ring
  have hm : x-z = v := by dsimp [x,z]; ring
  have hk : Real.sinh x * Real.sinh z = (Real.cosh u - Real.cosh v)/2 := by
    rw [←hp,←hm,Real.cosh_add,Real.cosh_sub]; ring
  change (if 0 < x ∧ x < _ ∧ 0 < z ∧ z < _ ∧ |x-z| < eta ∧ eta < x+z then _ else _) = _
  have he : (0 < x ∧ x < (s+d)/2 ∧ 0 < z ∧ z < (s-d)/2 ∧ |x-z| < eta ∧ eta < x+z) ↔
      |v| < eta ∧ eta < u ∧ u < s-|v-d| := by
    rw [hp,hm]
    exact commonScale_domain_iff s d eta u v
  by_cases h : |v| < eta ∧ eta < u ∧ u < s-|v-d|
  · rw [if_pos (he.mpr h), if_pos h]
    exact congrArg ENNReal.ofReal hk
  · rw [if_neg (fun a => h (he.mp a)), if_neg h]
#print axioms radialSlice_change
end
end Chronos.FourEvent
