#!/usr/bin/env bash
# Private release candidate: full project replay only, in a new scratch directory.
set -euo pipefail
ROOT="$(cd -- "$(dirname -- "${BASH_SOURCE[0]}")/.." && pwd -P)"
SOURCE_COMMIT="8c85a3f2aea82c270a986ab4482adef2d9c31cc2"
LEAN_REV="611c117bfaf7b7ae1cfcf246ce6fba31e8f509e9"
MATHLIB_REV="fc4f59e577feb1a4956671bc04ac18aaaf8cd842"

if [[ "${1:-}" == "--dry-run" ]]; then
  [[ $# -eq 1 ]]
  python3 "$ROOT/scripts/verify-release.py"
  python3 "$ROOT/scripts/test-cycle-lean-replay.py"
  python3 "$ROOT/scripts/test-release-result.py"
  echo "DRY RUN PASS: source/package integrity and 10 mock driver scenarios and 5 mock result-gate scenarios only."
  echo "No network, no Lean compilation, no official checker replay."
  exit 0
fi

python3 "$ROOT/scripts/verify-release.py"
python3 "$ROOT/scripts/test-cycle-lean-replay.py"
python3 "$ROOT/scripts/test-release-result.py"
if [[ $# -eq 0 ]]; then
  work="$(mktemp -d "${TMPDIR:-/tmp}/cycle-uam-full-replay.XXXXXX")"
elif [[ $# -eq 2 && "$1" == "--work-dir" ]]; then
  # Refuse an existing path; no deletion or reuse of a user's workspace.
  mkdir -- "$2"
  work="$(cd -- "$2" && pwd -P)"
else
  echo "Usage: bash scripts/replay.sh [--dry-run | --work-dir NEW_DIRECTORY]" >&2
  exit 2
fi
case "$work/" in "$ROOT/"*) echo "Work directory must be outside source package" >&2; exit 2;; esac
echo "Full replay workspace: $work"
cd "$work"
bash "$ROOT/scripts/cycle-lean-bootstrap.sh"
export PATH="$work/LeanCycleToolchain/lean-4.36.0-linux/bin:$PATH"
cd "$work/CycleMathlib"
cmp -- lake-manifest.json "$ROOT/dependencies/mathlib-lake-manifest.json"
cmp -- lean-toolchain "$ROOT/dependencies/mathlib-lean-toolchain"
mapfile -t cache_modules < "$ROOT/dependencies/mathlib-cache-modules.txt"
lake exe cache get "${cache_modules[@]}"
python3 "$ROOT/scripts/verify-release.py" --stage "$work/CycleMathlib"
mapfile -t modules < "$ROOT/MODULES.txt"
[[ ${#modules[@]} -eq 361 ]]
lake env bash -c 'set -euo pipefail
  export LEAN_PATH="$LEAN_PATH:$PWD"
  driver="$1"; head="$2"; lean_rev="$3"; mathlib_rev="$4"; shift 4
  python3 "$driver" --mode full --head "$head" --lean-rev "$lean_rev" --mathlib-rev "$mathlib_rev" "$@"' \
  _ "$ROOT/scripts/cycle-lean-replay.py" "$SOURCE_COMMIT" "$LEAN_REV" "$MATHLIB_REV" "${modules[@]}" 2>&1 | tee "$work/replay.log"
python3 "$ROOT/scripts/verify-replay-result.py" "$work/CycleMathlib" "$work/replay.log"
cmp -- lake-manifest.json "$ROOT/dependencies/mathlib-lake-manifest.json"
  echo "Replay evidence retained in: $work"
