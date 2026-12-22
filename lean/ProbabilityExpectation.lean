import FiniteProbabilityIdentity
import Mathlib.MeasureTheory.Integral.Bochner.Basic

open MeasureTheory Filter

namespace ChronosFinite

set_option maxRecDepth 100000
set_option maxHeartbeats 8000000

def extensionPresenceCheck (n : Nat) : Bool :=
  if probabilityStrictOrder n then
    decide (0 < extensionCount n)
  else true

theorem extension_presence_block_0 :
    (List.range 81).all
      (fun i => extensionPresenceCheck (81 * 0 + i)) =
        true := by
  decide

#print axioms extension_presence_block_0


theorem extension_presence_block_1 :
    (List.range 81).all
      (fun i => extensionPresenceCheck (81 * 1 + i)) =
        true := by
  decide

#print axioms extension_presence_block_1


theorem extension_presence_block_2 :
    (List.range 81).all
      (fun i => extensionPresenceCheck (81 * 2 + i)) =
        true := by
  decide

#print axioms extension_presence_block_2


theorem extension_presence_block_3 :
    (List.range 81).all
      (fun i => extensionPresenceCheck (81 * 3 + i)) =
        true := by
  decide

#print axioms extension_presence_block_3


theorem extension_presence_block_4 :
    (List.range 81).all
      (fun i => extensionPresenceCheck (81 * 4 + i)) =
        true := by
  decide

#print axioms extension_presence_block_4


theorem extension_presence_block_5 :
    (List.range 81).all
      (fun i => extensionPresenceCheck (81 * 5 + i)) =
        true := by
  decide

#print axioms extension_presence_block_5


theorem extension_presence_block_6 :
    (List.range 81).all
      (fun i => extensionPresenceCheck (81 * 6 + i)) =
        true := by
  decide

#print axioms extension_presence_block_6


theorem extension_presence_block_7 :
    (List.range 81).all
      (fun i => extensionPresenceCheck (81 * 7 + i)) =
        true := by
  decide

#print axioms extension_presence_block_7


theorem extension_presence_block_8 :
    (List.range 81).all
      (fun i => extensionPresenceCheck (81 * 8 + i)) =
        true := by
  decide

#print axioms extension_presence_block_8


theorem strict_order_extension_positive
    (n : Nat)
    (hn : n < 729)
    (hv : probabilityStrictOrder n = true) :
    0 < extensionCount n := by

  have hk :
      n / 81 = 0 ∨ n / 81 = 1 ∨
      n / 81 = 2 ∨ n / 81 = 3 ∨
      n / 81 = 4 ∨ n / 81 = 5 ∨
      n / 81 = 6 ∨ n / 81 = 7 ∨
      n / 81 = 8 := by
    omega

  have hb :
      (List.range 81).all
        (fun i =>
          extensionPresenceCheck
            (81 * (n / 81) + i)) = true := by

    rcases hk with h | h | h | h | h | h | h | h | h
    · simpa only [h] using extension_presence_block_0
    · simpa only [h] using extension_presence_block_1
    · simpa only [h] using extension_presence_block_2
    · simpa only [h] using extension_presence_block_3
    · simpa only [h] using extension_presence_block_4
    · simpa only [h] using extension_presence_block_5
    · simpa only [h] using extension_presence_block_6
    · simpa only [h] using extension_presence_block_7
    · simpa only [h] using extension_presence_block_8

  have hi : n % 81 < 81 :=
    Nat.mod_lt _ (by decide)

  have hm : n % 81 ∈ List.range 81 :=
    List.mem_range.mpr hi

  have hc :=
    (List.all_eq_true.mp hb) (n % 81) hm

  have he : 81 * (n / 81) + n % 81 = n := by
    omega

  rw [he] at hc

  simpa [extensionPresenceCheck, hv] using hc

noncomputable def finitePrefixProbability (n : Nat) : ℝ :=
  (prefixCount n : ℝ) / (extensionCount n : ℝ)

theorem finite_probability_rate
    (n : Nat)
    (hn : n < 729)
    (hv : probabilityStrictOrder n = true) :
    finitePrefixProbability n =
      (probabilityMotifNumerator n : ℝ) / 2880 := by

  have he :=
    strict_order_extension_positive n hn hv

  have he0 : (extensionCount n : ℝ) ≠ 0 := by
    exact_mod_cast (Nat.ne_of_gt he)

  have hR :=
    congrArg
      (fun t : ℤ => (t : ℝ))
      (finite_probability_identity n hn hv)

  push_cast at hR

  unfold finitePrefixProbability

  apply (div_eq_div_iff he0 (by norm_num)).2

  linear_combination hR

theorem probability_expectation_identity
    {Ω : Type*}
    [MeasurableSpace Ω]
    (μ : Measure Ω)
    (encode : Ω → Nat)
    (hvalid :
      ∀ᵐ ω ∂μ,
        encode ω < 729 ∧
        probabilityStrictOrder (encode ω) = true) :
    (∫ ω, finitePrefixProbability (encode ω) ∂μ) =
      (∫ ω,
        (probabilityMotifNumerator (encode ω) : ℝ) /
          2880 ∂μ) := by

  apply integral_congr_ae

  filter_upwards [hvalid] with ω hω

  exact finite_probability_rate
    (encode ω) hω.1 hω.2

end ChronosFinite

#print axioms ChronosFinite.strict_order_extension_positive
#print axioms ChronosFinite.finite_probability_rate
#print axioms ChronosFinite.probability_expectation_identity
