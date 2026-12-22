import PhysicalBipartiteMoment

open MeasureTheory Set
open scoped ENNReal

namespace ChronosFinite

open Chronos.FourEvent

noncomputable section

theorem physical_squared_spacelike_iff
    (a t : ℝ) (ha : 0 ≤ a) :
    t^2 - a^2 < 0 ↔
      -a < t ∧ t < a := by
  constructor
  · intro hs
    constructor
    · by_contra hn
      have ht : t ≤ -a := le_of_not_gt hn
      have hp : 0 ≤ (-t-a)*(-t+a) :=
        mul_nonneg (by linarith) (by linarith)
      nlinarith only [hp, hs]
    · by_contra hn
      have ht : a ≤ t := le_of_not_gt hn
      have hp : 0 ≤ (t-a)*(t+a) :=
        mul_nonneg (by linarith) (by linarith)
      nlinarith only [hp, hs]
  · rintro ⟨hl,hu⟩
    have hp : 0 < (a-t)*(a+t) :=
      mul_pos (by linarith) (by linarith)
    nlinarith only [hp]

def physicalForwardComparableKernel
    (p : Event × Event) : ℝ≥0∞ := by
  classical
  exact
    if Precedes p.1 p.2 then
      futureMass p.1 p.2 ^ 2
    else 0

def physicalSpacelikePairKernel
    (p : Event × Event) : ℝ≥0∞ := by
  classical
  exact
    if (p.2.1-p.1.1)^2 -
        ‖p.2.2-p.1.2‖^2 < 0 then
      futureMass p.1 p.2 ^ 2
    else 0

theorem physical_future_square_measurable :
    Measurable
      (fun p : Event × Event =>
        futureMass p.1 p.2 ^ 2) := by
  exact physical_futureMass_joint_measurable.pow_const 2

theorem physical_forward_comparable_measurable :
    Measurable physicalForwardComparableKernel := by
  classical
  unfold physicalForwardComparableKernel
  apply Measurable.ite
  · change MeasurableSet
      {p : Event × Event |
        ‖p.2.2-p.1.2‖ ≤ p.2.1-p.1.1}
    have hnorm : Measurable
        (fun p : Event × Event =>
          ‖p.2.2-p.1.2‖) := by
      fun_prop
    have htime : Measurable
        (fun p : Event × Event =>
          p.2.1-p.1.1) := by
      fun_prop
    exact measurableSet_le hnorm htime
  · exact physical_future_square_measurable
  · exact measurable_const

theorem physical_spacelike_pair_measurable :
    Measurable physicalSpacelikePairKernel := by
  classical
  unfold physicalSpacelikePairKernel
  apply Measurable.ite
  · have h : Measurable
        (fun p : Event × Event =>
          (p.2.1-p.1.1)^2 -
            ‖p.2.2-p.1.2‖^2) := by
      fun_prop
    exact measurableSet_lt h measurable_const
  · exact physical_future_square_measurable
  · exact measurable_const

theorem physical_pair_kernel_partition
    (x y : Event)
    (hstrict :
      physicalChronologicalBefore x y ↔
        Precedes x y) :
    futureMass x y ^ 2 =
      physicalSpacelikePairKernel (x,y) +
        (physicalForwardComparableKernel (x,y) +
          physicalForwardComparableKernel (y,x)) := by
  classical
  have hn :
      ‖x.2-y.2‖ = ‖y.2-x.2‖ :=
    norm_sub_rev _ _
  have ha : 0 ≤ ‖y.2-x.2‖ := norm_nonneg _
  have hsiff :=
    physical_squared_spacelike_iff
      ‖y.2-x.2‖ (y.1-x.1) ha

  by_cases hf : Precedes x y
  · have hfc := hf
    change ‖y.2-x.2‖ ≤ y.1-x.1 at hfc
    have hfs := hstrict.mpr hf
    change ‖y.2-x.2‖ < y.1-x.1 at hfs

    have hb : ¬ Precedes y x := by
      intro hb
      change ‖x.2-y.2‖ ≤ x.1-y.1 at hb
      rw [hn] at hb
      linarith

    have hs :
        ¬ ((y.1-x.1)^2 -
            ‖y.2-x.2‖^2 < 0) := by
      intro hs
      exact (not_lt_of_ge hfc) (hsiff.mp hs).2

    simp [physicalSpacelikePairKernel,
      physicalForwardComparableKernel, hf, hb, hs]

  · have hfc := hf
    change ¬ ‖y.2-x.2‖ ≤ y.1-x.1 at hfc

    by_cases hb : Precedes y x
    · have hbc := hb
      change ‖x.2-y.2‖ ≤ x.1-y.1 at hbc
      rw [hn] at hbc

      have hs :
          ¬ ((y.1-x.1)^2 -
              ‖y.2-x.2‖^2 < 0) := by
        intro hs
        have hh := (hsiff.mp hs).1
        linarith

      have hm : futureMass y x = futureMass x y :=
        physical_future_mass_swap y x

      simp [physicalSpacelikePairKernel,
        physicalForwardComparableKernel,
        hf, hb, hs, hm]

    · have hbc := hb
      change ¬ ‖x.2-y.2‖ ≤ x.1-y.1 at hbc
      rw [hn] at hbc

      have hs :
          (y.1-x.1)^2 -
            ‖y.2-x.2‖^2 < 0 := by
        apply hsiff.mpr
        constructor
        · have hh := lt_of_not_ge hbc
          linarith
        · exact lt_of_not_ge hfc

      simp [physicalSpacelikePairKernel,
        physicalForwardComparableKernel,
        hf, hb, hs]

theorem physical_pair_kernel_partition_ae :
    ∀ᵐ p : Event × Event ∂(uniform.prod uniform),
      futureMass p.1 p.2 ^ 2 =
        physicalSpacelikePairKernel p +
          (physicalForwardComparableKernel p +
            physicalForwardComparableKernel p.swap) := by
  filter_upwards
    [strict_chronology_precedes_ae_pair] with p hp
  exact physical_pair_kernel_partition p.1 p.2 hp

end

end ChronosFinite

#print axioms ChronosFinite.physical_squared_spacelike_iff
#print axioms ChronosFinite.physical_future_square_measurable
#print axioms ChronosFinite.physical_forward_comparable_measurable
#print axioms ChronosFinite.physical_spacelike_pair_measurable
#print axioms ChronosFinite.physical_pair_kernel_partition
#print axioms ChronosFinite.physical_pair_kernel_partition_ae

