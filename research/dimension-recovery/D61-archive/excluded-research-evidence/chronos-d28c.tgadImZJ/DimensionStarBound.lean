import DimensionPhysicalOne

open MeasureTheory
open scoped ENNReal BigOperators

namespace Chronos.DimensionStarBound

open Chronos.DimensionFinite
open Chronos.DimensionBridge
open Chronos.DimensionMoments
open Chronos.DimensionRadial
open Chronos.GeneralDirectedMotifs
open Chronos.PhysicalFutureMoments

noncomputable section

set_option maxRecDepth 20000
set_option maxHeartbeats 5000000

def starCount (r : Rel) : Nat :=
  unit (r 0 1 && r 0 2 && r 0 3) +
  unit (r 1 0 && r 1 2 && r 1 3) +
  unit (r 2 0 && r 2 1 && r 2 3) +
  unit (r 3 0 && r 3 1 && r 3 2) +
  unit (r 1 0 && r 2 0 && r 3 0) +
  unit (r 0 1 && r 2 1 && r 3 1) +
  unit (r 0 2 && r 1 2 && r 3 2) +
  unit (r 0 3 && r 1 3 && r 2 3)

def StarBounds (r : Rel) : Prop :=
  0 < extensionCount r ∧
    extensionCount r *
      (relationCount r + 3 * starCount r) ≤
    3 * (prefixCount r + suffixCount r) +
      extensionCount r * forkCount r

instance (r : Rel) : Decidable (StarBounds r) :=
  inferInstanceAs (Decidable (_ ∧ _))

def starCheck (k : Nat) : Bool :=
  !(valid (decode k)) ||
    decide (StarBounds (decode k))

def starCheckBlock (b : Nat) : Bool :=
  (List.range 27).all fun j =>
    starCheck (27 * b + j)

theorem star_checked_block
    (b : Nat) (hb : b < 27) :
    starCheckBlock b = true := by
  interval_cases b <;> decide

theorem encoded_star_bound
    (k : Code)
    (hv : valid (decode k.val) = true) :
    StarBounds (decode k.val) := by
  have hb : k.val / 27 < 27 := by
    have hk := k.isLt
    omega
  have hall :
      (List.range 27).all
        (fun j => starCheck (27 * (k.val / 27) + j)) =
          true :=
    star_checked_block (k.val / 27) hb
  have hm : k.val % 27 ∈ List.range 27 :=
    List.mem_range.mpr (Nat.mod_lt _ (by decide))
  have hc := (List.all_eq_true.mp hall) _ hm
  have he : 27 * (k.val / 27) + k.val % 27 = k.val := by
    omega
  rw [he] at hc
  have hd : decide (StarBounds (decode k.val)) = true := by
    simpa [starCheck, hv] using hc
  exact of_decide_eq_true hd

def stars (k : Code) : ℝ :=
  starCount (decode k.val)

def starLower (k : Code) : ℝ :=
  relCount k / 6 - forks k / 6 + stars k / 2

theorem pointwise_star_lower
    (k : Code)
    (hv : valid (decode k.val) = true) :
    starLower k ≤ symScore k := by
  let rr := decode k.val
  have h := encoded_star_bound k hv
  let e : ℝ := extensionCount rr
  let a : ℝ := prefixCount rr
  let b : ℝ := suffixCount rr
  let r : ℝ := relationCount rr
  let f : ℝ := forkCount rr
  let s : ℝ := starCount rr
  have he : 0 < e := by
    dsimp [e, rr]
    exact_mod_cast h.1
  have hc :
      e * (r + 3 * s) ≤
        3 * (a + b) + e * f := by
    dsimp [e, a, b, r, f, s, rr]
    exact_mod_cast h.2
  change r / 6 - f / 6 + s / 2 ≤
    (a / e + b / e) / 2
  rw [← add_div, div_div]
  have he' : 0 < e * 2 := by positivity
  apply (le_div_iff₀ he').2
  nlinarith only [hc]

theorem expected_star_lower
    (L : Law)
    (htime : expectation L front =
      expectation L back) :
    expectation L relCount / 6 -
      expectation L forks / 6 +
      expectation L stars / 2 ≤
        expectation L front := by
  have hh := expectation_mono_valid
    L starLower symScore
    (fun k hk => pointwise_star_lower k hk)
  have hs :
      expectation L symScore =
        expectation L front := by
    change expectation L
      (fun k => (front k + back k) / 2) = _
    rw [expectation_div, expectation_add]
    linarith
  have hl :
      expectation L starLower =
        expectation L relCount / 6 -
        expectation L forks / 6 +
        expectation L stars / 2 := by
    change expectation L
      (fun k =>
        relCount k / 6 - forks k / 6 + stars k / 2) = _
    rw [expectation_add L
      (fun k => relCount k / 6 - forks k / 6)
      (fun k => stars k / 2)]
    rw [expectation_sub L
      (fun k => relCount k / 6)
      (fun k => forks k / 6)]
    rw [expectation_div L relCount 6,
        expectation_div L forks 6,
        expectation_div L stars 2]
  rwa [hl, hs] at hh

theorem two_star_lower
    (L : Law)
    (htime : expectation L front =
      expectation L back)
    (hr : expectation L relCount = 3)
    (hf : expectation L forks = 8 / 3)
    (hs : expectation L stars = 1 / 2) :
    (11 : ℝ) / 36 ≤ expectation L front := by
  have h := expected_star_lower L htime
  rw [hr, hf, hs] at h
  norm_num at h ⊢ <;> linarith

theorem two_second_moment :
    M 2 = (1 : ℝ) / 9 := by
  norm_num [M, Real.Gamma_ofNat_eq_factorial,
    Nat.factorial]

theorem normalized_third_moment_two :
    triangle 3 0 / triangle 0 0 =
      (1 : ℝ) / 16 := by
  rw [triangle_eval 3 0 (by norm_num) (by norm_num),
      triangle_eval 0 0 (by norm_num) (by norm_num)]
  norm_num [betaValue, Real.Gamma_ofNat_eq_factorial,
    Nat.factorial, Real.Gamma_one]

variable {E : Type*}
variable [NormedAddCommGroup E]
variable [InnerProductSpace ℝ E]
variable [FiniteDimensional ℝ E]
variable [ProperSpace E]
variable [MeasurableSpace E]
variable [BorelSpace E]

theorem physical_third_moment_two
    (μ : Measure E)
    [μ.IsAddHaarMeasure]
    (hdim : Module.finrank ℝ E = 1) :
    (∫⁻ p,
      (Chronos.GeneralPhysicalVolume.futureMass μ p)^3
      ∂eventLaw μ) =
        ENNReal.ofReal ((1 : ℝ) / 16) := by
  have h := future_power_moment μ 0
    (by simpa using hdim) 3
  norm_num at h
  rw [normalized_third_moment_two] at h
  exact h

theorem two_three_contraction_from_bounds
    (x y : ℝ)
    (hx : (11 : ℝ) / 36 ≤ x)
    (hy : y ≤ (296 : ℝ) / 1225) :
    y < (4 / 5 : ℝ) * x := by
  linarith

#print axioms star_checked_block
#print axioms encoded_star_bound
#print axioms pointwise_star_lower
#print axioms expected_star_lower
#print axioms two_star_lower
#print axioms two_second_moment
#print axioms normalized_third_moment_two
#print axioms physical_third_moment_two
#print axioms two_three_contraction_from_bounds

end
end Chronos.DimensionStarBound
