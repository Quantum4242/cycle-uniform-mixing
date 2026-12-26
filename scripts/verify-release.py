#!/usr/bin/env python3
"""Check the exact private candidate package and optionally stage its Lean sources."""
from __future__ import annotations
import argparse
import csv
import hashlib
import json
from pathlib import Path
import re
import shutil

ROOT = Path(__file__).resolve().parents[1]
PIN = "8c85a3f2aea82c270a986ab4482adef2d9c31cc2"
COUNT = 361
LINES = 41101
BYTES = 1800206
NAME = re.compile(r"CyclePilot[A-Za-z0-9_]+\Z")
FORBIDDEN = re.compile(r"\b(?:sorry|admit|native_decide)\b|^\s*(?:private\s+)?axiom\b", re.M)


def require(condition, message):
    if not condition:
        raise SystemExit(message)


def digest(data):
    return hashlib.sha256(data).hexdigest()


def git_blob(data):
    return hashlib.sha1(b"blob " + str(len(data)).encode() + b"\0" + data).hexdigest()


def safe_file(rel):
    p = Path(rel)
    require(not p.is_absolute() and ".." not in p.parts, f"Unsafe path: {rel}")
    q = ROOT / p
    require(q.is_file() and not q.is_symlink(), f"Missing/nonregular file: {rel}")
    require(q.resolve().is_relative_to(ROOT), f"Escaping path: {rel}")
    return q


def main():
    arg = argparse.ArgumentParser()
    arg.add_argument("--stage", type=Path, help="Copy the verified Lean sources to a fresh Lake directory")
    args = arg.parse_args()

    # Package-wide hash ledger (except the ledger itself).
    sums = safe_file("SHA256SUMS").read_text().splitlines()
    names = set()
    for row in sums:
        m = re.fullmatch(r"([0-9a-f]{64})  (.+)", row)
        require(m is not None, f"Bad checksum row: {row}")
        expected, rel = m.groups()
        require(rel not in names and rel != "SHA256SUMS", f"Duplicate/invalid checksum path: {rel}")
        names.add(rel)
        require(digest(safe_file(rel).read_bytes()) == expected, f"Package checksum mismatch: {rel}")

    provenance = json.loads(safe_file("PROVENANCE.json").read_text())
    require(provenance["source_snapshot"] == PIN, "Unexpected source snapshot")
    require(provenance["static_project_import_closure"]["module_count"] == COUNT, "Unexpected source count")
    require(provenance["static_project_import_closure"]["physical_lines"] == LINES, "Unexpected line count")
    require(provenance["static_project_import_closure"]["source_bytes"] == BYTES, "Unexpected byte count")
    for rel, record in provenance["exact_helper_and_upstream_blobs"].items():
        require(git_blob(safe_file(rel).read_bytes()) == record["git_blob_sha1"],
                f"Exact helper/upstream blob mismatch: {rel}")

    raw = safe_file("SOURCE-MANIFEST.tsv").read_text().splitlines()
    require(f"# source_commit={PIN}" in raw, "Manifest snapshot mismatch")
    rows = list(csv.DictReader((x for x in raw if not x.startswith("#")), delimiter="\t"))
    require(len(rows) == COUNT, "Wrong manifest row count")
    order = safe_file("MODULES.txt").read_text().splitlines()
    require(order == [r["module"] for r in rows] and len(set(order)) == COUNT, "Bad module order")
    require(order[-1] == "CyclePilotAllCycleTheorem", "Root theorem is not last")
    actual = {p.name for p in (ROOT / "lean").iterdir()}
    require(actual == {f"{n}.lean" for n in order}, "Unexpected/missing Lean source")
    seen = set()
    direct_external = set()
    total_lines = total_bytes = 0

    for row in rows:
        n = row["module"]
        require(NAME.fullmatch(n) is not None, f"Bad module name: {n}")
        p = safe_file(f"lean/{n}.lean")
        b = p.read_bytes()
        s = b.decode("utf-8")
        lines = b.count(b"\n") + int(bool(b) and not b.endswith(b"\n"))
        total_lines += lines
        total_bytes += len(b)
        require(lines == int(row["physical_lines"]) and len(b) == int(row["source_bytes"]),
                f"Source length mismatch: {n}")
        require(digest(b) == row["sha256"] and git_blob(b) == row["git_blob_sha1"],
                f"Pinned source mismatch: {n}")
        require(not FORBIDDEN.search(s), f"Forbidden proof source pattern: {n}")
        imports = {v for m in re.finditer(r"^import[ \t]+([^\n]+)", s, re.M) for v in m.group(1).split()}
        deps = sorted(v for v in imports if v.startswith("CyclePilot"))
        require(deps == [x for x in row["project_imports"].split(",") if x],
                f"Static import mismatch: {n}")
        require(set(deps) <= seen, f"Non-topological source order: {n}")
        direct_external.update(v for v in imports if v.startswith("Mathlib."))
        seen.add(n)

    require(total_lines == LINES and total_bytes == BYTES, "Closure totals mismatch")
    cache = safe_file("dependencies/mathlib-cache-modules.txt").read_text().splitlines()
    require(direct_external <= set(cache), "Missing explicit Mathlib cache targets")
    require(all(re.fullmatch(r"Mathlib\.[A-Za-z0-9_.]+", x) for x in cache), "Bad cache target")
    require(provenance["final_source"]["sha256"] == rows[-1]["sha256"], "Final theorem hash mismatch")

    if args.stage:
        dst = args.stage.resolve()
        require(dst.is_dir(), f"Stage directory missing: {dst}")
        require(not list(dst.glob("CyclePilot*")), "Project source/object already present in stage directory")
        require(not dst.is_relative_to(ROOT), "Stage directory must not be inside the source package")
        for row in rows:
            n = row["module"]
            to = dst / f"{n}.lean"
            with safe_file(f"lean/{n}.lean").open("rb") as inp, to.open("xb") as out:
                shutil.copyfileobj(inp, out)
            require(digest(to.read_bytes()) == row["sha256"], f"Stage copy mismatch: {n}")
    print(f"PASS: {COUNT} pinned Lean sources, {LINES} physical lines, {BYTES} bytes; static import order and package hashes verified")


if __name__ == "__main__":
    main()
