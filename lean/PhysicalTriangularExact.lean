import PhysicalTonelliSeparation
import Mathlib.MeasureTheory.Integral.IntervalIntegral.Basic
import Mathlib.MeasureTheory.Integral.Bochner.Basic
import Mathlib.Tactic

open MeasureTheory Set Filter
open scoped ENNReal Topology

namespace ChronosAnalytic

theorem physical_open_closed_restrict (a b : ℝ) :
    (volume : Measure ℝ).restrict (Ioo a b) =
      volume.restrict (Ioc a b) := by
  apply Measure.restrict_congr_set
  have hn : ∀ᵐ x : ℝ ∂volume, x ≠ b := by
    rw [ae_iff]
    simpa only [not_ne_iff, Set.setOf_eq_eq_singleton]
      using (measure_singleton b :
        (volume : Measure ℝ) {b} = 0)
  filter_upwards [hn] with x hx
  change (a < x ∧ x < b) = (a < x ∧ x ≤ b)
  exact propext ⟨
    fun h => ⟨h.1, h.2.le⟩,
    fun h => ⟨h.1, lt_of_le_of_ne h.2 hx⟩⟩

theorem cubePolynomialMass_exact
    (r h : ℝ)
    (hr : r ∈ Ioo (0 : ℝ) 1) :
    cubePolynomialMass r h =
      ENNReal.ofReal (physicalPolynomialBracket r h) := by
  have hc :
      Continuous (fun q : ℝ =>
        physicalPolynomialIntegrand r h q) := by
    unfold physicalPolynomialIntegrand
    fun_prop
  have hi :
      IntegrableOn
        (fun q : ℝ => physicalPolynomialIntegrand r h q)
        (Ioc r 1) := by
    exact hc.intervalIntegrable r 1 |>.1
  have hn :
      0 ≤ᵐ[(volume : Measure ℝ).restrict (Ioc r 1)]
        (fun q : ℝ => physicalPolynomialIntegrand r h q) := by
    filter_upwards [ae_restrict_mem measurableSet_Ioc] with q hq
    have hq0 : 0 ≤ q := (lt_trans hr.1 hq.1).le
    unfold physicalPolynomialIntegrand
    exact mul_nonneg (pow_nonneg hq0 _) (sq_nonneg _)
  unfold cubePolynomialMass
  rw [physical_open_closed_restrict r 1]
  rw [← ofReal_integral_eq_lintegral_ofReal hi hn]
  rw [← intervalIntegral.integral_of_le hr.2.le]
  rw [physicalPolynomial_integral_exact]

theorem cubeScaleMass_exact
    (r h : ℝ)
    (hr : r ∈ Ioo (0 : ℝ) 1)
    (hh : h ∈ Ioo (0 : ℝ) 1) :
    cubeScaleMass r h =
      ENNReal.ofReal (physicalScaleFactor r h) := by
  have hc :
      Continuous (fun k : ℝ =>
        cubeScalePolynomial r h k) := by
    unfold cubeScalePolynomial
    fun_prop
  have hi :
      IntegrableOn
        (fun k : ℝ => cubeScalePolynomial r h k)
        (Ioc (0 : ℝ) 1) := by
    exact hc.intervalIntegrable 0 1 |>.1
  have hn :
      0 ≤ᵐ[(volume : Measure ℝ).restrict (Ioc (0 : ℝ) 1)]
        (fun k : ℝ => cubeScalePolynomial r h k) := by
    filter_upwards [ae_restrict_mem measurableSet_Ioc] with k hk
    have hkr : k*r ≤ r := by
      simpa using mul_le_mul_of_nonneg_right hk.2 hr.1.le
    have hkh : k*h ≤ h := by
      simpa using mul_le_mul_of_nonneg_right hk.2 hh.1.le
    unfold cubeScalePolynomial
    exact mul_nonneg
      (mul_nonneg
        (pow_nonneg hk.1.le _)
        (sub_nonneg.mpr (le_trans hkr hr.2.le)))
      (sub_nonneg.mpr (le_trans hkh hh.2.le))
  unfold cubeScaleMass
  rw [physical_open_closed_restrict 0 1]
  rw [← ofReal_integral_eq_lintegral_ofReal hi hn]
  rw [← intervalIntegral.integral_of_le
    (show (0 : ℝ) ≤ 1 by norm_num)]
  unfold cubeScalePolynomial
  rw [physical_scale_integral_exact]

theorem physicalPolynomialBracket_nonnegative
    (r h : ℝ)
    (hr : r ∈ Ioo (0 : ℝ) 1) :
    0 ≤ physicalPolynomialBracket r h := by
  rw [← physicalPolynomial_integral_exact]
  apply intervalIntegral.integral_nonneg hr.2.le
  intro q hq
  unfold physicalPolynomialIntegrand
  exact mul_nonneg
    (pow_nonneg (le_trans hr.1.le hq.1) _)
    (sq_nonneg _)

theorem physicalScaleFactor_nonnegative
    (r h : ℝ)
    (hr : r ∈ Ioo (0 : ℝ) 1)
    (hh : h ∈ Ioo (0 : ℝ) 1) :
    0 ≤ physicalScaleFactor r h := by
  rw [← physical_scale_integral_exact]
  apply intervalIntegral.integral_nonneg (by norm_num)
  intro k hk
  have hkr : k*r ≤ r := by
    simpa using mul_le_mul_of_nonneg_right hk.2 hr.1.le
  have hkh : k*h ≤ h := by
    simpa using mul_le_mul_of_nonneg_right hk.2 hh.1.le
  exact mul_nonneg
    (mul_nonneg
      (pow_nonneg hk.1 _)
      (sub_nonneg.mpr (le_trans hkr hr.2.le)))
    (sub_nonneg.mpr (le_trans hkh hh.2.le))

theorem physical_candidate_factor_identity
    (r h : ℝ) :
    72 * cubeRadialFactor r h *
      physicalScaleFactor r h *
      physicalPolynomialBracket r h =
        physicalCandidateKernel (r,h) := by
  unfold cubeRadialFactor physicalCandidateKernel
  simp only [div_eq_mul_inv]
  ring

theorem physicalCandidateKernel_nonnegative_on_square
    (r h : ℝ)
    (hr : r ∈ Ioo (0 : ℝ) 1)
    (hh : h ∈ Ioo (0 : ℝ) 1) :
    0 ≤ physicalCandidateKernel (r,h) := by
  rw [← physical_candidate_factor_identity]
  exact mul_nonneg
    (mul_nonneg
      (mul_nonneg (by norm_num)
        (cubeRadialFactor_nonnegative r h hr hh))
      (physicalScaleFactor_nonnegative r h hr hh))
    (physicalPolynomialBracket_nonnegative r h hr)

theorem separated_cube_candidate_integral :
    fullySeparatedCubeIntegral =
      ∫⁻ h in Ioo (0 : ℝ) 1,
        ∫⁻ r in Ioo (0 : ℝ) 1,
          ENNReal.ofReal (physicalCandidateKernel (r,h)) := by
  unfold fullySeparatedCubeIntegral
  rw [← lintegral_const_mul'
    (ENNReal.ofReal 72) _ ENNReal.ofReal_ne_top]
  apply setLIntegral_congr_fun measurableSet_Ioo
  intro h hh
  dsimp only
  rw [← lintegral_const_mul'
    (ENNReal.ofReal 72) _ ENNReal.ofReal_ne_top]
  apply setLIntegral_congr_fun measurableSet_Ioo
  intro r hr
  dsimp only
  rw [cubeScaleMass_exact r h hr hh,
    cubePolynomialMass_exact r h hr]
  have ha := cubeRadialFactor_nonnegative r h hr hh
  have hs := physicalScaleFactor_nonnegative r h hr hh
  rw [← mul_assoc, ← mul_assoc]
  rw [← ENNReal.ofReal_mul (show (0 : ℝ) ≤ 72 by norm_num)]
  rw [← ENNReal.ofReal_mul
    (mul_nonneg (by norm_num) ha)]
  rw [← ENNReal.ofReal_mul
    (mul_nonneg (mul_nonneg (by norm_num) ha) hs)]
  rw [physical_candidate_factor_identity]

theorem candidate_iterated_integral_eq_square :
    (∫⁻ h in Ioo (0 : ℝ) 1,
      ∫⁻ r in Ioo (0 : ℝ) 1,
        ENNReal.ofReal (physicalCandidateKernel (r,h))) =
    ∫⁻ z : ℝ × ℝ,
      ENNReal.ofReal (physicalCandidateKernel z)
        ∂unitSquareMeasure := by
  have hm :
      Measurable
        (fun z : ℝ × ℝ =>
          ENNReal.ofReal (physicalCandidateKernel z)) := by
    unfold physicalCandidateKernel physicalScaleFactor
      physicalPolynomialBracket physicalPolynomialPrimitive
    fun_prop
  rw [physical_open_closed_restrict 0 1]
  unfold unitSquareMeasure unitIntervalMeasure
  symm
  exact lintegral_prod_symm _ hm.aemeasurable

theorem physical_candidate_lintegral_exact :
    (∫⁻ z : ℝ × ℝ,
      ENNReal.ofReal (physicalCandidateKernel z)
        ∂unitSquareMeasure) =
      ENNReal.ofReal
        (80 * Real.pi^2 / 21 - 3316139 / 88200) := by
  have hn :
      0 ≤ᵐ[unitSquareMeasure] physicalCandidateKernel := by
    filter_upwards [unitSquare_ae_open] with z hz
    exact physicalCandidateKernel_nonnegative_on_square
      z.1 z.2 hz.1 hz.2
  rw [← ofReal_integral_eq_lintegral_ofReal
    physicalCandidateKernel_integrable hn]
  rw [physicalCandidateKernel_integral_exact]

theorem triangular_physical_integral_exact :
    triangularPhysicalIntegral =
      ENNReal.ofReal
        (80 * Real.pi^2 / 21 - 3316139 / 88200) := by
  calc
    _ = fullySeparatedCubeIntegral :=
      triangular_physical_integral_fully_separated
    _ = _ :=
      separated_cube_candidate_integral.trans
        (candidate_iterated_integral_eq_square.trans
          physical_candidate_lintegral_exact)

end ChronosAnalytic

#print axioms ChronosAnalytic.physical_open_closed_restrict
#print axioms ChronosAnalytic.cubePolynomialMass_exact
#print axioms ChronosAnalytic.cubeScaleMass_exact
#print axioms ChronosAnalytic.physicalPolynomialBracket_nonnegative
#print axioms ChronosAnalytic.physicalScaleFactor_nonnegative
#print axioms ChronosAnalytic.physical_candidate_factor_identity
#print axioms ChronosAnalytic.physicalCandidateKernel_nonnegative_on_square
#print axioms ChronosAnalytic.separated_cube_candidate_integral
#print axioms ChronosAnalytic.candidate_iterated_integral_eq_square
#print axioms ChronosAnalytic.physical_candidate_lintegral_exact
#print axioms ChronosAnalytic.triangular_physical_integral_exact
