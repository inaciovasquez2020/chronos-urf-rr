import DimensionChartBudget
import Mathlib.MeasureTheory.Measure.WithDensity
import Mathlib.Tactic

open MeasureTheory
open scoped ENNReal

namespace Chronos.DimensionNormalizedVolume

noncomputable section

variable {X Y : Type*}
variable [MeasurableSpace X] [MeasurableSpace Y]

def normalizeMeasure (m : Measure X) : Measure X :=
  (m Set.univ)⁻¹ • m

theorem smul_measure_mono_local
    (a b : ℝ≥0∞) (μ ν : Measure X)
    (hab : a ≤ b) (hm : μ ≤ ν) :
    a • μ ≤ b • ν := by
  apply Measure.le_iff'.mpr
  intro S
  change a * μ S ≤ b * ν S
  exact mul_le_mul' hab (hm S)

theorem normalize_probability
    (m : Measure X)
    (h0 : m Set.univ ≠ 0)
    (ht : m Set.univ ≠ ⊤) :
    IsProbabilityMeasure (normalizeMeasure m) := by
  constructor
  change (m Set.univ)⁻¹ * m Set.univ = 1
  exact ENNReal.inv_mul_cancel h0 ht

theorem restore_normalization
    (m : Measure X)
    (h0 : m Set.univ ≠ 0)
    (ht : m Set.univ ≠ ⊤) :
    m Set.univ • normalizeMeasure m = m := by
  unfold normalizeMeasure
  rw [smul_smul, ENNReal.mul_inv_cancel h0 ht, one_smul]

theorem normalized_sandwich
    (m a b : Measure X)
    [IsProbabilityMeasure a]
    [IsProbabilityMeasure b]
    (L U : ℝ≥0∞)
    (hL : L ≠ 0)
    (hU : U ≠ ⊤)
    (hlo : L • a ≤ m)
    (hhi : m ≤ U • b) :
    m Set.univ ≠ 0 ∧
    m Set.univ ≠ ⊤ ∧
    normalizeMeasure m ≤ (U/L) • b ∧
    a ≤ (U/L) • normalizeMeasure m := by

  have hmL : L ≤ m Set.univ := by
    have h := hlo Set.univ
    change L * a Set.univ ≤ m Set.univ at h
    rwa [measure_univ, mul_one] at h

  have hmU : m Set.univ ≤ U := by
    have h := hhi Set.univ
    change m Set.univ ≤ U * b Set.univ at h
    have hb1 : b Set.univ = 1 := measure_univ
    rwa [hb1, mul_one] at h

  have hm0 : m Set.univ ≠ 0 := by
    intro h
    have hh : L ≤ 0 := by simpa only [h] using hmL
    exact hL (le_antisymm hh (zero_le _))

  have hmt : m Set.univ ≠ ⊤ :=
    ne_of_lt
      (lt_of_le_of_lt hmU
        (lt_top_iff_ne_top.mpr hU))

  have hLt : L ≠ ⊤ :=
    ne_of_lt
      (lt_of_le_of_lt hmL
        (lt_top_iff_ne_top.mpr hmt))

  refine ⟨hm0, hmt, ?_, ?_⟩

  · apply Measure.le_iff'.mpr
    intro S
    have hs := hhi S
    change m S ≤ U * b S at hs
    change (m Set.univ)⁻¹ * m S ≤ (U/L) * b S

    calc
      (m Set.univ)⁻¹ * m S ≤
          (m Set.univ)⁻¹ * (U * b S) :=
        mul_le_mul' le_rfl hs
      _ ≤ L⁻¹ * (U * b S) :=
        mul_le_mul'
          (ENNReal.inv_le_inv.mpr hmL) le_rfl
      _ = (U/L) * b S := by
        rw [div_eq_mul_inv]
        ac_rfl

  · apply Measure.le_iff'.mpr
    intro S
    have hs := hlo S
    change L * a S ≤ m S at hs

    change a S ≤
      (U/L) * ((m Set.univ)⁻¹ * m S)

    calc
      a S = L⁻¹ * (L * a S) := by
        rw [ENNReal.inv_mul_cancel_left hL hLt]
      _ ≤ L⁻¹ * m S :=
        mul_le_mul' le_rfl hs
      _ = L⁻¹ *
          (m Set.univ * ((m Set.univ)⁻¹ * m S)) := by
        rw [ENNReal.mul_inv_cancel_left hm0 hmt]
      _ ≤ L⁻¹ *
          (U * ((m Set.univ)⁻¹ * m S)) :=
        mul_le_mul' le_rfl
          (mul_le_mul' hmU le_rfl)
      _ = (U/L) * ((m Set.univ)⁻¹ * m S) := by
        rw [div_eq_mul_inv]
        calc
          L⁻¹ * (U * ((m Set.univ)⁻¹ * m S)) =
              (L⁻¹ * U) * ((m Set.univ)⁻¹ * m S) :=
            (mul_assoc _ _ _).symm
          _ = (U * L⁻¹) * ((m Set.univ)⁻¹ * m S) := by
            rw [mul_comm L⁻¹ U]

def rawVolume
    (μ : Measure X) (C : Set X)
    (J : X → ℝ≥0∞) : Measure X :=
  (μ.restrict C).withDensity J

def volumeRatio
    (μ : Measure X) (A B : Set X)
    (lo hi : ℝ≥0∞) : ℝ≥0∞ :=
  (hi * (μ.restrict B) Set.univ) /
    (lo * (μ.restrict A) Set.univ)

theorem raw_density_sandwich
    (μ : Measure X)
    (A C B : Set X)
    (hAC : A ⊆ C)
    (hCB : C ⊆ B)
    (J : X → ℝ≥0∞)
    (lo hi : ℝ≥0∞)
    (hJlo :
      (fun _ : X => lo) ≤ᵐ[μ.restrict C] J)
    (hJhi :
      J ≤ᵐ[μ.restrict C] (fun _ : X => hi)) :
    lo • μ.restrict A ≤ rawVolume μ C J ∧
    rawVolume μ C J ≤ hi • μ.restrict B := by

  have hA :
      μ.restrict A ≤ μ.restrict C :=
    Measure.restrict_mono hAC le_rfl

  have hB :
      μ.restrict C ≤ μ.restrict B :=
    Measure.restrict_mono hCB le_rfl

  have hlow := withDensity_mono hJlo
  rw [withDensity_const] at hlow

  have hhigh := withDensity_mono hJhi
  rw [withDensity_const] at hhigh

  constructor
  · exact
      (smul_measure_mono_local lo lo _ _ le_rfl hA).trans hlow
  · exact hhigh.trans
      (smul_measure_mono_local hi hi _ _ le_rfl hB)

theorem normalized_density_sandwich
    (μ : Measure X)
    (A C B : Set X)
    (hAC : A ⊆ C)
    (hCB : C ⊆ B)
    (J : X → ℝ≥0∞)
    (lo hi : ℝ≥0∞)
    (hlo0 : lo ≠ 0)
    (hhiT : hi ≠ ⊤)
    (hA0 : (μ.restrict A) Set.univ ≠ 0)
    (hBT : (μ.restrict B) Set.univ ≠ ⊤)
    (hJlo :
      (fun _ : X => lo) ≤ᵐ[μ.restrict C] J)
    (hJhi :
      J ≤ᵐ[μ.restrict C] (fun _ : X => hi)) :
    (rawVolume μ C J) Set.univ ≠ 0 ∧
    (rawVolume μ C J) Set.univ ≠ ⊤ ∧
    normalizeMeasure (rawVolume μ C J) ≤
      volumeRatio μ A B lo hi •
        normalizeMeasure (μ.restrict B) ∧
    normalizeMeasure (μ.restrict A) ≤
      volumeRatio μ A B lo hi •
        normalizeMeasure (rawVolume μ C J) := by

  let a : Measure X := μ.restrict A
  let b : Measure X := μ.restrict B
  let m : Measure X := rawVolume μ C J

  have hab : a ≤ b :=
    Measure.restrict_mono (hAC.trans hCB) le_rfl

  have hv : a Set.univ ≤ b Set.univ := hab Set.univ

  have hat : a Set.univ ≠ ⊤ :=
    ne_of_lt
      (lt_of_le_of_lt hv
        (lt_top_iff_ne_top.mpr hBT))

  have hb0 : b Set.univ ≠ 0 := by
    intro h
    have hh : a Set.univ ≤ 0 :=
      by simpa only [h] using hv
    exact hA0 (le_antisymm hh (zero_le _))

  letI : IsProbabilityMeasure (normalizeMeasure a) :=
    normalize_probability a hA0 hat

  letI : IsProbabilityMeasure (normalizeMeasure b) :=
    normalize_probability b hb0 hBT

  have hraw := raw_density_sandwich
    μ A C B hAC hCB J lo hi hJlo hJhi

  have hlow :
      (lo * a Set.univ) • normalizeMeasure a ≤ m := by
    rw [← smul_smul, restore_normalization a hA0 hat]
    exact hraw.1

  have hhigh :
      m ≤ (hi * b Set.univ) • normalizeMeasure b := by
    rw [← smul_smul, restore_normalization b hb0 hBT]
    exact hraw.2

  exact normalized_sandwich
    m (normalizeMeasure a) (normalizeMeasure b)
    (lo * a Set.univ) (hi * b Set.univ)
    (mul_ne_zero hlo0 hA0)
    (ENNReal.mul_ne_top hhiT hBT)
    hlow hhigh

theorem chart_measure_domination
    (μ : Measure X)
    (A C B : Set X)
    (hAC : A ⊆ C)
    (hCB : C ⊆ B)
    (J : X → ℝ≥0∞)
    (lo hi : ℝ≥0∞)
    (hlo0 : lo ≠ 0)
    (hhiT : hi ≠ ⊤)
    (hA0 : (μ.restrict A) Set.univ ≠ 0)
    (hBT : (μ.restrict B) Set.univ ≠ ⊤)
    (hJlo :
      (fun _ : X => lo) ≤ᵐ[μ.restrict C] J)
    (hJhi :
      J ≤ᵐ[μ.restrict C] (fun _ : X => hi))
    (φplus φminus : X → Y)
    (hφplus : Measurable φplus)
    (hφminus : Measurable φminus)
    (η : Measure Y)
    (houter :
      Measure.map φplus
        (normalizeMeasure (μ.restrict B)) = η)
    (hinner :
      Measure.map φminus
        (normalizeMeasure (μ.restrict A)) = η)
    (k : ℝ)
    (hK : volumeRatio μ A B lo hi ≤ ENNReal.ofReal k) :
    IsProbabilityMeasure
      (Measure.map φplus
        (normalizeMeasure (rawVolume μ C J))) ∧
    IsProbabilityMeasure
      (Measure.map φminus
        (normalizeMeasure (rawVolume μ C J))) ∧
    Measure.map φplus
      (normalizeMeasure (rawVolume μ C J)) ≤
        ENNReal.ofReal k • η ∧
    η ≤ ENNReal.ofReal k •
      Measure.map φminus
        (normalizeMeasure (rawVolume μ C J)) := by

  obtain ⟨h0, ht, hu, hl⟩ :=
    normalized_density_sandwich
      μ A C B hAC hCB J lo hi
      hlo0 hhiT hA0 hBT hJlo hJhi

  letI : IsProbabilityMeasure
      (normalizeMeasure (rawVolume μ C J)) :=
    normalize_probability _ h0 ht

  refine ⟨
    Measure.isProbabilityMeasure_map hφplus.aemeasurable,
    Measure.isProbabilityMeasure_map hφminus.aemeasurable,
    ?_, ?_⟩

  · have hm := Measure.map_mono hu hφplus
    rw [Measure.map_smul, houter] at hm
    exact hm.trans
      (smul_measure_mono_local _ _ η η hK le_rfl)

  · have hm := Measure.map_mono hl hφminus
    rw [hinner, Measure.map_smul] at hm
    exact hm.trans
      (smul_measure_mono_local _ _ _ _ hK le_rfl)

end
end Chronos.DimensionNormalizedVolume

#print axioms Chronos.DimensionNormalizedVolume.smul_measure_mono_local
#print axioms Chronos.DimensionNormalizedVolume.normalize_probability
#print axioms Chronos.DimensionNormalizedVolume.restore_normalization
#print axioms Chronos.DimensionNormalizedVolume.normalized_sandwich
#print axioms Chronos.DimensionNormalizedVolume.raw_density_sandwich
#print axioms Chronos.DimensionNormalizedVolume.normalized_density_sandwich
#print axioms Chronos.DimensionNormalizedVolume.chart_measure_domination
