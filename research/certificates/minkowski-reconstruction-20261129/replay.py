#!/usr/bin/env python3
"""Rebuild Lean modules on macOS with pinned packages and a child RSS limit."""
import ctypes
import hashlib
import json
import os
from pathlib import Path
import re
import resource
import subprocess
import sys
import time

cache, pinfile, directory = map(lambda s: Path(s).resolve(), sys.argv[1:4])
toolchain = sys.argv[4]
modules = sys.argv[5:]
version = subprocess.check_output(
    ['elan', 'which', 'lean'], env=dict(os.environ, ELAN_TOOLCHAIN=toolchain), text=True
).strip()
print(subprocess.check_output([version, '--version'], text=True).strip(), flush=True)

configuration = json.loads(pinfile.read_text())
pins = configuration.get('dependency_pins') or {
    p['name']: p['rev'] for p in configuration['packages']
}
paths = [str(directory)]
for name, expected in pins.items():
    package = cache / '.lake/packages' / name
    command = ['git', '--no-optional-locks', '-C', str(package)]
    actual = subprocess.check_output(command + ['rev-parse', 'HEAD'], text=True).strip()
    dirty = subprocess.check_output(command + ['status', '--porcelain', '-uno'], text=True)
    if actual != expected or dirty:
        sys.exit(f'Dependency mismatch {package}: expected {expected}, got {actual}, dirty={bool(dirty)}')
    library = package / '.lake/build/lib/lean'
    if library.is_dir():
        paths.append(str(library))
    print(f'PIN {name} {actual}', flush=True)

libproc = ctypes.CDLL('/usr/lib/libproc.dylib', use_errno=True)
libproc.proc_pidinfo.argtypes = (
    ctypes.c_int, ctypes.c_int, ctypes.c_uint64, ctypes.c_void_p, ctypes.c_int
)
taskinfo = (ctypes.c_uint64 * 12)()
taskinfo_size = ctypes.sizeof(taskinfo)
max_rss = 8 * 1024**3
environment = dict(os.environ, LEAN_PATH=os.pathsep.join(paths))
environment.pop('LEAN_SRC_PATH', None)
allowed = {'propext', 'Classical.choice', 'Quot.sound'}

def cpu_limit():
    resource.setrlimit(resource.RLIMIT_CPU, (170, 175))

for name in modules:
    source = directory / f'{name}.lean'
    source_text = source.read_text()
    for imported in re.findall(r'^import (\S+)$', source_text, re.M):
        if not any((Path(p) / (imported.replace('.', '/') + '.olean')).is_file() for p in paths):
            sys.exit(f'INCOMPLETE missing cached module {imported} for {name}')
    peak = samples = missed = 0
    start = time.monotonic()
    receipt = source.with_suffix('.log')
    with receipt.open('w') as out, subprocess.Popen(
        [version, '--root=' + str(directory), '-o', str(source.with_suffix('.olean')), str(source)],
        cwd=directory, env=environment, stdout=out, stderr=subprocess.STDOUT, preexec_fn=cpu_limit
    ) as child:
        while child.poll() is None:
            size = libproc.proc_pidinfo(child.pid, 4, 0, ctypes.byref(taskinfo), taskinfo_size)
            if size == taskinfo_size and taskinfo[1]:
                peak = max(peak, taskinfo[1])
                samples += 1
                missed = 0
            else:
                missed += 1
            if peak > max_rss or time.monotonic() - start > 180 or (
                child.poll() is None and missed >= 5
            ):
                child.kill()
                child.wait()
                sys.exit(f'INCOMPLETE resource guard {name}, peak {peak}, sampler result {size}')
            time.sleep(0.10)
    print(f'{name} exit={child.returncode} sampled_peak_bytes={peak} samples={samples} '
          f'source_sha256={hashlib.sha256(source.read_bytes()).hexdigest()}', flush=True)
    log = receipt.read_text()
    print(log, end='', flush=True)
    if child.returncode or not samples:
        sys.exit('INCOMPLETE compilation or sampler')
    names = re.findall(r'^#print axioms (\S+)', source_text, re.M)
    results = {}
    for match in re.finditer(r"^'([^']+)' (?:depends on axioms: \[([^\]]*)\]|does not depend on any axioms)", log, re.M):
        theorem, axioms = match.groups()
        results[theorem] = set(a.strip() for a in (axioms or '').split(',') if a.strip())
    if not names or len(set(names)) != len(names) or set(names) != set(results) or any(
        axioms - allowed for axioms in results.values()
    ):
        sys.exit('INCOMPLETE axiom audit')
    print(f'AXIOM_AUDIT {name} PASS {len(names)}', flush=True)
