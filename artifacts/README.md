# Publication files and reproduction downloads

## Anonymous research manuscripts

**Uniform Average Mixing of Continuous-Time Quantum Walks on All Cycle Graphs** / **全体环图上连续时间量子行走的均匀平均混合**
- [English paper](paper-en.pdf) (21 pages)
- [中文论文](paper-zh.pdf) (21 pages)
- [Mathematical supplement](mathematical-supplement.pdf) (54 pages)

The editorial revision preserves all mathematical formulas and the 21/21/54-page layout. It adds direct literature attribution, accessible reproduction commands and C30 numerical figure data. The original publication and title-only revision remain in Git history. All three are compiled publication-layout documents, without a personal byline, affiliation, contact details or PDF-author metadata. AI-use disclosure appears at the end of the substantive text. These are machine-checked research results with internal mathematical review, not a claim of external peer review or exclusive priority.

## Editable sources and reproducibility
- [English LaTeX source](paper-en-latex.zip)
- [中文 LaTeX 源码](paper-zh-latex.zip)
- [Mathematical supplement LaTeX source](mathematical-supplement-latex.zip)
- [Standalone Lean reproduction source](lean-reproduction.zip), the source-only distribution from commit `9e62d1fd70401ca22cfb47caf7ee6c5e8656c587` before publication artifacts were attached. Its 361 Lean sources and replay tools match the clean verified snapshot; the ZIP excludes these PDFs and other release downloads.
- [Independent arithmetic certificate archive](arithmetic-certificates.zip); run `python3 verify_all_arithmetic.py` after extracting. It checks the 34 doubled-odd seeds, four fixed small-cycle witnesses and ten fixed dyadic root arrays.

- [C30 numerical illustration source and original data](c30-illustration.zip); extract and run `python3 c30_verify.py` using mpmath. The figure can be regenerated using the recorded NumPy, SciPy, mpmath and Matplotlib versions; it is a numerical illustration, not a rigorous equality certificate.

Run `sha256sum -c SHA256SUMS` in this directory to check the release artifacts. The separate [root reproduction ledger](../SHA256SUMS) pins Lean source and tooling. Read the [actual verification record](../VERIFICATION.md) and [rights and third-party notices](../RIGHTS.md). No extra license is granted by this directory.
