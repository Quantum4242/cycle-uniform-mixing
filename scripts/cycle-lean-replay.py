#!/usr/bin/env python3
"""Manual checked project replay; run in the pinned lake env with LEAN_PATH including cwd."""
import argparse
import hashlib
import json
from pathlib import Path
import re
import shutil
import subprocess
import sys
import time

SCHEMA = 1
NAME = re.compile(r"CyclePilot[A-Za-z0-9_]+\Z")
HEX = re.compile(r"[0-9a-f]{64}\Z")
MANIFEST = Path(".qmix-replay-manifest.json")
CWD = Path.cwd()


def digest(path):
    with Path(path).open("rb") as stream:
        return hashlib.file_digest(stream, "sha256").hexdigest()


def object_hashes(name):
    paths = sorted(Path(".").glob(name + ".olean*"))
    if not Path(name + ".olean").is_file():
        raise ValueError(f"missing object for {name}")
    if any(p.is_symlink() or not p.is_file() for p in paths):
        raise ValueError(f"unexpected object kind for {name}")
    return {p.name: digest(p) for p in paths}


def clear_objects(name=None):
    for p in Path(".").glob((name or "CyclePilot*") + ".olean*"):
        p.unlink()


def get_dependencies(name, earlier):
    # Lean itself parses imports and resolves direct dependencies; no regex import parser.
    output = subprocess.check_output(["lean", "--deps", name + ".lean"], text=True)
    deps = set()
    for line in output.splitlines():
        p = Path(line.strip()).resolve()
        if p.name.startswith("CyclePilot") and p.suffix == ".olean":
            if p.parent != CWD or p.stem not in earlier:
                raise ValueError(f"{name}: unexpected project dependency {p.name}")
            deps.add(p.stem)
        elif p.parent == CWD and p.suffix == ".olean":
            raise ValueError(f"{name}: untracked local dependency {p.name}")
    return sorted(deps)


def fingerprint(lean_rev, mathlib_rev):
    return {
        "lean_rev": lean_rev,
        "mathlib_rev": mathlib_rev,
        "driver": digest(__file__),
        "lean": digest(shutil.which("lean")),
        "leanchecker": digest(shutil.which("leanchecker")),
        "lake_manifest": digest("lake-manifest.json"),
    }


def previous_manifest(identity):
    try:
        data = json.loads(MANIFEST.read_text())
        if data["schema"] != SCHEMA or data["identity"] != identity:
            raise ValueError("schema or pinned environment mismatch")
        entries = data["modules"]
        if not isinstance(entries, dict) or not entries:
            raise ValueError("empty or malformed module manifest")
        for name, entry in entries.items():
            if not NAME.fullmatch(name) or not HEX.fullmatch(entry["source"]):
                raise ValueError("malformed module/source hash")
            if (not isinstance(entry["deps"], list) or
                    any(d not in entries or d == name for d in entry["deps"])):
                raise ValueError("malformed dependency manifest")
            if object_hashes(name) != entry["objects"]:
                raise ValueError(f"object hash mismatch for {name}")
        return entries
    except (OSError, ValueError, KeyError, TypeError, AttributeError) as e:
        print(f"Incremental cache unavailable: {e}; full replay.", flush=True)
        return None


def command(label, argv):
    print(f"::group::{label}", flush=True)
    start = time.monotonic()
    try:
        subprocess.run(argv, check=True)
    finally:
        print(f"elapsed: {time.monotonic() - start:.2f}s\n::endgroup::", flush=True)


def main():
    p = argparse.ArgumentParser(description=__doc__)
    p.add_argument("--mode", choices=("full", "incremental"), default="full")
    p.add_argument("--lean-rev", required=True)
    p.add_argument("--mathlib-rev", required=True)
    p.add_argument("--head", required=True)
    p.add_argument("modules", nargs="+")
    args = p.parse_args()
    names = args.modules
    if len(set(names)) != len(names) or any(not NAME.fullmatch(n) for n in names):
        raise ValueError("invalid/duplicate project module names")
    ident = fingerprint(args.lean_rev, args.mathlib_rev)
    old = previous_manifest(ident) if args.mode == "incremental" else None
    # A failed or interrupted invocation must not publish a new success manifest.
    MANIFEST.unlink(missing_ok=True)
    if old is None:
        clear_objects()
        old = {}
    else:
        # Never leave unmanifested project objects available for import.
        for path in Path(".").glob("CyclePilot*.olean*"):
            name = path.name.split(".olean", 1)[0]
            if name not in old or name not in names:
                path.unlink()
    rebuilt = set()
    entries = {}
    for name in names:
        src = Path(name + ".lean")
        if src.is_symlink() or not src.is_file():
            raise ValueError(f"missing or unexpected source {src}")
        source = digest(src)
        prior = old.get(name)
        reuse = (prior is not None and source == prior["source"] and
                 all(d in entries and d not in rebuilt for d in prior["deps"]))
        if reuse:
            deps = get_dependencies(name, entries)
            reuse = deps == prior["deps"]
        if reuse:
            print(f"Reuse checked {name}", flush=True)
        else:
            clear_objects(name)
            command(f"compile {name}", ["lean", "-o", name + ".olean", str(src)])
            deps = get_dependencies(name, entries)
            rebuilt.add(name)
        entries[name] = {"source": source, "objects": object_hashes(name), "deps": deps}
    # Preserve the old workflow's two-phase compile-then-official-replay order.
    for name in names:
        if name in rebuilt:
            command(f"official replay {name}", ["leanchecker", "--verbose", name])
    # Re-hash immediately before committing the manifest.
    for name, item in entries.items():
        if digest(name + ".lean") != item["source"] or object_hashes(name) != item["objects"]:
            raise ValueError(f"source or object changed during replay: {name}")
    result = {"schema": SCHEMA, "identity": ident, "head": args.head, "modules": entries}
    tmp = MANIFEST.with_suffix(".tmp")
    tmp.write_text(json.dumps(result, indent=2, sort_keys=True) + "\n")
    tmp.replace(MANIFEST)
    print(f"PASS: {len(rebuilt)} freshly compiled/replayed, "
          f"{len(names) - len(rebuilt)} verified reuses, {len(names)} total", flush=True)


if __name__ == "__main__":
    try:
        main()
    except (OSError, ValueError, subprocess.CalledProcessError) as exc:
        print(f"Replay failed: {exc}", file=sys.stderr)
        sys.exit(1)
