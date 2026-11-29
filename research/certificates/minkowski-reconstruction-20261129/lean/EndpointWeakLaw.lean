import JointIntervalLimit
import Mathlib.MeasureTheory.Measure.Portmanteau
import Mathlib.Topology.MetricSpace.Pseudo.Pi

open MeasureTheory Set Filter ProbabilityTheory
open scoped Topology Classical ENNReal

noncomputable section

namespace Chronos.ContinuumCertificate

-- Preserve the existing finite discrete topology.
local instance (m : ℕ) : MetricSpace (OrderPattern m 0) :=
  MetricSpace.ofDistTopology
    (fun x y => if x = y then 0 else 1)
    (by intro x; simp)
    (by intro x y; simp [eq_comm])
    (by
      intro x y z
      by_cases hxy : x = y
      · subst y
        simp
      · by_cases hyz : y = z
        · subst z
          simp
        · by_cases hxz : x = z
          · subst z
            simp [hxy, Ne.symm hxy]
          · norm_num [hxy, hyz, hxz])
    (by
      intro s
      constructor
      · intro _ x hx
        refine ⟨1, by norm_num, ?_⟩
        intro y hy
        by_cases h : x = y
        · rwa [← h]
        · norm_num [h] at hy
      · intro _
        exact isOpen_discrete _)
    (by
      intro x y h
      by_contra hn
      norm_num [hn] at h)

def finiteEndpointProbability
    {α : Type*} [Fintype α] [PartialOrder α]
    [MeasurableSpace α] [MeasurableSingletonClass α]
    (m : ℕ) : ProbabilityMeasure (EndpointObservation m) :=
  if h : m ≤ Fintype.card α then
    let E := distinctSamples α m 0
    have hp : IsProbabilityMeasure (uniformOn E) := by
      have hc : 0 < Fintype.card E := by
        change 0 < Fintype.card (distinctSamples α m 0)
        rw [distinctSamples_card, Nat.add_zero]
        exact Nat.descFactorial_pos.2 h
      obtain ⟨x⟩ := Fintype.card_pos_iff.mp hc
      exact uniformOn_isProbabilityMeasure
        (Set.toFinite E) ⟨x.val, x.property⟩
    let P : ProbabilityMeasure (Sample α m 0) :=
      ⟨uniformOn E, hp⟩
    P.map
      (show Measurable
        (fun s : Sample α m 0 =>
          normalizedEndpointObservation s.1) from
        fun _ _ => (Set.toFinite _).measurableSet).aemeasurable
  else
    ⟨Measure.dirac (default : EndpointObservation m),
      inferInstance⟩

def continuumEndpointProbability
    {β : Type*} [MeasurableSpace β]
    (ζ : Measure β) [IsProbabilityMeasure ζ]
    (S : β × β → Prop)
    (hS : MeasurableSet {z | S z}) (m : ℕ) :
    ProbabilityMeasure (EndpointObservation m) :=
  let P : ProbabilityMeasure (Fin m → β) :=
    ⟨Measure.pi (fun _ : Fin m => ζ), inferInstance⟩
  P.map (measurable_continuum_endpoint_observation
    (m := m) ζ S hS).aemeasurable

theorem finiteEndpointProbability_integral
    {α : Type*} [Fintype α] [PartialOrder α]
    [MeasurableSpace α] [MeasurableSingletonClass α]
    {m : ℕ} (hm : m ≤ Fintype.card α)
    (F : EndpointObservation m → ℝ)
    (hF : Measurable F) :
    (∫ o, F o ∂(finiteEndpointProbability
        (α := α) m : Measure (EndpointObservation m))) =
      distinctEndpointExpectation (α := α) F := by
  simp only [finiteEndpointProbability, dif_pos hm,
    ProbabilityMeasure.toMeasure_map]
  exact integral_map_of_stronglyMeasurable
    (show Measurable
      (fun s : Sample α m 0 =>
        normalizedEndpointObservation s.1) from
        fun _ _ => (Set.toFinite _).measurableSet)
    hF.stronglyMeasurable

theorem continuumEndpointProbability_integral
    {β : Type*} [MeasurableSpace β]
    (ζ : Measure β) [IsProbabilityMeasure ζ]
    (S : β × β → Prop)
    (hS : MeasurableSet {z | S z}) {m : ℕ}
    (F : EndpointObservation m → ℝ)
    (hF : Measurable F) :
    (∫ o, F o ∂(continuumEndpointProbability
        ζ S hS m : Measure (EndpointObservation m))) =
      ∫ y, F (continuumEndpointObservation ζ S y)
        ∂Measure.pi (fun _ : Fin m => ζ) := by
  simp only [continuumEndpointProbability,
    ProbabilityMeasure.toMeasure_map]
  exact integral_map_of_stronglyMeasurable
    (measurable_continuum_endpoint_observation
      (m := m) ζ S hS)
    hF.stronglyMeasurable

set_option maxHeartbeats 1000000 in
theorem endpoint_regular_tests_imply_weak_convergence
    {m : ℕ}
    (μs : ℕ → ProbabilityMeasure (EndpointObservation m))
    (μ : ProbabilityMeasure (EndpointObservation m))
    (h : ∀ ε : ℝ, 0 < ε → ∀ᶠ n in atTop,
      ∀ F : EndpointObservation m → ℝ, Measurable F →
        (∀ o, F o ∈ Icc (0 : ℝ) 1) →
        EndpointTestRegular F →
        |(∫ o, F o ∂(μs n : Measure _)) -
          ∫ o, F o ∂(μ : Measure _)| < ε) :
    Tendsto μs atTop (𝓝 μ) := by
  apply tendsto_iff_forall_lipschitz_integral_tendsto.mpr
  intro f hbounded hlip
  obtain ⟨C, hC⟩ := hbounded
  obtain ⟨L, hL⟩ := hlip
  let x₀ : EndpointObservation m := default
  have hC0 : 0 ≤ C := by
    simpa using hC x₀ x₀
  have hL0 : 0 ≤ (L : ℝ) := NNReal.coe_nonneg L
  let K : ℝ := 2*C + (L : ℝ) + 1
  have hK : 0 < K := by
    dsimp [K]
    linarith
  have hLK : (L : ℝ) ≤ K := by
    dsimp [K]
    linarith
  let F : EndpointObservation m → ℝ :=
    fun x => (f x - f x₀ + C) / K
  have hFm : Measurable F :=
    ((hL.continuous.measurable.sub measurable_const).add
      measurable_const).div measurable_const
  have hFb (x : EndpointObservation m) :
      F x ∈ Icc (0 : ℝ) 1 := by
    have hx := hC x x₀
    rw [Real.dist_eq, abs_le] at hx
    change 0 ≤ (f x - f x₀ + C) / K ∧
      (f x - f x₀ + C) / K ≤ 1
    constructor
    · exact div_nonneg (by linarith) hK.le
    · apply (div_le_iff₀ hK).2
      dsimp [K]
      linarith
  have hFr : EndpointTestRegular F := by
    intro x y hxy a ha hv
    have hd : dist x y ≤ a := by
      rw [Prod.dist_eq, hxy, dist_self, max_le_iff]
      exact ⟨ha, (dist_pi_le_iff ha).2
        (fun i => by
          simpa only [Real.dist_eq] using hv i)⟩
    have hfd := hL.dist_le_mul_of_le hd
    rw [Real.dist_eq] at hfd
    have he : F x - F y = (f x - f y) / K := by
      dsimp [F]
      ring
    rw [he, abs_div, abs_of_pos hK]
    apply (div_le_iff₀ hK).2
    exact hfd.trans (by
      simpa only [mul_comm] using
        mul_le_mul_of_nonneg_right hLK ha)
  have hT : Tendsto
      (fun n => ∫ o, F o ∂(μs n : Measure _))
      atTop (𝓝 (∫ o, F o ∂(μ : Measure _))) := by
    apply Metric.tendsto_nhds.mpr
    intro ε hε
    filter_upwards [h ε hε] with n hn
    simpa only [Real.dist_eq] using hn F hFm hFb hFr
  have hidentity (ν : ProbabilityMeasure
      (EndpointObservation m)) :
      (∫ o, f o ∂(ν : Measure _)) =
        K * (∫ o, F o ∂(ν : Measure _)) +
          (f x₀ - C) := by
    have hFi : Integrable F (ν : Measure _) :=
      Integrable.of_bound hFm.aestronglyMeasurable 1
        (ae_of_all _ fun x => by
          rw [Real.norm_eq_abs,
            abs_of_nonneg (hFb x).1]
          exact (hFb x).2)
    calc
      _ = ∫ o, K * F o + (f x₀ - C)
          ∂(ν : Measure _) := by
        apply integral_congr_ae
        apply ae_of_all
        intro x
        dsimp [F]
        field_simp [hK.ne'] <;> ring
      _ = _ := by
        rw [integral_add (hFi.const_mul K)
          (integrable_const _), integral_const_mul]
        simp [measureReal_def]
  simp_rw [hidentity]
  exact (tendsto_const_nhds.mul hT).add
    tendsto_const_nhds

set_option maxHeartbeats 1000000 in
theorem joint_interval_volume_weak_convergence
    {β : Type*} [MeasurableSpace β]
    (ζ : Measure β) [IsProbabilityMeasure ζ]
    (S : β × β → Prop)
    (hS : MeasurableSet {z | S z}) (m : ℕ)
    (α : ℕ → Type*)
    [∀ n, Fintype (α n)] [∀ n, Nonempty (α n)]
    [∀ n, PartialOrder (α n)]
    [∀ n, MeasurableSpace (α n)]
    [∀ n, MeasurableSingletonClass (α n)]
    (hN : Tendsto (fun n => Fintype.card (α n))
      atTop atTop)
    (hpattern : ∀ r, Tendsto
      (fun n => distinctPatternDiscrepancy
        (α := α n) ζ S m r)
      atTop (𝓝 0)) :
    Tendsto
      (fun n => finiteEndpointProbability (α := α n) m)
      atTop (𝓝 (continuumEndpointProbability ζ S hS m)) := by
  apply endpoint_regular_tests_imply_weak_convergence
  intro ε hε
  have hsize : ∀ᶠ n in atTop,
      m ≤ Fintype.card (α n) :=
    hN.eventually (eventually_ge_atTop m)
  filter_upwards [hsize,
    joint_interval_volume_test_convergence
      ζ S hS m α hN hpattern ε hε] with n hn ht
  intro F hFm hFb hFr
  rw [finiteEndpointProbability_integral hn F hFm,
    continuumEndpointProbability_integral ζ S hS F hFm]
  exact ht F hFm hFb hFr

end Chronos.ContinuumCertificate

#print axioms Chronos.ContinuumCertificate.finiteEndpointProbability_integral
#print axioms Chronos.ContinuumCertificate.continuumEndpointProbability_integral
#print axioms Chronos.ContinuumCertificate.endpoint_regular_tests_imply_weak_convergence
#print axioms Chronos.ContinuumCertificate.joint_interval_volume_weak_convergence
