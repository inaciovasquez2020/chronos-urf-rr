import PhysicalNPartialDomain
import PhysicalFinalScalar
import Mathlib.Tactic

open MeasureTheory Set
open scoped ENNReal

namespace ChronosFinite

noncomputable section

set_option maxHeartbeats 8000000

private theorem lower_measurable
    {α : Type*} [MeasurableSpace α]
    (u : α → ℝ)
    (hu : Measurable u)
    (K : α × ℝ → ℝ≥0∞)
    (hK : Measurable K) :
    Measurable
      (fun p => ∫⁻ a in Ioo (0 : ℝ) (u p), K (p,a)) := by
  classical

  let S : Set (α × ℝ) :=
    {p | 0 < p.2 ∧ p.2 < u p.1}

  have hs : MeasurableSet S :=
    (measurableSet_lt measurable_const measurable_snd).inter
      (measurableSet_lt measurable_snd
        (hu.comp measurable_fst))

  have he :
      (fun p =>
        ∫⁻ a in Ioo (0 : ℝ) (u p), K (p,a)) =
      fun p => ∫⁻ a, S.indicator K (p,a) := by
    funext p
    rw [← lintegral_indicator measurableSet_Ioo]
    apply lintegral_congr
    intro a
    by_cases h : a ∈ Ioo (0 : ℝ) (u p)
    · have hs' : (p,a) ∈ S := h
      rw [Set.indicator_of_mem h,
        Set.indicator_of_mem hs']
    · have hs' : (p,a) ∉ S := h
      rw [Set.indicator_of_notMem h,
        Set.indicator_of_notMem hs']

  rw [he]
  exact Measurable.lintegral_prod_right'
    (hK.indicator hs)


private theorem bounded_lower_step
    (G : ℝ → ℝ≥0∞)
    (hG : Measurable G)
    (b : ℝ)
    (hb0 : 0 ≤ b)
    (hb1 : b ≤ 1)
    (hbound : ∀ x ∈ Ioo (0 : ℝ) b,
      G x ≤ ENNReal.ofReal 144) :
    (∫⁻ x in Ioo (0 : ℝ) b, G x) ≤
        ENNReal.ofReal 144 ∧
      (∫⁻ x in Ioo (0 : ℝ) b, G x).toReal =
        ∫ x in (0 : ℝ)..b, (G x).toReal := by

  let μ : Measure ℝ :=
    volume.restrict (Ioo (0 : ℝ) b)

  have hμ :
      μ univ = ENNReal.ofReal b := by
    unfold μ
    rw [Measure.restrict_apply_univ,
      Real.volume_Ioo,sub_zero]

  letI : IsFiniteMeasure μ :=
    ⟨by rw [hμ]; exact ENNReal.ofReal_lt_top⟩

  have hae :
      ∀ᵐ x ∂μ, G x ≤ ENNReal.ofReal 144 := by
    filter_upwards
      [ae_restrict_mem
        (μ := (volume : Measure ℝ))
        (measurableSet_Ioo :
          MeasurableSet (Ioo (0 : ℝ) b))]
      with x hx
    exact hbound x hx

  have hfinite :
      ∀ᵐ x ∂μ, G x ≠ ⊤ := by
    filter_upwards [hae] with x hx
    exact (lt_of_le_of_lt hx
      ENNReal.ofReal_lt_top).ne

  have hi :
      Integrable (fun x => (G x).toReal) μ := by
    apply Integrable.of_bound
      hG.ennreal_toReal.aestronglyMeasurable 144
    filter_upwards [hae] with x hx
    rw [Real.norm_eq_abs,
      abs_of_nonneg ENNReal.toReal_nonneg]
    have ht :=
      ENNReal.toReal_mono
        ENNReal.ofReal_ne_top hx
    rwa [ENNReal.toReal_ofReal
      (by norm_num : (0 : ℝ) ≤ 144)] at ht

  have hnn :
      0 ≤ᵐ[μ] (fun x => (G x).toReal) :=
    ae_of_all μ (fun _ => ENNReal.toReal_nonneg)

  have he :
      (∫⁻ x, ENNReal.ofReal (G x).toReal ∂μ) =
      ∫⁻ x, G x ∂μ := by
    apply lintegral_congr_ae
    filter_upwards [hfinite] with x hx
    exact ENNReal.ofReal_toReal hx

  have hnonneg :
      0 ≤ ∫ x, (G x).toReal ∂μ :=
    integral_nonneg (fun _ => ENNReal.toReal_nonneg)

  constructor

  · change (∫⁻ x, G x ∂μ) ≤ _
    calc
      _ ≤ ∫⁻ _ : ℝ, ENNReal.ofReal 144 ∂μ :=
        lintegral_mono_ae hae
      _ = ENNReal.ofReal 144 *
          ENNReal.ofReal b := by
        rw [lintegral_const,hμ]
      _ ≤ ENNReal.ofReal 144 * 1 := by
        apply mul_le_mul_left'
        simpa using ENNReal.ofReal_le_ofReal hb1
      _ = _ := mul_one _

  · change (∫⁻ x, G x ∂μ).toReal = _
    calc
      _ = (ENNReal.ofReal
          (∫ x, (G x).toReal ∂μ)).toReal := by
        rw [ofReal_integral_eq_lintegral_ofReal
          hi hnn,he]
      _ = ∫ x, (G x).toReal ∂μ :=
        ENNReal.toReal_ofReal hnonneg
      _ = _ := by
        unfold μ
        rw [intervalIntegral.integral_of_le hb0,
          restrict_Ioo_eq_restrict_Ioc]


private theorem ordered_four_conversion
    (f : ℝ → ℝ → ℝ → ℝ → ℝ)
    (hm : Measurable
      (fun p : ℝ × ℝ × ℝ × ℝ =>
        ENNReal.ofReal
          (f p.1 p.2.1 p.2.2.1 p.2.2.2)))
    (hb : ∀ d c b a : ℝ,
      0 ≤ a → a ≤ b → b ≤ c → c ≤ d → d ≤ 1 →
      0 ≤ f d c b a ∧ f d c b a ≤ 144) :

    (∫⁻ d in Ioo (0 : ℝ) 1,
      ∫⁻ c in Ioo (0 : ℝ) d,
        ∫⁻ b in Ioo (0 : ℝ) c,
          ∫⁻ a in Ioo (0 : ℝ) b,
            ENNReal.ofReal (f d c b a)) ≤
      ENNReal.ofReal 144 ∧

    (∫⁻ d in Ioo (0 : ℝ) 1,
      ∫⁻ c in Ioo (0 : ℝ) d,
        ∫⁻ b in Ioo (0 : ℝ) c,
          ∫⁻ a in Ioo (0 : ℝ) b,
            ENNReal.ofReal (f d c b a)).toReal =
      ∫ d in (0 : ℝ)..1,
        ∫ c in (0 : ℝ)..d,
          ∫ b in (0 : ℝ)..c,
            ∫ a in (0 : ℝ)..b, f d c b a := by

  let G0 : ℝ × ℝ × ℝ × ℝ → ℝ≥0∞ :=
    fun p => ENNReal.ofReal
      (f p.1 p.2.1 p.2.2.1 p.2.2.2)

  let G1 : ℝ × ℝ × ℝ → ℝ≥0∞ :=
    fun p => ∫⁻ a in Ioo (0 : ℝ) p.2.2,
      G0 (p.1,p.2.1,p.2.2,a)

  let G2 : ℝ × ℝ → ℝ≥0∞ :=
    fun p => ∫⁻ b in Ioo (0 : ℝ) p.2,
      G1 (p.1,p.2,b)

  let G3 : ℝ → ℝ≥0∞ :=
    fun d => ∫⁻ c in Ioo (0 : ℝ) d,
      G2 (d,c)

  have hG0 : Measurable G0 := hm

  have hG1 : Measurable G1 := by
    exact lower_measurable
      (fun p : ℝ × ℝ × ℝ => p.2.2)
      (by fun_prop)
      (fun p : (ℝ × ℝ × ℝ) × ℝ =>
        G0 (p.1.1,p.1.2.1,p.1.2.2,p.2))
      (hG0.comp (by fun_prop))

  have hG2 : Measurable G2 := by
    exact lower_measurable
      (fun p : ℝ × ℝ => p.2)
      (by fun_prop)
      (fun p : (ℝ × ℝ) × ℝ =>
        G1 (p.1.1,p.1.2,p.2))
      (hG1.comp (by fun_prop))

  have hG3 : Measurable G3 := by
    apply lower_measurable (fun d : ℝ => d)
    · exact measurable_id
    · exact hG2

  have h1 :
      ∀ d c b : ℝ,
      0 ≤ b → b ≤ c → c ≤ d → d ≤ 1 →
      G1 (d,c,b) ≤ ENNReal.ofReal 144 ∧
      (G1 (d,c,b)).toReal =
        ∫ a in (0 : ℝ)..b, f d c b a := by

    intro d c b hb0 hbc hcd hd1

    have hmeas :
        Measurable (fun a : ℝ => G0 (d,c,b,a)) :=
      hG0.comp (by fun_prop)

    have hbound :
        ∀ a ∈ Ioo (0 : ℝ) b,
          G0 (d,c,b,a) ≤ ENNReal.ofReal 144 := by
      intro a ha
      exact ENNReal.ofReal_le_ofReal
        (hb d c b a ha.1.le ha.2.le
          hbc hcd hd1).2

    obtain ⟨hle,hreal⟩ :=
      bounded_lower_step
        (fun a => G0 (d,c,b,a))
        hmeas b hb0 (by linarith) hbound

    refine ⟨hle,hreal.trans ?_⟩

    apply intervalIntegral.integral_congr
    intro a ha
    rw [uIcc_of_le hb0] at ha

    exact ENNReal.toReal_ofReal
      (hb d c b a ha.1 ha.2 hbc hcd hd1).1

  have h2 :
      ∀ d c : ℝ,
      0 ≤ c → c ≤ d → d ≤ 1 →
      G2 (d,c) ≤ ENNReal.ofReal 144 ∧
      (G2 (d,c)).toReal =
        ∫ b in (0 : ℝ)..c,
          ∫ a in (0 : ℝ)..b, f d c b a := by

    intro d c hc0 hcd hd1

    have hmeas :
        Measurable (fun b : ℝ => G1 (d,c,b)) :=
      hG1.comp (by fun_prop)

    have hbound :
        ∀ b ∈ Ioo (0 : ℝ) c,
          G1 (d,c,b) ≤ ENNReal.ofReal 144 := by
      intro b hb'
      exact (h1 d c b hb'.1.le hb'.2.le
        hcd hd1).1

    obtain ⟨hle,hreal⟩ :=
      bounded_lower_step
        (fun b => G1 (d,c,b))
        hmeas c hc0 (by linarith) hbound

    refine ⟨hle,hreal.trans ?_⟩

    apply intervalIntegral.integral_congr
    intro b hb'
    rw [uIcc_of_le hc0] at hb'

    exact (h1 d c b hb'.1 hb'.2 hcd hd1).2

  have h3 :
      ∀ d : ℝ,
      0 ≤ d → d ≤ 1 →
      G3 d ≤ ENNReal.ofReal 144 ∧
      (G3 d).toReal =
        ∫ c in (0 : ℝ)..d,
          ∫ b in (0 : ℝ)..c,
            ∫ a in (0 : ℝ)..b, f d c b a := by

    intro d hd0 hd1

    have hmeas :
        Measurable (fun c : ℝ => G2 (d,c)) :=
      hG2.comp (by fun_prop)

    have hbound :
        ∀ c ∈ Ioo (0 : ℝ) d,
          G2 (d,c) ≤ ENNReal.ofReal 144 := by
      intro c hc
      exact (h2 d c hc.1.le hc.2.le hd1).1

    obtain ⟨hle,hreal⟩ :=
      bounded_lower_step
        (fun c => G2 (d,c))
        hmeas d hd0 hd1 hbound

    refine ⟨hle,hreal.trans ?_⟩

    apply intervalIntegral.integral_congr
    intro c hc
    rw [uIcc_of_le hd0] at hc

    exact (h2 d c hc.1 hc.2 hd1).2

  have hbound :
      ∀ d ∈ Ioo (0 : ℝ) 1,
        G3 d ≤ ENNReal.ofReal 144 := by
    intro d hd
    exact (h3 d hd.1.le hd.2.le).1

  obtain ⟨hle,hreal⟩ :=
    bounded_lower_step G3 hG3 1
      zero_le_one le_rfl hbound

  refine ⟨hle,hreal.trans ?_⟩

  apply intervalIntegral.integral_congr
  intro d hd
  rw [uIcc_of_le zero_le_one] at hd

  exact (h3 d hd.1 hd.2).2


private theorem unit_mul
    {x y : ℝ}
    (hx : x ∈ Icc (0 : ℝ) 1)
    (hy : y ∈ Icc (0 : ℝ) 1) :
    x*y ∈ Icc (0 : ℝ) 1 := by
  refine ⟨mul_nonneg hx.1 hy.1,?_⟩
  nlinarith [mul_nonneg
    (sub_nonneg.mpr hx.2) hy.1,hy.2]


private theorem unit_sq
    {x : ℝ}
    (hx : x ∈ Icc (0 : ℝ) 1) :
    x^2 ∈ Icc (0 : ℝ) 1 := by
  simpa only [pow_two] using unit_mul hx hx


private theorem full_polynomial_bounds
    (d c b a : ℝ)
    (ha : 0 ≤ a)
    (hab : a ≤ b)
    (hbc : b ≤ c)
    (hcd : c ≤ d)
    (hd : d ≤ 1) :
    0 ≤ 144*nFullPolynomial a b c d ∧
      144*nFullPolynomial a b c d ≤ 144 := by

  have h1 :
      (1-a)^2 ∈ Icc (0 : ℝ) 1 :=
    unit_sq ⟨by linarith,by linarith⟩

  have h2 :
      (1-b)^2 ∈ Icc (0 : ℝ) 1 :=
    unit_sq ⟨by linarith,by linarith⟩

  have h3 :
      c^2 ∈ Icc (0 : ℝ) 1 :=
    unit_sq ⟨by linarith,by linarith⟩

  have h4 :
      d^2 ∈ Icc (0 : ℝ) 1 :=
    unit_sq ⟨by linarith,by linarith⟩

  have h5 :
      (b-a)^2 ∈ Icc (0 : ℝ) 1 :=
    unit_sq ⟨by linarith,by linarith⟩

  have h6 :
      (d-c)^2 ∈ Icc (0 : ℝ) 1 :=
    unit_sq ⟨by linarith,by linarith⟩

  have hp :
      nFullPolynomial a b c d ∈ Icc (0 : ℝ) 1 := by
    unfold nFullPolynomial
    exact unit_mul
      (unit_mul
        (unit_mul
          (unit_mul (unit_mul h1 h2) h3) h4) h5) h6

  exact ⟨by linarith [hp.1],by linarith [hp.2]⟩


private theorem partial_polynomial_bounds
    (d b c a : ℝ)
    (ha : 0 ≤ a)
    (hac : a ≤ c)
    (hcb : c ≤ b)
    (hbd : b ≤ d)
    (hd : d ≤ 1) :
    0 ≤ 144*nPartialPolynomial a b c d ∧
      144*nPartialPolynomial a b c d ≤ 144 := by

  have h1 :
      (1-a)^2 ∈ Icc (0 : ℝ) 1 :=
    unit_sq ⟨by linarith,by linarith⟩

  have h2 :
      (1-b)^2 ∈ Icc (0 : ℝ) 1 :=
    unit_sq ⟨by linarith,by linarith⟩

  have h3 :
      c^2 ∈ Icc (0 : ℝ) 1 :=
    unit_sq ⟨by linarith,by linarith⟩

  have h4 :
      d^2 ∈ Icc (0 : ℝ) 1 :=
    unit_sq ⟨by linarith,by linarith⟩

  have h5 : b-a ∈ Icc (0 : ℝ) 1 :=
    ⟨by linarith,by linarith⟩

  have h6 : d-c ∈ Icc (0 : ℝ) 1 :=
    ⟨by linarith,by linarith⟩

  have h7 : c-a ∈ Icc (0 : ℝ) 1 :=
    ⟨by linarith,by linarith⟩

  have h8 : d-b ∈ Icc (0 : ℝ) 1 :=
    ⟨by linarith,by linarith⟩

  have hp :
      nPartialPolynomial a b c d ∈ Icc (0 : ℝ) 1 := by
    unfold nPartialPolynomial
    exact unit_mul
      (unit_mul
        (unit_mul
          (unit_mul
            (unit_mul
              (unit_mul (unit_mul h1 h2) h3) h4) h5)
          h6) h7) h8

  exact ⟨by linarith [hp.1],by linarith [hp.2]⟩


private theorem compact_full_scalar :
    (∫ d in (0 : ℝ)..1,
      ∫ c in (0 : ℝ)..d,
        ∫ b in (0 : ℝ)..c,
          ∫ a in (0 : ℝ)..b,
            nFullPolynomial a b c d) =
      (29663 : ℝ)/5189184000 := by
  convert ChronosFinalScalar.scalarN_full using 1
  apply intervalIntegral.integral_congr
  intro d hd
  apply intervalIntegral.integral_congr
  intro c hc
  apply intervalIntegral.integral_congr
  intro b hb
  apply intervalIntegral.integral_congr
  intro a ha
  unfold nFullPolynomial
  ring


private theorem compact_partial_scalar :
    (∫ d in (0 : ℝ)..1,
      ∫ b in (0 : ℝ)..d,
        ∫ c in (0 : ℝ)..b,
          ∫ a in (0 : ℝ)..c,
            nPartialPolynomial a b c d) =
      (266113 : ℝ)/72648576000 := by
  convert ChronosFinalScalar.scalarN_partial using 1
  apply intervalIntegral.integral_congr
  intro d hd
  apply intervalIntegral.integral_congr
  intro b hb
  apply intervalIntegral.integral_congr
  intro c hc
  apply intervalIntegral.integral_congr
  intro a ha
  unfold nPartialPolynomial
  ring


theorem physical_n_full_scalar_transport :
    (∫⁻ d in Ioo (0 : ℝ) 1,
      ∫⁻ c in Ioo (0 : ℝ) d,
        ∫⁻ b in Ioo (0 : ℝ) c,
          ∫⁻ a in Ioo (0 : ℝ) b,
            ENNReal.ofReal
              (144*nFullPolynomial a b c d)) ≤
        ENNReal.ofReal 144 ∧
    (∫⁻ d in Ioo (0 : ℝ) 1,
      ∫⁻ c in Ioo (0 : ℝ) d,
        ∫⁻ b in Ioo (0 : ℝ) c,
          ∫⁻ a in Ioo (0 : ℝ) b,
            ENNReal.ofReal
              (144*nFullPolynomial a b c d)).toReal =
        144*((29663 : ℝ)/5189184000) := by

  have hm : Measurable
      (fun p : ℝ × ℝ × ℝ × ℝ =>
        ENNReal.ofReal
          (144*nFullPolynomial
            p.2.2.2 p.2.2.1 p.2.1 p.1)) := by
    unfold nFullPolynomial
    fun_prop

  have h := ordered_four_conversion
    (fun d c b a => 144*nFullPolynomial a b c d)
    hm full_polynomial_bounds

  refine ⟨h.1,?_⟩

  calc
    _ = ∫ d in (0 : ℝ)..1,
          ∫ c in (0 : ℝ)..d,
            ∫ b in (0 : ℝ)..c,
              ∫ a in (0 : ℝ)..b,
                144*nFullPolynomial a b c d := h.2
    _ = _ := by
      simp_rw [intervalIntegral.integral_const_mul]
      rw [compact_full_scalar]


theorem physical_n_partial_scalar_transport :
    (∫⁻ d in Ioo (0 : ℝ) 1,
      ∫⁻ b in Ioo (0 : ℝ) d,
        ∫⁻ c in Ioo (0 : ℝ) b,
          ∫⁻ a in Ioo (0 : ℝ) c,
            ENNReal.ofReal
              (144*nPartialPolynomial a b c d)) ≤
        ENNReal.ofReal 144 ∧
    (∫⁻ d in Ioo (0 : ℝ) 1,
      ∫⁻ b in Ioo (0 : ℝ) d,
        ∫⁻ c in Ioo (0 : ℝ) b,
          ∫⁻ a in Ioo (0 : ℝ) c,
            ENNReal.ofReal
              (144*nPartialPolynomial a b c d)).toReal =
        144*((266113 : ℝ)/72648576000) := by

  have hm : Measurable
      (fun p : ℝ × ℝ × ℝ × ℝ =>
        ENNReal.ofReal
          (144*nPartialPolynomial
            p.2.2.2 p.2.1 p.2.2.1 p.1)) := by
    unfold nPartialPolynomial
    fun_prop

  have h := ordered_four_conversion
    (fun d b c a => 144*nPartialPolynomial a b c d)
    hm partial_polynomial_bounds

  refine ⟨h.1,?_⟩

  calc
    _ = ∫ d in (0 : ℝ)..1,
          ∫ b in (0 : ℝ)..d,
            ∫ c in (0 : ℝ)..b,
              ∫ a in (0 : ℝ)..c,
                144*nPartialPolynomial a b c d := h.2
    _ = _ := by
      simp_rw [intervalIntegral.integral_const_mul]
      rw [compact_partial_scalar]


theorem physical_n_motif_exact :
    physicalLabeledExpectation physicalNEdges =
      (953 : ℝ)/705600 := by

  have hn :
      0 ≤ physicalLabeledExpectation physicalNEdges := by
    unfold physicalLabeledExpectation
    apply integral_nonneg
    intro x
    unfold physicalLabeledMotif
    split <;> norm_num

  have hfull := physical_n_full_scalar_transport
  have hpartial := physical_n_partial_scalar_transport

  have hf :
      (∫⁻ d in Ioo (0 : ℝ) 1,
        ∫⁻ c in Ioo (0 : ℝ) d,
          ∫⁻ b in Ioo (0 : ℝ) c,
            ∫⁻ a in Ioo (0 : ℝ) b,
              ENNReal.ofReal
                (144*nFullPolynomial a b c d)) ≠ ⊤ :=
    (lt_of_le_of_lt hfull.1
      ENNReal.ofReal_lt_top).ne

  have hp :
      (∫⁻ d in Ioo (0 : ℝ) 1,
        ∫⁻ b in Ioo (0 : ℝ) d,
          ∫⁻ c in Ioo (0 : ℝ) b,
            ∫⁻ a in Ioo (0 : ℝ) c,
              ENNReal.ofReal
                (144*nPartialPolynomial a b c d)) ≠ ⊤ :=
    (lt_of_le_of_lt hpartial.1
      ENNReal.ofReal_lt_top).ne

  have he :=
    congrArg ENNReal.toReal
      physical_n_split_null_integral

  rw [ENNReal.toReal_ofReal hn,
    physical_n_full_ordered_domain,
    physical_n_partial_ordered_domain,
    ENNReal.toReal_add hf hp,
    hfull.2,hpartial.2] at he

  calc
    _ = _ := he
    _ = 144 *
        ((29663 : ℝ)/5189184000 +
          266113/72648576000) := by ring
    _ = _ := ChronosFinalScalar.scalar_N_normalization

end
end ChronosFinite

#print axioms ChronosFinite.physical_n_full_scalar_transport
#print axioms ChronosFinite.physical_n_partial_scalar_transport
#print axioms ChronosFinite.physical_n_motif_exact

#check ChronosFinite.physical_n_motif_exact
