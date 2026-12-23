import Mathlib.MeasureTheory.Measure.Haar.Unique
import Mathlib.Analysis.SpecialFunctions.Integrals.Basic
import Mathlib.MeasureTheory.Measure.WithDensity
import Mathlib.MeasureTheory.Measure.Lebesgue.EqHaar
import Mathlib.MeasureTheory.Measure.Prod
import Mathlib.Tactic
import PhysicalMomentsBase
import Mathlib.Analysis.SpecialFunctions.Gamma.Beta
import Mathlib.Analysis.SpecialFunctions.Gamma.Basic
import Mathlib.Tactic.FieldSimp
import Mathlib.Tactic.Ring
import Mathlib.Tactic.Linarith
import Mathlib.Tactic.NormNum
import Mathlib.Tactic.Positivity
import Lean.Elab.Tactic.Omega
import LorentzBase



namespace Chronos.GeneralRadial

open MeasureTheory Set Metric
open scoped ENNReal Pointwise

variable {E : Type*}
variable [NormedAddCommGroup E]
variable [NormedSpace ℝ E]
variable [FiniteDimensional ℝ E]
variable [MeasurableSpace E]
variable [BorelSpace E]

theorem scaled_unit_ball
    (r : ℝ) (hr : 0 < r) :
    r • closedBall (0 : E) 1 =
      closedBall (0 : E) r := by
  ext x
  constructor
  · intro hx
    obtain ⟨y, hy, rfl⟩ := hx
    rw [mem_closedBall, dist_zero_right] at hy ⊢
    rw [norm_smul, Real.norm_eq_abs, abs_of_pos hr]
    simpa using mul_le_mul_of_nonneg_left hy hr.le
  · intro hx
    rw [mem_closedBall, dist_zero_right] at hx
    refine ⟨r⁻¹ • x, ?_, ?_⟩
    · rw [mem_closedBall, dist_zero_right, norm_smul,
        Real.norm_eq_abs, abs_of_pos (inv_pos.mpr hr)]
      calc
        r⁻¹ * ‖x‖ ≤ r⁻¹ * r :=
          mul_le_mul_of_nonneg_left hx
            (inv_nonneg.mpr hr.le)
        _ = 1 := inv_mul_cancel₀ hr.ne'
    · change r • (r⁻¹ • x) = x
      rw [smul_smul, mul_inv_cancel₀ hr.ne', one_smul]

theorem ball_volume_power
    (μ : Measure E) [μ.IsAddHaarMeasure]
    (r : ℝ) (hr : 0 < r) :
    μ (closedBall (0 : E) r) =
      ENNReal.ofReal (r ^ Module.finrank ℝ E) *
        μ (closedBall (0 : E) 1) := by
  rw [← scaled_unit_ball r hr]
  exact Measure.addHaar_smul_of_nonneg μ hr.le _

theorem radial_preimage_Iic (r : ℝ) :
    (fun x : E => ‖x‖) ⁻¹' Iic r =
      closedBall (0 : E) r := by
  ext x
  simp [mem_closedBall, dist_zero_right]

theorem radial_cdf
    (μ : Measure E) [μ.IsAddHaarMeasure]
    (r : ℝ) (hr : 0 < r) (hr1 : r ≤ 1) :
    ((μ.restrict (closedBall (0 : E) 1)).map
      (fun x : E => ‖x‖)) (Iic r) =
      ENNReal.ofReal (r ^ Module.finrank ℝ E) *
        μ (closedBall (0 : E) 1) := by
  rw [Measure.map_apply continuous_norm.measurable
    measurableSet_Iic]
  rw [radial_preimage_Iic]
  rw [Measure.restrict_apply measurableSet_closedBall]
  have hs :
      closedBall (0 : E) r ⊆
        closedBall (0 : E) 1 := by
    intro x hx
    rw [mem_closedBall] at hx ⊢
    exact hx.trans hr1
  rw [inter_eq_left.mpr hs]
  exact ball_volume_power μ r hr

theorem radial_cdf_dimension
    (μ : Measure E) [μ.IsAddHaarMeasure]
    (n : ℕ)
    (hdim : Module.finrank ℝ E = n)
    (r : ℝ) (hr : 0 < r) (hr1 : r ≤ 1) :
    ((μ.restrict (closedBall (0 : E) 1)).map
      (fun x : E => ‖x‖)) (Iic r) =
      ENNReal.ofReal (r ^ n) *
        μ (closedBall (0 : E) 1) := by
  simpa only [hdim] using radial_cdf μ r hr hr1

#print axioms scaled_unit_ball
#print axioms ball_volume_power
#print axioms radial_preimage_Iic
#print axioms radial_cdf
#print axioms radial_cdf_dimension

end Chronos.GeneralRadial

namespace Chronos.GeneralRadial

open MeasureTheory Set Metric
open scoped ENNReal Pointwise

variable {E : Type*}
variable [NormedAddCommGroup E]
variable [NormedSpace ℝ E]
variable [FiniteDimensional ℝ E]
variable [MeasurableSpace E]
variable [BorelSpace E]

noncomputable section

def radialMeasure (μ : Measure E) : Measure ℝ :=
  (μ.restrict (closedBall (0 : E) 1)).map
    (fun x : E => ‖x‖)

def cylinderMap (p : ℝ × E) : ℝ × ℝ :=
  (p.1, ‖p.2‖)

theorem cylinderMap_measurable :
    Measurable (cylinderMap (E := E)) := by
  unfold cylinderMap
  fun_prop

theorem radialMeasure_Iic
    (μ : Measure E) [μ.IsAddHaarMeasure]
    (r : ℝ) (hr : 0 < r) (hr1 : r ≤ 1) :
    radialMeasure μ (Iic r) =
      ENNReal.ofReal (r ^ Module.finrank ℝ E) *
        μ (closedBall (0 : E) 1) := by
  exact radial_cdf μ r hr hr1

theorem cylinder_rectangle_preimage
    (s t : Set ℝ) :
    cylinderMap (E := E) ⁻¹' (s ×ˢ t) =
      s ×ˢ ((fun x : E => ‖x‖) ⁻¹' t) := by
  ext p
  rfl

theorem cylinder_rectangle_transport
    (timeMeasure : Measure ℝ) (μ : Measure E)
    [SFinite (μ.restrict (closedBall (0 : E) 1))]
    (s t : Set ℝ)
    (hs : MeasurableSet s)
    (ht : MeasurableSet t) :
    (Measure.map (cylinderMap (E := E))
      (timeMeasure.prod (μ.restrict (closedBall (0 : E) 1))))
        (s ×ˢ t) =
      timeMeasure s * radialMeasure μ t := by
  rw [Measure.map_apply cylinderMap_measurable
    (hs.prod ht)]
  rw [cylinder_rectangle_preimage]
  rw [Measure.prod_prod]
  unfold radialMeasure
  rw [Measure.map_apply continuous_norm.measurable ht]

#print axioms cylinderMap_measurable
#print axioms radialMeasure_Iic
#print axioms cylinder_rectangle_preimage
#print axioms cylinder_rectangle_transport

end

end Chronos.GeneralRadial

namespace Chronos.GeneralRadial

open MeasureTheory Set Metric
open scoped ENNReal Interval Pointwise

noncomputable section

def generalDensity (k : ℕ) (r : ℝ) : ℝ≥0∞ :=
  ENNReal.ofReal (((k : ℝ)+1)*r^k)

def generalRadialLaw (k : ℕ) : Measure ℝ :=
  (volume.restrict (Ioc (0 : ℝ) 1)).withDensity
    (generalDensity k)

theorem general_density_interval
    (k : ℕ) (b : ℝ) (hb : 0 ≤ b) :
    (∫⁻ r in Ioc 0 b, generalDensity k r ∂volume) =
      ENNReal.ofReal (b^(k+1)) := by
  have hi : IntervalIntegrable
      (fun r : ℝ => ((k : ℝ)+1)*r^k)
      volume 0 b :=
    (show Continuous
      (fun r : ℝ => ((k : ℝ)+1)*r^k) by
        fun_prop).intervalIntegrable _ _
  have hn :
      0 ≤ᵐ[volume.restrict (Ioc 0 b)]
        (fun r : ℝ => ((k : ℝ)+1)*r^k) := by
    filter_upwards [ae_restrict_mem
      (μ := volume) measurableSet_Ioc] with r hr
    exact mul_nonneg (by positivity)
      (pow_nonneg hr.1.le _)
  unfold generalDensity
  rw [← ofReal_integral_eq_lintegral_ofReal hi.1 hn]
  rw [← intervalIntegral.integral_of_le hb]
  have he :
      (∫ r in (0 : ℝ)..b, ((k : ℝ)+1)*r^k) =
        b^(k+1) := by
    rw [intervalIntegral.integral_const_mul, integral_pow]
    have hk : (k : ℝ)+1 ≠ 0 := by positivity
    simp only [Nat.cast_add, Nat.cast_one, zero_pow
      (Nat.succ_ne_zero k), sub_zero]
    field_simp
  rw [he]

theorem general_radialLaw_mass (k : ℕ) :
    generalRadialLaw k Set.univ = 1 := by
  unfold generalRadialLaw
  rw [withDensity_apply _ MeasurableSet.univ,
      Measure.restrict_univ,
      general_density_interval k 1 zero_le_one]
  simp

variable {E : Type*}
variable [NormedAddCommGroup E]
variable [NormedSpace ℝ E]
variable [FiniteDimensional ℝ E]
variable [ProperSpace E]
variable [MeasurableSpace E]
variable [BorelSpace E]

theorem general_radial_pushforward
    (μ : Measure E) [μ.IsAddHaarMeasure]
    (k : ℕ)
    (hdim : Module.finrank ℝ E = k+1) :
    radialMeasure μ =
      μ (closedBall (0 : E) 1) •
        generalRadialLaw k := by
  have hn : Measurable (fun x : E => ‖x‖) :=
    continuous_norm.measurable
  unfold radialMeasure generalRadialLaw
  letI : IsFiniteMeasure
      (μ.restrict (closedBall (0 : E) 1)) :=
    isFiniteMeasure_restrict.mpr
      (isCompact_closedBall (0 : E) 1).measure_lt_top.ne
  letI : IsFiniteMeasure
      ((μ.restrict (closedBall (0 : E) 1)).map
        (fun x => ‖x‖)) :=
    Measure.isFiniteMeasure_map _ _
  apply Measure.ext_of_Iic
  intro r
  rw [Measure.map_apply hn measurableSet_Iic,
      Measure.restrict_apply (hn measurableSet_Iic),
      Measure.smul_apply, smul_eq_mul,
      withDensity_apply _ measurableSet_Iic,
      Measure.restrict_restrict measurableSet_Iic]
  by_cases hr : 0 ≤ r
  · let b := min r 1
    have hb : 0 ≤ b := le_min hr zero_le_one
    have hleft :
        (fun x : E => ‖x‖) ⁻¹' Iic r ∩
          closedBall (0 : E) 1 =
          closedBall (0 : E) b := by
      ext x
      simp only [mem_inter_iff, mem_preimage,
        mem_Iic, Metric.mem_closedBall,
        dist_zero_right, b, le_min_iff]
    have hright :
        Iic r ∩ Ioc (0 : ℝ) 1 = Ioc 0 b := by
      ext x
      simp only [mem_inter_iff, mem_Iic,
        mem_Ioc, b, le_min_iff]
      tauto
    simp only [hleft, hright,
      general_density_interval k b hb,
      Measure.addHaar_closedBall' μ (0 : E) hb,
      hdim, mul_comm]
  · have hleft :
        (fun x : E => ‖x‖) ⁻¹' Iic r ∩
          closedBall (0 : E) 1 = ∅ := by
      ext x
      simp only [mem_inter_iff, mem_preimage,
        mem_Iic, mem_empty_iff_false]
      constructor
      · intro hx
        exact hr (le_trans (norm_nonneg x) hx.1)
      · intro h
        exact h.elim
    have hright :
        Iic r ∩ Ioc (0 : ℝ) 1 = ∅ := by
      ext x
      simp only [mem_inter_iff, mem_Iic,
        mem_Ioc, mem_empty_iff_false]
      constructor
      · intro hx
        exact hr (le_trans hx.2.1.le hx.1)
      · intro h
        exact h.elim
    rw [hleft, hright]
    simp

#print axioms general_density_interval
#print axioms general_radialLaw_mass
#print axioms general_radial_pushforward

end
end Chronos.GeneralRadial

namespace Chronos.GeneralRadial

open MeasureTheory Set Metric
open scoped ENNReal Pointwise

noncomputable section

variable {E : Type*}
variable [NormedAddCommGroup E]
variable [NormedSpace ℝ E]
variable [FiniteDimensional ℝ E]
variable [ProperSpace E]
variable [MeasurableSpace E]
variable [BorelSpace E]

theorem full_cylinder_transport
    (timeMeasure : Measure ℝ)
    (μ : Measure E)
    [SFinite timeMeasure]
    [SFinite (μ.restrict (closedBall (0 : E) 1))] :
    (timeMeasure.prod
      (μ.restrict (closedBall (0 : E) 1))).map
        (cylinderMap (E := E)) =
      timeMeasure.prod (radialMeasure μ) := by
  have hmap :=
    Measure.map_prod_map timeMeasure
      (μ.restrict (closedBall (0 : E) 1))
      measurable_id
      (continuous_norm.measurable :
        Measurable (fun x : E => ‖x‖))
  rw [Measure.map_id] at hmap
  exact hmap.symm

theorem full_cylinder_density
    (μ : Measure E) [μ.IsAddHaarMeasure]
    (k : ℕ)
    (hdim : Module.finrank ℝ E = k+1) :
    (((volume : Measure ℝ).prod μ).restrict
      ((Set.univ : Set ℝ) ×ˢ
        closedBall (0 : E) 1)).map
          (cylinderMap (E := E)) =
      μ (closedBall (0 : E) 1) •
        ((volume : Measure ℝ).prod
          (generalRadialLaw k)) := by
  letI : IsFiniteMeasure
      (μ.restrict (closedBall (0 : E) 1)) :=
    isFiniteMeasure_restrict.mpr
      (isCompact_closedBall (0 : E) 1).measure_lt_top.ne
  letI : IsFiniteMeasure (generalRadialLaw k) :=
    ⟨by rw [general_radialLaw_mass]; simp⟩
  have hp :=
    Measure.prod_restrict
      (μ := (volume : Measure ℝ))
      (ν := μ)
      Set.univ (closedBall (0 : E) 1)
  rw [Measure.restrict_univ] at hp
  rw [← hp,
      full_cylinder_transport,
      general_radial_pushforward μ k hdim,
      Measure.prod_smul_right]

#print axioms full_cylinder_transport
#print axioms full_cylinder_density

end
end Chronos.GeneralRadial

namespace Chronos.GeneralRadial

open MeasureTheory Set Metric
open scoped ENNReal Pointwise

noncomputable section

variable {E : Type*}
variable [NormedAddCommGroup E]
variable [NormedSpace ℝ E]
variable [FiniteDimensional ℝ E]
variable [ProperSpace E]
variable [MeasurableSpace E]
variable [BorelSpace E]

def generalRegion : Set (ℝ × ℝ) :=
  {z | z.2 < z.1 ∧ z.2 < 1-z.1}

def generalDiamond : Set (ℝ × E) :=
  {p | ‖p.2‖ < p.1 ∧ ‖p.2‖ < 1-p.1}

theorem generalRegion_open :
    IsOpen generalRegion := by
  have h₁ :
      IsOpen {z : ℝ × ℝ | z.2 < z.1} :=
    isOpen_lt continuous_snd continuous_fst
  have h₂ :
      IsOpen {z : ℝ × ℝ | z.2 < 1-z.1} :=
    isOpen_lt continuous_snd
      (continuous_const.sub continuous_fst)
  exact h₁.inter h₂

theorem generalDiamond_preimage :
    cylinderMap (E := E) ⁻¹' generalRegion =
      generalDiamond (E := E) := by
  ext p
  rfl

theorem generalDiamond_measurable :
    MeasurableSet (generalDiamond (E := E)) := by
  rw [← generalDiamond_preimage]
  exact cylinderMap_measurable
    generalRegion_open.measurableSet

theorem generalDiamond_in_cylinder :
    generalDiamond (E := E) ⊆
      (Set.univ : Set ℝ) ×ˢ
        closedBall (0 : E) 1 := by
  intro p hp
  change ‖p.2‖ < p.1 ∧
    ‖p.2‖ < 1-p.1 at hp
  refine ⟨Set.mem_univ _, ?_⟩
  rw [Metric.mem_closedBall, dist_zero_right]
  linarith [hp.1, hp.2]

theorem generalDiamond_pushforward
    (μ : Measure E) [μ.IsAddHaarMeasure]
    (k : ℕ)
    (hdim : Module.finrank ℝ E = k+1) :
    (((volume : Measure ℝ).prod μ).restrict
      (generalDiamond (E := E))).map
        (cylinderMap (E := E)) =
      (μ (closedBall (0 : E) 1) •
        ((volume : Measure ℝ).prod
          (generalRadialLaw k))).restrict
            generalRegion := by
  let ν := (volume : Measure ℝ).prod μ
  let S := (Set.univ : Set ℝ) ×ˢ
    closedBall (0 : E) 1
  let D := generalDiamond (E := E)
  have hsub : D ⊆ S :=
    generalDiamond_in_cylinder
  have hpre :
      cylinderMap (E := E) ⁻¹' generalRegion = D :=
    generalDiamond_preimage
  have hr :
      (ν.restrict S).map (cylinderMap (E := E)) =
        μ (closedBall (0 : E) 1) •
          ((volume : Measure ℝ).prod
            (generalRadialLaw k)) :=
    full_cylinder_density μ k hdim
  have hf := cylinderMap_measurable (E := E)
  change (ν.restrict D).map
    (cylinderMap (E := E)) = _
  calc
    _ = ((ν.restrict S).restrict D).map
          (cylinderMap (E := E)) := by
        rw [Measure.restrict_restrict_of_subset hsub]
    _ = ((ν.restrict S).map
          (cylinderMap (E := E))).restrict
            generalRegion := by
        rw [Measure.restrict_map hf
          generalRegion_open.measurableSet, hpre]
    _ = _ := by rw [hr]

theorem generalDiamond_radial_integral
    (μ : Measure E) [μ.IsAddHaarMeasure]
    (k : ℕ)
    (hdim : Module.finrank ℝ E = k+1)
    (g : ℝ × ℝ → ℝ≥0∞)
    (hg : Measurable g) :
    (∫⁻ p in generalDiamond (E := E),
      g (cylinderMap p)
        ∂((volume : Measure ℝ).prod μ)) =
      μ (closedBall (0 : E) 1) *
        (∫⁻ z in generalRegion, g z
          ∂((volume : Measure ℝ).prod
            (generalRadialLaw k))) := by
  calc
    _ = ∫⁻ z, g z ∂
        ((((volume : Measure ℝ).prod μ).restrict
          (generalDiamond (E := E))).map
            (cylinderMap (E := E))) :=
      (lintegral_map hg
        (cylinderMap_measurable (E := E))).symm
    _ = _ := by
      rw [generalDiamond_pushforward μ k hdim,
        Measure.restrict_smul,
        lintegral_smul_measure, smul_eq_mul]

#print axioms generalRegion_open
#print axioms generalDiamond_preimage
#print axioms generalDiamond_measurable
#print axioms generalDiamond_in_cylinder
#print axioms generalDiamond_pushforward
#print axioms generalDiamond_radial_integral

end
end Chronos.GeneralRadial



namespace Chronos.DimensionMoments

noncomputable section

set_option maxRecDepth 20000
set_option maxHeartbeats 5000000

def R (x : ℝ) : ℝ :=
  Real.Gamma (x + 1) * Real.Gamma (x / 2) /
    (2 * Real.Gamma (3 * x / 2))

def M (x : ℝ) : ℝ :=
  Real.Gamma x * Real.Gamma (x + 1) /
    (3 * Real.Gamma (2 * x))

def rStep (x : ℝ) : ℝ :=
  4 * (x + 1) * (x + 2) /
    (3 * (3 * x + 2) * (3 * x + 4))

def mStep (x : ℝ) : ℝ :=
  (x + 1) / (2 * (2 * x + 1))

theorem gamma_two (x : ℝ) (hx : 0 < x) :
    Real.Gamma (x + 2) =
      (x + 1) * x * Real.Gamma x := by
  rw [show x + 2 = (x + 1) + 1 by ring,
      Real.Gamma_add_one (show x + 1 ≠ 0 by linarith),
      Real.Gamma_add_one (ne_of_gt hx)]
  ring

theorem gamma_three (x : ℝ) (hx : 0 < x) :
    Real.Gamma (x + 3) =
      (x + 2) * (x + 1) * x * Real.Gamma x := by
  rw [show x + 3 = (x + 2) + 1 by ring,
      Real.Gamma_add_one (show x + 2 ≠ 0 by linarith),
      gamma_two x hx]
  ring

theorem R_pos (x : ℝ) (hx : 0 < x) :
    0 < R x := by
  unfold R
  positivity

theorem M_pos (x : ℝ) (hx : 0 < x) :
    0 < M x := by
  unfold M
  positivity

theorem r_recurrence (x : ℝ) (hx : 0 < x) :
    R (x + 2) = R x * rStep x := by
  unfold R rStep
  rw [show x + 2 + 1 = x + 1 + 2 by ring,
      show (x + 2) / 2 = x / 2 + 1 by ring,
      show 3 * (x + 2) / 2 = 3 * x / 2 + 3 by ring]
  rw [gamma_two (x + 1) (by linarith),
      Real.Gamma_add_one (show x / 2 ≠ 0 by linarith),
      gamma_three (3 * x / 2) (by linarith)]
  have hg : Real.Gamma (3 * x / 2) ≠ 0 :=
    ne_of_gt (Real.Gamma_pos_of_pos (by linarith))
  have h0 : x ≠ 0 := ne_of_gt hx
  have h1 : 3 * x / 2 ≠ 0 := by linarith
  have h2 : 3 * x / 2 + 1 ≠ 0 := by linarith
  have h3 : 3 * x / 2 + 2 ≠ 0 := by linarith
  have h4 : 3 * x + 2 ≠ 0 := by linarith
  have h5 : 3 * x + 4 ≠ 0 := by linarith
  field_simp [hg, h0, h1, h2, h3, h4, h5] <;> ring

theorem m_recurrence (x : ℝ) (hx : 0 < x) :
    M (x + 1) = M x * mStep x := by
  unfold M mStep
  rw [show 2 * (x + 1) = 2 * x + 2 by ring,
      gamma_two (2 * x) (by linarith),
      Real.Gamma_add_one (show x + 1 ≠ 0 by linarith),
      Real.Gamma_add_one (ne_of_gt hx)]
  have hg : Real.Gamma (2 * x) ≠ 0 :=
    ne_of_gt (Real.Gamma_pos_of_pos (by linarith))
  have h0 : x ≠ 0 := ne_of_gt hx
  have h1 : 2 * x ≠ 0 := by linarith
  have h2 : 2 * x + 1 ≠ 0 := by linarith
  field_simp [hg, h0, h1, h2] <;> ring

theorem r_two : R 2 = 1 / 2 := by
  norm_num [R, Real.Gamma_ofNat_eq_factorial, Nat.factorial]

theorem r_three : R 3 = 8 / 35 := by
  unfold R
  rw [show (3 : ℝ) + 1 = 4 by norm_num,
      show 3 * (3 : ℝ) / 2 = 3 / 2 + 3 by norm_num,
      gamma_three (3 / 2) (by norm_num)]
  have hfour : Real.Gamma 4 = 6 := by
    norm_num [Real.Gamma_ofNat_eq_factorial, Nat.factorial]
  rw [hfour]
  have hg : Real.Gamma (3 / 2) ≠ 0 :=
    ne_of_gt (Real.Gamma_pos_of_pos (by norm_num))
  field_simp [hg] <;> ring

theorem r_four : R 4 = 1 / 10 := by
  have h := r_recurrence 2 (by norm_num)
  norm_num [rStep, r_two] at h
  exact h

theorem r_five : R 5 = 128 / 3003 := by
  have h := r_recurrence 3 (by norm_num)
  norm_num [rStep, r_three] at h
  exact h

theorem m_three : M 3 = 1 / 30 := by
  norm_num [M, Real.Gamma_ofNat_eq_factorial, Nat.factorial]

theorem m_four : M 4 = 1 / 105 := by
  have h := m_recurrence 3 (by norm_num)
  norm_num [mStep, m_three] at h
  exact h

theorem m_five : M 5 = 1 / 378 := by
  have h := m_recurrence 4 (by norm_num)
  norm_num [mStep, m_four] at h
  exact h

theorem rStep_decreasing (x : ℝ) (hx : 0 ≤ x) :
    rStep (x + 1) ≤ rStep x := by
  unfold rStep
  have hp : 0 < 3 * (3 * x + 2) * (3 * x + 4) := by
    positivity
  have hp' :
      0 < 3 * (3 * (x + 1) + 2) * (3 * (x + 1) + 4) := by
    positivity
  apply (div_le_div_iff₀ hp' hp).2
  have h :
      0 ≤ (x + 2) * (9 * x + 11) :=
    mul_nonneg (by linarith) (by linarith)
  nlinarith only [h]

theorem rStep_lower (x : ℝ) (hx : 0 ≤ x) :
    (4 / 27 : ℝ) ≤ rStep x := by
  unfold rStep
  have hp : 0 < 3 * (3 * x + 2) * (3 * x + 4) := by
    positivity
  apply (le_div_iff₀ hp).2
  nlinarith

theorem mStep_upper (x : ℝ) (hx : 1 ≤ x) :
    mStep x ≤ (1 / 3 : ℝ) := by
  unfold mStep
  have h0 : 0 < x := by linarith
  have hp : 0 < 2 * (2 * x + 1) := by positivity
  apply (div_le_iff₀ hp).2
  linarith

theorem half_ratio_step (x : ℝ) (hx : 0 < x)
    (h : R (x + 1) ≤ R x / 2) :
    R (x + 2 + 1) ≤ R (x + 2) / 2 := by
  have hs := rStep_decreasing x (le_of_lt hx)
  have hspos : 0 ≤ rStep (x + 1) := by
    unfold rStep
    positivity
  have hrpos : 0 ≤ R x / 2 := by
    have hp := R_pos x hx
    linarith
  calc
    R (x + 2 + 1) = R (x + 1) * rStep (x + 1) := by
      rw [show x + 2 + 1 = x + 1 + 2 by ring,
          r_recurrence (x + 1) (by linarith)]
    _ ≤ (R x / 2) * rStep (x + 1) :=
      mul_le_mul_of_nonneg_right h hspos
    _ ≤ (R x / 2) * rStep x :=
      mul_le_mul_of_nonneg_left hs hrpos
    _ = R (x + 2) / 2 := by
      rw [r_recurrence x hx]
      ring

theorem m_small_step (x : ℝ) (hx : 1 ≤ x) :
    M (x + 1) ≤ M x / 3 := by
  have hm := M_pos x (by linarith)
  rw [m_recurrence x (by linarith)]
  have h := mul_le_mul_of_nonneg_left
    (mStep_upper x hx) (le_of_lt hm)
  linarith

theorem moment_step (x : ℝ) (hx : 1 ≤ x)
    (h : M x ≤ (2 / 21 : ℝ) * R x) :
    M (x + 2) ≤ (2 / 21 : ℝ) * R (x + 2) := by
  have h1 := m_small_step x hx
  have h2 := m_small_step (x + 1) (by linarith)
  have hm : M (x + 2) ≤ M x / 9 := by
    rw [show x + 2 = x + 1 + 1 by ring]
    linarith
  have hp := R_pos x (by linarith)
  have hr := mul_le_mul_of_nonneg_left
    (rStep_lower x (by linarith)) (le_of_lt hp)
  rw [← r_recurrence x (by linarith)] at hr
  linarith

theorem two_step_induction {P : ℕ → Prop}
    (h0 : P 0) (h1 : P 1)
    (hs : ∀ n, P n → P (n + 2)) :
    ∀ n, P n := by
  have h : ∀ n : ℕ, P n ∧ P (n + 1) := by
    intro n
    induction n with
    | zero => exact ⟨h0, h1⟩
    | succ n ih => exact ⟨ih.2, hs n ih.1⟩
  intro n
  exact (h n).1

theorem half_ratio_nat (d : ℕ) (hd : 3 ≤ d) :
    R ((d : ℝ) + 1) ≤ R (d : ℝ) / 2 := by
  have h : ∀ n : ℕ,
      R ((n : ℝ) + 3 + 1) ≤ R ((n : ℝ) + 3) / 2 := by
    apply two_step_induction
    · norm_num [r_three, r_four]
    · norm_num [r_four, r_five]
    · intro n hn
      have hs := half_ratio_step ((n : ℝ) + 3)
        (by positivity) hn
      have he : ((↑(n + 2) : ℝ) + 3) =
          (n : ℝ) + 3 + 2 := by
        push_cast
        ring
      rw [he]
      exact hs
  have he : d - 3 + 3 = d := by omega
  have hc : ((↑(d - 3) : ℝ) + 3) = (d : ℝ) := by
    exact_mod_cast he
  simpa only [hc] using h (d - 3)

theorem moment_ratio_nat (d : ℕ) (hd : 4 ≤ d) :
    M (d : ℝ) ≤ (2 / 21 : ℝ) * R (d : ℝ) := by
  have h : ∀ n : ℕ,
      M ((n : ℝ) + 4) ≤ (2 / 21 : ℝ) * R ((n : ℝ) + 4) := by
    apply two_step_induction
    · norm_num [m_four, r_four]
    · norm_num [m_five, r_five]
    · intro n hn
      have hx : (1 : ℝ) ≤ (n : ℝ) + 4 := by
        have hn0 : (0 : ℝ) ≤ (n : ℝ) := by positivity
        linarith
      have hs := moment_step ((n : ℝ) + 4) hx hn
      have he : ((↑(n + 2) : ℝ) + 4) =
          (n : ℝ) + 4 + 2 := by
        push_cast
        ring
      rw [he]
      exact hs
  have he : d - 4 + 4 = d := by omega
  have hc : ((↑(d - 4) : ℝ) + 4) = (d : ℝ) := by
    exact_mod_cast he
  simpa only [hc] using h (d - 4)

#print axioms r_recurrence
#print axioms m_recurrence
#print axioms r_three
#print axioms r_four
#print axioms r_five
#print axioms m_three
#print axioms m_four
#print axioms m_five
#print axioms rStep_decreasing
#print axioms rStep_lower
#print axioms half_ratio_nat
#print axioms moment_ratio_nat

end
end Chronos.DimensionMoments

namespace Chronos.DimensionRadial

noncomputable section

open MeasureTheory

set_option maxRecDepth 20000
set_option maxHeartbeats 5000000

def betaValue (a b : ℝ) : ℝ :=
  Real.Gamma (a + 1) * Real.Gamma (b + 1) /
    Real.Gamma (a + b + 2)

def triangle (a b : ℝ) : ℝ :=
  ∫ v in (0 : ℝ)..1,
    v ^ a * (∫ u in (0 : ℝ)..v, u ^ a * (v - u) ^ b)

theorem inner_scaled (a b v : ℝ)
    (ha : 0 ≤ a) (hb : 0 ≤ b) (hv : 0 < v) :
    (∫ u in (0 : ℝ)..v, u ^ a * (v - u) ^ b) =
      v ^ (a + b + 1) * betaValue a b := by
  let s : ℂ := ((a + 1 : ℝ) : ℂ)
  let t : ℂ := ((b + 1 : ℝ) : ℂ)

  have hA : s - 1 = (a : ℂ) := by
    dsimp [s]
    push_cast <;> ring

  have hB : t - 1 = (b : ℂ) := by
    dsimp [t]
    push_cast <;> ring

  have hAB : s + t = ((a + b + 2 : ℝ) : ℂ) := by
    dsimp [s, t]
    push_cast <;> ring

  have hPow : s + t - 1 = ((a + b + 1 : ℝ) : ℂ) := by
    dsimp [s, t]
    push_cast <;> ring

  have hs : 0 < s.re := by
    change 0 < a + 1
    linarith

  have ht : 0 < t.re := by
    change 0 < b + 1
    linarith

  have hbeta :=
    Complex.Gamma_mul_Gamma_eq_betaIntegral hs ht

  rw [hAB] at hbeta

  have hbeta' :
      (↑(Real.Gamma (a + 1)) : ℂ) *
      (↑(Real.Gamma (b + 1)) : ℂ) =
      (↑(Real.Gamma (a + b + 2)) : ℂ) *
        Complex.betaIntegral s t := by
    simpa only [s, t, Complex.Gamma_ofReal] using hbeta

  have hg : (↑(Real.Gamma (a + b + 2)) : ℂ) ≠ 0 := by
    exact_mod_cast
      (ne_of_gt (Real.Gamma_pos_of_pos
        (show 0 < a + b + 2 by linarith)))

  have hbEq :
      Complex.betaIntegral s t = (betaValue a b : ℂ) := by
    unfold betaValue
    push_cast
    apply (eq_div_iff hg).2
    rw [mul_comm]
    exact hbeta'.symm

  have hCast :
      (∫ u in (0 : ℝ)..v,
        ((u ^ a * (v - u) ^ b : ℝ) : ℂ)) =
      (((∫ u in (0 : ℝ)..v,
        u ^ a * (v - u) ^ b) : ℝ) : ℂ) := by
    exact RCLike.intervalIntegral_ofReal
      (𝕜 := ℂ) (a := (0 : ℝ)) (b := v)
      (μ := MeasureTheory.volume)
      (f := fun u : ℝ => u ^ a * (v - u) ^ b)

  apply Complex.ofReal_injective
  refine hCast.symm.trans ?_

  calc
    (∫ u in (0 : ℝ)..v,
      ((u ^ a * (v - u) ^ b : ℝ) : ℂ)) =
      ∫ u in (0 : ℝ)..v,
        (u : ℂ) ^ (s - 1) *
          ((v : ℂ) - (u : ℂ)) ^ (t - 1) := by
      apply intervalIntegral.integral_congr
      intro u hu
      rw [Set.uIcc_of_le (le_of_lt hv)] at hu
      change ((u ^ a * (v - u) ^ b : ℝ) : ℂ) =
        (u : ℂ) ^ (s - 1) *
          ((v : ℂ) - (u : ℂ)) ^ (t - 1)
      rw [Complex.ofReal_mul,
          Complex.ofReal_cpow hu.1 a,
          Complex.ofReal_cpow
            (sub_nonneg.mpr hu.2) b,
          Complex.ofReal_sub, hA, hB]
    _ = (v : ℂ) ^ (s + t - 1) *
          Complex.betaIntegral s t :=
      Complex.betaIntegral_scaled s t hv
    _ = ((v ^ (a + b + 1) * betaValue a b : ℝ) : ℂ) := by
      rw [hPow, hbEq, Complex.ofReal_mul,
          Complex.ofReal_cpow (le_of_lt hv) (a + b + 1)]

theorem triangle_eval (a b : ℝ) (ha : 0 ≤ a) (hb : 0 ≤ b) :
    triangle a b = betaValue a b / (2 * a + b + 2) := by
  unfold triangle
  calc
    (∫ v in (0 : ℝ)..1,
      v ^ a *
        (∫ u in (0 : ℝ)..v, u ^ a * (v - u) ^ b)) =
      ∫ v in (0 : ℝ)..1,
        v ^ (2 * a + b + 1) * betaValue a b := by
      apply intervalIntegral.integral_congr
      intro v hv
      rw [Set.uIcc_of_le
        (show (0 : ℝ) ≤ 1 by norm_num)] at hv
      change v ^ a *
        (∫ u in (0 : ℝ)..v, u ^ a * (v - u) ^ b) =
          v ^ (2 * a + b + 1) * betaValue a b
      by_cases hz : v = 0
      · subst v
        have hzero : 2 * a + b + 1 ≠ 0 := by linarith
        simp [Real.zero_rpow hzero]
      · have hvpos : 0 < v :=
          lt_of_le_of_ne hv.1 (Ne.symm hz)
        rw [inner_scaled a b v ha hb hvpos,
            ← mul_assoc, ← Real.rpow_add hvpos,
            show a + (a + b + 1) =
              2 * a + b + 1 by ring]
    _ = betaValue a b / (2 * a + b + 2) := by
      rw [intervalIntegral.integral_mul_const,
          integral_rpow (Or.inl (by linarith)),
          Real.one_rpow,
          Real.zero_rpow (by linarith)]
      ring

theorem gamma_sub_step (d : ℝ) (hd : 2 ≤ d) :
    Real.Gamma d = (d - 1) * Real.Gamma (d - 1) := by
  have h := Real.Gamma_add_one
    (show d - 1 ≠ 0 by linarith)
  rw [show d - 1 + 1 = d by ring] at h
  exact h

theorem radial_normalization (d : ℝ) (hd : 2 ≤ d) :
    triangle 0 (d - 2) = 1 / (d * (d - 1)) := by
  rw [triangle_eval 0 (d - 2)
      (by norm_num) (by linarith)]
  unfold betaValue
  simp only [zero_add, zero_mul, Real.Gamma_one, one_mul]
  rw [show d - 2 + 1 = d - 1 by ring,
      show d - 2 + 2 = d by ring,
      gamma_sub_step d hd]
  have hg : Real.Gamma (d - 1) ≠ 0 :=
    ne_of_gt (Real.Gamma_pos_of_pos (by linarith))
  have hd0 : d ≠ 0 := by linarith
  have hdm : d - 1 ≠ 0 := by linarith
  field_simp [hg, hd0, hdm] <;> ring

theorem normalized_first_moment (d : ℝ) (hd : 2 ≤ d) :
    triangle (d / 2) (d - 2) / triangle 0 (d - 2) =
      Chronos.DimensionMoments.R d / 2 := by
  rw [triangle_eval (d / 2) (d - 2)
      (by linarith) (by linarith),
      radial_normalization d hd]
  unfold betaValue Chronos.DimensionMoments.R
  rw [show d / 2 + (d - 2) + 2 = 3 * d / 2 by ring,
      show 2 * (d / 2) + (d - 2) + 2 = 2 * d by ring,
      show d - 2 + 1 = d - 1 by ring,
      Real.Gamma_add_one (show d / 2 ≠ 0 by linarith),
      Real.Gamma_add_one (show d ≠ 0 by linarith),
      gamma_sub_step d hd]
  have hg : Real.Gamma (3 * d / 2) ≠ 0 :=
    ne_of_gt (Real.Gamma_pos_of_pos (by linarith))
  have hd0 : d ≠ 0 := by linarith
  have hdm : d - 1 ≠ 0 := by linarith
  field_simp [hg, hd0, hdm] <;> ring

theorem normalized_second_moment (d : ℝ) (hd : 2 ≤ d) :
    triangle d (d - 2) / triangle 0 (d - 2) =
      Chronos.DimensionMoments.M d := by
  rw [triangle_eval d (d - 2)
      (by linarith) (by linarith),
      radial_normalization d hd]
  unfold betaValue Chronos.DimensionMoments.M
  rw [show d + (d - 2) + 2 = 2 * d by ring,
      show 2 * d + (d - 2) + 2 = 3 * d by ring,
      show d - 2 + 1 = d - 1 by ring,
      gamma_sub_step d hd]
  have hg : Real.Gamma (2 * d) ≠ 0 :=
    ne_of_gt (Real.Gamma_pos_of_pos (by linarith))
  have hd0 : d ≠ 0 := by linarith
  have hdm : d - 1 ≠ 0 := by linarith
  field_simp [hg, hd0, hdm] <;> ring

#print axioms inner_scaled
#print axioms triangle_eval
#print axioms gamma_sub_step
#print axioms radial_normalization
#print axioms normalized_first_moment
#print axioms normalized_second_moment

end
end Chronos.DimensionRadial

open MeasureTheory Set
open scoped ENNReal Interval

namespace Chronos.GeneralTriangle

open Chronos.NullCoordinates
  (Plane triangle triangle_measurable)

open Chronos.DimensionRadial
  (betaValue inner_scaled)

noncomputable section

def weight (a b : ℝ) (p : Plane) : ℝ≥0∞ :=
  ENNReal.ofReal
    (p.2^a * (p.1^a * (p.2-p.1)^b))

def outer (a b y : ℝ) : ℝ :=
  y^a * (y^(a+b+1) * betaValue a b)

theorem weight_measurable
    (a b : ℝ)
    (ha : 0 ≤ a)
    (hb : 0 ≤ b) :
    Measurable (weight a b) := by
  have h1 : Continuous
      (fun p : Plane => p.1^a) :=
    continuous_fst.rpow_const
      (fun _ => Or.inr ha)

  have h2 : Continuous
      (fun p : Plane => p.2^a) :=
    continuous_snd.rpow_const
      (fun _ => Or.inr ha)

  have h3 : Continuous
      (fun p : Plane => (p.2-p.1)^b) :=
    (continuous_snd.sub continuous_fst).rpow_const
      (fun _ => Or.inr hb)

  unfold weight
  apply Measurable.ennreal_ofReal
  exact (h2.mul (h1.mul h3)).measurable

theorem inner_lintegral
    (a b y : ℝ)
    (ha : 0 ≤ a)
    (hb : 0 ≤ b)
    (hy : 0 < y) :
    (∫⁻ x in Ioo 0 y,
      weight a b (x,y) ∂volume) =
      ENNReal.ofReal (outer a b y) := by

  have h1 : Continuous
      (fun x : ℝ => x^a) :=
    Real.continuous_rpow_const ha

  have h2 : Continuous
      (fun x : ℝ => (y-x)^b) :=
    (continuous_const.sub continuous_id).rpow_const
      (fun _ => Or.inr hb)

  have hi : IntervalIntegrable
      (fun x : ℝ =>
        y^a * (x^a * (y-x)^b))
      volume 0 y :=
    (continuous_const.mul
      (h1.mul h2)).intervalIntegrable _ _

  have hn :
      0 ≤ᵐ[volume.restrict (Ioc 0 y)]
        (fun x : ℝ =>
          y^a * (x^a * (y-x)^b)) := by
    filter_upwards
      [ae_restrict_mem (μ := volume)
        measurableSet_Ioc] with x hx

    exact mul_nonneg
      (Real.rpow_nonneg hy.le _)
      (mul_nonneg
        (Real.rpow_nonneg hx.1.le _)
        (Real.rpow_nonneg
          (sub_nonneg.mpr hx.2) _))

  rw [restrict_Ioo_eq_restrict_Ioc]

  change
    (∫⁻ x in Ioc 0 y,
      ENNReal.ofReal
        (y^a * (x^a * (y-x)^b))
          ∂volume) = _

  rw [← ofReal_integral_eq_lintegral_ofReal
        hi.1 hn,
      ← intervalIntegral.integral_of_le hy.le,
      intervalIntegral.integral_const_mul,
      inner_scaled a b y ha hb hy,
      outer]

theorem triangle_lintegral
    (a b : ℝ)
    (ha : 0 ≤ a)
    (hb : 0 ≤ b) :
    (∫⁻ p in triangle,
      weight a b p ∂volume) =
      ENNReal.ofReal
        (Chronos.DimensionRadial.triangle a b) := by

  have hf := weight_measurable a b ha hb

  have he :
      (∫⁻ p in triangle,
        weight a b p ∂volume) =
        ∫⁻ y in Ioo (0:ℝ) 1,
          ENNReal.ofReal
            (outer a b y) ∂volume := by

    rw [← lintegral_indicator
          triangle_measurable,
        Measure.volume_eq_prod,
        lintegral_prod_symm _
          (hf.indicator
            triangle_measurable).aemeasurable,
        ← lintegral_indicator measurableSet_Ioo]

    apply lintegral_congr
    intro y

    by_cases hy : y ∈ Ioo (0:ℝ) 1

    · rw [Set.indicator_of_mem hy,
          ← inner_lintegral a b y ha hb hy.1,
          ← lintegral_indicator measurableSet_Ioo]

      apply lintegral_congr
      intro x

      have hm :
          (x,y) ∈ triangle ↔
            x ∈ Ioo 0 y := by
        change
          (0 < x ∧ x < y ∧ y < 1) ↔
          (0 < x ∧ x < y)

        exact ⟨
          fun h => ⟨h.1,h.2.1⟩,
          fun h => ⟨h.1,h.2,hy.2⟩⟩

      by_cases hx : x ∈ Ioo 0 y

      · rw [Set.indicator_of_mem (hm.mpr hx),
            Set.indicator_of_mem hx]

      · rw [Set.indicator_of_notMem
              (fun h => hx (hm.mp h)),
            Set.indicator_of_notMem hx]

    · rw [Set.indicator_of_notMem hy]

      have hn (x : ℝ) :
          (x,y) ∉ triangle := by
        intro h

        change
          0 < x ∧ x < y ∧ y < 1 at h

        exact hy
          ⟨lt_trans h.1 h.2.1,h.2.2⟩

      simp only [Set.indicator_of_notMem (hn _),
        lintegral_zero]

  have hExp : 0 ≤ a+b+1 := by
    linarith

  have hbeta : 0 ≤ betaValue a b := by
    unfold betaValue

    exact div_nonneg
      (mul_nonneg
        (Real.Gamma_pos_of_pos
          (show 0 < a+1 by linarith)).le
        (Real.Gamma_pos_of_pos
          (show 0 < b+1 by linarith)).le)
      (Real.Gamma_pos_of_pos
        (show 0 < a+b+2 by linarith)).le

  have hc : Continuous (outer a b) := by
    unfold outer

    exact (Real.continuous_rpow_const ha).mul
      ((Real.continuous_rpow_const hExp).mul
        continuous_const)

  have hi :
      IntervalIntegrable
        (outer a b) volume 0 1 :=
    hc.intervalIntegrable _ _

  have hn :
      0 ≤ᵐ[volume.restrict (Ioc (0:ℝ) 1)]
        outer a b := by

    filter_upwards
      [ae_restrict_mem (μ := volume)
        measurableSet_Ioc] with y hy

    unfold outer

    exact mul_nonneg
      (Real.rpow_nonneg hy.1.le _)
      (mul_nonneg
        (Real.rpow_nonneg hy.1.le _)
        hbeta)

  rw [he,restrict_Ioo_eq_restrict_Ioc,
      ← ofReal_integral_eq_lintegral_ofReal
        hi.1 hn,
      ← intervalIntegral.integral_of_le
        zero_le_one]

  congr 1

  unfold Chronos.DimensionRadial.triangle

  apply intervalIntegral.integral_congr

  intro y hy

  rw [Set.uIcc_of_le zero_le_one] at hy

  unfold outer

  by_cases hy0 : y = 0

  · subst y

    have hne : a+b+1 ≠ 0 := by
      linarith

    simp [Real.zero_rpow hne]

  · exact congrArg (fun z : ℝ => y^a * z)
      (inner_scaled a b y ha hb
        (lt_of_le_of_ne hy.1
          (Ne.symm hy0))).symm

#print axioms weight_measurable
#print axioms inner_lintegral
#print axioms triangle_lintegral

end

end Chronos.GeneralTriangle

open MeasureTheory Set
open scoped ENNReal Interval

namespace Chronos.GeneralWeightedRadial

open Chronos.GeneralRadial
  (generalDensity generalRadialLaw
    generalRegion generalRegion_open)

open Chronos.NullCoordinates
  (Plane sourceRegion nullMap
    nullMap_measurable null_preimage
    null_change_of_variables
    null_proper_time_square triangle_measurable)

open Chronos.GeneralTriangle
  (weight weight_measurable triangle_lintegral)

noncomputable section

def radialWeight (a : ℝ) (p : Plane) : ℝ≥0∞ :=
  ENNReal.ofReal
    (((1-p.1)^2-p.2^2)^a)

def radialFactor (k : ℕ) : ℝ :=
  ((k : ℝ)+1)/(2:ℝ)^k

theorem radialWeight_measurable
    (a : ℝ)
    (ha : 0 ≤ a) :
    Measurable (radialWeight a) := by

  have hc : Continuous
      (fun p : Plane =>
        (1-p.1)^2-p.2^2) := by
    fun_prop

  unfold radialWeight

  apply Measurable.ennreal_ofReal

  exact (hc.rpow_const
    (fun _ => Or.inr ha)).measurable

theorem radialLaw_weighted
    (k : ℕ)
    (a : ℝ)
    (ha : 0 ≤ a) :
    (∫⁻ p in generalRegion,
      radialWeight a p
        ∂((volume : Measure ℝ).prod
          (generalRadialLaw k))) =
      ENNReal.ofReal
        (radialFactor k *
          ((1/2:ℝ) *
            Chronos.DimensionRadial.triangle
              a (k:ℝ))) := by

  have hk : (0:ℝ) ≤ (k:ℝ) := by
    positivity

  have hf0 : 0 ≤ radialFactor k := by
    unfold radialFactor
    positivity

  have hd : Measurable (generalDensity k) := by
    unfold generalDensity
    apply Measurable.ennreal_ofReal
    fun_prop

  have hp :
      (volume : Measure ℝ).prod
        (volume.restrict (Ioc (0:ℝ) 1)) =
      (volume : Measure Plane).restrict
        ((Set.univ : Set ℝ) ×ˢ
          Ioc (0:ℝ) 1) := by

    rw [Measure.volume_eq_prod]

    simpa only [Measure.restrict_univ] using
      (Measure.prod_restrict
        (μ := (volume : Measure ℝ))
        (ν := (volume : Measure ℝ))
        Set.univ (Ioc (0:ℝ) 1))

  rw [generalRadialLaw,
      prod_withDensity_right hd,
      hp,
      restrict_withDensity
        generalRegion_open.measurableSet,
      Measure.restrict_restrict
        generalRegion_open.measurableSet]

  have hweighted :
      (∫⁻ p : Plane, radialWeight a p
        ∂((volume.restrict
          (generalRegion ∩
            ((Set.univ : Set ℝ) ×ˢ
              Ioc (0:ℝ) 1))).withDensity
                (fun z : Plane =>
                  generalDensity k z.2))) =
        ∫⁻ p : Plane,
          generalDensity k p.2 *
            radialWeight a p
          ∂(volume.restrict
            (generalRegion ∩
              ((Set.univ : Set ℝ) ×ˢ
                Ioc (0:ℝ) 1))) := by

    exact lintegral_withDensity_eq_lintegral_mul
      _
      (show Measurable
        (fun z : Plane =>
          generalDensity k z.2)
        from hd.comp measurable_snd)
      (radialWeight_measurable a ha)

  rw [hweighted]

  change
    (∫⁻ p in sourceRegion,
      generalDensity k p.2 *
        radialWeight a p ∂volume) = _

  have hs : MeasurableSet sourceRegion := by
    rw [← null_preimage]

    exact nullMap_measurable
      triangle_measurable

  have he :
      (∫⁻ p in sourceRegion,
        generalDensity k p.2 *
          radialWeight a p ∂volume) =
        ∫⁻ p in sourceRegion,
          ENNReal.ofReal (radialFactor k) *
            weight a (k:ℝ) (nullMap p)
              ∂volume := by

    apply lintegral_congr_ae

    filter_upwards
      [ae_restrict_mem
        (μ := (volume : Measure Plane)) hs]
      with p hp

    have htriangle :
        nullMap p ∈
          Chronos.NullCoordinates.triangle := by
      change p ∈ nullMap ⁻¹'
        Chronos.NullCoordinates.triangle
      rw [null_preimage]
      exact hp

    change
      0 < (nullMap p).1 ∧
      (nullMap p).1 < (nullMap p).2 ∧
      (nullMap p).2 < 1 at htriangle

    have hu : 0 ≤ (nullMap p).1 :=
      htriangle.1.le

    have hv : 0 ≤ (nullMap p).2 :=
      (lt_trans htriangle.1
        htriangle.2.1).le

    have hgap :
        (nullMap p).2-(nullMap p).1 =
          2*p.2 := by

      change
        (1-p.1+p.2) -
          (1-p.1-p.2) = 2*p.2

      ring

    have hr : 0 ≤ p.2 := by
      linarith [htriangle.2.1,hgap]

    have hden :
        0 ≤ ((k:ℝ)+1)*p.2^k := by
      positivity

    have hradial :
        ((k:ℝ)+1)*p.2^k =
        radialFactor k *
          ((nullMap p).2-(nullMap p).1)^(k:ℝ) := by

      rw [Real.rpow_natCast,hgap,mul_pow]

      unfold radialFactor

      have hne : (2:ℝ)^k ≠ 0 :=
        pow_ne_zero _ (by norm_num)

      field_simp [hne] <;> ring

    unfold generalDensity radialWeight weight

    rw [← ENNReal.ofReal_mul hden,
        null_proper_time_square,
        Real.mul_rpow hu hv,
        hradial,
        ← ENNReal.ofReal_mul hf0]

    congr 1 <;> ring

  have hm : Measurable
      (fun p : Plane =>
        weight a (k:ℝ) (nullMap p)) :=
    (weight_measurable a (k:ℝ) ha hk).comp
      nullMap_measurable

  have hmul :
      (∫⁻ p in sourceRegion,
        ENNReal.ofReal (radialFactor k) *
          weight a (k:ℝ) (nullMap p)
            ∂volume) =
        ENNReal.ofReal (radialFactor k) *
          (∫⁻ p in sourceRegion,
            weight a (k:ℝ) (nullMap p)
              ∂volume) :=
    lintegral_const_mul
      (ENNReal.ofReal (radialFactor k)) hm

  rw [he,hmul,
      null_change_of_variables
        (weight a (k:ℝ))
        (weight_measurable a (k:ℝ) ha hk),
      triangle_lintegral a (k:ℝ) ha hk,
      ← ENNReal.ofReal_mul
        (by norm_num : (0:ℝ) ≤ 1/2),
      ← ENNReal.ofReal_mul hf0]

#print axioms radialWeight_measurable
#print axioms radialLaw_weighted

end

end Chronos.GeneralWeightedRadial


open MeasureTheory Set
open scoped ENNReal Interval

namespace Chronos.GeneralRadialHaar

noncomputable section

def density (n : ℕ) (r : ℝ) : ℝ≥0∞ :=
  ENNReal.ofReal (((n : ℝ) + 1) * r ^ n)

theorem density_interval
    (n : ℕ) (b : ℝ) (hb : 0 ≤ b) :
    (∫⁻ r in Ioc 0 b, density n r ∂volume) =
      ENNReal.ofReal (b ^ (n + 1)) := by
  have hi : IntervalIntegrable
      (fun r : ℝ => ((n : ℝ) + 1) * r ^ n)
      volume 0 b :=
    (show Continuous
      (fun r : ℝ => ((n : ℝ) + 1) * r ^ n) by
        fun_prop).intervalIntegrable _ _

  have hn :
      0 ≤ᵐ[volume.restrict (Ioc 0 b)]
        (fun r : ℝ => ((n : ℝ) + 1) * r ^ n) := by
    filter_upwards
      [ae_restrict_mem (μ := volume) measurableSet_Ioc]
      with r hr
    have hr0 : 0 ≤ r := hr.1.le
    positivity

  unfold density
  rw [← ofReal_integral_eq_lintegral_ofReal hi.1 hn]
  rw [← intervalIntegral.integral_of_le hb]

  have he :
      (∫ r in (0 : ℝ)..b,
        ((n : ℝ) + 1) * r ^ n) =
        b ^ (n + 1) := by
    rw [intervalIntegral.integral_const_mul,
        integral_pow]
    have hpow : (0 : ℝ) ^ (n + 1) = 0 :=
      zero_pow (by omega)
    rw [hpow, sub_zero]
    have hn1 : (n : ℝ) + 1 ≠ 0 := by positivity
    push_cast <;> field_simp [hn1] <;> ring

  rw [he]

section Spatial

variable {E : Type*}

variable [NormedAddCommGroup E]
variable [NormedSpace ℝ E]
variable [FiniteDimensional ℝ E]
variable [ProperSpace E]
variable [MeasurableSpace E]
variable [BorelSpace E]

theorem radial_pushforward
    (μ : Measure E)
    [μ.IsAddHaarMeasure]
    (n : ℕ)
    (hdim : Module.finrank ℝ E = n + 1) :
    (μ.restrict
      (Metric.closedBall (0 : E) 1)).map
        (fun x => ‖x‖) =
      μ (Metric.closedBall (0 : E) 1) •
        ((volume.restrict (Ioc (0 : ℝ) 1)).withDensity
          (density n)) := by

  have hn : Measurable
      (fun x : E => ‖x‖) :=
    continuous_norm.measurable

  letI : IsFiniteMeasure
      (μ.restrict (Metric.closedBall (0 : E) 1)) :=
    isFiniteMeasure_restrict.mpr
      (isCompact_closedBall
        (0 : E) 1).measure_lt_top.ne

  letI : IsFiniteMeasure
      ((μ.restrict
        (Metric.closedBall (0 : E) 1)).map
          (fun x => ‖x‖)) :=
    Measure.isFiniteMeasure_map _ _

  apply Measure.ext_of_Iic
  intro r

  rw [Measure.map_apply hn measurableSet_Iic,
    Measure.restrict_apply
      (hn measurableSet_Iic),
    Measure.smul_apply,
    smul_eq_mul,
    withDensity_apply _ measurableSet_Iic,
    Measure.restrict_restrict measurableSet_Iic]

  by_cases hr : 0 ≤ r

  · let b := min r 1

    have hb : 0 ≤ b :=
      le_min hr zero_le_one

    have hleft :
        (fun x : E => ‖x‖) ⁻¹' Iic r ∩
          Metric.closedBall (0 : E) 1 =
        Metric.closedBall (0 : E) b := by
      ext x
      simp only [mem_inter_iff,
        mem_preimage, mem_Iic,
        Metric.mem_closedBall,
        dist_zero_right, b, le_min_iff]

    have hright :
        Iic r ∩ Ioc (0 : ℝ) 1 =
          Ioc 0 b := by
      ext x
      simp only [mem_inter_iff,
        mem_Iic, mem_Ioc, b, le_min_iff]
      tauto

    simp only [hleft, hright,
      density_interval n b hb,
      Measure.addHaar_closedBall' μ (0 : E) hb,
      hdim, mul_comm]

  · have hleft :
        (fun x : E => ‖x‖) ⁻¹' Iic r ∩
          Metric.closedBall (0 : E) 1 =
        ∅ := by
      ext x
      simp only [mem_inter_iff,
        mem_preimage, mem_Iic,
        mem_empty_iff_false]
      constructor
      · intro hx
        exact hr
          (le_trans (norm_nonneg x) hx.1)
      · intro h
        exact h.elim

    have hright :
        Iic r ∩ Ioc (0 : ℝ) 1 = ∅ := by
      ext x
      simp only [mem_inter_iff,
        mem_Iic, mem_Ioc,
        mem_empty_iff_false]
      constructor
      · intro hx
        exact hr (le_trans hx.2.1.le hx.1)
      · intro h
        exact h.elim

    rw [hleft, hright]
    simp

end Spatial

theorem density_three (r : ℝ) :
    density 2 r = ENNReal.ofReal (3 * r ^ 2) := by
  norm_num [density]

theorem sqrt_power_rpow
    (z : ℝ) (hz : 0 ≤ z) (d : ℕ) :
    (Real.sqrt z) ^ d = z ^ ((d : ℝ) / 2) := by
  calc
    (Real.sqrt z) ^ d =
        (z ^ (1 / 2 : ℝ)) ^ d := by
      rw [Real.sqrt_eq_rpow]
    _ = (z ^ (1 / 2 : ℝ)) ^ (d : ℝ) :=
      (Real.rpow_natCast _ d).symm
    _ = z ^ ((1 / 2 : ℝ) * (d : ℝ)) :=
      (Real.rpow_mul hz _ _).symm
    _ = z ^ ((d : ℝ) / 2) := by
      congr 1 <;> ring

#print axioms density_interval
#print axioms radial_pushforward
#print axioms density_three
#print axioms sqrt_power_rpow

end
end Chronos.GeneralRadialHaar

open MeasureTheory Set
open scoped ENNReal

namespace Chronos.GeneralPhysicalVolume

open Chronos.MinkowskiDiamond

noncomputable section

variable {E : Type*}
variable [NormedAddCommGroup E]
variable [InnerProductSpace ℝ E]
variable [FiniteDimensional ℝ E]
variable [ProperSpace E]
variable [MeasurableSpace E]
variable [BorelSpace E]

def unitTip : ℝ × E := (1, 0)

theorem future_volume_ratio
    (μ : Measure E)
    [μ.IsAddHaarMeasure]
    (n : ℕ)
    (hdim : Module.finrank ℝ E = n + 1)
    (p : ℝ × E)
    (hp : p ∈ diamond (0 : ℝ × E) unitTip) :
    ((volume : Measure ℝ).prod μ)
      (diamond p unitTip) =
    ENNReal.ofReal
      (((1-p.1)^2-‖p.2‖^2) ^
        (((n+2 : ℕ) : ℝ) / 2)) *
    ((volume : Measure ℝ).prod μ)
      (diamond (0 : ℝ × E) unitTip) := by

  let ν := (volume : Measure ℝ).prod μ

  letI : ν.IsAddHaarMeasure := by
    change ((volume : Measure ℝ).prod μ).IsAddHaarMeasure
    infer_instance

  change precedes 0 p ∧
    precedes p unitTip at hp

  have ht : ‖p.2‖ < 1-p.1 := by
    simpa [precedes, unitTip] using hp.2

  have htime : 0 < 1-p.1 :=
    lt_of_le_of_lt (norm_nonneg _) ht

  have hsq :
      0 ≤ (1-p.1)^2-‖p.2‖^2 := by
    nlinarith [mul_nonneg
      (sub_nonneg.mpr ht.le)
      (add_nonneg htime.le (norm_nonneg p.2))]

  have hdimall :
      Module.finrank ℝ (ℝ × E) = n + 2 := by
    simp [Module.finrank_prod, hdim] <;> omega

  have hpow :
      Real.sqrt ((1-p.1)^2-‖p.2‖^2) ^ (n+2) =
      ((1-p.1)^2-‖p.2‖^2) ^
        (((n+2 : ℕ) : ℝ) / 2) :=
    Chronos.GeneralRadialHaar.sqrt_power_rpow
      _ hsq (n+2)

  have hv :=
    Chronos.MinkowskiVolume.diamond_volume_scaling
      ν p unitTip hp.2

  simpa only [unitTip, zero_sub, norm_neg,
    hdimall, hpow] using hv

#print axioms future_volume_ratio

end

end Chronos.GeneralPhysicalVolume

open MeasureTheory Set
open scoped ENNReal

namespace Chronos.GeneralPhysicalVolume

open Chronos.MinkowskiDiamond
open Chronos.MinkowskiProbability (uniform diamond_volume_bounds)
open Chronos.FutureMoments (futureSet futureSet_open future_inter_diamond)

noncomputable section

variable {E : Type*}
variable [NormedAddCommGroup E]
variable [InnerProductSpace ℝ E]
variable [FiniteDimensional ℝ E]
variable [ProperSpace E]
variable [MeasurableSpace E]
variable [BorelSpace E]

def futureMass
    (μ : Measure E) (p : ℝ × E) : ℝ≥0∞ :=
  uniform
    ((volume : Measure ℝ).prod μ)
    (0 : ℝ × E) unitTip
    (futureSet p)

theorem future_mass_rpow
    (μ : Measure E)
    [μ.IsAddHaarMeasure]
    (n : ℕ)
    (hdim : Module.finrank ℝ E = n + 1)
    (p : ℝ × E)
    (hp : p ∈ diamond (0 : ℝ × E) unitTip) :
    futureMass μ p =
      ENNReal.ofReal
        (((1-p.1)^2-‖p.2‖^2) ^
          (((n+2 : ℕ) : ℝ) / 2)) := by

  let ν := (volume : Measure ℝ).prod μ
  let D := diamond (0 : ℝ × E) unitTip

  letI : ν.IsAddHaarMeasure := by
    change ((volume : Measure ℝ).prod
      μ).IsAddHaarMeasure
    infer_instance

  have hab :
      precedes (0 : ℝ × E) unitTip := by
    norm_num [precedes, unitTip]

  have hD :
      0 < ν D ∧ ν D < ∞ :=
    diamond_volume_bounds ν 0 unitTip hab

  have hv :=
    future_volume_ratio μ n hdim p hp

  have hF :
      futureSet p ∩
        diamond (0 : ℝ × E) unitTip =
      diamond p unitTip := by
    exact future_inter_diamond hp

  unfold futureMass uniform
    Chronos.GeometricTransport.normalized

  rw [Measure.smul_apply, smul_eq_mul,
    Measure.restrict_apply_univ,
    Measure.restrict_apply
      (futureSet_open p).measurableSet,
    hF, hv]

  calc
    _ = (ν D)⁻¹ *
        (ν D * ENNReal.ofReal
          (((1-p.1)^2-‖p.2‖^2) ^
            (((n+2 : ℕ) : ℝ) / 2))) := by
      dsimp only [ν, D]
      ac_rfl
    _ = _ :=
      ENNReal.inv_mul_cancel_left
        hD.1.ne' hD.2.ne

#print axioms future_mass_rpow

end

end Chronos.GeneralPhysicalVolume

open MeasureTheory Set
open scoped ENNReal

namespace Chronos.GeneralNormalizedPhysical

open Chronos.MinkowskiDiamond

open Chronos.MinkowskiProbability
  (uniform diamond_volume_bounds)

open Chronos.GeneralPhysicalVolume
  (unitTip)

open Chronos.GeneralRadial
  (generalDiamond generalRegion cylinderMap
    generalDiamond_radial_integral)

open Chronos.GeneralWeightedRadial
  (radialWeight radialWeight_measurable
    radialFactor radialLaw_weighted)

open Chronos.DimensionRadial
  (triangle radial_normalization)

noncomputable section

variable {E : Type*}
variable [NormedAddCommGroup E]
variable [InnerProductSpace ℝ E]
variable [FiniteDimensional ℝ E]
variable [ProperSpace E]
variable [MeasurableSpace E]
variable [BorelSpace E]

def coefficient (k : ℕ) : ℝ :=
  radialFactor k * (1/2:ℝ)

theorem diamond_eq_general :
    diamond (0:ℝ × E) unitTip =
      generalDiamond (E := E) := by
  ext p
  simp [diamond,precedes,unitTip,
    generalDiamond,norm_neg]

theorem raw_moment
    (μ : Measure E)
    [μ.IsAddHaarMeasure]
    (k : ℕ)
    (hdim : Module.finrank ℝ E = k+1)
    (a : ℝ)
    (ha : 0 ≤ a) :
    (∫⁻ p in diamond (0:ℝ × E) unitTip,
      ENNReal.ofReal
        (((1-p.1)^2-‖p.2‖^2)^a)
        ∂((volume : Measure ℝ).prod μ)) =
      μ (Metric.closedBall (0:E) 1) *
        ENNReal.ofReal
          (coefficient k *
            triangle a (k:ℝ)) := by

  rw [diamond_eq_general]

  change
    (∫⁻ p in generalDiamond (E := E),
      radialWeight a (cylinderMap p)
        ∂((volume : Measure ℝ).prod μ)) = _

  rw [generalDiamond_radial_integral
        μ k hdim (radialWeight a)
          (radialWeight_measurable a ha),
      radialLaw_weighted k a ha] <;>
    simp only [coefficient,mul_assoc]

theorem diamond_mass
    (μ : Measure E)
    [μ.IsAddHaarMeasure]
    (k : ℕ)
    (hdim : Module.finrank ℝ E = k+1) :
    ((volume : Measure ℝ).prod μ)
      (diamond (0:ℝ × E) unitTip) =
      μ (Metric.closedBall (0:E) 1) *
        ENNReal.ofReal
          (coefficient k *
            triangle 0 (k:ℝ)) := by

  simpa [Real.rpow_zero] using
    raw_moment μ k hdim 0 (by norm_num)

theorem normalized_raw_moment
    (μ : Measure E)
    [μ.IsAddHaarMeasure]
    (k : ℕ)
    (hdim : Module.finrank ℝ E = k+1)
    (a : ℝ)
    (ha : 0 ≤ a) :
    (∫⁻ p,
      ENNReal.ofReal
        (((1-p.1)^2-‖p.2‖^2)^a)
        ∂uniform
          ((volume : Measure ℝ).prod μ)
          (0:ℝ × E) unitTip) =
      ENNReal.ofReal
        (triangle a (k:ℝ) /
          triangle 0 (k:ℝ)) := by

  let ν := (volume : Measure ℝ).prod μ
  let D := diamond (0:ℝ × E) unitTip

  letI : ν.IsAddHaarMeasure := by
    change ((volume : Measure ℝ).prod
      μ).IsAddHaarMeasure
    infer_instance

  have hab :
      precedes (0:ℝ × E) unitTip := by
    norm_num [precedes,unitTip]

  have hD :
      0 < ν D ∧ ν D < ∞ :=
    diamond_volume_bounds ν 0 unitTip hab

  have hk : (0:ℝ) ≤ (k:ℝ) := by
    positivity

  have hd : (2:ℝ) ≤ (k:ℝ)+2 := by
    linarith

  have hT : 0 < triangle 0 (k:ℝ) := by

    have hN :=
      radial_normalization ((k:ℝ)+2) hd

    have he :
        (k:ℝ)+2-2 = (k:ℝ) := by
      ring

    rw [he] at hN
    rw [hN]

    exact div_pos zero_lt_one
      (mul_pos (by linarith) (by linarith))

  have hcoef : 0 ≤ coefficient k := by
    unfold coefficient radialFactor
    positivity

  have hsplit :
      ENNReal.ofReal
        (coefficient k *
          triangle a (k:ℝ)) =
      ENNReal.ofReal
        (coefficient k *
          triangle 0 (k:ℝ)) *
      ENNReal.ofReal
        (triangle a (k:ℝ) /
          triangle 0 (k:ℝ)) := by

    rw [← ENNReal.ofReal_mul
      (mul_nonneg hcoef hT.le)]

    congr 1

    field_simp [hT.ne'] <;> ring

  have hraw :
      (∫⁻ p in D,
        ENNReal.ofReal
          (((1-p.1)^2-‖p.2‖^2)^a)
          ∂ν) =
        ν D *
          ENNReal.ofReal
            (triangle a (k:ℝ) /
              triangle 0 (k:ℝ)) := by

    dsimp only [ν,D]

    rw [raw_moment μ k hdim a ha,
        hsplit,
        diamond_mass μ k hdim] <;>
      ac_rfl

  unfold uniform
    Chronos.GeometricTransport.normalized

  rw [lintegral_smul_measure,
      smul_eq_mul,
      Measure.restrict_apply_univ,
      hraw]

  exact ENNReal.inv_mul_cancel_left
    hD.1.ne' hD.2.ne

#print axioms diamond_eq_general
#print axioms raw_moment
#print axioms diamond_mass
#print axioms normalized_raw_moment

end

end Chronos.GeneralNormalizedPhysical

open MeasureTheory Set
open scoped ENNReal

namespace Chronos.PhysicalFutureMoments

open Chronos.MinkowskiDiamond

open Chronos.MinkowskiProbability
  (uniform)

open Chronos.GeneralPhysicalVolume
  (unitTip futureMass future_mass_rpow)

open Chronos.GeneralNormalizedPhysical
  (normalized_raw_moment)

open Chronos.DimensionRadial
  (triangle normalized_first_moment
    normalized_second_moment)

open Chronos.DimensionMoments (R M)

noncomputable section

variable {E : Type*}
variable [NormedAddCommGroup E]
variable [InnerProductSpace ℝ E]
variable [FiniteDimensional ℝ E]
variable [ProperSpace E]
variable [MeasurableSpace E]
variable [BorelSpace E]

theorem future_power_moment
    (μ : Measure E)
    [μ.IsAddHaarMeasure]
    (k : ℕ)
    (hdim : Module.finrank ℝ E = k+1)
    (q : ℕ) :
    (∫⁻ p, (futureMass μ p)^q
      ∂uniform
        ((volume : Measure ℝ).prod μ)
        (0:ℝ × E) unitTip) =
      ENNReal.ofReal
        (triangle
          ((((k+2:ℕ):ℝ)/2)*(q:ℝ))
          (k:ℝ) /
          triangle 0 (k:ℝ)) := by

  let a : ℝ :=
    (((k+2:ℕ):ℝ)/2)*(q:ℝ)

  have ha : 0 ≤ a := by
    dsimp [a]
    positivity

  have he :
      (∫⁻ p, (futureMass μ p)^q
        ∂uniform
          ((volume : Measure ℝ).prod μ)
          (0:ℝ × E) unitTip) =
      (∫⁻ p,
        ENNReal.ofReal
          (((1-p.1)^2-‖p.2‖^2)^a)
        ∂uniform
          ((volume : Measure ℝ).prod μ)
          (0:ℝ × E) unitTip) := by

    unfold uniform
      Chronos.GeometricTransport.normalized

    simp only [lintegral_smul_measure,
      smul_eq_mul]

    congr 1

    apply lintegral_congr_ae

    filter_upwards
      [ae_restrict_mem
        (μ := ((volume : Measure ℝ).prod μ))
        (diamond_open
          (0:ℝ × E) unitTip).measurableSet]
      with p hp

    let z : ℝ :=
      (1-p.1)^2-‖p.2‖^2

    let e : ℝ :=
      (((k+2:ℕ):ℝ)/2)

    have hp' :
        precedes 0 p ∧
          precedes p unitTip := hp

    have ht :
        ‖p.2‖ < 1-p.1 := by
      simpa [precedes,unitTip] using hp'.2

    have htime : 0 < 1-p.1 :=
      lt_of_le_of_lt (norm_nonneg _) ht

    have hz : 0 ≤ z := by
      dsimp [z]

      nlinarith [
        mul_nonneg
          (sub_nonneg.mpr ht.le)
          (add_nonneg htime.le
            (norm_nonneg p.2))]

    have hpw :
        futureMass μ p =
          ENNReal.ofReal (z^e) :=
      future_mass_rpow μ k hdim p hp

    change
      (futureMass μ p)^q =
        ENNReal.ofReal (z^a)

    rw [hpw,
        ← ENNReal.ofReal_pow
          (Real.rpow_nonneg hz e) q,
        ← Real.rpow_natCast (z^e) q,
        ← Real.rpow_mul hz] <;> rfl

  exact he.trans
    (normalized_raw_moment μ k hdim a ha)

theorem future_first_moment
    (μ : Measure E)
    [μ.IsAddHaarMeasure]
    (k : ℕ)
    (hdim : Module.finrank ℝ E = k+1) :
    (∫⁻ p, futureMass μ p
      ∂uniform
        ((volume : Measure ℝ).prod μ)
        (0:ℝ × E) unitTip) =
      ENNReal.ofReal
        (R ((k+2:ℕ):ℝ)/2) := by

  have hd :
      (2:ℝ) ≤ ((k+2:ℕ):ℝ) := by
    exact_mod_cast (show 2 ≤ k+2 by omega)

  have hb :
      ((k+2:ℕ):ℝ)-2 = (k:ℝ) := by
    push_cast <;> ring

  have hm :=
    normalized_first_moment
      (((k+2:ℕ):ℝ)) hd

  rw [hb] at hm

  simpa only [pow_one,Nat.cast_one,
    mul_one,hm] using
      future_power_moment μ k hdim 1

theorem future_second_moment
    (μ : Measure E)
    [μ.IsAddHaarMeasure]
    (k : ℕ)
    (hdim : Module.finrank ℝ E = k+1) :
    (∫⁻ p, (futureMass μ p)^2
      ∂uniform
        ((volume : Measure ℝ).prod μ)
        (0:ℝ × E) unitTip) =
      ENNReal.ofReal
        (M ((k+2:ℕ):ℝ)) := by

  have hd :
      (2:ℝ) ≤ ((k+2:ℕ):ℝ) := by
    exact_mod_cast (show 2 ≤ k+2 by omega)

  have hb :
      ((k+2:ℕ):ℝ)-2 = (k:ℝ) := by
    push_cast <;> ring

  have hm :=
    normalized_second_moment
      (((k+2:ℕ):ℝ)) hd

  rw [hb] at hm

  have he :
      (((k+2:ℕ):ℝ)/2) *
        ((2:ℕ):ℝ) =
      ((k+2:ℕ):ℝ) := by
    norm_num <;> ring

  have h :=
    future_power_moment μ k hdim 2

  rw [he,hm] at h

  exact h

#print axioms future_power_moment
#print axioms future_first_moment
#print axioms future_second_moment

end

end Chronos.PhysicalFutureMoments

open MeasureTheory Set
open scoped ENNReal

namespace Chronos.GeneralDirectedMotifs

open Chronos.MinkowskiDiamond

open Chronos.MinkowskiProbability
  (uniform uniform_probability)

open Chronos.GeneralPhysicalVolume
  (unitTip futureMass)

open Chronos.FutureMoments
  (futureSet futureSet_open)

open Chronos.PhysicalFutureMoments
  (future_first_moment future_second_moment)

open Chronos.DimensionMoments (R M)

noncomputable section

variable {E : Type*}
variable [NormedAddCommGroup E]
variable [InnerProductSpace ℝ E]
variable [FiniteDimensional ℝ E]
variable [ProperSpace E]
variable [MeasurableSpace E]
variable [BorelSpace E]

def eventLaw (μ : Measure E) :
    Measure (ℝ × E) :=
  uniform
    ((volume : Measure ℝ).prod μ)
    (0:ℝ × E) unitTip

theorem eventLaw_probability
    (μ : Measure E)
    [μ.IsAddHaarMeasure] :
    IsProbabilityMeasure (eventLaw μ) := by

  let ν := (volume : Measure ℝ).prod μ

  letI : ν.IsAddHaarMeasure := by
    change ((volume : Measure ℝ).prod
      μ).IsAddHaarMeasure
    infer_instance

  have hab :
      precedes (0:ℝ × E) unitTip := by
    norm_num [precedes,unitTip]

  exact uniform_probability
    ν 0 unitTip hab

def edgeIndicator
    (z : (ℝ × E) × (ℝ × E)) : ℝ≥0∞ := by
  classical

  exact if precedes z.1 z.2
    then 1 else 0

theorem edgeIndicator_measurable :
    Measurable (edgeIndicator (E := E)) := by

  classical

  unfold edgeIndicator

  apply Measurable.ite

  · unfold precedes
    exact measurableSet_lt
      (by fun_prop) (by fun_prop)

  · exact measurable_const

  · exact measurable_const

theorem leaf_integral
    (μ : Measure E)
    (p : ℝ × E) :
    (∫⁻ z : ℝ × E,
      edgeIndicator (p,z)
        ∂eventLaw μ) =
      futureMass μ p := by

  classical

  have he :
      (fun z : ℝ × E =>
        edgeIndicator (p,z)) =
      (futureSet p).indicator
        (fun _ : ℝ × E => (1:ℝ≥0∞)) := by

    funext z

    by_cases hz : z ∈ futureSet p

    · have h : precedes p z := hz

      rw [Set.indicator_of_mem hz]

      simp [edgeIndicator,h]

    · have h : ¬ precedes p z := hz

      rw [Set.indicator_of_notMem hz]

      simp [edgeIndicator,h]

  rw [he,
      lintegral_indicator
        (futureSet_open p).measurableSet,
      lintegral_const,
      one_mul,
      Measure.restrict_apply_univ] <;> rfl

theorem directed_edge_exact
    (μ : Measure E)
    [μ.IsAddHaarMeasure]
    (k : ℕ)
    (hdim : Module.finrank ℝ E = k+1) :
    (∫⁻ z : (ℝ × E) × (ℝ × E),
      edgeIndicator z
        ∂((eventLaw μ).prod (eventLaw μ))) =
      ENNReal.ofReal
        (R ((k+2:ℕ):ℝ)/2) := by

  letI : IsProbabilityMeasure (eventLaw μ) :=
    eventLaw_probability μ

  rw [lintegral_prod _
    (edgeIndicator_measurable
      (E := E)).aemeasurable]

  have he :
      (∫⁻ p : ℝ × E,
        (∫⁻ z : ℝ × E,
          edgeIndicator (p,z)
            ∂eventLaw μ)
        ∂eventLaw μ) =
      ∫⁻ p : ℝ × E, futureMass μ p
        ∂eventLaw μ := by

    apply lintegral_congr

    intro p

    exact leaf_integral μ p

  rw [he]

  exact future_first_moment μ k hdim

theorem directed_outfork_exact
    (μ : Measure E)
    [μ.IsAddHaarMeasure]
    (k : ℕ)
    (hdim : Module.finrank ℝ E = k+1) :
    (∫⁻ z : (ℝ × E) × (ℝ × E) × (ℝ × E),
      edgeIndicator (z.1,z.2.1) *
        edgeIndicator (z.1,z.2.2)
        ∂((eventLaw μ).prod
          ((eventLaw μ).prod
            (eventLaw μ)))) =
      ENNReal.ofReal
        (M ((k+2:ℕ):ℝ)) := by

  letI : IsProbabilityMeasure (eventLaw μ) :=
    eventLaw_probability μ

  have hm1 : Measurable
      (fun z :
        (ℝ × E) × (ℝ × E) × (ℝ × E) =>
          edgeIndicator (z.1,z.2.1)) :=
    (edgeIndicator_measurable
      (E := E)).comp (by fun_prop)

  have hm2 : Measurable
      (fun z :
        (ℝ × E) × (ℝ × E) × (ℝ × E) =>
          edgeIndicator (z.1,z.2.2)) :=
    (edgeIndicator_measurable
      (E := E)).comp (by fun_prop)

  rw [lintegral_prod _
      (hm1.mul hm2).aemeasurable]

  have he :
      (∫⁻ p : ℝ × E,
        (∫⁻ z : (ℝ × E) × (ℝ × E),
          edgeIndicator (p,z.1) *
            edgeIndicator (p,z.2)
          ∂((eventLaw μ).prod
            (eventLaw μ)))
          ∂eventLaw μ) =
      ∫⁻ p : ℝ × E,
        (futureMass μ p)^2
          ∂eventLaw μ := by

    apply lintegral_congr

    intro p

    have hf : Measurable
        (fun z : ℝ × E =>
          edgeIndicator (p,z)) :=
      (edgeIndicator_measurable
        (E := E)).comp
        (measurable_const.prodMk measurable_id)

    rw [lintegral_prod_mul
          hf.aemeasurable hf.aemeasurable,
        leaf_integral μ p,
        pow_two]

  rw [he]

  exact future_second_moment μ k hdim

theorem directed_disjoint_exact
    (μ : Measure E)
    [μ.IsAddHaarMeasure]
    (k : ℕ)
    (hdim : Module.finrank ℝ E = k+1) :
    (∫⁻ z :
      ((ℝ × E) × (ℝ × E)) ×
      ((ℝ × E) × (ℝ × E)),
        edgeIndicator z.1 *
          edgeIndicator z.2
        ∂(((eventLaw μ).prod (eventLaw μ)).prod
          ((eventLaw μ).prod (eventLaw μ)))) =
      (ENNReal.ofReal
        (R ((k+2:ℕ):ℝ)/2))^2 := by

  letI : IsProbabilityMeasure (eventLaw μ) :=
    eventLaw_probability μ

  have hf :=
    edgeIndicator_measurable (E := E)

  rw [lintegral_prod_mul
        hf.aemeasurable hf.aemeasurable,
      directed_edge_exact μ k hdim,
      pow_two]

#print axioms eventLaw_probability
#print axioms edgeIndicator_measurable
#print axioms leaf_integral
#print axioms directed_edge_exact
#print axioms directed_outfork_exact
#print axioms directed_disjoint_exact

end

end Chronos.GeneralDirectedMotifs

open MeasureTheory Set
open scoped ENNReal

namespace Chronos.GeneralTimeReversal

open Chronos.MinkowskiDiamond
open Chronos.MinkowskiProbability (uniform)
open Chronos.GeneralPhysicalVolume (unitTip)
open Chronos.GeneralDirectedMotifs
open Chronos.FutureMoments (futureSet futureSet_open)
open Chronos.DimensionMoments (M)

noncomputable section

variable {E : Type*}
variable [NormedAddCommGroup E]
variable [InnerProductSpace ℝ E]
variable [FiniteDimensional ℝ E]
variable [ProperSpace E]
variable [MeasurableSpace E]
variable [BorelSpace E]

def reverseEvent (p : ℝ × E) : ℝ × E :=
  unitTip - p

theorem reverse_precedes (p q : ℝ × E) :
    precedes (reverseEvent q) (reverseEvent p) ↔
      precedes p q := by
  simp only [precedes, reverseEvent,
    Prod.fst_sub, Prod.snd_sub,
    sub_sub_sub_cancel_left]

theorem reverse_preimage_diamond :
    (reverseEvent (E := E)) ⁻¹'
      diamond (0 : ℝ × E) unitTip =
        diamond (0 : ℝ × E) unitTip := by
  have hz : reverseEvent (0 : ℝ × E) = unitTip := by
    simp [reverseEvent]
  have ht : reverseEvent (unitTip : ℝ × E) = 0 := by
    simp [reverseEvent]
  ext p
  change
    (precedes 0 (reverseEvent p) ∧
      precedes (reverseEvent p) unitTip) ↔
    (precedes 0 p ∧ precedes p unitTip)
  have h1 := reverse_precedes p (unitTip : ℝ × E)
  have h2 := reverse_precedes (0 : ℝ × E) p
  rw [ht] at h1
  rw [hz] at h2
  rw [h1, h2, and_comm]

theorem reverse_preserving
    (μ : Measure E) [μ.IsAddHaarMeasure] :
    MeasurePreserving
      (reverseEvent (E := E))
      (eventLaw μ) (eventLaw μ) := by
  let ν := (volume : Measure ℝ).prod μ
  let D := diamond (0 : ℝ × E) unitTip
  letI : ν.IsAddHaarMeasure := by
    change ((volume : Measure ℝ).prod μ).IsAddHaarMeasure
    infer_instance
  have hneg : MeasurePreserving
      (fun p : ℝ × E => -p) ν ν :=
    Measure.measurePreserving_neg ν
  have hadd : MeasurePreserving
      (fun p : ℝ × E => p + unitTip) ν ν :=
    measurePreserving_add_right ν unitTip
  have hrev : MeasurePreserving
      (reverseEvent (E := E)) ν ν := by
    have he : (reverseEvent (E := E)) =
        (fun p : ℝ × E => p + unitTip) ∘
          (fun p : ℝ × E => -p) := by
      funext p
      change unitTip - p = -p + unitTip
      abel
    rw [he]
    exact hadd.comp hneg
  have hD : MeasurableSet D := by
    change MeasurableSet
      ({p : ℝ × E | precedes 0 p} ∩
       {p : ℝ × E | precedes p unitTip})
    apply MeasurableSet.inter
    · exact (futureSet_open (0 : ℝ × E)).measurableSet
    · unfold precedes
      exact measurableSet_lt (by fun_prop) (by fun_prop)
  have hp : (reverseEvent (E := E)) ⁻¹' D = D :=
    reverse_preimage_diamond
  have hrest :
      (ν.restrict D).map (reverseEvent (E := E)) =
        ν.restrict D := by
    have h := Measure.restrict_map
      (μ := ν) hrev.measurable hD
    rw [hp, hrev.map_eq] at h
    exact h.symm
  refine ⟨hrev.measurable, ?_⟩
  unfold eventLaw uniform Chronos.GeometricTransport.normalized
  change
    Measure.map (reverseEvent (E := E))
      (((ν.restrict D) Set.univ)⁻¹ • ν.restrict D) =
      ((ν.restrict D) Set.univ)⁻¹ • ν.restrict D
  rw [Measure.map_smul, hrest] <;>
    exact hrev.measurable.aemeasurable

theorem reverse_edge (p q : ℝ × E) :
    edgeIndicator (reverseEvent q, reverseEvent p) =
      edgeIndicator (p,q) := by
  classical
  simp [edgeIndicator, reverse_precedes]

theorem directed_infork_exact
    (μ : Measure E) [μ.IsAddHaarMeasure]
    (k : ℕ) (hdim : Module.finrank ℝ E = k+1) :
    (∫⁻ z : (ℝ × E) × (ℝ × E) × (ℝ × E),
      edgeIndicator (z.2.1,z.1) *
      edgeIndicator (z.2.2,z.1)
        ∂((eventLaw μ).prod
          ((eventLaw μ).prod (eventLaw μ)))) =
      ENNReal.ofReal (M ((k+2 : ℕ) : ℝ)) := by
  letI : IsProbabilityMeasure (eventLaw μ) :=
    eventLaw_probability μ
  let τ := (eventLaw μ).prod
    ((eventLaw μ).prod (eventLaw μ))
  let f : (ℝ × E) × (ℝ × E) × (ℝ × E) → ℝ≥0∞ :=
    fun z => edgeIndicator (z.1,z.2.1) *
      edgeIndicator (z.1,z.2.2)
  let g : (ℝ × E) × (ℝ × E) × (ℝ × E) →
      (ℝ × E) × (ℝ × E) × (ℝ × E) :=
    Prod.map reverseEvent
      (Prod.map reverseEvent reverseEvent)
  have hρ := reverse_preserving μ
  have hg : MeasurePreserving g τ τ :=
    hρ.prod (hρ.prod hρ)
  have hf1 : Measurable
      (fun z : (ℝ × E) × (ℝ × E) × (ℝ × E) =>
        edgeIndicator (z.1,z.2.1)) :=
    (edgeIndicator_measurable (E := E)).comp (by fun_prop)
  have hf2 : Measurable
      (fun z : (ℝ × E) × (ℝ × E) × (ℝ × E) =>
        edgeIndicator (z.1,z.2.2)) :=
    (edgeIndicator_measurable (E := E)).comp (by fun_prop)
  have hf : Measurable f := hf1.mul hf2
  have hi :
      (∫⁻ z, f z ∂Measure.map g τ) =
        ∫⁻ z, f (g z) ∂τ :=
    lintegral_map hf hg.measurable
  rw [hg.map_eq] at hi
  calc
    _ = ∫⁻ z, f (g z) ∂τ := by
      apply lintegral_congr
      intro z
      change
        edgeIndicator (z.2.1,z.1) *
          edgeIndicator (z.2.2,z.1) =
        edgeIndicator (reverseEvent z.1,reverseEvent z.2.1) *
          edgeIndicator (reverseEvent z.1,reverseEvent z.2.2)
      simp only [reverse_edge]
    _ = ∫⁻ z, f z ∂τ := hi.symm
    _ = _ := directed_outfork_exact μ k hdim

#print axioms reverse_precedes
#print axioms reverse_preimage_diamond
#print axioms reverse_preserving
#print axioms reverse_edge
#print axioms directed_infork_exact

end
end Chronos.GeneralTimeReversal
