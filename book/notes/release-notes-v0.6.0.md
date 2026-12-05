## Highlights

- **Ten new chapters (50 to 59), 59 in all.** The egg carton (the squiggly line theorem for a surface with random phases: steeper and no better in full; closer for one term, under a squeeze and with one dominant term, since without one a draw can cancel; the four claims as one statement; and the same for any number of inputs), sums of waves and fractal curves, heat (smoothing as a way to be less steep; noise on the input is heat), gated layers (SwiGLU: a gated unit multiplies, the swish near zero, a ReLU layer needs more units as the error falls, squiggles per parameter), and six chapters on long context (positions that carry over, attending to less, keeping what was computed, putting less in, a state instead of a context, the prompt).
- **821 theorems**, built by `lake build` with only the three standard axioms (checked by `scripts/print_axioms.py` and CI). New files: egg carton, hyper egg carton, Fourier series, SwiGLU and its trade, the heat equation and its sandwich, and long context (bounds, state, positions).
- **Every chapter now has a Lean proof, an experiment in a notebook, an explanatory diagram and measured results with graphs.** 49 diagrams were added to chapters 1 to 49, and `book/tools/check_book.py` fails a chapter that lacks any of the four.
- **Python lives in notebooks, not scripts.** Twelve experiment scripts and nine diagram scripts were moved into notebooks (outputs compared with the originals, mostly byte for byte); a `.py` file is now only tooling or utils.
- **A search tool over the theorems** (`scripts/find_theorem.py`, `book/notes/theorem-index.md`) and a **bibliography** with a citation syntax, a check, and 15 entries checked against their sources.
- **Predictions before runs, and misses reported.** The SwiGLU notebook missed two predictions (51 checks passed); the long-context notebook missed one prediction and one control threshold; the heat notebook found three things its page did not say. Each is in its chapter.
- **Corrections made along the way:** the proposal's claim that SwiGLU makes fewer squiggles per parameter is now "measured, not proved" and mixed; the B4 dropped-share bound is measured sharp for softmax weights; the A2 far-share bound is loose by about 100 at small penalties; the Performer rejects the cosine features the proposal describes; the key-value cache has no originating paper.

## Not done

Rubber discs (the first priority) wait for a graphics-card run; the crossings lower bound for lacunary sums and the F2 item of long context have no Lean statement; 54 chapters have no Bibliography section yet. The list for next week is `book/notes/handoff-2026-12-02.md`.

**Full Changelog**: https://github.com/Ghost---Shadow/squiggly-line-theorem/compare/v0.5.0...v0.6.0
