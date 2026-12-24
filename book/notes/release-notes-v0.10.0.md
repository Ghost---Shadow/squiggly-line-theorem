# Release notes: v0.10.0 (24 Dec 2026)

The project is parked after this version. What is open, and how to pick it up, is in
[the hand-off of 24 Dec 2026](handoff-2026-12-24.md).

## Highlights

- **2253 theorems** (1041 in v0.9.0) in 279 Lean files (127), built by `lake build` with only the three
  standard axioms; 19 need no axiom at all. 262 notebooks (107), each with its predictions written before
  the run.
- **The pages of "If you train models" and of "What it connects to"** are rebuilt to the layout of the page
  on double descent as the travel peak: the theorem with the most dependencies first, a diagram for the
  mechanism, a graph of measured numbers next to each claim, and a table that says what is proved, measured,
  argued or open.
- **New pages, each with Lean, a notebook, diagrams and graphs:** two labels at one input (outside
  information is needed, proved); smoothing by heat and what it costs; the theorem for any function, with
  its instances; a denoiser that runs heat backwards; a wave in two valleys; a denoiser that can be trained
  on paper; a tent stack on a clock, the first model with every cell of its row proved; a network with a
  slope budget; scaling laws; real architectures.
- **The tables of the variants** are made from one data file, `scripts/variants.tsv`, by
  `scripts/make_variant_tables.py`. A check is "proved to hold", a cross is "proved not to hold", and a cell
  can be both.
- **Our contributions.** Every page ends with a section that says what on it is new and what is known, and
  one page collects them by kind.
- **Rules of thumb: 126 rules** (93 in v0.8.0), sharded by the kind of model, with an index from each page
  of the book to its rules that CI keeps current. The folder is the Claude skill `training-rules-of-thumb`,
  whose script reads a training repository and proposes its hyperparameters. Trials of the skill that went
  against it are reported with the others.
- **The checklist is at 95%** (56% in v0.9.0). The 61 items left each carry a line that says what was done
  and what is left.
- **Fable's check of the helpers' theorems.** All 774 theorems added by Sonnet helpers since 23 Dec were
  read, the name against the full Lean statement, with the 174 definitions they use; none was rejected
  (`scripts/fable_checked.tsv`). The proofs are left to Lean and the axiom check.
- **The PDF** has the rules-of-thumb pages with their formulas typeset, no missing characters, and tables
  too wide for the page turned sideways.
- **The bibliography** has 338 entries (113), and the audit of the connections sorts every connection page.
- **For a shared machine:** `scripts/machine_lock.py` has locks for the graphics card, for Lean and for the
  processor, and lets one Lean process run at a time.

## Predictions that failed

Reported as failed, not tuned. Each is on its page, with its numbers.

- Edge of stability (two), spectral bias (two), what training does to the dimple (two), lottery tickets
  (one), flat minima (one), mode connectivity (one).
- A network trained until it copies its training set: no network copied reliably.
- Both layers of a ReLU network trained: neither optimiser fitted the noisy labels at any width, so the
  place of the peak stays untested.
- Loop counts that favour the middle block: behind uniform loop counts on the harder task (one seed).
- Benign overfitting with moving features (two of three), waves fitted to the primes (the first three, then
  a declared follow-up held), the rank of a ReLU layer, the two ReLU wave families, steadfastness under
  pruning, the samples of a network at test time (one of four).
- Not tested: the squeeze, depth and skips of the position-score transformer, whose run was cut by the cap
  of five minutes on the graphics card.

## Not done

The 61 open items are in `progress/PROGRESS.md`, each with its reason. The large ones: the open cells of
the tables of the variants, the tutorial layout for the pages beyond the first part, the early access
pages still to be polished, and the proofs that are only partly done. Nine sources could not be read and
their claims stay "recollected".

The clean build of this version, made from `git archive` of the commit, has 173 web pages and a PDF of
2569 pages (162 and 1023 in v0.8.0).
