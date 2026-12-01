#!/usr/bin/env python3
"""Replay on an existing pinned Chronos environment. No dependency installation."""
from pathlib import Path
import hashlib, os, re, signal, subprocess, tempfile

here = Path(__file__).resolve().parent
repo = Path(subprocess.check_output(["git", "-C", str(here), "rev-parse", "--show-toplevel"], text=True).strip())
allowed = {"propext", "Classical.choice", "Quot.sound"}
pattern = re.compile(r"'([^']+)'\s+(?:depends on axioms:\s*\[([^\]]*)\]|does not depend on any axioms)")
counts = {"DimensionOverwatch.lean": 4, "FlagTraceBudget.lean": 3, "PivotalDistinction.lean": 7, "PivotalIdealEquivalence.lean": 2, "FinalObstruction.lean": 35}

def audit(log):
    assert "sorryAx" not in log and "uses 'sorry'" not in log
    assert not re.search(r"\berror(?:\(|:)", log)
    result = {}
    for name, raw in pattern.findall(log):
        deps = {s.strip() for s in raw.split(',') if s.strip()}
        assert name not in result and deps <= allowed, (name, deps)
        result[name] = deps
    return result

for line in (here / "SHA256SUMS").read_text().splitlines():
    digest, path = line.split("  ", 1)
    assert hashlib.sha256((here / path).read_bytes()).hexdigest() == digest, path
assert (repo / "lean-toolchain").read_text().strip() == "leanprover/lean4:v4.29.0"
mathlib = repo / ".lake/packages/mathlib"
assert mathlib.is_dir(), "existing Mathlib checkout required"
assert subprocess.check_output(["git", "-C", str(mathlib), "rev-parse", "HEAD"], text=True).strip() == "69cbc416b3f58ba11e331db067644d0508e78341"
# Direct pinned executable; no elan/lake download. Existing Mathlib olean path required.
lean = Path.home() / ".elan/toolchains/leanprover--lean4---v4.29.0/bin/lean"
assert lean.is_file(), "existing pinned Lean installation required"
paths = sorted(p / ".lake/build/lib/lean" for p in (repo / ".lake/packages").iterdir() if (p / ".lake/build/lib/lean").is_dir())
assert mathlib / ".lake/build/lib/lean" in paths, "existing Mathlib oleans required"
env = dict(os.environ, LEAN_PATH=os.pathsep.join(map(str, paths)))
seen = set()
receipts = Path(tempfile.mkdtemp(prefix="chronos-replay-"))
print("RECEIPTS :=", receipts, flush=True)
for name, count in counts.items():
    source = here / "lean" / name
    old = audit((here / "receipts" / (name + ".replay.log")).read_text())
    assert len(old) == count
    log = receipts / (name + ".log")
    with log.open("w") as out:
        proc = subprocess.Popen([str(lean), str(source)], cwd=repo, env=env, stdout=out, stderr=subprocess.STDOUT, start_new_session=True)
        try:
            rc = proc.wait(timeout=240)
        except subprocess.TimeoutExpired:
            try:
                os.killpg(proc.pid, signal.SIGKILL)
            except ProcessLookupError:
                pass
            proc.wait()
            raise SystemExit("INCOMPLETE: resource guard")
    actual = audit(log.read_text())
    assert rc == 0 and actual == old and not seen.intersection(actual), (name, log)
    seen.update(actual)
    print("REPLAY_PASS:", name, count, flush=True)
assert len(seen) == 51
print("TOTAL_REPLAYED_DECLARATIONS := 51")
