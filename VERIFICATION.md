# Verification evidence

## Standalone reproduction package — full clean PASS

This is an actual successful compiler and official kernel replay, not a static source scan or a mock test.

- Workflow: [manual GitHub Actions run #1](https://github.com/Quantum4242/cycle-uniform-mixing/actions/runs/51961093053)
- Official job: [160654320406](https://github.com/Quantum4242/cycle-uniform-mixing/actions/runs/51961093053/job/160654320406)
- Exact checked-out source commit: [8091596127e24b41b54869ecb698eb7807d0ad08](https://github.com/Quantum4242/cycle-uniform-mixing/commit/8091596127e24b41b54869ecb698eb7807d0ad08).
- Verified package Git tree: `57f2401fdf9cf423250cc18b529fd425ca97a842`.
- Completed: 2026-12-26 15:26:44 UTC.
- Lean v4.36.0 (`611c117bfaf7b7ae1cfcf246ce6fba31e8f509e9`) and Mathlib (`fc4f59e577feb1a4956671bc04ac18aaaf8cd842`).

Raw job-log verification found:

| Evidence | Result |
|---|---:|
| Unique actual compiler groups | 361 |
| Unique official leanchecker groups | 361 |
| Compiler and checker module-order equality | exact |
| Reused verified project objects | 0 |
| Nonempty standard-axiom audit reports | 1,325 |
| Explicit axiom-free audit reports | 2 |
| Unexpected axioms | 0 |

Terminal replay evidence:

```
PASS: 361 freshly compiled/replayed, 0 verified reuses, 361 total
PASS: exact full replay groups, fresh-only summary, all final standard axiom audits, and source/object/dependency manifest verified
```

The four principal exported theorem audits all list exactly `[propext, Classical.choice, Quot.sound]`:

- `CyclePilotAllCycles.finiteUniform_double_all`
- `CyclePilotAllCycles.finiteUniform_all`
- `CyclePilotAllCycles.finiteUniform_all_order`
- `CyclePilotAllCycles.finiteUniform_all_bounded`

The complete 361-module static import closure contains 41,101 physical Lean source lines. The final theorem SHA-256 is `4bd3fba521a218f734bc773ea36ac1b01199399ea75e5a3a727873b862290a19`. The source and replay tools remain byte-identical to the successful commit; post-verification updates are documentation/ledger only. No previous project proof objects are necessary. Public external toolchain/dependency downloads are part of the pinned environment setup.

The wider 423-module development tree also completed clean compilation and official checker replay with zero project-object reuse. That separate tree is not included in this distribution.

This verification establishes the formal theorem stated in the exported Lean source using standard Lean axioms. It does not establish peer review, priority, an optimal support bound, instantaneous uniformity or a general graph classification.
