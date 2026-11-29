import Mathlib.Topology.Instances.Real.Lemmas
import Mathlib.Topology.Order.Basic
import Mathlib.Tactic.Linarith
import Mathlib.Tactic.NormNum

open Filter
open scoped Topology
noncomputable section
namespace Chronos.ContinuumCertificate

/-- Coupling-independent error transfer with a vanishing finite-size bias.
The probe count is fixed before taking the large population limit. -/
theorem two_scale_bias_limit (err bias : ℕ → ℝ) (delta : ℕ → ℕ → ℝ) (C : ℝ)
    (hC : 0 ≤ C) (h0 : ∀ n, 0 ≤ err n)
    (hbias : Tendsto bias atTop (𝓝 0))
    (hdelta : ∀ r, Tendsto (fun n => delta n r) atTop (𝓝 0))
    (hbound : ∀ t : ℝ, 0 < t → ∀ r : ℕ, 0 < r → ∀ᶠ n in atTop,
       err n ≤ 2*t + bias n + delta n r + C/((r : ℝ)*t^2)) :
    Tendsto err atTop (𝓝 0) := by
  apply tendsto_order.mpr
  constructor
  · intro a ha
    exact Filter.Eventually.of_forall (fun n => lt_of_lt_of_le ha (h0 n))
  · intro b hb
    let t := b/8
    have ht : 0 < t := by dsimp [t]; linarith
    have hbt : 0 < b*t^2 := mul_pos hb (pow_pos ht _)
    obtain ⟨r, hr⟩ := exists_nat_gt (4*C/(b*t^2))
    have hrR : (0 : ℝ) < r := lt_of_le_of_lt (div_nonneg (mul_nonneg (by norm_num) hC) hbt.le) hr
    have hrN : 0 < r := by exact_mod_cast hrR
    have hs : C/((r : ℝ)*t^2) < b/4 := by
      apply (div_lt_iff₀ (mul_pos hrR (pow_pos ht _))).2
      have h := (div_lt_iff₀ hbt).1 hr
      nlinarith
    have hB := (tendsto_order.mp hbias).2 (b/4) (by linarith)
    have hD := (tendsto_order.mp (hdelta r)).2 (b/4) (by linarith)
    filter_upwards [hbound t ht r hrN, hB, hD] with n hn hbn hdn
    dsimp [t] at hn
    linarith

end Chronos.ContinuumCertificate
#print axioms Chronos.ContinuumCertificate.two_scale_bias_limit
