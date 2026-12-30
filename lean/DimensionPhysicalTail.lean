import DimensionContraction
import DimensionPhysicalReversal
import DimensionAggregateMoments
import FinalExactClosure
import Mathlib.Tactic

open MeasureTheory
open scoped BigOperators

namespace Chronos.DimensionPhysicalTail

open Chronos.DimensionBridge
open Chronos.DimensionMoments
open Chronos.PhysicalFourEvent
open Chronos.DimensionPhysicalReversal
open Chronos.DimensionAggregateMoments
open Chronos.DimensionContraction

noncomputable section

abbrev Spatial (d : ℕ) :=
  EuclideanSpace ℝ (Fin (d-1))

def law (d : ℕ) : Law :=
  physicalFiniteLaw (volume : Measure (Spatial d))

def p (d : ℕ) : ℝ :=
  expectation (law d) front

theorem spatial_rank (d : ℕ) :
    Module.finrank ℝ (Spatial d) = d-1 := by
  exact finrank_euclideanSpace_fin

theorem physical_relation
    (d : ℕ) (hd : 2 ≤ d) :
    expectation (law d) relCount =
      6 * R (d : ℝ) := by

  have hdim :
      Module.finrank ℝ (Spatial d) =
        d-2+1 := by
    rw [spatial_rank]
    omega

  have h := relation_identity
    (volume : Measure (Spatial d)) (d-2) hdim

  have he : d-2+2 = d := by omega
  rw [he] at h
  exact h

theorem physical_disjoint
    (d : ℕ) (hd : 2 ≤ d) :
    expectation (law d) disjoint =
      3 * (R (d : ℝ))^2 := by

  have hdim :
      Module.finrank ℝ (Spatial d) =
        d-2+1 := by
    rw [spatial_rank]
    omega

  have h := disjoint_identity
    (volume : Measure (Spatial d)) (d-2) hdim

  have he : d-2+2 = d := by omega
  rw [he] at h
  exact h

theorem physical_forks
    (d : ℕ) (hd : 2 ≤ d) :
    expectation (law d) forks =
      24 * M (d : ℝ) := by

  have hdim :
      Module.finrank ℝ (Spatial d) =
        d-2+1 := by
    rw [spatial_rank]
    omega

  have h := fork_identity
    (volume : Measure (Spatial d)) (d-2) hdim

  have he : d-2+2 = d := by omega
  rw [he] at h
  exact h

theorem physical_envelope
    (d : ℕ) (hd : 2 ≤ d) :
    R (d : ℝ) - R (d : ℝ)^2 -
      2 * M (d : ℝ) ≤ p d ∧
    p d ≤ R (d : ℝ) + R (d : ℝ)^2 / 4 := by

  exact expected_envelope
    (law d)
    (p d)
    (R (d : ℝ))
    (M (d : ℝ))
    (physical_finite_time_symmetric
      (volume : Measure (Spatial d)))
    rfl
    (physical_relation d hd)
    (physical_disjoint d hd)
    (physical_forks d hd)

theorem physical_four_exact :
    p 4 =
      32 * Real.pi^2 / 7 - 13239637 / 294000 := by

  exact Chronos.PhysicalIdentification.unified_physical_finite_law_exact

theorem physical_three_bounds :
    (403 : ℝ) / 3675 ≤ p 3 ∧
    p 3 ≤ (296 : ℝ) / 1225 := by

  have h := physical_envelope 3 (by decide)
  norm_num [r_three, m_three] at h
  constructor <;> linarith [h.1, h.2]

theorem physical_four_upper :
    p 4 ≤ (78666727 : ℝ) / 918750000 := by

  rw [physical_four_exact]
  exact exact_four_value_upper

theorem physical_r_tail_bound
    (d : ℕ) (hd : 4 ≤ d) :
    R (d : ℝ) ≤ (1 : ℝ) / 10 := by

  have h : ∀ n : ℕ,
      R ((n+4 : ℕ) : ℝ) ≤ (1 : ℝ) / 10 := by

    intro n
    induction n with
    | zero =>
        norm_num [r_four]
    | succ n ih =>
        have hs := half_ratio_nat (n+4) (by omega)
        have he : n.succ+4 = n+4+1 := by omega
        rw [he, Nat.cast_add, Nat.cast_one]
        linarith

  have he : d-4+4 = d := by omega
  simpa only [he] using h (d-4)

theorem physical_tail_separation
    (d : ℕ) (hd : 4 ≤ d) :
    p (d+1) ≤ (41 / 80 : ℝ) * R (d : ℝ) ∧
    (149 / 210 : ℝ) * R (d : ℝ) ≤ p d := by

  have hn : 4 ≤ d+1 := by omega
  have hp := R_pos (d : ℝ) (by positivity)
  have hp' := R_pos ((d+1 : ℕ) : ℝ) (by positivity)

  have hr := physical_r_tail_bound d hd
  have hr' := physical_r_tail_bound (d+1) hn

  have hs :
      R (d : ℝ)^2 ≤ (1 / 10 : ℝ) * R (d : ℝ) := by
    nlinarith only
      [mul_nonneg hp.le (sub_nonneg.mpr hr)]

  have hs' :
      R ((d+1 : ℕ) : ℝ)^2 ≤
        (1 / 10 : ℝ) * R ((d+1 : ℕ) : ℝ) := by
    nlinarith only
      [mul_nonneg hp'.le (sub_nonneg.mpr hr')]

  have hb := physical_envelope d (by omega)
  have hb' := physical_envelope (d+1) (by omega)

  have hm := moment_ratio_nat d hd

  have hh :
      R ((d+1 : ℕ) : ℝ) ≤ R (d : ℝ) / 2 := by
    simpa only [Nat.cast_add, Nat.cast_one]
      using half_ratio_nat d (by omega)

  constructor
  · linarith [hb'.2, hs', hh]
  · linarith [hb.1, hs, hm]

theorem physical_contraction_ge_three
    (d : ℕ) (hd : 3 ≤ d) :
    p (d+1) < (4 / 5 : ℝ) * p d := by

  by_cases ht : 4 ≤ d
  · have h := physical_tail_separation d ht
    have hp := R_pos (d : ℝ) (by positivity)
    linarith [h.1, h.2]
  · have he : d = 3 := by omega
    subst d
    change p 4 < (4 / 5 : ℝ) * p 3
    linarith [physical_three_bounds.1,
      physical_four_upper]

theorem physical_positive_ge_three
    (d : ℕ) (hd : 3 ≤ d) :
    0 < p d := by

  by_cases ht : 4 ≤ d
  · have h := (physical_tail_separation d ht).2
    have hp := R_pos (d : ℝ) (by positivity)
    linarith
  · have he : d = 3 := by omega
    subst d
    linarith [physical_three_bounds.1]

theorem physical_strict_ge_three
    (d : ℕ) (hd : 3 ≤ d) :
    p (d+1) < p d := by

  have hc := physical_contraction_ge_three d hd
  have hp := physical_positive_ge_three d hd
  linarith

theorem physical_dimension_identification_ge_three
    {d e : ℕ}
    (hd : 3 ≤ d) (he : 3 ≤ e)
    (h : p d = p e) :
    d = e := by

  have strict :
      ∀ a b : ℕ, 3 ≤ a → a < b → p b < p a := by

    intro a b ha hab

    have hi :
        ∀ n : ℕ, p (a+n+1) < p a := by

      intro n
      induction n with
      | zero =>
          simpa using physical_strict_ge_three a ha
      | succ n ih =>
          have hn :=
            physical_strict_ge_three (a+n+1) (by omega)

          have heq :
              a+n.succ+1 = a+n+1+1 := by omega

          rw [heq]
          exact lt_trans hn ih

    have heq : a+(b-a-1)+1 = b := by omega
    simpa only [heq] using hi (b-a-1)

  by_contra hne

  have hdif : d < e ∨ e < d := by omega

  rcases hdif with hlt | hlt
  · have hs := strict d e hd hlt
    linarith
  · have hs := strict e d he hlt
    linarith

end
end Chronos.DimensionPhysicalTail

#print axioms Chronos.DimensionPhysicalTail.spatial_rank
#print axioms Chronos.DimensionPhysicalTail.physical_relation
#print axioms Chronos.DimensionPhysicalTail.physical_disjoint
#print axioms Chronos.DimensionPhysicalTail.physical_forks
#print axioms Chronos.DimensionPhysicalTail.physical_envelope
#print axioms Chronos.DimensionPhysicalTail.physical_four_exact
#print axioms Chronos.DimensionPhysicalTail.physical_three_bounds
#print axioms Chronos.DimensionPhysicalTail.physical_four_upper
#print axioms Chronos.DimensionPhysicalTail.physical_r_tail_bound
#print axioms Chronos.DimensionPhysicalTail.physical_tail_separation
#print axioms Chronos.DimensionPhysicalTail.physical_contraction_ge_three
#print axioms Chronos.DimensionPhysicalTail.physical_positive_ge_three
#print axioms Chronos.DimensionPhysicalTail.physical_strict_ge_three
#print axioms Chronos.DimensionPhysicalTail.physical_dimension_identification_ge_three
