import Mathlib.Analysis.Calculus.Deriv.Inverse
import Mathlib.Analysis.Calculus.Deriv.Comp
import Mathlib.Analysis.Calculus.Deriv.MeanValue
import Mathlib.Tactic

open Filter
open scoped Topology

set_option autoImplicit false

namespace Chronos.DimensionInverseTime

theorem inverse_time_derivative
    (T S : ℝ → ℝ)
    (s d : ℝ)
    (hS : ContinuousAt S s)
    (hT : HasDerivAt T d (S s))
    (hd : 0 < d)
    (hinv : ∀ᶠ y in 𝓝 s, T (S y) = y) :
    HasDerivAt S d⁻¹ s := by
  exact HasDerivAt.of_local_left_inverse
    hS hT (ne_of_gt hd) hinv

theorem inverse_time_derivative_positive
    (T S : ℝ → ℝ)
    (s d : ℝ)
    (hS : ContinuousAt S s)
    (hT : HasDerivAt T d (S s))
    (hd : 0 < d)
    (hinv : ∀ᶠ y in 𝓝 s, T (S y) = y) :
    0 < deriv S s := by
  rw [(inverse_time_derivative
    T S s d hS hT hd hinv).deriv]
  exact inv_pos.mpr hd

theorem reparameterized_spatial_derivative
    {E : Type*}
    [NormedAddCommGroup E]
    [NormedSpace ℝ E]
    (T S : ℝ → ℝ)
    (X : ℝ → E)
    (s d : ℝ)
    (v : E)
    (hS : ContinuousAt S s)
    (hT : HasDerivAt T d (S s))
    (hd : 0 < d)
    (hinv : ∀ᶠ y in 𝓝 s, T (S y) = y)
    (hX : HasDerivAt X v (S s)) :
    HasDerivAt (X ∘ S) (d⁻¹ • v) s := by
  exact hX.scomp s
    (inverse_time_derivative T S s d hS hT hd hinv)

theorem positive_time_strict_monotonicity
    (T : ℝ → ℝ)
    (hT : ∀ u, 0 < deriv T u) :
    StrictMono T := by
  exact strictMono_of_deriv_pos hT

end Chronos.DimensionInverseTime

#print axioms Chronos.DimensionInverseTime.inverse_time_derivative
#print axioms Chronos.DimensionInverseTime.inverse_time_derivative_positive
#print axioms Chronos.DimensionInverseTime.reparameterized_spatial_derivative
#print axioms Chronos.DimensionInverseTime.positive_time_strict_monotonicity
