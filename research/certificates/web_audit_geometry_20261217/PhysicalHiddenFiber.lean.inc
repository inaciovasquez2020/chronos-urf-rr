
namespace Chronos.CosmologyBridge

/-- Exact fiber at a visibly admissible point of the flat diamond. The
    squared visible spatial norm is represented by R. -/
theorem physical_hidden_fiber_iff (δ t R z : ℝ)
    (hR : R ≤ (δ - |t|)^2) :
    R + z^2 ≤ (δ - |t|)^2 ↔
      |z| ≤ Real.sqrt ((δ - |t|)^2 - R) := by
  have hh : 0 ≤ (δ - |t|)^2 - R := sub_nonneg.mpr hR
  have hs := Real.sq_sqrt hh
  have hn := Real.sqrt_nonneg ((δ - |t|)^2 - R)
  constructor
  · intro h
    have hsq : z^2 ≤ (Real.sqrt ((δ - |t|)^2 - R))^2 := by linarith
    simpa only [abs_of_nonneg hn] using (sq_le_sq.mp hsq)
  · intro h
    have hsq : z^2 ≤ (Real.sqrt ((δ - |t|)^2 - R))^2 :=
      sq_le_sq.mpr (by simpa only [abs_of_nonneg hn] using h)
    linarith

/-- Fiber admissibility implies the lifted-circle diamond bound required
    by the previously verified nonwinding theorem. -/
theorem physical_hidden_fiber_lift_bound (δ t R z : ℝ)
    (ht : |t| ≤ δ) (hR0 : 0 ≤ R) (hR : R ≤ (δ - |t|)^2)
    (hz : |z| ≤ Real.sqrt ((δ - |t|)^2 - R)) :
    |t| + |z| ≤ δ := by
  have hh : 0 ≤ (δ - |t|)^2 - R := sub_nonneg.mpr hR
  have hs := Real.sq_sqrt hh
  have hsq : (Real.sqrt ((δ - |t|)^2 - R))^2 ≤ (δ - |t|)^2 := by
    linarith
  have hroot := sq_le_sq.mp hsq
  rw [abs_of_nonneg (Real.sqrt_nonneg _), abs_of_nonneg (sub_nonneg.mpr ht)] at hroot
  linarith

/-- For two actual flat diamond fibers, visible causal separation and the
    nonwinding bound reduce quotient causal order to the hidden strip.
    A,B represent the squared visible spatial norms and V the squared
    visible spatial separation. No sampling or measure identification is
    assumed by this pointwise geometric theorem. -/
theorem physical_quotient_causal_strip_iff
    (L δ s t y z A B V : ℝ)
    (hL : 0 < L) (hwidth : 2*δ < L)
    (hs : |s| ≤ δ) (ht : |t| ≤ δ)
    (hA0 : 0 ≤ A) (hB0 : 0 ≤ B)
    (hA : A ≤ (δ - |s|)^2) (hB : B ≤ (δ - |t|)^2)
    (hy : A + y^2 ≤ (δ - |s|)^2) (hz : B + z^2 ≤ (δ - |t|)^2)
    (hV0 : 0 ≤ V) (hV : V ≤ (t-s)^2) :
    (∃ j : ℤ, 0 ≤ t-s ∧ V + (z-y+(j:ℝ)*L)^2 ≤ (t-s)^2) ↔
      0 ≤ t-s ∧ |z-y| ≤ Real.sqrt ((t-s)^2 - V) := by
  have hy' := (physical_hidden_fiber_iff δ s A y hA).mp hy
  have hz' := (physical_hidden_fiber_iff δ t B z hB).mp hz
  have hsLift := physical_hidden_fiber_lift_bound δ s A y hs hA0 hA hy'
  have htLift := physical_hidden_fiber_lift_bound δ t B z ht hB0 hB hz'
  rw [diamond_translated_causal_iff L δ s t y z V
    hL hwidth hsLift htLift hV0]
  have hh : 0 ≤ (t-s)^2 - V := sub_nonneg.mpr hV
  have hroot := Real.sq_sqrt hh
  have hn := Real.sqrt_nonneg ((t-s)^2 - V)
  constructor
  · rintro ⟨hdt, hc⟩
    have hsq : (z-y)^2 ≤ (Real.sqrt ((t-s)^2 - V))^2 := by linarith
    exact ⟨hdt, by simpa only [abs_of_nonneg hn] using (sq_le_sq.mp hsq)⟩
  · rintro ⟨hdt, hc⟩
    have hsq : (z-y)^2 ≤ (Real.sqrt ((t-s)^2 - V))^2 :=
      sq_le_sq.mpr (by simpa only [abs_of_nonneg hn] using hc)
    exact ⟨hdt, by linarith⟩

/-- Visible spacelike separation cannot become causal through any deck
    translate, independently of the nonwinding condition. -/
theorem physical_visibly_spacelike_not_causal
    (L s t y z V : ℝ) (hV : (t-s)^2 < V) :
    ¬ (∃ j : ℤ, 0 ≤ t-s ∧ V + (z-y+(j:ℝ)*L)^2 ≤ (t-s)^2) := by
  rintro ⟨j, _, hj⟩
  linarith [sq_nonneg (z-y+(j:ℝ)*L)]

#print axioms physical_hidden_fiber_iff
#print axioms physical_hidden_fiber_lift_bound
#print axioms physical_quotient_causal_strip_iff
#print axioms physical_visibly_spacelike_not_causal

end Chronos.CosmologyBridge
