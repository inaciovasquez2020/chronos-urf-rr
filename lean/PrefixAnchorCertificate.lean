import PrefixStrictPositivity
import Mathlib.Tactic

namespace ChronosFinite.Perturbation

set_option maxHeartbeats 8000000
set_option maxRecDepth 4096

def anchorMinimum (n : Nat) (a : Fin 4) : Bool :=
  (List.finRange 4).all fun j =>
    if j = a then true
    else precedes n a.val j.val

def anchorMaximumStar (n : Nat) (a : Fin 4) : Bool :=
  (List.finRange 4).all fun i =>
    (List.finRange 4).all fun j =>
      if i = j then true
      else if j = a then precedes n i.val j.val
      else !(precedes n i.val j.val)

theorem anchor_minimum_certificate :
    ∀ (n : Fin 729) (a : Fin 4),
      probabilityStrictOrder n.val = true →
      anchorMinimum n.val a = true →
      prefixCount n.val = extensionCount n.val := by
  decide

theorem anchor_maximum_star_certificate :
    ∀ (n : Fin 729) (a : Fin 4),
      probabilityStrictOrder n.val = true →
      anchorMaximumStar n.val a = true →
      prefixCount n.val = 0 := by
  decide

theorem anchor_minimum_probability
    (n : Nat) (hn : n < 729)
    (hv : probabilityStrictOrder n = true)
    (a : Fin 4)
    (ha : anchorMinimum n a = true) :
    finitePrefixProbability n = 1 := by
  have hc :=
    anchor_minimum_certificate ⟨n, hn⟩ a hv ha
  have hp := strict_order_extension_positive n hn hv
  have hne : (extensionCount n : ℝ) ≠ 0 := by
    exact_mod_cast (Nat.ne_of_gt hp)
  unfold finitePrefixProbability
  rw [hc, div_self hne]

theorem anchor_maximum_star_probability
    (n : Nat) (hn : n < 729)
    (hv : probabilityStrictOrder n = true)
    (a : Fin 4)
    (ha : anchorMaximumStar n a = true) :
    finitePrefixProbability n = 0 := by
  have hc :=
    anchor_maximum_star_certificate ⟨n, hn⟩ a hv ha
  unfold finitePrefixProbability
  rw [hc]
  simp

end ChronosFinite.Perturbation
