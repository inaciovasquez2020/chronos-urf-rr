import ConditionedEndpointTest

open MeasureTheory Set Filter ProbabilityTheory
open scoped Topology ENNReal BigOperators

noncomputable section

namespace Chronos.ContinuumCertificate

def distinctPatternDiscrepancy {α β : Type*} [Fintype α] [MeasurableSpace α]
    [PartialOrder α] [MeasurableSpace β] (ζ : Measure β) (S : β × β → Prop)
    (m r : ℕ) : ℝ :=
  massTV (samplePatternMass (uniformOn (distinctSamples α m r)) (fun q : α × α => q.1 < q.2))
    (samplePatternMass (sampleLaw ζ m r) S)

set_option maxHeartbeats 1000000 in
/-- Joint finite-dimensional interval-volume convergence in bounded Lipschitz
tests, with actual uniform distinct finite endpoints and IID continuum
endpoints. The error bound holds for all tests at the same population index. -/
theorem joint_interval_volume_test_convergence {β : Type*} [MeasurableSpace β]
    (ζ : Measure β) [IsProbabilityMeasure ζ] (S : β × β → Prop)
    (hS : MeasurableSet {z | S z}) (m : ℕ)
    (α : ℕ → Type*) [∀ n, Fintype (α n)] [∀ n, Nonempty (α n)]
    [∀ n, PartialOrder (α n)] [∀ n, MeasurableSpace (α n)]
    [∀ n, MeasurableSingletonClass (α n)]
    (hN : Tendsto (fun n => Fintype.card (α n)) atTop atTop)
    (hpattern : ∀ r, Tendsto (fun n => distinctPatternDiscrepancy (α := α n) ζ S m r)
      atTop (𝓝 0)) :
    ∀ ε : ℝ, 0 < ε → ∀ᶠ n in atTop,
      ∀ F : EndpointObservation m → ℝ, Measurable F →
        (∀ o, F o ∈ Icc (0 : ℝ) 1) → EndpointTestRegular F →
        |distinctEndpointExpectation (α := α n) F -
          ∫ y, F (continuumEndpointObservation ζ S y) ∂Measure.pi (fun _ : Fin m => ζ)| < ε := by
  intro ε hε
  let t := ε / 12
  have ht : 0 < t := by dsimp [t]; positivity
  let C : ℝ := (m * (m - 1) : ℕ)
  have hC : 0 ≤ C := by positivity
  have hden : 0 < ε * t ^ 2 := mul_pos hε (pow_pos ht _)
  obtain ⟨r, h_r⟩ := exists_nat_gt (4 * C / (ε * t ^ 2))
  have hrR : 0 < (r : ℝ) :=
    (div_nonneg (mul_nonneg (by norm_num) hC) hden.le).trans_lt h_r
  have hr : 0 < r := by exact_mod_cast hrR
  have htail : C / (2 * (r : ℝ) * t ^ 2) < ε / 8 := by
    apply (div_lt_iff₀ (by positivity)).2
    have h := (div_lt_iff₀ hden).1 h_r
    nlinarith
  let N := fun n => Fintype.card (α n)
  let c := fun k n => 1 - (((N n).descFactorial k : ℝ) / (N n : ℝ) ^ k)
  have hc (k : ℕ) : Tendsto (c k) atTop (𝓝 0) := (iid_collision_tends_to_zero k).comp hN
  have hb : Tendsto (fun n => (2 : ℝ) / (N n : ℝ)) atTop (𝓝 0) :=
    (tendsto_const_div_atTop_nhds_zero_nat (2 : ℝ)).comp hN
  have hε8 : 0 < ε / 8 := by positivity
  have hpop : ∀ᶠ n in atTop, max 3 (m + r) ≤ N n :=
    hN.eventually (eventually_ge_atTop _)
  filter_upwards [hpop, (tendsto_order.mp (hpattern r)).2 _ hε8,
    (tendsto_order.mp (hc (m + r))).2 _ hε8, (tendsto_order.mp (hc m)).2 _ hε8,
    (tendsto_order.mp hb).2 _ hε8] with n hpop hδ hcr hcm hn
  intro F hFm hFb hLip
  have hK : m + r ≤ N n := (le_max_right _ _).trans hpop
  have hm : m ≤ N n := (Nat.le_add_right _ _).trans hK
  have hsize : 2 < N n := (show 2 < 3 by decide).trans_le ((le_max_left _ _).trans hpop)
  have h1 := distinct_endpoint_test_bias (α := α n) m hm F hFb
  have h2 := finite_poset_endpoint_test_bound (α := α n) ζ S hS hsize
    m r hr hK t ht F hFm hFb hLip
  let I := ∫ x, F (normalizedEndpointObservation x)
    ∂Measure.pi (fun _ : Fin m => (uniformVertex : Measure (α n)))
  let J := ∫ y, F (continuumEndpointObservation ζ S y)
    ∂Measure.pi (fun _ : Fin m => ζ)
  change |distinctEndpointExpectation (α := α n) F - I| ≤ c m n at h1
  change |I - J| ≤ 2*t + 2/(N n : ℝ) + distinctPatternDiscrepancy (α := α n) ζ S m r +
    c (m + r) n + C / (2 * (r : ℝ) * t ^ 2) at h2
  change |distinctEndpointExpectation (α := α n) F - J| < ε
  have htri := abs_sub_le (distinctEndpointExpectation (α := α n) F) I J
  dsimp [t] at h2
  linarith

end Chronos.ContinuumCertificate

#print axioms Chronos.ContinuumCertificate.joint_interval_volume_test_convergence
