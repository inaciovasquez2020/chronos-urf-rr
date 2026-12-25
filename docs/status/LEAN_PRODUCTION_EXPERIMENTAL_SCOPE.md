# Explicit production and experimental Lean build scopes

Production: `lake build Chronos` (all current main roots retained) and `lake build ChronosUrf` (six explicitly named finite-cycle modules). The latter is a finite-cycle reachability and independent-path-gauge model, not a general graph-ball or first-order equivalence theorem. CI audits six load-bearing declarations; this is not a blanket axiom audit of every Chronos declaration.

Historical diagnostic: `lake build ChronosUrfLegacy` retains the previous roots `Chronos.XorReduce`, `Chronos.EP2Bundle`, and `Oblivion`. It is intentionally not a default target or a required production gate. The separate CI job records the actual exit status and uploads the log. A failed legacy build is not a successful verification.

Excluded legacy roots and their known problematic import closure: Oblivion, CycloneTwoLift, CycloneSignedLift, Beta1, Ball, Cycle, BallIso, Tree, CycleMap, ClosedWalk, TreePathExtension, GirthRadiusTree, LocalPotential, ChronosUrfRr.Graph; Chronos.XorReduce and Chronos.EP2Bundle are trivial stubs. The missing Oblivion.Graph module, circular imports, placeholder definitions and false or unsupported claims remain unresolved. Other non-production modules are not certified by this change. No Lean source is deleted or altered. Local reconstruction checkpoints are not promoted by this PR.

Historical evidence: Chronos commit 2fafb3e6c956366fad5b55275ac8767294400626 changed an import to Oblivion.Graph without adding that file. Cyclone commit a648f91cbe9d6b1bb21343623f6b57904ae0c1f1 contains a related explicit two-lift, not a verified drop-in replacement.

Status: production CI pending; legacy library OPEN. No novelty or independent review claim.
