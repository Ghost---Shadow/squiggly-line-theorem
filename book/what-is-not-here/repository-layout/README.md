# Repository layout

**In the repository:** [`lakefile.lean`](../../lakefile.lean), [`SquigglyLine.lean`](../../SquigglyLine.lean).
**You need:** nothing.

> **Why it matters.** To check a claim you need to find its file and build it.
>
> **Where it fits.** A reference page: where things are and how to build the proofs.

Where things are in this repository, and how to build the Lean proofs. The page is early access: a list, not a chapter.

## Where things are

| Path | Contents |
|---|---|
| `book/` | the book: a guided tour of the proofs, chapter by chapter, with the scripts that build its PDF |
| `book/the-squiggly-line-theorem/` | the first part of the book: the proof of the theorem, with its figures and notebooks |
| `book/lean-tests/` | checks that each restyled statement says what its original said |
| `book/notes/lean/STYLE.md` | how every statement is written |
| `book/reading-the-proofs/reading-a-proof/Style.lean` | the proof step `unfold_named_pieces`, and the names `RealFunction` and `PI` |
| `book/tools/StatementFingerprint.lean` | the check that a restyle changed no statement |
| `book/notes/lean/RENAMES.txt` | old and new names of the definitions |
| `book/lakefile.lean` | the Lean project: each folder of a page of the book holds the proofs, figures and notebooks of the page |
| `book/rules-of-thumb/` | a checklist for a training run, sharded by kind of model, its formulas, a page with sliders, an index from each page of the book to its rules, and the same folder as a Claude skill (`SKILL.md`) with a calculator |
| `paper/` | a NeurIPS-format draft of the paper |
| `book/details-folds/RESOLUTION/README.md` | the findings in full |
| `book/<part>/<page>/README.md` | a page of the book; its figures, notebooks and Lean files are in the same folder |
| `book/what-is-not-here/wishlist/README.md` | what this repository leaves open, each item marked open, known but not formalised, or measured |
| `book/details-folds/EXPERIMENT_LOG/README.md`, `book/what-is-not-here/literature-survey/README.md` | a re-run of every script with raw output; related work |
| `scripts/curves.py` | shared sine-curve geometry, with an exact point-to-curve distance |
| `scripts/` (experiments) | the scripts listed above |
| `scripts/` (other) | the first exploratory code, kept as a record |
| `book/figures/` | figures that no single page owns |

## Building the proofs

[`book/`](../../README.md) is also a Lean 4 project on Mathlib (`book/lakefile.lean`). There is no `sorry`, and each
theorem depends only on Lean's three standard axioms (`scripts/print_axioms.py --check`). The Lean files sit in the folder
of the page of the book that explains them, next to its figures and its notebooks. The first build downloads Mathlib:

```bash
cd book
lake exe cache get
lake build
```

`lake build` passes with Lean 4.36.0-rc1 and the Mathlib commit pinned in
[`book/lake-manifest.json`](../../lake-manifest.json). Every push is built from scratch by CI, which fails on any `sorry`.
How the Lean code is written is in [`book/notes/lean/STYLE.md`](../../notes/lean/STYLE.md) and in the chapter
[How to read a proof here](../../reading-the-proofs/reading-a-proof/README.md).
