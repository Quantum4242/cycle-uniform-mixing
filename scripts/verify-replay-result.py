#!/usr/bin/env python3
"""Validate a completed actual full replay, not the mock or dry-run test."""
from __future__ import annotations
import csv
import hashlib
import json
from pathlib import Path
import re
import sys

ROOT = Path(__file__).resolve().parents[1]
allowed = {"propext", "Classical.choice", "Quot.sound"}
required = {
    "CyclePilotAllCycles.finiteUniform_double_all",
    "CyclePilotAllCycles.finiteUniform_all",
    "CyclePilotAllCycles.finiteUniform_all_order",
    "CyclePilotAllCycles.finiteUniform_all_bounded",
}


def require(condition, message):
    if not condition:
        raise SystemExit(message)


def main():
    work, log_path = map(Path, sys.argv[1:])
    log = log_path.read_text()
    order = (ROOT / "MODULES.txt").read_text().splitlines()
    require("PASS: 361 freshly compiled/replayed, 0 verified reuses, 361 total" in log.splitlines(),
            "Missing full-replay PASS summary")
    require(re.findall(r"^::group::compile (CyclePilot[A-Za-z0-9_]+)$", log, re.M) == order,
            "Actual compiler groups do not match exact module order")
    require(re.findall(r"^::group::official replay (CyclePilot[A-Za-z0-9_]+)$", log, re.M) == order,
            "Actual checker groups do not match exact module order")
    reports = {}
    for name, xs in re.findall(r"'([^']+)' depends on axioms:\s*\[([^\]]*)\]", log, re.M):
        axioms = {x.strip() for x in xs.split(",") if x.strip()}
        require(axioms <= allowed, f"Unexpected axioms in {name}: {axioms}")
        reports[name] = axioms
    require(required <= reports.keys(), "Missing final theorem axiom audits")
    require(all(reports[n] == allowed for n in required), "Unexpected final theorem axiom reports")
    data = json.loads((work / ".qmix-replay-manifest.json").read_text())
    provenance = json.loads((ROOT / "PROVENANCE.json").read_text())
    require(data["head"] == provenance["source_snapshot"], "Replay source snapshot mismatch")
    require(data["identity"]["lean_rev"] == provenance["toolchain"]["lean_revision"], "Lean pin mismatch")
    require(data["identity"]["mathlib_rev"] == provenance["toolchain"]["mathlib_revision"], "Mathlib pin mismatch")
    require(set(data["modules"]) == set(order), "Replay manifest module set mismatch")
    raw = (ROOT / "SOURCE-MANIFEST.tsv").read_text().splitlines()
    for row in csv.DictReader((x for x in raw if not x.startswith("#")), delimiter="\t"):
        entry = data["modules"][row["module"]]
        require(entry["source"] == row["sha256"], f"Replay source hash mismatch: {row['module']}")
        require(sorted(entry["deps"]) == sorted(x for x in row["project_imports"].split(",") if x),
                f"Lean-resolved project import mismatch: {row['module']}")
        for name, sha in entry["objects"].items():
            p = work / name
            require(p.is_file() and not p.is_symlink() and p.parent == work,
                    f"Missing/unsafe replay object: {name}")
            require(hashlib.sha256(p.read_bytes()).hexdigest() == sha, f"Replay object hash mismatch: {name}")
    print("PASS: exact full replay groups, fresh-only summary, all final standard axiom audits, and source/object/dependency manifest verified")


if __name__ == "__main__":
    main()
