import DimensionVolumeRatio
import Mathlib.Analysis.Matrix.Spectrum
import Mathlib.Tactic

open MeasureTheory
open Matrix
open scoped ENNReal BigOperators InnerProductSpace

namespace Chronos.DimensionMetricDensity

noncomputable section

abbrev Vec (d : ℕ) :=
  EuclideanSpace ℝ (Fin d)

abbrev MetricMatrix (d : ℕ) :=
  Matrix (Fin d) (Fin d) ℝ

def matrixAction {d : ℕ}
    (A : MetricMatrix d) (v : Vec d) : Vec d :=
  WithLp.toLp 2 (Matrix.mulVec A (WithLp.ofLp v))

def referenceReflection {d : ℕ}
    (v : Vec d) : Vec d :=
  WithLp.toLp 2
    (fun i => if i.val = 0 then -v i else v i)

theorem referenceReflection_norm
    {d : ℕ} (v : Vec d) :
    ‖referenceReflection v‖ = ‖v‖ := by

  have hs :
      ‖referenceReflection v‖^2 = ‖v‖^2 := by

    rw [EuclideanSpace.real_norm_sq_eq,
      EuclideanSpace.real_norm_sq_eq]

    apply Finset.sum_congr rfl
    intro i hi

    change (if i.val = 0 then -v i else v i)^2 =
      (v i)^2

    split <;> ring

  have hh := congrArg Real.sqrt hs

  rw [Real.sqrt_sq (norm_nonneg (referenceReflection v)),
    Real.sqrt_sq (norm_nonneg v)] at hh

  exact hh

theorem action_norm_band
    {d : ℕ}
    (A : MetricMatrix d)
    (a : ℝ)
    (hpert : ∀ v : Vec d,
      ‖matrixAction A v - referenceReflection v‖ ≤
        a * ‖v‖)
    (v : Vec d) :
    (1-a)*‖v‖ ≤ ‖matrixAction A v‖ ∧
    ‖matrixAction A v‖ ≤ (1+a)*‖v‖ := by

  have hu := norm_add_le
    (matrixAction A v - referenceReflection v)
    (referenceReflection v)

  rw [sub_add_cancel, referenceReflection_norm] at hu

  have hl := norm_add_le
    (referenceReflection v - matrixAction A v)
    (matrixAction A v)

  rw [sub_add_cancel, referenceReflection_norm,
    norm_sub_rev] at hl

  constructor
  · linarith only [hl, hpert v]
  · linarith only [hu, hpert v]

theorem matrix_action_eigenvector
    {d : ℕ} {A : MetricMatrix d}
    (hA : A.IsHermitian)
    (i : Fin d) :
    matrixAction A (hA.eigenvectorBasis i) =
      (hA.eigenvalues i) • hA.eigenvectorBasis i := by

  change WithLp.toLp 2
      (Matrix.mulVec A (⇑(hA.eigenvectorBasis i))) = _

  rw [hA.mulVec_eigenvectorBasis] <;> rfl

theorem eigenvalue_absolute_band
    {d : ℕ} {A : MetricMatrix d}
    (hA : A.IsHermitian)
    (a : ℝ)
    (hpert : ∀ v : Vec d,
      ‖matrixAction A v - referenceReflection v‖ ≤
        a * ‖v‖)
    (i : Fin d) :
    1-a ≤ |hA.eigenvalues i| ∧
    |hA.eigenvalues i| ≤ 1+a := by

  have hv : ‖hA.eigenvectorBasis i‖ = 1 :=
    hA.eigenvectorBasis.norm_eq_one i

  have h := action_norm_band A a hpert
    (hA.eigenvectorBasis i)

  simpa only [matrix_action_eigenvector hA i,
    norm_smul, Real.norm_eq_abs, hv, mul_one] using h

theorem determinant_absolute_band
    {d : ℕ} {A : MetricMatrix d}
    (hA : A.IsHermitian)
    (a : ℝ) (ha : 0 ≤ a) (ha1 : a < 1)
    (hpert : ∀ v : Vec d,
      ‖matrixAction A v - referenceReflection v‖ ≤
        a * ‖v‖) :
    (1-a)^d ≤ |A.det| ∧
    |A.det| ≤ (1+a)^d := by

  have hLower :
      (∏ _ : Fin d, (1-a)) ≤
        ∏ i : Fin d, |hA.eigenvalues i| := by

    apply Finset.prod_le_prod
    · intro i hi
      linarith only [ha1]
    · intro i hi
      exact (eigenvalue_absolute_band hA a hpert i).1

  have hUpper :
      (∏ i : Fin d, |hA.eigenvalues i|) ≤
        ∏ _ : Fin d, (1+a) := by

    apply Finset.prod_le_prod
    · intro i hi
      exact abs_nonneg _
    · intro i hi
      exact (eigenvalue_absolute_band hA a hpert i).2

  rw [hA.det_eq_prod_eigenvalues, Finset.abs_prod]

  constructor
  · simpa only [Finset.prod_const, Finset.card_univ,
      Fintype.card_fin] using hLower
  · simpa only [Finset.prod_const, Finset.card_univ,
      Fintype.card_fin] using hUpper

def metricDensity {d : ℕ}
    (A : MetricMatrix d) : ℝ :=
  Real.sqrt |A.det|

theorem metric_density_band
    {d : ℕ} {A : MetricMatrix d}
    (hA : A.IsHermitian)
    (a : ℝ) (ha : 0 ≤ a) (ha1 : a < 1)
    (hpert : ∀ v : Vec d,
      ‖matrixAction A v - referenceReflection v‖ ≤
        a * ‖v‖) :
    Real.sqrt ((1-a)^d) ≤ metricDensity A ∧
    metricDensity A ≤ Real.sqrt ((1+a)^d) := by

  have h := determinant_absolute_band hA a ha ha1 hpert

  exact ⟨Real.sqrt_le_sqrt h.1,
    Real.sqrt_le_sqrt h.2⟩

theorem exact_density_ratio
    (d : ℕ) (a : ℝ)
    (ha : 0 ≤ a) (ha1 : a < 1) :
    (Real.sqrt ((1+a)^d) /
      Real.sqrt ((1-a)^d))^2 =
      1/(((1-a)/(1+a))^d) := by

  have hp : 0 < 1+a := by linarith
  have hm : 0 < 1-a := by linarith

  rw [div_pow,
    Real.sq_sqrt (pow_nonneg hp.le d),
    Real.sq_sqrt (pow_nonneg hm.le d),
    div_pow, one_div_div]

theorem metric_density_field_bounds
    {X : Type*} [MeasurableSpace X]
    (μ : Measure X)
    (C : Set X)
    (d : ℕ)
    (G : X → MetricMatrix d)
    (a : ℝ) (ha : 0 ≤ a) (ha1 : a < 1)
    (hSymm : ∀ x, (G x).IsHermitian)
    (hpert : ∀ x (v : Vec d),
      ‖matrixAction (G x) v -
        referenceReflection v‖ ≤ a*‖v‖) :
    (fun _ : X =>
      ENNReal.ofReal (Real.sqrt ((1-a)^d)))
        ≤ᵐ[μ.restrict C]
      (fun x => ENNReal.ofReal (metricDensity (G x)))
    ∧
    (fun x => ENNReal.ofReal (metricDensity (G x)))
        ≤ᵐ[μ.restrict C]
      (fun _ : X =>
        ENNReal.ofReal (Real.sqrt ((1+a)^d))) := by

  constructor
  · exact Filter.Eventually.of_forall fun x =>
      ENNReal.ofReal_le_ofReal
        (metric_density_band
          (hSymm x) a ha ha1 (hpert x)).1
  · exact Filter.Eventually.of_forall fun x =>
      ENNReal.ofReal_le_ofReal
        (metric_density_band
          (hSymm x) a ha ha1 (hpert x)).2

end
end Chronos.DimensionMetricDensity

#print axioms Chronos.DimensionMetricDensity.referenceReflection_norm
#print axioms Chronos.DimensionMetricDensity.action_norm_band
#print axioms Chronos.DimensionMetricDensity.matrix_action_eigenvector
#print axioms Chronos.DimensionMetricDensity.eigenvalue_absolute_band
#print axioms Chronos.DimensionMetricDensity.determinant_absolute_band
#print axioms Chronos.DimensionMetricDensity.metric_density_band
#print axioms Chronos.DimensionMetricDensity.exact_density_ratio
#print axioms Chronos.DimensionMetricDensity.metric_density_field_bounds
