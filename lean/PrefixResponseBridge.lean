import PrefixMarginal

open MeasureTheory

namespace ChronosFinite.Perturbation

noncomputable section

theorem physical_sample_integral_preserving
    (T : PhysicalSample → PhysicalSample)
    (hT : MeasurePreserving T
      physicalFourEventMeasure physicalFourEventMeasure)
    (g : PhysicalSample → ℝ)
    (hg : Measurable g) :
    (∫ x, g (T x) ∂physicalFourEventMeasure) =
    ∫ x, g x ∂physicalFourEventMeasure := by
  have hm :
      AEStronglyMeasurable g
        (Measure.map T physicalFourEventMeasure) :=
    hg.aestronglyMeasurable
  calc
    _ = ∫ x, g x ∂Measure.map T
          physicalFourEventMeasure :=
      (integral_map hT.measurable.aemeasurable hm).symm
    _ = _ := by rw [hT.map_eq]

theorem prefix_move_two_coordinate
    (x : PhysicalSample) :
    (prefixMoveTwo x).2.1 = x.1 := by
  rfl

theorem prefix_move_three_coordinate
    (x : PhysicalSample) :
    (prefixMoveThree x).2.2.1 = x.1 := by
  rfl

theorem prefix_move_four_coordinate
    (x : PhysicalSample) :
    (prefixMoveFour x).2.2.2 = x.1 := by
  rfl

theorem prefix_weighted_integrable
    (q : PhysicalSample → ℝ)
    (c : PhysicalSample → PrefixEvent)
    (f : PrefixEvent → ℝ)
    (M : ℝ)
    (hq : Measurable q)
    (hc : Measurable c)
    (hf : Measurable f)
    (hb : ∀ x, 0 ≤ q x ∧ q x ≤ 1)
    (hM : ∀ x, |f x| ≤ M) :
    Integrable (fun x => q x * f (c x))
      physicalFourEventMeasure := by
  letI : IsProbabilityMeasure physicalFourEventMeasure :=
    physical_sampling_probability
  apply bounded_observable_integrable
    physicalFourEventMeasure _ M
  · exact (hq.mul (hf.comp hc)).aestronglyMeasurable
  · apply Filter.Eventually.of_forall
    intro x
    rw [Real.norm_eq_abs, abs_mul,
      abs_of_nonneg (hb x).1]
    calc
      _ ≤ 1 * |f (c x)| :=
        mul_le_mul_of_nonneg_right
          (hb x).2 (abs_nonneg _)
      _ ≤ M := by simpa using hM (c x)

theorem physical_response_marginal_bridge
    (f : PrefixEvent → ℝ)
    (hf : Measurable f)
    (M : ℝ)
    (hM : ∀ x, |f x| ≤ M) :
    physicalResponseLinear f =
      4 * (∫ x, physicalAveragedInfluence x * f x
        ∂Chronos.FourEvent.uniform) := by
  let q := physicalPrefixObservable
  let μ := physicalFourEventMeasure

  let g1 : PhysicalSample → ℝ :=
    fun x => q x * f x.1
  let g2 : PhysicalSample → ℝ :=
    fun x => q x * f x.2.1
  let g3 : PhysicalSample → ℝ :=
    fun x => q x * f x.2.2.1
  let g4 : PhysicalSample → ℝ :=
    fun x => q x * f x.2.2.2

  let k2 : PhysicalSample → ℝ :=
    fun x => q (prefixMoveTwo x) * f x.1
  let k3 : PhysicalSample → ℝ :=
    fun x => q (prefixMoveThree x) * f x.1
  let k4 : PhysicalSample → ℝ :=
    fun x => q (prefixMoveFour x) * f x.1

  have hc2 : Measurable
      (fun x : PhysicalSample => x.2.1) :=
    measurable_fst.comp measurable_snd

  have hc3 : Measurable
      (fun x : PhysicalSample => x.2.2.1) :=
    measurable_fst.comp
      (measurable_snd.comp measurable_snd)

  have hc4 : Measurable
      (fun x : PhysicalSample => x.2.2.2) :=
    measurable_snd.comp
      (measurable_snd.comp measurable_snd)

  have hi1 : Integrable g1 μ :=
    prefix_weighted_integrable q
      (fun x => x.1) f M
      physical_prefix_measurable measurable_fst hf
      physical_prefix_bounds hM

  have hi2 : Integrable g2 μ :=
    prefix_weighted_integrable q
      (fun x => x.2.1) f M
      physical_prefix_measurable hc2 hf
      physical_prefix_bounds hM

  have hi3 : Integrable g3 μ :=
    prefix_weighted_integrable q
      (fun x => x.2.2.1) f M
      physical_prefix_measurable hc3 hf
      physical_prefix_bounds hM

  have hi4 : Integrable g4 μ :=
    prefix_weighted_integrable q
      (fun x => x.2.2.2) f M
      physical_prefix_measurable hc4 hf
      physical_prefix_bounds hM

  have hk2 : Integrable k2 μ :=
    prefix_weighted_integrable
      (fun x => q (prefixMoveTwo x))
      (fun x => x.1) f M
      (physical_prefix_measurable.comp
        prefix_move_two_preserving.measurable)
      measurable_fst hf
      (fun x => physical_prefix_bounds
        (prefixMoveTwo x)) hM

  have hk3 : Integrable k3 μ :=
    prefix_weighted_integrable
      (fun x => q (prefixMoveThree x))
      (fun x => x.1) f M
      (physical_prefix_measurable.comp
        prefix_move_three_preserving.measurable)
      measurable_fst hf
      (fun x => physical_prefix_bounds
        (prefixMoveThree x)) hM

  have hk4 : Integrable k4 μ :=
    prefix_weighted_integrable
      (fun x => q (prefixMoveFour x))
      (fun x => x.1) f M
      (physical_prefix_measurable.comp
        prefix_move_four_preserving.measurable)
      measurable_fst hf
      (fun x => physical_prefix_bounds
        (prefixMoveFour x)) hM

  have E2 :
      (∫ x, k2 x ∂μ) = ∫ x, g2 x ∂μ := by
    calc
      _ = ∫ x, g2 (prefixMoveTwo x) ∂μ := by
        apply integral_congr_ae
        apply Filter.Eventually.of_forall
        intro x
        change q (prefixMoveTwo x) * f x.1 =
          q (prefixMoveTwo x) *
            f (prefixMoveTwo x).2.1
        rw [prefix_move_two_coordinate]
      _ = _ :=
        physical_sample_integral_preserving
          prefixMoveTwo prefix_move_two_preserving g2
          (physical_prefix_measurable.mul (hf.comp hc2))

  have E3 :
      (∫ x, k3 x ∂μ) = ∫ x, g3 x ∂μ := by
    calc
      _ = ∫ x, g3 (prefixMoveThree x) ∂μ := by
        apply integral_congr_ae
        apply Filter.Eventually.of_forall
        intro x
        change q (prefixMoveThree x) * f x.1 =
          q (prefixMoveThree x) *
            f (prefixMoveThree x).2.2.1
        rw [prefix_move_three_coordinate]
      _ = _ :=
        physical_sample_integral_preserving
          prefixMoveThree prefix_move_three_preserving g3
          (physical_prefix_measurable.mul (hf.comp hc3))

  have E4 :
      (∫ x, k4 x ∂μ) = ∫ x, g4 x ∂μ := by
    calc
      _ = ∫ x, g4 (prefixMoveFour x) ∂μ := by
        apply integral_congr_ae
        apply Filter.Eventually.of_forall
        intro x
        change q (prefixMoveFour x) * f x.1 =
          q (prefixMoveFour x) *
            f (prefixMoveFour x).2.2.2
        rw [prefix_move_four_coordinate]
      _ = _ :=
        physical_sample_integral_preserving
          prefixMoveFour prefix_move_four_preserving g4
          (physical_prefix_measurable.mul (hf.comp hc4))

  have L :
      physicalResponseLinear f =
        (∫ x, g1 x ∂μ) +
        (∫ x, g2 x ∂μ) +
        (∫ x, g3 x ∂μ) +
        (∫ x, g4 x ∂μ) := by
    calc
      _ = ∫ x, g1 x + g2 x + g3 x + g4 x ∂μ := by
        unfold physicalResponseLinear
        apply integral_congr_ae
        apply Filter.Eventually.of_forall
        intro x
        dsimp [coeff1, s1, coordinateOne,
          coordinateTwo, coordinateThree,
          coordinateFour, g1, g2, g3, g4, q]
        ring
      _ = _ := by
        have J4 := integral_add ((hi1.add hi2).add hi3) hi4
        have J3 := integral_add (hi1.add hi2) hi3
        have J2 := integral_add hi1 hi2
        simp only [Pi.add_apply] at J4 J3 J2
        rw [J4, J3, J2]

  have A :
      (∫ x, averagedPrefixObservable x * f x.1 ∂μ) =
        (1 / 4 : ℝ) *
          ((∫ x, g1 x ∂μ) +
           (∫ x, k2 x ∂μ) +
           (∫ x, k3 x ∂μ) +
           (∫ x, k4 x ∂μ)) := by
    calc
      _ = ∫ x, (1 / 4 : ℝ) *
          (g1 x + k2 x + k3 x + k4 x) ∂μ := by
        apply integral_congr_ae
        apply Filter.Eventually.of_forall
        intro x
        dsimp [averagedPrefixObservable,
          g1, k2, k3, k4, q]
        ring
      _ = _ := by
        have J4 := integral_add ((hi1.add hk2).add hk3) hk4
        have J3 := integral_add (hi1.add hk2) hk3
        have J2 := integral_add hi1 hk2
        simp only [Pi.add_apply] at J4 J3 J2
        rw [integral_const_mul, J4, J3, J2]

  have F := physical_marginal_weighted_fubini f hf M hM

  change
    (∫ x, averagedPrefixObservable x * f x.1 ∂μ) =
      ∫ x, physicalAveragedInfluence x * f x
        ∂Chronos.FourEvent.uniform at F

  rw [E2, E3, E4] at A
  linarith only [L, A, F]

def canonicalPhysicalPerturbation : PrefixEvent → ℝ :=
  physicalOddPart physicalAveragedInfluence

theorem canonical_physical_measurable :
    Measurable canonicalPhysicalPerturbation :=
  physical_odd_part_measurable
    physicalAveragedInfluence
    physical_averaged_influence_measurable

theorem canonical_physical_bounded
    (x : PrefixEvent) :
    |canonicalPhysicalPerturbation x| ≤ 1 :=
  physical_odd_part_bounds
    physicalAveragedInfluence
    physical_averaged_influence_bounds x

theorem canonical_physical_mean_zero :
    (∫ x, canonicalPhysicalPerturbation x
      ∂Chronos.FourEvent.uniform) = 0 :=
  physical_odd_part_mean_zero
    physicalAveragedInfluence
    physical_averaged_influence_measurable

theorem canonical_physical_response_square :
    physicalResponseLinear canonicalPhysicalPerturbation =
      2 * (∫ x, canonicalPhysicalPerturbation x ^ 2
        ∂Chronos.FourEvent.uniform) := by
  have H := physical_response_marginal_bridge
    canonicalPhysicalPerturbation
    canonical_physical_measurable 1
    canonical_physical_bounded
  have S := canonical_odd_square_identity
    physicalAveragedInfluence
    physical_averaged_influence_measurable
    physical_averaged_influence_bounds
  change
    2 * (∫ x, physicalAveragedInfluence x *
      canonicalPhysicalPerturbation x
        ∂Chronos.FourEvent.uniform) =
    ∫ x, canonicalPhysicalPerturbation x ^ 2
      ∂Chronos.FourEvent.uniform at S
  linarith only [H, S]

theorem canonical_physical_response_nonnegative :
    0 ≤ physicalResponseLinear
      canonicalPhysicalPerturbation := by
  rw [canonical_physical_response_square]
  exact mul_nonneg (by norm_num)
    (integral_nonneg (fun x => sq_nonneg _))

end

end ChronosFinite.Perturbation
