import DimensionStarAggregate

open MeasureTheory

namespace Chronos.DimensionIdentification

open Chronos.DimensionFinite
open Chronos.DimensionBridge
open Chronos.DimensionMoments
open Chronos.DimensionPhysicalReversal
open Chronos.DimensionPhysicalTail
open Chronos.DimensionPhysicalOne
open Chronos.DimensionStarBound
open Chronos.DimensionStarAggregate
open Chronos.DimensionRadial

noncomputable section

theorem physical_two_lower :
    (11 : ℝ) / 36 ≤ p 2 := by
  have ht :
      expectation (law 2) front =
        expectation (law 2) back := by
    exact physical_finite_time_symmetric
      (volume : Measure (Spatial 2))
  have hr : expectation (law 2) relCount = 3 := by
    rw [physical_relation 2 (by omega)]
    norm_num [r_two]
  have hf : expectation (law 2) forks = 8 / 3 := by
    rw [physical_forks 2 (by omega)]
    norm_num [two_second_moment]
  exact two_star_lower
    (law 2) ht hr hf physical_stars_two

theorem physical_two_contraction :
    p 3 < (4 / 5 : ℝ) * p 2 := by
  exact two_three_contraction_from_bounds
    (p 2) (p 3)
    physical_two_lower physical_three_bounds.2

theorem physical_contraction_all
    (d : ℕ) (hd : 1 ≤ d) :
    p (d + 1) < (4 / 5 : ℝ) * p d := by
  by_cases h1 : d = 1
  · subst d
    exact physical_one_contraction
  by_cases h2 : d = 2
  · subst d
    exact physical_two_contraction
  exact physical_contraction_ge_three d (by omega)

theorem physical_positive_all
    (d : ℕ) (hd : 1 ≤ d) :
    0 < p d := by
  by_cases h1 : d = 1
  · subst d
    rw [physical_one_exact]
    norm_num
  by_cases h2 : d = 2
  · subst d
    linarith [physical_two_lower]
  exact physical_positive_ge_three d (by omega)

theorem physical_strict_step_all
    (d : ℕ) (hd : 1 ≤ d) :
    p (d + 1) < p d := by
  have hc := physical_contraction_all d hd
  have hp := physical_positive_all d hd
  linarith

theorem physical_strictAnti_shifted :
    StrictAnti (fun n : ℕ => p (n + 1)) := by
  apply strictAnti_nat_of_succ_lt
  intro n
  exact physical_strict_step_all (n + 1) (by omega)

theorem physical_dimension_identification
    (d e : ℕ) (hd : 1 ≤ d) (he : 1 ≤ e) :
    p d = p e ↔ d = e := by
  constructor
  · intro h
    have hd' : d - 1 + 1 = d := by omega
    have he' : e - 1 + 1 = e := by omega
    have hh :
        p (d - 1 + 1) = p (e - 1 + 1) := by
      simpa only [hd', he'] using h
    have hi :=
      physical_strictAnti_shifted.injective hh
    omega
  · intro h
    rw [h]

end
end Chronos.DimensionIdentification

#print axioms Chronos.DimensionIdentification.physical_two_lower
#print axioms Chronos.DimensionIdentification.physical_two_contraction
#print axioms Chronos.DimensionIdentification.physical_contraction_all
#print axioms Chronos.DimensionIdentification.physical_positive_all
#print axioms Chronos.DimensionIdentification.physical_strict_step_all
#print axioms Chronos.DimensionIdentification.physical_strictAnti_shifted
#print axioms Chronos.DimensionIdentification.physical_dimension_identification

#check Chronos.DimensionIdentification.physical_contraction_all
#check Chronos.DimensionIdentification.physical_dimension_identification
#print Chronos.DimensionPhysicalTail.p
#print Chronos.DimensionPhysicalTail.law
