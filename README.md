# Exact random-time uniform mixing on all cycle graphs — private Lean release candidate

**Private candidate. Do not publish.** Project authorship, release/DOI metadata, project-wide licensing and the final publication decision are pending. See `LICENSE-PENDING.md`, `third_party/NOTICES.md`, and `REFERENCES.md`.

## Formal result

For every ordinary simple unweighted cycle graph $C_n$, $n\ge3$, with adjacency matrix $A$, there is a finite probability law on strictly positive real observation times such that the expected continuous-time quantum-walk transition probability from any vertex to any other vertex is exactly $1/n$.

The stronger support theorem gives a nonempty finite set of **distinct** strictly positive times with strictly positive normalized weights and at most $\lfloor n/2\rfloor+1$ support points. This is an upper bound, not an optimal-support classification.

Entry point: [`lean/CyclePilotAllCycleTheorem.lean`](lean/CyclePilotAllCycleTheorem.lean).

```lean
CyclePilotAllCycles.finiteUniform_all_order
CyclePilotAllCycles.finiteUniform_all_bounded
```

The primary statement is `finiteUniform_all_order (n : ℕ) (hn : 3≤n) : @residueLaw n ⟨by omega⟩`. The exact law is defined in [`lean/CyclePilotCanonicalRadicalLift.lean`](lean/CyclePilotCanonicalRadicalLift.lean), using the ordinary modulo-n cycle adjacency and actual matrix exponential in [`lean/CyclePilotFourier.lean`](lean/CyclePilotFourier.lean) and [`lean/CyclePilotMatrix.lean`](lean/CyclePilotMatrix.lean). A single time law works for all vertex pairs.

No instantaneous uniform mixing, ordinary infinite-time Cesàro mixing, algebraic-time optimality, general graph classification or smooth-density claim is asserted here.

## Source snapshot and validation status

- Source snapshot: `8c85a3f2aea82c270a986ab4482adef2d9c31cc2`. This is the exact **361-module static import closure** (41,101 physical source lines), flattened into `lean/`; 360 files match original Git blobs exactly, and one same-length module documentation comment in `CyclePilotRelation.lean` was sanitized without changing executable Lean code. `SOURCE-MANIFEST.tsv` records original relative paths, ordered direct project imports, packaged Git blob and SHA-256 hashes; `PROVENANCE.json` records the comment-only difference.
- Final theorem source SHA-256: `4bd3fba521a218f734bc773ea36ac1b01199399ea75e5a3a727873b862290a19`.
- The exact final theorem was compiled with pinned Lean 4.36.0 and passed the official leanchecker locally. The four exported axiom reports contain only `propext`, `Classical.choice`, `Quot.sound`. The corresponding full research tree's checked incremental GitHub validation passed 31 fresh module builds/replays plus 392 verified reuses (423 total), including the exact final theorem source.
- The separate 423-module full clean replay is not claimed as completed by this candidate. This newly extracted 361-module standalone clean replay has not yet been executed; package verification and replay-driver mock tests are distinct from real Lean compilation. The proof's publication/priority assessment remains separate.

The source closure excludes 62 unrelated or alternative private research modules. Except for the documented comment-only sanitization, no original source edits, theorem weakening, fabricated premises, private histories or local build artifacts are included. No `sorry`, `admit`, `native_decide`, or new axioms are permitted; the static verifier checks those source patterns and the replay driver checks actual compilation and official replay.

## Replay on Linux x86_64

Prerequisites: Bash, Python 3.11+, Git, curl, tar with zstd, flock, timeout, and network access to public Lean/Mathlib releases and dependency repositories/cache. The package has no bundled binaries.

```bash
# No network, no actual Lean build: checks exact source bytes/order and mock driver tests.
bash scripts/replay.sh --dry-run

# Full clean compile and official replay of all 361 project modules.
# Uses a new scratch directory; no prior project .olean is reused.
bash scripts/replay.sh
```

Optionally supply a **new, nonexistent** directory using `--work-dir /path/to/new-replay`. The script leaves its logs and verified-object manifest there. The pinned environment is Lean 4.36.0 revision `611c117bfaf7b7ae1cfcf246ce6fba31e8f509e9` and Mathlib revision `fc4f59e577feb1a4956671bc04ac18aaaf8cd842`. The Mathlib dependency lockfile and lean-toolchain are copied exactly from that immutable upstream revision.

The full replay must print:

```text
PASS: 361 freshly compiled/replayed, 0 verified reuses, 361 total
```

It also checks the final theorem's actual axiom reports and exact replay manifest. The included GitHub Actions workflow is manual-only; it is a candidate workflow and has not been executed here.

## 中文说明

该私有候选包证明全体普通环图 $n\ge3$ 的严格正实际时间随机平均均匀混合存在性；并给出至多 $\lfloor n/2\rfloor+1$ 个互异正权重采样时刻。它只包含主定理的 361 个必要静态导入模块及复现脚本，不包含其他研究记录。最终 Lean 证明已完成本地及原研究仓库增量验证，本候选包独立全新回放与公开授权仍待完成。

The package-wide `SHA256SUMS` covers all candidate files except itself. The build scripts verify both this ledger and each Lean source against its packaged Git blob and SHA-256; exact helper and upstream dependency files are separately identified in `PROVENANCE.json`.
