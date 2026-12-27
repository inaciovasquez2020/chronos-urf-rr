import PrefixSpacelikeRegions

open Set MeasureTheory
open scoped ENNReal

namespace ChronosFinite.Perturbation

noncomputable section

def prefixExhaustionRadius (n : Nat) : ℝ :=
  1 / ((n : ℝ) + 8)

def prefixExhaustionSet (n : Nat) : Set PrefixEvent :=
  prefixInnerDiamond (prefixExhaustionRadius n)

theorem prefix_exhaustion_radius_positive (n : Nat) :
    0 < prefixExhaustionRadius n := by
  unfold prefixExhaustionRadius
  positivity

theorem prefix_exhaustion_radius_le (n : Nat) :
    prefixExhaustionRadius n ≤ 1 / 8 := by
  unfold prefixExhaustionRadius
  have hn : 0 ≤ (n : ℝ) := by positivity
  apply (div_le_div_iff₀
    (by positivity : 0 < (n : ℝ) + 8)
    (by norm_num : (0 : ℝ) < 8)).mpr
  linarith

theorem prefix_exhaustion_monotone :
    Monotone prefixExhaustionSet := by
  intro m n hmn
  unfold prefixExhaustionSet
  apply prefix_inner_diamond_antitone
  unfold prefixExhaustionRadius
  have hcast : (m : ℝ) ≤ (n : ℝ) := by
    exact_mod_cast hmn
  apply (div_le_div_iff₀
    (by positivity : 0 < (n : ℝ) + 8)
    (by positivity : 0 < (m : ℝ) + 8)).mpr
  linarith

theorem prefix_exhaustion_union :
    (⋃ n : Nat, prefixExhaustionSet n) =
      Chronos.FourEvent.diamond := by
  ext x
  constructor
  · intro hx
    obtain ⟨n, hn⟩ := Set.mem_iUnion.mp hx
    exact prefix_inner_diamond_subset
      (prefixExhaustionRadius n)
      (prefix_exhaustion_radius_positive n).le hn
  · intro hx
    change ‖x.2‖ < x.1 ∧
      ‖x.2‖ < 1 - x.1 at hx

    let d : ℝ :=
      min (x.1 - ‖x.2‖)
        (1 - x.1 - ‖x.2‖)

    have hd : 0 < d := by
      dsimp [d]
      exact lt_min
        (by linarith [hx.1])
        (by linarith [hx.2])

    obtain ⟨n, hn⟩ := exists_nat_gt (1 / d)

    have hn' : 1 / d < (n : ℝ) + 8 := by
      linarith

    have hm : 1 < ((n : ℝ) + 8) * d := by
      exact (div_lt_iff₀ hd).mp hn'

    have hr : prefixExhaustionRadius n < d := by
      unfold prefixExhaustionRadius
      apply (div_lt_iff₀
        (by positivity : 0 < (n : ℝ) + 8)).mpr
      simpa only [mul_comm] using hm

    have h1 : d ≤ x.1 - ‖x.2‖ := by
      exact min_le_left _ _

    have h2 : d ≤ 1 - x.1 - ‖x.2‖ := by
      exact min_le_right _ _

    apply Set.mem_iUnion.mpr
    refine ⟨n, ?_⟩

    change ‖x.2‖ + prefixExhaustionRadius n < x.1 ∧
      ‖x.2‖ + prefixExhaustionRadius n < 1 - x.1

    constructor <;> linarith

theorem prefix_uniform_diamond_full :
    Chronos.FourEvent.uniform
      Chronos.FourEvent.diamond = 1 := by
  unfold Chronos.FourEvent.uniform
  rw [Measure.smul_apply,
    Measure.restrict_apply
      Chronos.FourEvent.diamond_isOpen.measurableSet,
    Set.inter_self]
  change
    ((volume : Measure PrefixEvent)
      Chronos.FourEvent.diamond)⁻¹ *
      (volume : Measure PrefixEvent)
        Chronos.FourEvent.diamond = 1
  exact ENNReal.inv_mul_cancel
    (ne_of_gt Chronos.FourEvent.diamond_volume_pos)
    (ne_of_lt Chronos.FourEvent.diamond_volume_lt_top)

theorem prefix_exhaustion_measure_sup :
    (⨆ n : Nat,
      Chronos.FourEvent.uniform
        (prefixExhaustionSet n)) = 1 := by
  calc
    (⨆ n : Nat,
      Chronos.FourEvent.uniform
        (prefixExhaustionSet n)) =
        Chronos.FourEvent.uniform
          (⋃ n : Nat, prefixExhaustionSet n) :=
      (prefix_exhaustion_monotone.measure_iUnion).symm
    _ = Chronos.FourEvent.uniform
          Chronos.FourEvent.diamond := by
      rw [prefix_exhaustion_union]
    _ = 1 := prefix_uniform_diamond_full

end

end ChronosFinite.Perturbation
