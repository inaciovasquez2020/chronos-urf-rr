import PhysicalRadialAssembly
import ExplicitSpacelikeIntegral
import Mathlib.Tactic

open MeasureTheory Set
open scoped ENNReal

namespace ChronosAnalytic

open Chronos.FourEvent
open Chronos.NullCoordinates

noncomputable section

theorem physical_inverse_radial_coordinates
    (z : ℝ × ℝ)
    (hz : z ∈ triangle) :
    rapidityRadial (inverseRapidity z) =
      nullInverse z := by
  have hu : 0 < z.1 := hz.1
  have hv : 0 < z.2 := hu.trans hz.2.1
  unfold rapidityRadial
  rw [inverseRapidity_null_right z hu hv]

theorem physical_second_null_assembly
    (p : ℝ × ℝ) :
    secondRapidityAverage spacelikeRadialKernel p =
      ∫⁻ z in triangle,
        ENNReal.ofReal (12*(z.2-z.1)^2) *
          jointAngularAverage spacelikeRadialKernel
            (p,nullInverse z) := by
  let G : (ℝ × ℝ) → ℝ≥0∞ :=
    fun q =>
      jointAngularAverage spacelikeRadialKernel
        (p,rapidityRadial q)
  have hG : Measurable G := by
    unfold G
    exact
      (jointAngularAverage_measurable
        spacelikeRadialKernel
        spacelikeRadialKernel_measurable).comp
          (measurable_const.prodMk
            rapidityRadial_measurable)
  unfold secondRapidityAverage
  change
    ENNReal.ofReal (16 : ℝ) *
      (∫⁻ q in rapidityRegion,
        rapidityWeight q * G q) = _
  rw [physical_normalized_radial_transport G hG]
  apply setLIntegral_congr_fun triangle_measurable
  intro z hz
  dsimp only [G]
  rw [physical_inverse_radial_coordinates z hz]

theorem spacelikeMoment_joint_null_integral :
    spacelikeMoment =
      ∫⁻ z in triangle,
        ENNReal.ofReal (12*(z.2-z.1)^2) *
          (∫⁻ w in triangle,
            ENNReal.ofReal (12*(w.2-w.1)^2) *
              jointAngularAverage
                spacelikeRadialKernel
                (nullInverse z,nullInverse w)) := by
  rw [spacelikeMoment_joint_reduction]
  let G : (ℝ × ℝ) → ℝ≥0∞ :=
    fun p =>
      secondRapidityAverage
        spacelikeRadialKernel (rapidityRadial p)
  have hG : Measurable G := by
    unfold G
    exact
      (secondRapidityAverage_measurable
        spacelikeRadialKernel
        spacelikeRadialKernel_measurable).comp
          rapidityRadial_measurable
  change
    ENNReal.ofReal (16 : ℝ) *
      (∫⁻ p in rapidityRegion,
        rapidityWeight p * G p) = _
  rw [physical_normalized_radial_transport G hG]
  apply setLIntegral_congr_fun triangle_measurable
  intro z hz
  dsimp only [G]
  rw [physical_inverse_radial_coordinates z hz]
  rw [physical_second_null_assembly]

end

end ChronosAnalytic

#print axioms ChronosAnalytic.physical_inverse_radial_coordinates
#print axioms ChronosAnalytic.physical_second_null_assembly
#print axioms ChronosAnalytic.spacelikeMoment_joint_null_integral
