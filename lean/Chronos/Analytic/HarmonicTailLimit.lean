import Chronos.Analytic.MonomialTelescoping

open MeasureTheory Set Filter
open scoped BigOperators Topology

namespace ChronosAnalytic

theorem shifted_reciprocal_tendsto_zero (d : ℕ) :
    Tendsto
      (fun K : ℕ => 1 / ((K : ℝ) + d + 1))
      atTop (𝓝 0) := by
  have h :
      Tendsto
        (fun K : ℕ => (K : ℝ) + d + 1)
        atTop atTop := by
    apply tendsto_atTop_mono
      (f := fun K : ℕ => (K : ℝ))
    · intro K
      have hd : 0 ≤ (d : ℝ) := by positivity
      linarith
    · exact tendsto_natCast_atTop_atTop
  simpa [one_div] using
    tendsto_inv_atTop_zero.comp h

theorem harmonic_fixed_shift_tendsto_zero (d : ℕ) :
    Tendsto
      (fun K : ℕ =>
        harmonicOne (K + d) - harmonicOne K)
      atTop (𝓝 0) := by
  induction d with
  | zero =>
      simpa using
        (tendsto_const_nhds :
          Tendsto (fun _ : ℕ => (0 : ℝ))
            atTop (𝓝 0))
  | succ d ih =>
      have h :=
        ih.add (shifted_reciprocal_tendsto_zero d)
      have he :
          (fun K : ℕ =>
            harmonicOne (K + (d + 1)) -
              harmonicOne K) =
          (fun K : ℕ =>
            (harmonicOne (K + d) - harmonicOne K) +
              1 / ((K : ℝ) + d + 1)) := by
        funext K
        rw [← Nat.add_assoc, harmonicOne_succ]
        push_cast
        ring
      rw [he]
      simpa using h

theorem harmonic_shift_difference_tendsto_zero
    (m n : ℕ) :
    Tendsto
      (fun K : ℕ =>
        harmonicOne (m + K) -
          harmonicOne (n + K))
      atTop (𝓝 0) := by
  have h :=
    (harmonic_fixed_shift_tendsto_zero m).sub
      (harmonic_fixed_shift_tendsto_zero n)
  have he :
      (fun K : ℕ =>
        harmonicOne (m + K) -
          harmonicOne (n + K)) =
      (fun K : ℕ =>
        (harmonicOne (K + m) - harmonicOne K) -
          (harmonicOne (K + n) - harmonicOne K)) := by
    funext K
    rw [Nat.add_comm m K, Nat.add_comm n K]
    ring
  rw [he]
  simpa using h

end ChronosAnalytic

#print axioms ChronosAnalytic.shifted_reciprocal_tendsto_zero
#print axioms ChronosAnalytic.harmonic_fixed_shift_tendsto_zero
#print axioms ChronosAnalytic.harmonic_shift_difference_tendsto_zero
