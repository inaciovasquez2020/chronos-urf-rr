import FiniteFourEventEncoding

namespace ChronosFinite

def blockCount (b : Nat) : Nat :=
  ((List.range 81).map
    (fun k => 81*b+k)).filter
      transitiveCheck |>.length

set_option maxRecDepth 100000 in
set_option maxHeartbeats 20000000 in
theorem poset_block_0 :
    blockCount 0 = 39 := by
  decide

set_option maxRecDepth 100000 in
set_option maxHeartbeats 20000000 in
theorem poset_block_1 :
    blockCount 1 = 24 := by
  decide

set_option maxRecDepth 100000 in
set_option maxHeartbeats 20000000 in
theorem poset_block_2 :
    blockCount 2 = 24 := by
  decide

set_option maxRecDepth 100000 in
set_option maxHeartbeats 20000000 in
theorem poset_block_3 :
    blockCount 3 = 24 := by
  decide

set_option maxRecDepth 100000 in
set_option maxHeartbeats 20000000 in
theorem poset_block_4 :
    blockCount 4 = 32 := by
  decide

set_option maxRecDepth 100000 in
set_option maxHeartbeats 20000000 in
theorem poset_block_5 :
    blockCount 5 = 10 := by
  decide

set_option maxRecDepth 100000 in
set_option maxHeartbeats 20000000 in
theorem poset_block_6 :
    blockCount 6 = 24 := by
  decide

set_option maxRecDepth 100000 in
set_option maxHeartbeats 20000000 in
theorem poset_block_7 :
    blockCount 7 = 10 := by
  decide

set_option maxRecDepth 100000 in
set_option maxHeartbeats 20000000 in
theorem poset_block_8 :
    blockCount 8 = 32 := by
  decide

theorem block_count_total :
    blockCount 0 + blockCount 1 + blockCount 2 + blockCount 3 + blockCount 4 + blockCount 5 + blockCount 6 + blockCount 7 + blockCount 8 = 219 := by
  rw [poset_block_0, poset_block_1, poset_block_2, poset_block_3, poset_block_4, poset_block_5, poset_block_6, poset_block_7, poset_block_8]

theorem empty_relation_valid :
    transitiveCheck 0 = true := by
  decide

theorem directed_cycle_rejected :
    transitiveCheck 16 = false := by
  decide

#print axioms poset_block_0
#print axioms poset_block_1
#print axioms poset_block_2
#print axioms poset_block_3
#print axioms poset_block_4
#print axioms poset_block_5
#print axioms poset_block_6
#print axioms poset_block_7
#print axioms poset_block_8
#print axioms block_count_total
#print axioms empty_relation_valid
#print axioms directed_cycle_rejected

end ChronosFinite
