import PhysicalAffineAngularAssembly
import PhysicalTriangularExact

open MeasureTheory Set
open scoped ENNReal

namespace ChronosAnalytic

theorem physical_global_scale_mass :
    (∫⁻ s in Ioo (0 : ℝ) 1,
      ENNReal.ofReal (s^15)) =
        ENNReal.ofReal (1/16 : ℝ) := by
  have hi :
      IntervalIntegrable
        (fun s : ℝ => s^15) volume 0 1 :=
    (show Continuous (fun s : ℝ => s^15) by
      fun_prop).intervalIntegrable 0 1

  have hn :
      0 ≤ᵐ[volume.restrict (Ioc (0 : ℝ) 1)]
        (fun s : ℝ => s^15) := by
    filter_upwards [ae_restrict_mem measurableSet_Ioc]
      with s hs
    exact pow_nonneg hs.1.le _

  rw [physical_open_closed_restrict 0 1]
  rw [← ofReal_integral_eq_lintegral_ofReal hi.1 hn]
  rw [← intervalIntegral.integral_of_le
    (show (0 : ℝ) ≤ 1 by norm_num)]
  rw [integral_pow]
  norm_num

theorem physical_global_scale_normalization :
    (288 : ℝ≥0∞) * 2 * 2 *
      (∫⁻ s in Ioo (0 : ℝ) 1,
        ENNReal.ofReal (s^15)) = 72 := by
  rw [physical_global_scale_mass]
  norm_num
  have hc : ENNReal.ofReal (1152 : ℝ) = 1152 := by
    norm_num
  rw [← hc, ← ENNReal.ofReal_mul
    (show (0 : ℝ) ≤ 1152 by norm_num)]
  norm_num

end ChronosAnalytic

#print axioms ChronosAnalytic.physical_global_scale_mass
#print axioms ChronosAnalytic.physical_global_scale_normalization

