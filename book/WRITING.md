# Writing a chapter of the book: the brief for helpers

This is the standing brief for anyone, human or AI, who writes a chapter
of the book in this folder. Your prompt names the chapters that are
yours. Everything else you need is here.

## The book and its reader

The book is a guided tour of the machine-checked proofs in this
repository. Parts I to III (the chapters [The theorem for sines](the-squiggly-line-theorem/the-sine/README.md) to [New inputs](a-map/new-inputs/README.md)) are written. They give the
theorem, the tools, and a short map of what the tools say about deep
learning. Parts IV to VII, which you are writing, go through the
supporting proofs **one topic per chapter**, gently, and connect each to
the research or the practice it is about.

The reader can read Python and remembers school mathematics. They do not
know Lean, and they may not know the deep-learning result the chapter is
about. They have read the chapters [The theorem for sines](the-squiggly-line-theorem/the-sine/README.md) to [New inputs](a-map/new-inputs/README.md).

## Your job

Write the chapter files named in your prompt, in `book/`, with the Write
tool. Then run the checker on them and fix what it reports.

- Write **only** your chapter files. Do not edit any other file.
- Do **not** run git, and do not build Lean.
- Do not search the web. Everything is in the repository.
- Write files with the Write tool, never a shell heredoc.

## What to read, once each

1. Three finished chapters, to see the form and the voice:
   `book/the-squiggly-line-theorem/slope/README.md`, `book/the-squiggly-line-theorem/nearness/README.md`, `book/why-networks-obey-it/the-kernel/README.md`.
2. The map chapter of your part (the table below says which): it already
   states your results in one line each. Your chapter must agree with it.
3. For each of your chapters, the **notes** listed in the table. A note
   is the plain-English account of the proofs, marks each statement
   **proved**, **argued**, **recollected** or **open**, and ends with "How
   this meets the squiggly line" and "What is not shown".
4. For each of your chapters, the **Lean files** listed. Read the header
   comment, then the statements. For a file over 300 lines, read the
   header, list the statements with
   `grep -n -E "^(theorem|def|noncomputable def|abbrev)" <file>`, and
   read only the ones you will use. Skim a proof only for the names
   after `have`: they are the outline of the argument.

## The shape of a chapter

Follow this template. Keep the section titles, except where a different
title says the same thing better.

```
# Title

**In the repository:**
[`File.lean`](File.lean) and the notebook [`name.ipynb`](name.ipynb), in the folder of this page.
**You need:** chapters ... (the earlier chapters this one leans on)

> **Why it matters.** ...
>
> **Where it fits.** ...

## The idea
## An example you can do by hand
## The statement
## Why it is true
## What it explains
## How this meets the squiggly line
## What is not shown
## Check yourself

Previous: [..](..) · Next: [..](..)
```

**The box after "You need".** Every page of the reading order opens with the two lines of the box,
`**Why it matters.**` and `**Where it fits.**`, set as a blockquote (added 19 Dec 2026, because a reader
lost the thread between chapters). Write them for a reader who has just finished the page before.

- *Why it matters* is one or two sentences, in the terms of the book's story, not of the page: what the
  reader can do, see or no longer believe after the page. It names no Lean theorem and no symbol.
  "This chapter shows the proof of X" is not a reason; "without it, Y could not be said" is.
- *Where it fits* is one or two sentences: which of the three claims of the conjecture the page is about
  (Geometry, Parameters or Learning, the chapter [Two distances](the-squiggly-line-theorem/two-distances/README.md)), or which tool of the map it is, and which page comes
  before and after in the argument. A page that is a tool or an aside says so.
- Do not repeat the first paragraph of "The idea". If the box and the paragraph say the same thing,
  keep the box and shorten the paragraph.

`python scripts/check_big_picture.py` lists the pages of the reading order that have no box.

- **The idea.** Start from something the reader has met: a habit of
  people who train models, or a well-known puzzle. Say in plain words
  what is going on. Then give the result as one sentence in a quote
  block (`> ...`). No Lean yet.
- **An example you can do by hand.** Small round numbers. The reader
  should be able to check it with a calculator.
- **The statement.** One to three statements copied from the Lean file,
  the most important first. After each, a line starting *Read aloud:*
  that says it in one plain sentence, and a short explanation of any
  name or symbol the chapters [The theorem for sines](the-squiggly-line-theorem/the-sine/README.md) to [New inputs](a-map/new-inputs/README.md) did not introduce. Other results of
  the file can be named in a sentence with their theorem name in
  backticks, without being quoted.
- **Why it is true.** The argument in words, in a few short paragraphs,
  following the steps of the Lean proof.
- **What it explains.** The research or practice this connects to. Say
  what the proof adds to what people already believed.
- **How this meets the squiggly line.** Which of the six ideas it uses
  (slope, nearness, travel, the kernel and the lift, folds, averages),
  and which earlier chapter introduced them.
- **What is not shown.** Take this from the note. It is not optional.
  Say which simplified model the proof is for.
- **A common misunderstanding.** Where a sentence invites a wrong
  reading, put a short paragraph directly after it, starting
  `**A common misunderstanding.**`. Say the wrong reading, then why it
  is wrong, in three to six sentences. Keep it local to the place where
  the reader would go wrong. Do not collect these in a section of their
  own. A claim made in one carries a label like any other.
- **Exercises left for the reader.** A section "Left as an exercise for the
  reader" (a chapter) or "Exercise for the reader" (a notes page) gives no
  answer. It tells the reader to try the exercise themselves first and then
  to check their answer with an LLM, by giving it the answer and the page
  (the author, 9 Dec 2026). Answer keys, where there are any, are kept out
  of git in `book/notes/answer-keys/`.
- **Check yourself.** Three questions, then a paragraph starting
  `**Answers.**`. Each answer must follow from a statement the chapter
  quoted or named.
- The last line is the navigation line, exactly in the form used by the
  finished chapters, with the titles and file names from the table
  below.

Length: 110 to 170 lines of your own prose, wrapped at about 72 columns
like the finished chapters. Quoted Lean does not count, but keep the
whole file under about 220 lines: quote fewer statements and name the
rest. Table rows and quoted Lean lines are not wrapped.

## The tutorial layout

A page that states results reads like a short maths tutorial, not like a collection of remarks (the
author, 6 and 8 Dec 2026). The golden example is
[Double descent, as the travel peak](connection-to-double-descent/double-descent-as-the-travel-peak/README.md).
Where the list below leaves a choice open (how long a key takeaway is, how a proof idea is phrased,
where a figure goes), copy what that page does. Change that page only to improve the layout, and then
carry the change to the pages already laid out this way.

1. **A header.** The title, one block of links to the Lean files and the notebook, and a boxed
   paragraph with the main claim. A page of the reading order keeps its "Why it matters" box
   (above).
2. **How to read this page.** What the sections are, what the reader needs first (with links to
   [Preliminaries](front-and-back-matter/preliminaries/README.md)), and the markers **proved**,
   **measured**, **recollected**, **open**.
3. **Numbered sections.** Section 1 shows the phenomenon with one picture and one table. Section 2
   fixes the notation, so that later statements need no outside symbols. It also says what the
   theorems assume: where the Lean statements are general and the graphs use one family as an
   example, say so.
4. **Numbered statements**, each a *Definition*, *Theorem*, *Lemma* or *Proposition*, in dependency
   order. For each: the statement in plain words; where there is a Lean theorem, the Lean block with
   its "Rests on" line; *In words*; *Idea of the proof*; a diagram drawn with numbers by a notebook
   cell that asserts the claim on them; and a one-line **Key takeaway** in a quote block.
5. **Examples and exercises.** At least one example by hand, and an exercise where the page
   introduces a formula.
6. **Experiments** in their own subsections, the prediction written before the run, the result
   marked **measured**, a failed prediction reported as failed.
7. **What to do with it** (where there is something to do) and **What is not shown**.
8. **Key takeaways**: the big picture in three or four numbered points, then one line per numbered
   statement. "Our contributions" and the Bibliography follow, as on every page.

The preface, glossary, licence and other pages that state no result keep their own form. Laying out an
existing page is a rewrite of order and framing, not a new page: statements, Lean quotes, numbers and
figures stay, and a Lean block is never edited by hand. A page is done when it has this layout, its
checks pass (`book/tools/check_book.py`, `scripts/check_docs_lean.py`) and every numbered statement has
a diagram and a key takeaway.

## Diagrams and graphs

A chapter explains with pictures as well as words. While you write it, add:

- **Diagrams** that explain. Draw the by-hand example of "An example you can
  do by hand" with its own numbers, and the step of "Why it is true" that a
  reader would have to picture (a segment between two points, a shift of
  every phase, a squeeze of the plane). A diagram is a schematic: say so in
  its alt text, label every quantity with the name the chapter uses, and draw
  it in a cell of the chapter's notebook (a `## Diagrams` section; not a separate `.py` script), with the numbers of the example, so that it cannot
  disagree with the text.
- **Graphs** of the measured numbers of "Run it yourself", from the notebook:
  the quantity the theorem is about against what it depends on, with the
  bound drawn on the same axes (the rules are in `book/utils/WRITING.md`,
  "Rules for figures").

Put each picture right after the sentence it explains, with one sentence
saying what to look at. A chapter with only a graph, or only text, is not
finished. Do not add a picture that repeats another. Keep the diagram code in
the notebook, and the images in `figures/`.

## Voice

- Name a chapter by its title, as a link: "the chapter [Slope](../slope/README.md)". Never by its number: the reading
  order changes, and a number goes stale without a sound. `python scripts/link_chapter_references.py --write` turns a
  `chapter 5` you typed into such a link, and CI runs `--check`.
- Plain English. Short sentences. One idea per sentence.
- Address the reader as "you". Do not write "we".
- British spelling, as in the repository: normalisation, initialisation.
- No single letters and no Greek for quantities, not even for a
  temporary one in an argument (write `move`, not `d`). Use the names the Lean
  file uses: `learning_rate`, `strength`, `slope_limit`, `decay`. In a
  formula write `×` for times and spell the names out.
- A formula that is not Lean goes in a plain fenced block or in
  backticks.
- Bold a key term the first time it appears, and say what it means.
- No dashes used as punctuation. Use a full stop, a comma or a colon.
- No sales talk: not "powerful", "elegant", "remarkably", "crucial".
- Be gentle. If a step needs an idea the reader may lack, give it one
  sentence. Do not say "clearly", "simply" or "obviously".

## Truth

These rules matter more than anything above.

- **Claim nothing the Lean statement does not say.** If the note marks
  something argued, recollected, measured or open, the chapter says so in
  the same word.
- **Quote Lean by copying.** Inside a ```` ```lean ```` block every line
  must be a whole line of the Lean file, unchanged, comments included.
  Quote a statement from its `/-- ... -/` comment or its `theorem` line
  down to the line ending in `:= by`. You may leave out the comment. For
  a long statement you may quote a run of whole lines and say what you
  left out. Never retype, shorten or tidy a line.
  `python scripts/sync_lean_blocks.py` lists the quotes that are no longer
  the text of the theorem they name, and `--write` copies them again from
  the source.
- **Every theorem or definition name in backticks must exist** in the
  Lean files.
- **Say which model.** Nearly every proof is for a simplified model: a
  fixed kernel, a model linear in its weights, one direction, two
  weights multiplied. Say which, in "What is not shown". Never write
  that a proof explains what real networks do.
- **Do the arithmetic twice.** Every number in an example or an answer
  must be right.
- **Papers.** Cite from [`references.bib`](../references.bib), the one
  bibliography of the repository (the paper and the book both read it; do
  not start a second copy). Name a paper or its authors where the note or
  `book/what-is-not-here/supporting-proofs/README.md` names it, mark it the way the notes do,
  `(**recollected**: Author year)`, and add the key next to it:
  `(**recollected**: Frankle and Carbin 2019 [@frankle2019lottery])`. The
  syntax is `[@key]`, `[@key1; @key2]`, or `[@key, section 7.8]` with a
  place in the source. Inside backticks or a code block it is not read as a
  citation. The checker fails on a key that is not in `references.bib`.
- **Adding an entry.** Add an entry to `references.bib` only after you have
  checked it against its source (the publisher page or arXiv): authors,
  title and year, and then the date in its `x-metadata-checked` field. Never
  write an entry from memory, and leave a field out rather than guess it.
  An entry whose details you could not check gets `note = {unchecked}` and
  no `x-metadata-checked`, and the checker warns about it. A claim from a
  paper stays marked **recollected** until you have read it in the paper
  itself; then the entry gets `x-claim-checked` and `x-claim` (the header
  of `references.bib` says how). Do not add an entry for a paper you
  cannot find.
- **Bibliography section.** A chapter that cites ends with a section
  `## Bibliography` before its navigation line, one line `- [@key]` for each
  source the chapter cites in its text and no others. Not every chapter has
  one yet; `python book/tools/check_book.py --strict` lists those that do
  not, as warnings.
- **Our contributions.** Every page ends with a section `## Our contributions`
  (the author's name for it, 23 Dec 2026; the rule against "we" holds inside it),
  before its Bibliography and its navigation line. It says in one sentence
  whether anything on the page is new, and then lists items, each starting
  with its kind in bold: `New result`, `New model`, `Negative result`,
  `New link`, `New measurement`, `New proof in Lean`, `Known`. A
  `New result` or a `New model` says what was looked for (`Looked for:` the
  search words and what came back), and every item carries the status the
  page gives the claim. Most of the book restates known results, so the
  usual section starts "Nothing new" and names what the page restates under
  `Known`. Calling a known result new is the worst mistake this section can
  make: when in doubt, the item is `Known`. Write "as far as a short search
  can tell", never "for the first time".
  A section that starts "Nothing new" has only `Known` items; with a Lean
  proof or a measurement to list, start "No new result". A source named in a
  `Known` item that the page does not cite is recollected.
  `python scripts/make_contributions_page.py --write` collects the sections
  into the page [Our contributions](front-and-back-matter/original-contributions/README.md),
  and CI runs `--check`.
- If the note and the Lean file disagree, follow the Lean file and say
  so in your report.

## The checker

```bash
python book/tools/check_book.py 17 18 19
```

Give it your chapter numbers. It checks that every quoted Lean line is
in the repository word for word, that names in backticks exist, and that
links resolve, and that every `[@key]` citation is an entry of
`references.bib` (`book/tools/check_bibliography.py`, which it runs). It
must end with `problems: 0`. Look at each warning: a
warning about a name is fine only if the name is a made-up local name
in a formula, not a theorem.

It also runs `book/tools/check_chapter_standard.py`, which holds every chapter
to the four points of `progress/PROGRESS.md` ("What every chapter has"): a Lean
reference (a ```` ```lean ```` block or a link or path to an existing
a `.lean` file in the folder of the page), an experiment reference (a link to a
notebook or script that exists, normally a `.ipynb` in the folder of the page), a graph (an image that is not a
diagram, and a "Run it yourself" heading), and a diagram (an image whose alt text
says "diagram" or "schematic" and which says it is drawn from the chapter's
numbers or by a script, in its alt text or the caption below it). A missing
diagram is a problem (since 2 Dec 2026, when every chapter had one); for a
draft, `python book/tools/check_book.py --allow-missing-diagrams` makes it a
warning with a summary line `N chapters without a diagram`. The preface is exempt; chapter 4 needs only the Lean reference and the
diagram. The docstring of the script gives the exact test.

## Your report

Under 80 words: the files you wrote, the checker's last line, and any
place where a note and a Lean file disagreed or where you were unsure a
claim was proved. Do not summarise the chapters.

## Where a page lives

A part is a folder of `book/` and a page is a folder of the part: `book/<part>/<page>/README.md`. The
page's figures (no number in the name), its notebooks and its Lean files sit in the same folder, and
the Lean project (`book/lakefile.lean`) builds them from there: a module is
`«<part>».«<page>».<File>`. `book/README.md` is the contents and the one place where the reading
order is kept; a page belongs to exactly one part. `scripts/make_lakefile.py` is not needed: the
lakefile lists the part folders, so a new part folder is added there.

## Contents of the book

Every page is `book/<part>/<page>/README.md`; its Lean files, notebooks and figures are in its folder.
`T/` is `Supporting/Training/`, `S/` is `Supporting/NetworkShape/`,
`N/` is `Supporting/NewInputs/`. For notes, `t/` is
`supporting/training/`, `s/` is `supporting/network-shape/`, `n/` is
`supporting/new-inputs/`.

### Written: parts I to III

| # | File | Title |
|---|---|---|
| 1 | `the-squiggly-line-theorem/two-distances/README.md` | Two distances |
| 2 | `reading-the-proofs/reading-a-proof/README.md` | How to read a proof here |
| 3 | `the-squiggly-line-theorem/slope/README.md` | Slope |
| 4 | `the-squiggly-line-theorem/nearness/README.md` | Nearness |
| 5 | `the-squiggly-line-theorem/the-blind-loss/README.md` | What the loss cannot see |
| 6 | `the-squiggly-line-theorem/the-sine/README.md` | The theorem for sines |
| 7 | `the-squiggly-line-theorem/any-function/README.md` | The theorem for any function |
| 8 | `connection-to-the-wind-tunnel/folds/README.md` | Folds |
| 9 | `why-networks-obey-it/travel/README.md` | Travel |
| 10 | `why-networks-obey-it/the-kernel/README.md` | The kernel |
| 11 | `connection-to-the-shape-of-a-network/the-lift/README.md` | The lift |
| 12 | `connection-to-exotic-hardware-light-and-rubber/polarizers/README.md` | Layers as polarizers |
| 13 | `a-map/one-factor/README.md` | One factor, again and again (map of part IV) |
| 14 | `a-map/combining-slope/README.md` | Three ways to combine slope (map of part V) |
| 15 | `a-map/averages/README.md` | Averages (map of part VI) |
| 16 | `a-map/new-inputs/README.md` | New inputs (map of part VII) |

### Part IV. Training, proof by proof (map: chapter 14)

| # | File | Title | Lean files | Notes |
|---|---|---|---|---|
| 17 | `fundamentals-the-shortest-trip/the-shortest-trip/README.md` | The shortest trip | `T/LeastAction.lean` | `t/least-action.md` |
| 18 | `fundamentals-strong-directions-first/strong-directions-first/README.md` | Strong directions first | `T/SpectralBias.lean` | `t/spectral-bias.md` |
| 19 | `connection-to-how-training-works/the-largest-step/README.md` | The largest step | `T/EdgeOfStability.lean`, `T/Optimisers.lean` | `t/edge-of-stability.md`, `t/spectral-bias.md` |
| 20 | `fundamentals-weight-decay-and-early-stopping/weight-decay-and-early-stopping/README.md` | Weight decay and early stopping | `T/WeightDecay.lean` | (merged into the chapter) |
| 21 | `fundamentals-dropout-noise-and-other-regularisers/dropout-and-noise/README.md` | Dropout, noise and other regularisers | `T/Dropout.lean`, `T/Regularisers.lean` | `t/dropout.md` |
| 22 | `fundamentals-batches-small-steps-and-budgets/batches-steps-and-budgets/README.md` | Batches, small steps and budgets | `T/BatchSize.lean`, `T/SmallSteps.lean`, `T/ComputeBudget.lean` | `t/batch-size.md`, `t/small-steps.md`, `t/compute-budget.md` |
| 23 | `fundamentals-adam-adamw-and-clipping/adam-and-clipping/README.md` | Adam, AdamW and clipping | `T/StepRules.lean`, `T/AdamW.lean` | `t/step-rules.md` |
| 24 | `connection-to-regularisation-losses-and-games/symmetry/README.md` | Symmetry: flat minima and normalisation | `T/Reparam.lean`, `T/Symmetry.lean`, `S/RmsNorm.lean` | `t/flat-minima.md`, `t/symmetry.md` |
| 25 | `fundamentals-classification/classification/README.md` | Classification | `T/CrossEntropy.lean`, `T/PolicyGradient.lean` | `t/cross-entropy.md` |
| 26 | `fundamentals-the-perceptron-xor-and-no-free-lunch/the-perceptron/README.md` | The perceptron, XOR and no free lunch | `T/Perceptron.lean` | `t/perceptron.md` |
| 27 | `connection-to-regularisation-losses-and-games/two-players/README.md` | Two players: the GAN game | `T/GanGame.lean` | `t/gan-game.md` |

### Part V. Architecture, proof by proof (map: chapter 15)

| # | File | Title | Lean files | Notes |
|---|---|---|---|---|
| 28 | `connection-to-the-shape-of-a-network/the-slope-of-a-network/README.md` | The slope of a network | `S/NetworkSlope.lean` | `s/network-slope.md` |
| 29 | `connection-to-the-shape-of-a-network/the-distance-field/README.md` | The distance field | `S/SignedDistance.lean`, `S/Eikonal.lean` | `s/signed-distance.md` |
| 30 | `fundamentals-signals-through-depth/signals-through-depth/README.md` | Signals through depth | `S/VanishingGradients.lean`, `S/Gain.lean`, `S/Activations.lean` | (merged into the chapter) |
| 31 | `fundamentals-skips-and-normalisation/skips-and-normalisation/README.md` | Skips and normalisation | `S/SkipAndNorm.lean`, `S/Residual.lean` | `s/skip-and-norm.md` |
| 32 | `fundamentals-depth-against-width/depth-against-width/README.md` | Depth against width | `S/DepthSeparation.lean`, `S/UniversalApproximation.lean`, `S/KolmogorovArnold.lean` | (merged into the chapter) |
| 33 | `fundamentals-convolution/convolution/README.md` | Convolution | `S/Convolution.lean` | `s/convolution.md` |
| 34 | `connection-to-the-shape-of-a-network/capacity-and-compression/README.md` | Capacity and compression | `S/Capacity.lean`, `S/Bottleneck.lean`, `S/CodeLength.lean`, `S/Mixtures.lean` | `s/capacity.md`, `s/information-bottleneck.md`, `s/code-length.md` |
| 35 | `connection-to-the-shape-of-a-network/the-landscape/README.md` | The landscape: connected fits and collapsed classes | `S/ModeConnectivity.lean`, `S/NeuralCollapse.lean` | `s/mode-connectivity.md`, `s/neural-collapse.md` |

### Part VI. Averages, proof by proof (map: chapter 16)

| # | File | Title | Lean files | Notes |
|---|---|---|---|---|
| 36 | `fundamentals-attention/attention/README.md` | Attention | `S/Attention.lean`, `S/AttentionRate.lean` | `s/attention.md` |
| 37 | `connection-to-ensembles-and-diffusion/ensembles-and-the-denoiser/README.md` | Ensembles and the ideal denoiser | `N/Averaging.lean` | `n/averaging.md` |
| 38 | `connection-to-ensembles-and-diffusion/mixing/README.md` | Mixing: graphs, noise schedules and guidance | `N/Mixing.lean`, `N/OnAverage.lean` | `n/mixing.md` |
| 39 | `connection-to-similarity-and-counting/hard-choices-and-temperature/README.md` | Hard choices and temperature | `S/HardChoices.lean`, `S/Temperature.lean` | `s/attention.md`, `s/network-slope.md` |
| 40 | `connection-to-similarity-and-counting/neighbours/README.md` | Neighbours | `N/Neighbours.lean` | `n/neighbours.md` |
| 41 | `connection-to-similarity-and-counting/counting/README.md` | Counting | `N/Counting.lean` | `n/counting.md` |

### Part VII. New inputs, proof by proof (map: chapter 17)

| # | File | Title | Lean files | Notes |
|---|---|---|---|---|
| 42 | `connection-to-similarity-and-counting/same-kernel/README.md` | Same kernel, same predictions | `N/SameKernel.lean` | `n/same-kernel.md` |
| 43 | `fundamentals-bias-and-variance/bias-and-variance/README.md` | Bias and variance | `N/BiasVariance.lean` | `n/bias-variance.md` |
| 44 | `connection-to-generalisation-and-robustness/benign-overfitting/README.md` | Benign overfitting | `N/BenignOverfitting.lean` | `n/benign-overfitting.md` |
| 45 | `connection-to-generalisation-and-robustness/pruning-and-forgetting/README.md` | Pruning and forgetting | `N/Pruning.lean`, `N/Forgetting.lean` | `n/lottery-ticket.md` |
| 46 | `connection-to-generalisation-and-robustness/the-dimpled-manifold/README.md` | The dimpled manifold | `N/Dimple.lean` | `n/dimpled-manifold.md` |

### Closing

| # | File | Title |
|---|---|---|
| 47 | `what-is-not-here/what-is-not-here/README.md` | What is not here |

The navigation line of a chapter links the chapter before it and the
chapter after it in this list, for example for chapter 19:

```
Previous: [17. The shortest trip](fundamentals-the-shortest-trip/the-shortest-trip/README.md) · Next: [19. The largest step](connection-to-how-training-works/the-largest-step/README.md)
```
