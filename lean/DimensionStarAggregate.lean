import DimensionStarExpectations

open MeasureTheory
open scoped ENNReal

namespace Chronos.DimensionStarAggregate

open Chronos.DimensionFinite
open Chronos.DimensionBridge
open Chronos.DimensionMoments
open Chronos.DimensionMotifExpectations
open Chronos.DimensionAggregateMoments
open Chronos.DimensionStarBound
open Chronos.DimensionStarExpectations
open Chronos.DimensionPhysicalTail
open Chronos.PhysicalFourEvent

noncomputable section

theorem stars_score (c : Code) :
    stars c =
      score (outTest 0 1 2 3) c +
      score (outTest 1 0 2 3) c +
      score (outTest 2 0 1 3) c +
      score (outTest 3 0 1 2) c +
      score (inTest 0 1 2 3) c +
      score (inTest 1 0 2 3) c +
      score (inTest 2 0 1 3) c +
      score (inTest 3 0 1 2) c := by
  unfold stars starCount
  simp only [Nat.cast_add]
  unfold score outTest inTest edgeTest unit
  simp only [Bool.and_assoc]
  <;> split <;> simp_all

theorem physical_stars_two :
    expectation (law 2) stars = (1 : ℝ) / 2 := by
  let μ : Measure (Spatial 2) := volume
  have hd : Module.finrank ℝ (Spatial 2) = 1 := by
    rw [spatial_rank] <;> norm_num
  change expectation (physicalFiniteLaw μ) stars = _
  rw [show stars = (fun c : Code =>
      score (outTest 0 1 2 3) c +
      score (outTest 1 0 2 3) c +
      score (outTest 2 0 1 3) c +
      score (outTest 3 0 1 2) c +
      score (inTest 0 1 2 3) c +
      score (inTest 1 0 2 3) c +
      score (inTest 2 0 1 3) c +
      score (inTest 3 0 1 2) c)
      from funext stars_score]
  simp only [expectation_add]
  rw [
    outstar_expectation_two μ hd 0 1 2 3
      (by decide) (by decide) (by decide)
      (by decide) (by decide) (by decide),
    outstar_expectation_two μ hd 1 0 2 3
      (by decide) (by decide) (by decide)
      (by decide) (by decide) (by decide),
    outstar_expectation_two μ hd 2 0 1 3
      (by decide) (by decide) (by decide)
      (by decide) (by decide) (by decide),
    outstar_expectation_two μ hd 3 0 1 2
      (by decide) (by decide) (by decide)
      (by decide) (by decide) (by decide),
    instar_expectation_two μ hd 0 1 2 3
      (by decide) (by decide) (by decide)
      (by decide) (by decide) (by decide),
    instar_expectation_two μ hd 1 0 2 3
      (by decide) (by decide) (by decide)
      (by decide) (by decide) (by decide),
    instar_expectation_two μ hd 2 0 1 3
      (by decide) (by decide) (by decide)
      (by decide) (by decide) (by decide),
    instar_expectation_two μ hd 3 0 1 2
      (by decide) (by decide) (by decide)
      (by decide) (by decide) (by decide)]
  norm_num

end
end Chronos.DimensionStarAggregate

#print axioms Chronos.DimensionStarAggregate.stars_score
#print axioms Chronos.DimensionStarAggregate.physical_stars_two
