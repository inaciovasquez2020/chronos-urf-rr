import DimensionDiamondContraction

noncomputable section

open Set Metric MeasureTheory MeasureTheory.Measure
open scoped ENNReal

namespace Chronos.DimensionStrictShell

open Chronos.DimensionPairContraction
open Chronos.DimensionDiamondContraction

variable {E : Type*}
    [NormedAddCommGroup E]
    [NormedSpace ℝ E]
    [FiniteDimensional ℝ E]
    [MeasurableSpace E]
    [BorelSpace E]
    [Nontrivial E]

def strictPairs (r s u : ℝ) : Set (E × E) :=
  {z | ‖z.1‖ < r ∧
       ‖z.2‖ < s ∧
       ‖z.2 - z.1‖ < u}

theorem strictPairs_measurable (r s u : ℝ) :
    MeasurableSet (strictPairs (E := E) r s u) := by
  have h₁ :
      Continuous (fun z : E × E => ‖z.1‖) := by
    fun_prop
  have h₂ :
      Continuous (fun z : E × E => ‖z.2‖) := by
    fun_prop
  have h₃ :
      Continuous (fun z : E × E => ‖z.2-z.1‖) := by
    fun_prop
  exact (isOpen_lt h₁ continuous_const).measurableSet.inter
    ((isOpen_lt h₂ continuous_const).measurableSet.inter
      (isOpen_lt h₃ continuous_const).measurableSet)

def distanceBoundary (u : ℝ) : Set (E × E) :=
  {z | ‖z.2-z.1‖ = u}

theorem distanceBoundary_measurable (u : ℝ) :
    MeasurableSet (distanceBoundary (E := E) u) := by
  have hc :
      Continuous (fun z : E × E => ‖z.2-z.1‖) := by
    fun_prop
  exact (isClosed_eq hc continuous_const).measurableSet

variable (μ : Measure E) [μ.IsAddHaarMeasure] [SFinite μ]

theorem distanceBoundary_null (u : ℝ) :
    (μ.prod μ) (distanceBoundary u) = 0 := by
  rw [Measure.prod_apply (distanceBoundary_measurable u)]
  have hs (x : E) :
      Prod.mk x ⁻¹' distanceBoundary u = sphere x u := by
    ext y
    simp [distanceBoundary, Metric.mem_sphere, dist_eq_norm]
  simp_rw [hs, μ.addHaar_sphere]
  simp

theorem pair_boundary_null (r s u : ℝ) :
    (μ.prod μ) (pairs r s u \ strictPairs r s u) = 0 := by
  let A : Set (E × E) :=
    sphere (0 : E) r ×ˢ (Set.univ : Set E)
  let B : Set (E × E) :=
    (Set.univ : Set E) ×ˢ sphere (0 : E) s
  let C : Set (E × E) := distanceBoundary u
  have hA : (μ.prod μ) A = 0 := by
    simp [A, Measure.prod_prod, μ.addHaar_sphere]
  have hB : (μ.prod μ) B = 0 := by
    simp [B, Measure.prod_prod, μ.addHaar_sphere]
  have hC : (μ.prod μ) C = 0 :=
    distanceBoundary_null μ u
  have hAB : (μ.prod μ) (A ∪ B) = 0 := by
    apply le_antisymm _ bot_le
    simpa [hA,hB] using
      (measure_union_le (μ := μ.prod μ) A B)
  have hABC : (μ.prod μ) ((A ∪ B) ∪ C) = 0 := by
    apply le_antisymm _ bot_le
    simpa [hAB,hC] using
      (measure_union_le (μ := μ.prod μ) (A ∪ B) C)
  have hs :
      pairs r s u \ strictPairs r s u ⊆ (A ∪ B) ∪ C := by
    intro z hz
    change
      (‖z.1‖ ≤ r ∧ ‖z.2‖ ≤ s ∧ ‖z.2-z.1‖ ≤ u) ∧
      ¬ (‖z.1‖ < r ∧ ‖z.2‖ < s ∧ ‖z.2-z.1‖ < u) at hz
    by_cases h₁ : ‖z.1‖ = r
    · exact Or.inl (Or.inl (by
        simp [A, Metric.mem_sphere, dist_zero_right, h₁]))
    by_cases h₂ : ‖z.2‖ = s
    · exact Or.inl (Or.inr (by
        simp [B, Metric.mem_sphere, dist_zero_right, h₂]))
    by_cases h₃ : ‖z.2-z.1‖ = u
    · exact Or.inr (by simp [C, distanceBoundary, h₃])
    exact False.elim
      (hz.2 ⟨lt_of_le_of_ne hz.1.1 h₁,
        lt_of_le_of_ne hz.1.2.1 h₂,
        lt_of_le_of_ne hz.1.2.2 h₃⟩)
  exact le_antisymm
    ((measure_mono hs).trans_eq hABC) bot_le

theorem strict_pair_volume (r s u : ℝ) :
    (μ.prod μ) (strictPairs r s u) =
      (μ.prod μ) (pairs r s u) := by
  have hs : strictPairs (E := E) r s u ⊆ pairs r s u := by
    intro z hz
    exact ⟨hz.1.le,hz.2.1.le,hz.2.2.le⟩
  have h :=
    measure_diff_add_inter
      (μ := μ.prod μ)
      (pairs (E := E) r s u)
      (strictPairs_measurable r s u)
  rw [Set.inter_eq_right.mpr hs,
    pair_boundary_null μ r s u, zero_add] at h
  exact h

def strictRegion (c : ℝ) :
    Set ((ℝ × ℝ) × (E × E)) :=
  {z |
    ‖z.2.1‖ < radius z.1.1 ∧
    ‖z.2.2‖ < radius z.1.2 ∧
    ‖z.2.2-z.2.1‖ < c * |z.1.2-z.1.1|}

theorem strictRegion_measurable (c : ℝ) :
    MeasurableSet (strictRegion (E := E) c) := by
  have h₁ :
      Continuous (fun z : (ℝ × ℝ) × (E × E) => ‖z.2.1‖) := by
    fun_prop
  have h₂ :
      Continuous (fun z : (ℝ × ℝ) × (E × E) => ‖z.2.2‖) := by
    fun_prop
  have h₃ :
      Continuous (fun z : (ℝ × ℝ) × (E × E) =>
        ‖z.2.2-z.2.1‖) := by
    fun_prop
  have h₄ :
      Continuous (fun z : (ℝ × ℝ) × (E × E) =>
        radius z.1.1) := by
    unfold radius
    fun_prop
  have h₅ :
      Continuous (fun z : (ℝ × ℝ) × (E × E) =>
        radius z.1.2) := by
    unfold radius
    fun_prop
  have h₆ :
      Continuous (fun z : (ℝ × ℝ) × (E × E) =>
        c * |z.1.2-z.1.1|) := by
    fun_prop
  exact (isOpen_lt h₁ h₄).measurableSet.inter
    ((isOpen_lt h₂ h₅).measurableSet.inter
      (isOpen_lt h₃ h₆).measurableSet)

theorem strict_time_section (c : ℝ) (t : ℝ × ℝ) :
    Prod.mk t ⁻¹' strictRegion (E := E) c =
      strictPairs (radius t.1) (radius t.2)
        (c * |t.2-t.1|) := by
  rfl

theorem strict_region_volume
    (τ : Measure (ℝ × ℝ)) (c : ℝ) :
    (τ.prod (μ.prod μ)) (strictRegion c) =
      (τ.prod (μ.prod μ)) (region c) := by
  rw [Measure.prod_apply (strictRegion_measurable c),
      Measure.prod_apply (region_measurable c)]
  apply lintegral_congr
  intro t
  change
    (μ.prod μ) (Prod.mk t ⁻¹' strictRegion c) =
      (μ.prod μ) (Prod.mk t ⁻¹' region c)
  rw [strict_time_section,time_section]
  exact strict_pair_volume μ _ _ _

theorem strict_diamond_contraction
    (τ : Measure (ℝ × ℝ))
    (ρ : ℝ) (h₀ : 0 ≤ ρ) (h₁ : ρ ≤ 1) :
    ENNReal.ofReal (ρ ^ Module.finrank ℝ E) *
      (τ.prod (μ.prod μ)) (strictRegion 1) ≤
        (τ.prod (μ.prod μ)) (strictRegion ρ) := by
  rw [strict_region_volume μ τ 1,
      strict_region_volume μ τ ρ]
  exact diamond_contraction μ τ ρ h₀ h₁

end Chronos.DimensionStrictShell

#print axioms Chronos.DimensionStrictShell.strictPairs_measurable
#print axioms Chronos.DimensionStrictShell.distanceBoundary_measurable
#print axioms Chronos.DimensionStrictShell.distanceBoundary_null
#print axioms Chronos.DimensionStrictShell.pair_boundary_null
#print axioms Chronos.DimensionStrictShell.strict_pair_volume
#print axioms Chronos.DimensionStrictShell.strictRegion_measurable
#print axioms Chronos.DimensionStrictShell.strict_time_section
#print axioms Chronos.DimensionStrictShell.strict_region_volume
#print axioms Chronos.DimensionStrictShell.strict_diamond_contraction
