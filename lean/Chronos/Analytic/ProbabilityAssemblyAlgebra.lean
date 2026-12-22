import Chronos.Analytic.RationalKernelExact

open MeasureTheory Set Filter
open scoped BigOperators Topology

namespace ChronosAnalytic

noncomputable def evaluatedSpacelikeMoment : ℝ :=
  ∫ z : ℝ × ℝ, rationalSquareKernel z
    ∂unitSquareMeasure

noncomputable def evaluatedCommonFutureMoment : ℝ :=
  evaluatedSpacelikeMoment + 1 / 17640

noncomputable def evaluatedFourEventExpression : ℝ :=
  24919 / 294000 + (6 / 5) * evaluatedSpacelikeMoment

theorem evaluatedSpacelikeMoment_exact :
    evaluatedSpacelikeMoment =
      80 * Real.pi^2 / 21 - 3316139 / 88200 := by
  exact rationalSquareKernel_integral_exact

theorem evaluatedCommonFutureMoment_exact :
    evaluatedCommonFutureMoment =
      80 * Real.pi^2 / 21 - 552689 / 14700 := by
  unfold evaluatedCommonFutureMoment
  rw [evaluatedSpacelikeMoment_exact]
  ring

theorem evaluatedFourEventExpression_exact :
    evaluatedFourEventExpression =
      32 * Real.pi^2 / 7 - 13239637 / 294000 := by
  unfold evaluatedFourEventExpression
  rw [evaluatedSpacelikeMoment_exact]
  ring

end ChronosAnalytic

#print axioms ChronosAnalytic.evaluatedSpacelikeMoment_exact
#print axioms ChronosAnalytic.evaluatedCommonFutureMoment_exact
#print axioms ChronosAnalytic.evaluatedFourEventExpression_exact
