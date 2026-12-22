import PosetBlocks

namespace ChronosFinite

set_option maxRecDepth 100000 in
set_option maxHeartbeats 40000000 in
theorem four_event_poset_count :
    validPosets.length = 219 := by
  decide

#print axioms four_event_poset_count

end ChronosFinite
