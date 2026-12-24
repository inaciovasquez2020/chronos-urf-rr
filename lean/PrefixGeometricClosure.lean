import PrefixDirectAnchor

open Set MeasureTheory
open scoped ENNReal

namespace ChronosFinite.Perturbation

noncomputable section

set_option maxHeartbeats 2000000 in
theorem canonical_physical_response_strictly_positive :
    0 < physicalResponseLinear
      canonicalPhysicalPerturbation := by
  classical

  let μ := Chronos.FourEvent.uniform

  obtain ⟨A, B, C, hAo, hBo, hCo,
    hAK, hBK, hCK, hA, hB, hC,
    hAB, hAC, hBC⟩ :=
    prefix_three_spacelike_regions

  let S : Set PrefixTriple := A ×ˢ (B ×ˢ C)

  have hS : MeasurableSet S :=
    hAo.measurableSet.prod
      (hBo.measurableSet.prod hCo.measurableSet)

  have hSmass :
      prefixTripleMeasure S =
        μ A * (μ B * μ C) := by
    unfold S prefixTripleMeasure μ
    rw [Measure.prod_prod, Measure.prod_prod]

  have hSpos : 0 < prefixTripleMeasure S := by
    rw [hSmass]
    exact ENNReal.mul_pos hA.ne'
      (ENNReal.mul_pos hB.ne' hC.ne').ne'

  let β : ℝ := (prefixTripleMeasure S).toReal

  have hβ : 0 < β :=
    ENNReal.toReal_pos hSpos.ne'
      (measure_ne_top prefixTripleMeasure S)

  let η : ℝ := min (β / 16) (1 / 4)

  have hη : 0 < η := by
    dsimp [η]
    exact lt_min (by linarith) (by norm_num)

  have hηβ : η ≤ β / 16 :=
    min_le_left _ _

  have hηquarter : η ≤ 1 / 4 :=
    min_le_right _ _

  have hthreshold :
      ENNReal.ofReal (1 - η) <
        ⨆ n : Nat, μ (prefixExhaustionSet n) := by
    change ENNReal.ofReal (1 - η) <
      ⨆ n : Nat,
        Chronos.FourEvent.uniform
          (prefixExhaustionSet n)
    rw [prefix_exhaustion_measure_sup]
    exact ENNReal.ofReal_lt_one.mpr (by linarith)

  obtain ⟨n, hn⟩ := lt_iSup_iff.mp hthreshold

  let δ := prefixExhaustionRadius n
  let K := prefixExhaustionSet n
  let T : Set PrefixTriple := K ×ˢ (K ×ˢ K)

  have hδ : 0 < δ :=
    prefix_exhaustion_radius_positive n

  have hδ8 : δ ≤ 1 / 8 :=
    prefix_exhaustion_radius_le n

  have hδ1 : δ < 1 := by linarith

  have hKopen : IsOpen K :=
    prefix_inner_diamond_open δ

  have hT : MeasurableSet T :=
    hKopen.measurableSet.prod
      (hKopen.measurableSet.prod hKopen.measurableSet)

  have hmass :
      1 - η < (μ K).toReal := by
    have h :=
      (ENNReal.toReal_lt_toReal
        ENNReal.ofReal_ne_top
        (measure_ne_top μ K)).mpr hn
    rw [ENNReal.toReal_ofReal (by linarith)] at h
    exact h

  have hKnonneg : 0 ≤ (μ K).toReal :=
    ENNReal.toReal_nonneg

  have hKupper : (μ K).toReal ≤ 1 := by
    have hle : μ K ≤ 1 := by
      calc
        μ K ≤ μ Set.univ :=
          measure_mono (Set.subset_univ K)
        _ = 1 := measure_univ
    have ht := ENNReal.toReal_mono
      (by simp : (1 : ℝ≥0∞) ≠ ∞) hle
    simpa using ht

  have hTmass :
      (prefixTripleMeasure T).toReal =
        (μ K).toReal ^ 3 := by
    unfold T prefixTripleMeasure μ
    rw [Measure.prod_prod, Measure.prod_prod,
      ENNReal.toReal_mul, ENNReal.toReal_mul]
    ring

  have hcube :
      1 - β / 4 < (prefixTripleMeasure T).toReal := by
    rw [hTmass]
    have hsq :
        0 ≤ ((μ K).toReal - 1)^2 *
          ((μ K).toReal + 2) := by
      positivity
    have hlinear :
        1 - 3 * η < (μ K).toReal ^ 3 := by
      nlinarith only [hsq, hmass]
    linarith

  have hcontain :
      prefixInnerDiamond (1 / 8) ⊆ K :=
    prefix_inner_diamond_antitone hδ8

  have hgap :
      ∀ x ∈ prefixPastCap δ,
        0 < canonicalPhysicalPerturbation x := by
    intro x hx

    have hpast :
        (prefixTripleMeasure T).toReal ≤
          physicalAveragedInfluence x := by
      have hi :
          Integrable
            (T.indicator (fun _ : PrefixTriple => (1 : ℝ)))
            prefixTripleMeasure :=
        (integrable_const (1 : ℝ)).indicator hT

      have hm := integral_mono hi
        (averaged_prefix_section_integrable x)
        (show
          T.indicator (fun _ : PrefixTriple => (1 : ℝ)) ≤
            (fun y : PrefixTriple =>
              averagedPrefixObservable (x, y)) from by
          intro y
          by_cases hy : y ∈ T
          · change y.1 ∈ K ∧ y.2.1 ∈ K ∧
              y.2.2 ∈ K at hy
            rw [Set.indicator_of_mem
              (show y ∈ T from hy)]
            exact le_of_eq
              (averaged_past_anchor_one
                x y.1 y.2.1 y.2.2
                (prefix_cap_precedes_inner
                  δ x y.1 hx hy.1)
                (prefix_cap_precedes_inner
                  δ x y.2.1 hx hy.2.1)
                (prefix_cap_precedes_inner
                  δ x y.2.2 hx hy.2.2)).symm
          · rw [Set.indicator_of_notMem hy]
            exact (averaged_prefix_bounds (x, y)).1)

      rw [integral_indicator_const (1 : ℝ) hT] at hm
      simpa [Measure.real, physicalAveragedInfluence]
        using hm

    have hfuture :
        physicalAveragedInfluence
          (physicalReverseEvent x) ≤ 1 - β / 4 := by

      let F : PrefixTriple → ℝ :=
        fun y => averagedPrefixObservable
          (physicalReverseEvent x, y)

      let G : PrefixTriple → ℝ :=
        S.indicator (fun _ => (1 / 4 : ℝ))

      have hFi : Integrable F prefixTripleMeasure :=
        averaged_prefix_section_integrable
          (physicalReverseEvent x)

      have hGi : Integrable G prefixTripleMeasure :=
        (integrable_const (1 / 4 : ℝ)).indicator hS

      have hupper :
          F ≤ fun y => 1 - G y := by
        intro y
        by_cases hy : y ∈ S
        · have hy' :
              y.1 ∈ A ∧ y.2.1 ∈ B ∧
                y.2.2 ∈ C := hy

          have ha := prefix_inner_precedes_reverse_cap
            δ x y.1 hx
            (hcontain (hAK hy'.1))

          have hb := prefix_inner_precedes_reverse_cap
            δ x y.2.1 hx
            (hcontain (hBK hy'.2.1))

          have hc := prefix_inner_precedes_reverse_cap
            δ x y.2.2 hx
            (hcontain (hCK hy'.2.2))

          have hab := hAB y.1 hy'.1 y.2.1 hy'.2.1
          have hac := hAC y.1 hy'.1 y.2.2 hy'.2.2
          have hbc := hBC y.2.1 hy'.2.1
            y.2.2 hy'.2.2

          have hasym (a b : PrefixEvent)
              (h : physicalChronologicalBefore a b) :
              ¬ physicalChronologicalBefore b a := by
            intro hh
            unfold physicalChronologicalBefore at h hh
            rw [norm_sub_rev a.2 b.2] at hh
            linarith [norm_nonneg (b.2 - a.2)]

          have har := hasym _ _ ha
          have hbr := hasym _ _ hb
          have hcr := hasym _ _ hc

          have hzero :
              physicalPrefixObservable
                (physicalReverseEvent x, y) = 0 := by
            apply physical_anchor_maximum_star_observable
              _ (0 : Fin 4)
            · intro i hi
              fin_cases i <;>
                simp_all [physicalSampleLabel]
            · intro i j hij hj
              fin_cases i <;> fin_cases j <;>
                simp_all [physicalSampleLabel]

          have hd := averaged_future_anchor_deficit
            (physicalReverseEvent x, y) hzero

          change F y ≤ 1 - G y
          unfold F G
          rw [Set.indicator_of_mem hy]
          linarith

        · change F y ≤ 1 - G y
          unfold F G
          rw [Set.indicator_of_notMem hy, sub_zero]
          exact (averaged_prefix_bounds
            (physicalReverseEvent x, y)).2

      have hm := integral_mono hFi
        ((integrable_const (1 : ℝ)).sub hGi)
        hupper

      have hG :
          (∫ y, G y ∂prefixTripleMeasure) =
            β / 4 := by
        unfold G
        rw [integral_indicator_const (1 / 4 : ℝ) hS]
        change β * (1 / 4) = β / 4
        ring

      change (∫ y, F y ∂prefixTripleMeasure) ≤
        ∫ y, 1 - G y ∂prefixTripleMeasure at hm

      rw [integral_sub (integrable_const (1 : ℝ)) hGi,
        hG] at hm

      simpa [F, physicalAveragedInfluence] using hm

    unfold canonicalPhysicalPerturbation physicalOddPart
    linarith

  apply canonical_physical_response_positive_iff.mpr
  intro hzero

  have houtside :
      ∀ᵐ x ∂μ, x ∉ prefixPastCap δ := by
    filter_upwards [hzero] with x hx
    intro hmem
    have hp := hgap x hmem
    change canonicalPhysicalPerturbation x = 0 at hx
    linarith

  have hz :
      μ (prefixPastCap δ) = 0 :=
    measure_eq_zero_iff_ae_notMem.mpr houtside

  exact (prefix_past_cap_uniform_positive
    δ hδ hδ1).ne' hz

end

end ChronosFinite.Perturbation
