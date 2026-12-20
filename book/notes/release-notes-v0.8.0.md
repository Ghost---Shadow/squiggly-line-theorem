## Highlights

- **Chapter 61, double descent**, 61 chapters in all: the five pages on the peak made into one chapter. What the height of the peak means, which side of it is better, where the best small model is, and what the peak says about wrong labels.
- **Rules of thumb: a checklist for a training run.** `book/rules-of-thumb/` has 93 rules in 13 groups, each with what practitioners say, what the model of the book says (labelled proved, measured, argued or recollected) and the page to read. A formulas page turns one setting into another, a page with sliders (three.js, kept in the repository, and on the web site at `rules-of-thumb/widget/`) lets a reader play with them, and a generated index goes from every page of the book to its rules. CI fails when a page changes and was not read again for rules. Work in progress, and it says so.
- **The checklist as a Claude skill**, `.claude/skills/training-rules-of-thumb/`, with a calculator. The README says how to install it.
- **1037 theorems** (913 in v0.7.0), built by `lake build` with only the three standard axioms. 17 need no axiom at all, and a page says which and why the others cannot do without.
- **The two sides of the peak.** Left against right is two straight lines in the noise variance. In the Gaussian-features model the best model on the left is half way to the peak when the signal energy falls as one over the square, and label noise moves it left. On the right, a target that fits in half the points is learned better on the left, and a signal spread over more features than points is worth a large model exactly when the signal per feature is above the noise per spare feature. Both recollected formulas held against 4000 simulated draws.
- **Noise on the double descent curve, and denoising a data set with it.** The author's three readings of the peak as one formula. Scores that point at wrong labels from a small and a large model; why no score of the training labels can tell a wrong label from a hard sample, and what from outside can; harm of one sample taken apart; at-risk test samples; distillation.
- **Stubbornness and steadfastness** in Lean, as two orders on one ellipse, and extended to the egg carton, where strengths and steadfastness numbers multiply.
- **When to stop training**, **test-time compute** and **looped transformers** each have a page, Lean and a notebook. A looped network is the wind tunnel run in a loop; keeping every loop's output gives the parabola from the tent loop and never a full series.
- **A tool that keeps quoted Lean current.** `scripts/sync_lean_blocks.py` finds every Lean statement quoted in a Markdown page that is no longer the text of its theorem, and rewrites it from the source. CI runs it.
- **Lean style ports** for the new files and sections: proof bodies and comments only, no statement changed.
- **Thirteen new experiment notebooks**, with their predictions committed before the runs.

## Predictions that failed

Reported as failed, not tuned. Each is in its page, with its numbers.

- Denoising: a narrow bump did not make the large model count a correct hard sample as harmful in most data sets (32% against a predicted 80%); at-risk test inputs do sit on a real bump (13%); the deciding rule with five held-out labels was right about a hard sample in 66% (80% predicted), and five labels were worse than one; a small student taught at fresh inputs was a little better than its teacher, not worse; flat waves were 9 points worse than `1/k` waves at the large shift, not 10.
- Noise on the curve: the noise estimate is not steadier away from the threshold.
- The two sides: for the `1/k` waves the right side wins in 55% of the draws at noise 0.2. For the egg carton: P2b and P3a.
- Looped networks: P4c and P4e; and a fold did not push the tokens apart again, at two sharpness values.
- Double descent for the egg carton: the two sine predictions.

## Not done

`PROGRESS.md` stands at 56%. The first priority for the week of 22 Dec is that Claude, given the skill and a training repository, fixes the hyperparameters; the skill's calculator still asks for numbers no repository holds. The checklist and its formulas are not pages of the web site or the PDF yet (the site does not draw MathJax); the links go to the repository. The pages the README links are not yet polished to the layout of the double-descent note. Eleven statements of the checklist are only argued. The open points are collected in `book/proposals/proposal-20261222.md`.

The clean build of this version has 162 web pages and a PDF of 1023 pages (151 and 870 in v0.7.0).
