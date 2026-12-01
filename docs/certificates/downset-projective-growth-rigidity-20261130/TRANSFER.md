# Transfer and verification boundary

- Original Mac HEAD: `a999b816df08bc393036cc7ebe8d0a6ed1939b6b`.
- Original Mac branch: `proof/gfe-corrected-generator-projector-20260814-070005`.
- Five original Lean source files and five original replay logs are byte-identical to the uploaded consolidation archive.
- The archive's 50-entry SHA-256 manifest passed before transfer. The five replay logs contain 51 distinct audited declarations, with only `propext`, `Classical.choice`, and `Quot.sound` where required. Recorded Mac replay passed. No fresh remote Lean build is claimed.
- Target remote base: `0e4fb7d8ce1d6c7a48ad03685539e56f7163f9d3`. Its Lean and Mathlib pins match the Mac receipt. The standalone sources import Mathlib/Lean only; no assumption is made about unrelated dirty Mac files.
- Original intermediate checkpoint manifests, redundant logs, and working-tree snapshots are retained in the user's private archive, not duplicated here. This package has its own SHA-256 manifest.
- `replay.py` is a new bounded replay harness; its Python syntax has been checked, but Lean execution of the harness has not been run in the transfer environment.
- The continuum corollary and finite-cutoff sharpness in `THEOREM.md` are paper proofs, not Lean declarations. Neither physical emergence nor novelty is established.
- Research branch only; not an academic submission or a claim of external acceptance.
