#!/usr/bin/env python3
"""Synthetic result-gate unit tests; these are NOT Lean proofs or actual kernel replay."""
import csv
import hashlib
import json
from pathlib import Path
import subprocess
import sys
import tempfile

ROOT = Path(__file__).resolve().parents[1]
order = (ROOT / "MODULES.txt").read_text().splitlines()
source_commit = "8c85a3f2aea82c270a986ab4482adef2d9c31cc2"
raw = (ROOT / "SOURCE-MANIFEST.tsv").read_text().splitlines()
rows = list(csv.DictReader((x for x in raw if not x.startswith("#")), delimiter="\t"))
audits = [
    "CyclePilotAllCycles.finiteUniform_double_all",
    "CyclePilotAllCycles.finiteUniform_all",
    "CyclePilotAllCycles.finiteUniform_all_order",
    "CyclePilotAllCycles.finiteUniform_all_bounded",
]
good = "\n".join(
    [f"::group::compile {n}" for n in order]
    + [f"'{n}' depends on axioms: [propext, Classical.choice, Quot.sound]" for n in audits]
    + [f"::group::official replay {n}" for n in order]
    + ["PASS: 361 freshly compiled/replayed, 0 verified reuses, 361 total", ""]
)
with tempfile.TemporaryDirectory(prefix="cycle-uam-result-gate-mock-") as tmp:
    work = Path(tmp)
    data = {
        "head": source_commit,
        "identity": {
            "lean_rev": "611c117bfaf7b7ae1cfcf246ce6fba31e8f509e9",
            "mathlib_rev": "fc4f59e577feb1a4956671bc04ac18aaaf8cd842",
        },
        "modules": {},
    }
    for row in rows:
        n = row["module"]
        name = n + ".olean"
        b = ("MOCK, NOT A LEAN OBJECT: " + n).encode()
        (work / name).write_bytes(b)
        data["modules"][n] = {
            "source": row["sha256"],
            "deps": [x for x in row["project_imports"].split(",") if x],
            "objects": {name: hashlib.sha256(b).hexdigest()},
        }
    (work / ".qmix-replay-manifest.json").write_text(json.dumps(data))
    log = work / "mock.log"
    def run(text, ok):
        log.write_text(text)
        r = subprocess.run([sys.executable, str(ROOT / "scripts/verify-replay-result.py"),
                            str(work), str(log)], text=True, capture_output=True)
        assert (r.returncode == 0) == ok, r
    run(good, True)
    run(good.replace("0 verified reuses", "1 verified reuses"), False)
    run(good.replace(f"::group::official replay {order[-1]}\n", ""), False)
    run(good.replace("propext, Classical.choice, Quot.sound", "propext, sorryAx"), False)
    (work / (order[-1] + ".olean")).write_bytes(b"tampered mock")
    run(good, False)
print("5 replay-result gate MOCK scenarios PASS (not actual kernel verification)")
