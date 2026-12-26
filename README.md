# Uniform Average Mixing of Continuous-Time Quantum Walks on All Cycle Graphs — Lean formal proof and reproduction package

This repository contains the machine-checked cycle graph theorem and its standalone reproduction package. See [verification evidence](VERIFICATION.md), [rights and third-party material](RIGHTS.md), and [mathematical references](REFERENCES.md). The account hosting this repository does not establish the author byline of a separate anonymous manuscript.

## Paper and reproducibility files

- [English paper](artifacts/paper-en.pdf) · [中文论文](artifacts/paper-zh.pdf)
- [Complete mathematical supplement](artifacts/mathematical-supplement.pdf)
- [Standalone Lean reproduction ZIP](artifacts/lean-reproduction.zip) · [Exact arithmetic certificates](artifacts/arithmetic-certificates.zip)
- [Editable LaTeX sources and artifact checksums](artifacts/README.md)
- [C30 figure data and numerical reproduction](artifacts/c30-illustration.zip)

The manuscript titles and running headers follow the established term “uniform average mixing”. A subsequent editorial audit added direct attribution to Kuprel’s finite cosine quadrature, corrected the supplement’s public reproduction commands, and released the C30 figure inputs and verifier. All mathematical formulas, Lean source, and verification results remain unchanged. The initially published version remains available at commit `d74abbf55ec40e9fcc62e64f11ff8dc240ceac51`.

All three manuscripts omit personal bylines and include an AI-use disclosure. The formal result is verified; external peer review and priority are separate questions.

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
- Independent standalone clean validation passed on [GitHub Actions run #1](https://github.com/Quantum4242/cycle-uniform-mixing/actions/runs/51961093053), exact source commit `8091596127e24b41b54869ecb698eb7807d0ad08`: **361 fresh compilations and 361 official leanchecker replays, zero checked-object reuse**. The final gate rechecked the exact source, object and import manifests. Four final exported theorem axiom reports contain only `propext`, `Classical.choice`, `Quot.sound`; all other actual axiom reports are standard or axiom-free. Current documentation changes preserve all verified Lean and replay-tool bytes.
- The larger 423-module development tree separately completed a full clean compiler and official-checker replay; it is not distributed here. These are formal verification results, not peer review or a claim of exclusive priority.

The source closure excludes 62 unrelated or alternative development modules. Except for the documented comment-only sanitization, no original source edits, theorem weakening, fabricated premises, development histories or local build artifacts are included. No `sorry`, `admit`, `native_decide`, or new axioms are permitted; the static verifier checks those source patterns and the replay driver checks actual compilation and official replay.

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

It also checks the final theorem's actual axiom reports and exact replay manifest. The included GitHub Actions workflow is manual-only; the unchanged workflow completed the successful standalone run linked above.

## 中文说明

本形式化复现包证明全体普通环图 $n\ge3$ 的严格正实际时间随机平均均匀混合存在性；并给出至多 $\lfloor n/2\rfloor+1$ 个互异正权重采样时刻。它只包含主定理的 361 个必要静态导入模块及复现脚本，不包含其他研究记录。独立全新 GitHub 回放已通过：361 个模块全部重新编译并通过官方 leanchecker，零证明对象复用，最终定理仅依赖 Lean 标准公理。完整验证证据见 `VERIFICATION.md`。

The reproduction-package `SHA256SUMS` covers all audited reproduction-package files except itself. The build scripts verify both this ledger and each Lean source against its packaged Git blob and SHA-256; exact helper and upstream dependency files are separately identified in `PROVENANCE.json`.
