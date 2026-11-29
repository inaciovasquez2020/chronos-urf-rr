import MinkowskiContinuumLimit
import Mathlib.MeasureTheory.Measure.LevyProkhorovMetric
import Mathlib.Data.Nat.Find

open MeasureTheory Set Filter
open scoped Topology Classical ENNReal

noncomputable section

namespace Chronos.ContinuumCertificate

attribute [local instance] signedDecoderOutput_opensMeasurable

-- General diagonal selection, including an eventual
-- feasibility constraint on the selected trial count.

theorem diagonal_limit_with_capacity
    {X : Type*} [TopologicalSpace X]
    (a : ℕ → ℕ → X)
    (b : ℕ → X) (z : X)
    [(𝓝 z).IsCountablyGenerated]
    (cap : ℕ → ℕ → Prop)
    (hin : ∀ l, Tendsto
      (fun n => a n l) atTop (𝓝 (b l)))
    (hout : Tendsto b atTop (𝓝 z))
    (hcap : ∀ l, ∀ᶠ n in atTop, cap n l) :
    ∃ L : ℕ → ℕ,
      Tendsto L atTop atTop ∧
      (∀ᶠ n in atTop, cap n (L n)) ∧
      Tendsto (fun n => a n (L n)) atTop (𝓝 z) := by

  obtain ⟨U, hU⟩ := (𝓝 z).exists_antitone_basis

  choose V hVU hVo hVz using
    fun j => mem_nhds_iff.mp (hU.mem j)

  have hlExists (j : ℕ) :
      ∃ l : ℕ, j ≤ l ∧ b l ∈ V j := by
    have h :
        ∀ᶠ l in atTop, j ≤ l ∧ b l ∈ V j :=
      (eventually_ge_atTop j).and
        (hout.eventually ((hVo j).mem_nhds (hVz j)))
    exact h.exists

  choose l hlge hlV using hlExists

  have hNExists (j : ℕ) :
      ∃ N : ℕ, ∀ n ≥ N,
        a n (l j) ∈ U j ∧ cap n (l j) := by
    have ha :
        ∀ᶠ n in atTop, a n (l j) ∈ V j :=
      (hin (l j)).eventually
        ((hVo j).mem_nhds (hlV j))
    apply eventually_atTop.mp
    filter_upwards [ha, hcap (l j)] with n hn hc
    exact ⟨hVU j hn, hc⟩

  choose N hN using hNExists

  let J : ℕ → ℕ :=
    fun n => Nat.findGreatest (fun j => N j ≤ n) n

  have hJ (j : ℕ) :
      ∀ᶠ n in atTop, j ≤ J n := by
    filter_upwards [eventually_ge_atTop (max j (N j))]
      with n hn
    change j ≤ Nat.findGreatest (fun i => N i ≤ n) n
    exact Nat.le_findGreatest
      ((le_max_left _ _).trans hn)
      ((le_max_right _ _).trans hn)

  have hvalid :
      ∀ᶠ n in atTop, N (J n) ≤ n := by
    filter_upwards [eventually_ge_atTop (N 0)]
      with n hn
    change N (Nat.findGreatest (fun i => N i ≤ n) n) ≤ n
    exact Nat.findGreatest_spec (P := fun j : ℕ => N j ≤ n) (Nat.zero_le n) hn

  refine ⟨fun n => l (J n), ?_, ?_, ?_⟩

  · apply tendsto_atTop.mpr
    intro j
    filter_upwards [hJ j] with n hn
    exact hn.trans (hlge (J n))

  · filter_upwards [hvalid] with n hn
    exact (hN (J n) n hn).2

  · apply hU.toHasBasis.tendsto_right_iff.mpr
    intro j _
    filter_upwards [hJ j, hvalid] with n hj hn
    exact hU.2 hj (hN (J n) n hn).1

-- Encode the failure state without losing information.
-- The ambient product is a separable metrizable space.

def encodeSignedOutput {k : ℕ} :
    Unit ⊕ SignedTargetMatrix k →
      Bool × SignedTargetMatrix k :=
  Sum.elim
    (fun _ => (false, fun _ _ => 0))
    (fun x => (true, x))

def retractSignedOutput {k : ℕ}
    (p : Bool × SignedTargetMatrix k) :
    Unit ⊕ SignedTargetMatrix k :=
  if p.1 = true then Sum.inr p.2 else Sum.inl ()

theorem encodeSignedOutput_continuous (k : ℕ) :
    Continuous
      (encodeSignedOutput :
        Unit ⊕ SignedTargetMatrix k →
          Bool × SignedTargetMatrix k) := by
  apply continuous_sumElim.mpr
  exact ⟨continuous_const,
    continuous_const.prodMk continuous_id⟩

theorem retractSignedOutput_continuous (k : ℕ) :
    Continuous
      (retractSignedOutput :
        Bool × SignedTargetMatrix k →
          Unit ⊕ SignedTargetMatrix k) := by
  apply continuous_prod_of_discrete_left.mpr
  intro b
  cases b
  · simpa [retractSignedOutput] using
      (continuous_const :
        Continuous
          (fun _ : SignedTargetMatrix k =>
            (Sum.inl () : Unit ⊕ SignedTargetMatrix k)))
  · simpa [retractSignedOutput] using
      (continuous_inr :
        Continuous
          (Sum.inr : SignedTargetMatrix k →
            Unit ⊕ SignedTargetMatrix k))

theorem retractSignedOutput_measurable (k : ℕ) :
    Measurable
      (retractSignedOutput :
        Bool × SignedTargetMatrix k →
          Unit ⊕ SignedTargetMatrix k) := by
  apply measurable_from_prod_countable_right
  intro b
  cases b
  · simpa [retractSignedOutput] using
      (measurable_const :
        Measurable
          (fun _ : SignedTargetMatrix k =>
            (Sum.inl () : Unit ⊕ SignedTargetMatrix k)))
  · simpa [retractSignedOutput] using
      (measurable_inr :
        Measurable
          (Sum.inr : SignedTargetMatrix k →
            Unit ⊕ SignedTargetMatrix k))

def encodeSignedProbability {k : ℕ}
    (μ : ProbabilityMeasure (Unit ⊕ SignedTargetMatrix k)) :
    ProbabilityMeasure (Bool × SignedTargetMatrix k) :=
  μ.map (encodeSignedOutput_continuous k).measurable.aemeasurable

def retractSignedProbability {k : ℕ}
    (μ : ProbabilityMeasure (Bool × SignedTargetMatrix k)) :
    ProbabilityMeasure (Unit ⊕ SignedTargetMatrix k) :=
  μ.map (retractSignedOutput_measurable k).aemeasurable

theorem retract_encodeSignedProbability {k : ℕ}
    (μ : ProbabilityMeasure (Unit ⊕ SignedTargetMatrix k)) :
    retractSignedProbability (encodeSignedProbability μ) = μ := by
  apply ProbabilityMeasure.toMeasure_injective
  change
    ((μ : Measure (Unit ⊕ SignedTargetMatrix k)).map
      (@encodeSignedOutput k)).map
      (@retractSignedOutput k) =
        (μ : Measure (Unit ⊕ SignedTargetMatrix k))
  rw [Measure.map_map
    (retractSignedOutput_measurable k)
    (encodeSignedOutput_continuous k).measurable]
  have he :
      (retractSignedOutput ∘ encodeSignedOutput :
        Unit ⊕ SignedTargetMatrix k →
          Unit ⊕ SignedTargetMatrix k) = id := by
    funext x
    cases x with
    | inl u =>
        cases u
        rfl
    | inr v => rfl
  rw [he, Measure.map_id]

-- Principal theorem: actual finite-poset samples converge
-- to the true signed Lorentzian interval-matrix law.

set_option maxHeartbeats 1500000 in
theorem minkowski_signed_metric_reconstruction_limit
    (k : ℕ)
    (α : ℕ → Type*)
    [∀ n, Fintype (α n)] [∀ n, Nonempty (α n)]
    [∀ n, PartialOrder (α n)]
    [∀ n, MeasurableSpace (α n)]
    [∀ n, MeasurableSingletonClass (α n)]
    (hN : Tendsto
      (fun n => Fintype.card (α n)) atTop atTop)
    (hpattern : ∀ m r, Tendsto
      (fun n => distinctPatternDiscrepancy
        (α := α n) diamondProbability
        (fun z => timelikeBefore z.1 z.2) m r)
      atTop (𝓝 0)) :
    ∃ L : ℕ → ℕ,
      Tendsto L atTop atTop ∧
      (∀ᶠ n in atTop,
        k + L n * 5 ≤ Fintype.card (α n)) ∧
      Tendsto
        (fun n =>
          decodedEndpointProbability
            (anchorEndpointEquiv k (L n))
            (finiteEndpointProbability
              (α := α n) (k + L n * 5)))
        atTop (𝓝 (trueSignedProbability k)) := by

  let a : ℕ → ℕ →
      ProbabilityMeasure (Unit ⊕ SignedTargetMatrix k) :=
    fun n l =>
      decodedEndpointProbability
        (anchorEndpointEquiv k l)
        (finiteEndpointProbability
          (α := α n) (k + l * 5))

  let b := continuumSignedTrialProbability k
  let z := trueSignedProbability k

  have hin (l : ℕ) :
      Tendsto (fun n => a n l) atTop (𝓝 (b l)) := by
    exact minkowski_fixed_trial_signed_law
      (anchorEndpointEquiv k l) α hN
      (hpattern (k + l * 5))

  have hout : Tendsto b atTop (𝓝 z) :=
    continuumSignedTrial_tendsto_true k

  have henc (l : ℕ) :
      Tendsto
        (fun n => encodeSignedProbability (a n l))
        atTop (𝓝 (encodeSignedProbability (b l))) :=
    ProbabilityMeasure.tendsto_map_of_tendsto_of_continuous
      (fun n => a n l) (b l) (hin l)
      (encodeSignedOutput_continuous k)

  have hencOut :
      Tendsto
        (fun l => encodeSignedProbability (b l))
        atTop (𝓝 (encodeSignedProbability z)) :=
    ProbabilityMeasure.tendsto_map_of_tendsto_of_continuous
      b z hout (encodeSignedOutput_continuous k)

  have hcap (l : ℕ) :
      ∀ᶠ n in atTop,
        k + l * 5 ≤ Fintype.card (α n) :=
    hN.eventually (eventually_ge_atTop (k + l * 5))

  obtain ⟨L, hL, hfit, hdiag⟩ :=
    diagonal_limit_with_capacity
      (fun n l => encodeSignedProbability (a n l))
      (fun l => encodeSignedProbability (b l))
      (encodeSignedProbability z)
      (fun n l => k + l * 5 ≤ Fintype.card (α n))
      henc hencOut hcap

  refine ⟨L, hL, hfit, ?_⟩

  have hback :=
    ae_continuous_probability_map_tendsto
      hdiag
      (retractSignedOutput_measurable k)
      (ae_of_all _ fun _ =>
        (retractSignedOutput_continuous k).continuousAt)

  change Tendsto
    (fun n =>
      retractSignedProbability
        (encodeSignedProbability (a n (L n))))
    atTop
    (𝓝 (retractSignedProbability
      (encodeSignedProbability z))) at hback

  simpa only [retract_encodeSignedProbability] using hback

end Chronos.ContinuumCertificate

#print axioms Chronos.ContinuumCertificate.diagonal_limit_with_capacity
#print axioms Chronos.ContinuumCertificate.encodeSignedOutput_continuous
#print axioms Chronos.ContinuumCertificate.retractSignedOutput_continuous
#print axioms Chronos.ContinuumCertificate.retractSignedOutput_measurable
#print axioms Chronos.ContinuumCertificate.retract_encodeSignedProbability
#print axioms Chronos.ContinuumCertificate.minkowski_signed_metric_reconstruction_limit
