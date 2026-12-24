---
name: training-rules-of-thumb
description: A checklist of 126 rules of thumb, sharded by kind of model (any network, attention and transformers, convolutional networks, recurrent and state models, generative and shape models, looped models), for training neural networks, each labelled proved, measured, argued or recollected, plus formulas that compute a setting instead of guessing it. Use it whenever the user is planning, reviewing or debugging a training run, or asks how to choose the learning rate, weight decay, batch size, warm-up, model size or width, depth, initialisation, dropout, when to stop training, how to deal with noisy or wrong labels, why test error rises (double descent), how to fine-tune, prune, distil or quantise, how to compare or ensemble models, long-context, attention, prompt-repetition or sampling-temperature settings, or how many samples or retries to spend on one question, or gives a repository that trains a model and asks to check, tune or fix its hyperparameters. Use it even if the user does not ask for "rules of thumb" and only says that a run diverged, overfits, plateaus or got worse with a bigger model.
metadata:
  version: "0.10.1"
---

# Rules of thumb for a training run

A checklist of 126 rules, sharded by the kind of model. One page holds the **general** rules, for any
network. One page for each kind of model (attention, convolution, ...) holds the rules for that kind.
Each rule gives the **Practice** (what people say), the **Model** (what a small, exactly solvable model
says, with a label), a **Verdict** (agrees, sharpens, limits, disagrees, new) and a page of the book to
read. A formulas page lets a setting be computed from other settings. The model is mostly one that is
linear in its weights, trained from zero by gradient descent on squared error. That is why the rules are
checkable, and also why they are hints for a real network and not guarantees.

This folder is both a part of the book and this skill. There is no other copy. To use it
elsewhere, copy the folder `book/rules-of-thumb/` into `.claude/skills/training-rules-of-thumb/`. The
links in the pages are relative to the book, so outside the repository they point at nothing: use the
page names, or the same path on GitHub.

**Work in progress.** The book these rules come from is still being written (early access). Rules and
formulas will be added, reworded and withdrawn over time. Tell the user this once when you use the
skill, and point to the book on GitHub for the current version.

## The files

Do not read a page whole. Find the groups with `grep -n "^## " <page>` and read only the groups that
apply. A rule starts with `- [ ] **O1. ...**`, so `grep -n "O1\." <page>` finds one.

| Page | Read it when the run has | Rules |
|---|---|---|
| `the-checklist/README.md` | how to read a rule and the two formulas; no rules of its own | none |
| `general-rules/README.md` | any network: always | D, S, O, R, T, N, E, F, H, A1 to A5, A11, A14, A15, A16, A18 |
| `attention-and-transformers/README.md` | attention, a transformer, long context, prompts | A6, A8, A9, X1 to X8, X11 to X13 |
| `convolutional-networks/README.md` | convolutions, strides, upsampling | A7, A10, A17 |
| `recurrent-and-state-models/README.md` | a recurrent or state-space model, a summary kept as a state | X9, X10 |
| `generative-and-shape-models/README.md` | a GAN, a diffusion model, sampling, a distance field | A12, G1 to G12 |
| `looped-models-and-test-time-compute/README.md` | a looped or weight-tied layer, voting, retrying | A13, Q1 to Q4 |
| `formulas/README.md` | a number to compute | the formulas, with their Python |
| `fixing-a-repository/README.md` | a repository that trains a model, whose hyperparameters are to be checked or fixed | none of its own: the flow, what to measure and how, what each rule decides |
| `inverted-index/README.md` | a page of the book to look up | from each page to its rules |

- `scripts/calculate.py`: a command-line tool around the formulas. Needs `torch`. Run
  `python scripts/calculate.py --help` for every command.
- `scripts/formulas.py`: the Python of the formulas page, joined in order, importable. It is generated
  by `python scripts/make_rules_skill.py --write` in the repository; do not edit it.
- `scripts/calculate.py repository SETTINGS.json`: the report for a repository. It takes only what a
  repository knows, plus what you measured, and gives for each hyperparameter a new value, "left as
  it was" or "not decided by the rules". `--text` prints it as a table.
- `scripts/probe.py`: functions that measure, with the repository's own model, loss and batches, what
  no file of a repository holds (sharpness, the gain of each layer, dead units, the size of the
  features under dropout). Needs `torch`.

## How to work through it

1. **Learn the run.** What is trained (model, data size, number of parameters), with which settings
   (learning rate, batch size, optimiser, weight decay, steps), how the labels were made, and what went
   wrong or what is to be decided. Ask for a missing number only if no rule can be checked without it.
2. **Pick the pages.** Always the general rules page (`general-rules/`), and read `the-checklist/` once for how to read a rule. Then one page for each kind of model the run uses (a
   transformer with a convolutional front end needs two). On the general page, most runs need the groups
   on size, learning rate, regularisation and stopping, and the honest-experiment group if results will
   be reported. Skip a group the run has nothing to do with.
3. **For every rule in those groups**, say one of: *followed*, *not followed, because ...* (a reason, and
   whether the departure is a problem), or *does not apply* (and why). Do not skip a rule silently.
4. **Compute, do not guess.** When a rule gives a formula, run it with the user's numbers. Example:
   `python scripts/calculate.py report --strongest 2 --patterns 1 --signal 0.4 --noise-variance 0.04 --learning-rate 0.01 --steps 80`
   gives the share learned, the best step to stop at, the matching weight decay and whether the learning
   rate is stable. The "strengths" are the eigenvalues of `features @ features.T`; the sharpness is the
   largest one. For a real network, estimate the sharpness from the training run (for example with power
   iteration on the Hessian) and say that it is an estimate.
5. **Give the answer** in the form below.

## Given a repository: fix its hyperparameters

When the user gives a repository that already trains a model and wants its settings checked, tuned
or fixed, read `fixing-a-repository/README.md` and follow its flow. In short:

1. Find every hyperparameter the repository sets, each with its file and line. Write them into a
   settings file with the keys of that page. Do not guess a value the repository does not have.
   Read the architecture too, not only the optimiser: the number of residual blocks and whether a
   normalisation sits before the branch or after the sum, whether one follows the last block, the
   width and the heads of an attention layer, the rank of a LoRA adapter, the kernel sizes, dilations
   and strides of a convolution stack. The report decides these from theorems about those very
   pieces (rules A16, A17, F11, O14, X12, X13).
2. Measure what the rules need and no file holds, with `scripts/probe.py` and the repository's own
   model, loss and data. Leave out what you cannot measure. If the repository clips the gradient,
   measure the share of clipped steps (`clipped_share`): the ceiling of O1 is for steps that are not
   clipped. For a residual stack with no normalisation, measure the slope of a branch
   (`probe.get_residual_branch_slopes`); before choosing a LoRA rank, measure the rank of the change
   of a short full fine-tune (`probe.get_rank_of_change`); for a convolution stack, say how large the
   thing is that one output must see (`object_size`).
3. Run `python scripts/calculate.py repository settings.json --text`.
4. Change only what the report changes. Before the changed run, write down what it should do and
   what would count as a failure. Then run the repository as it was and as changed, with the same
   seed and the same budget, and report both. A worse result is reported as worse. Then run the
   report again on the changed settings, because the changes act on each other.
5. Report every hyperparameter: old value, then new value, "left as it was" or "not decided by the
   rules", with the rule, its label and the formula with its numbers. Most hyperparameters of a real
   repository are not decided by the rules. Say so. Never make a number up.

The page ends with trials on public repositories (22 and 23 Dec 2026). On a feed-forward MNIST
script four changes gave a test loss about 8% lower in a first set of three seeds, and no gain in a
second set, one change at a time or all four: claim no gain. On an LSTM the lower learning rate that
O1 asked for made the run slower. The book has a result for one
recurrent weight only and none for a recurrent network: set `recurrent` for one, and say so to a user
who expects the rules to help there. A raise by O2 to half the ceiling is a hint to test: on one small
network it ended worse than the old rate (three seeds; a quarter of the ceiling ended best in that one
sweep, picked after the runs: an observation, not advice). An
entry with `near_threshold` was decided by a number close to its threshold: say so. Two more trials failed a
rule: A16 under Adam made a 16-block network worse, and A17 followed on a network that ends in a fully
connected layer left it at chance (three seeds each). The tool now decides neither in those cases.

## The groups

The labels run across the pages: a letter says what a rule is about, not which page it is on.

- **D, data and labels** (D1 to D10): how much data a steep target needs, outlier labels, lifting the input.
- **S, how big a model** (S1 to S10): double descent, the peak at parameters = points, width against noise.
- **A, architecture and initialisation** (A1 to A18): gain per layer, skips and norms, activations, strides;
  general ones on the general page, the rest on the page of their kind of model.
- **O, learning rate, batch and optimiser** (O1 to O15): stability limit, warm-up, batch scaling, Adam, clipping.
- **R, regularisation** (R1 to R7): weight decay, dropout, label floors, input noise and how much of it, mixup.
- **T, when to stop** (T1 to T5): early stopping, noise-level stopping, validation, noisy labels.
- **N, noisy labels and cleaning a data set** (N1 to N9): reading the peak as noise, flagging wrong labels, contradicting labels (the same input with two labels).
- **E, reading results and comparing models** (E1 to E6): kernels, ensembles, weight averaging, calibration.
- **F, fine-tuning, pruning and distillation** (F1 to F10): gentle fine-tuning, keeping an old task, pruning, quantising.
- **X, transformers, long context and prompts** (X1 to X13): attention, position, caches, repeated
  instructions, picking (attention page), state and summaries (recurrent page).
- **G, generative models and sampling** (G1 to G12): GANs, diffusion, guidance, temperature, the floor of a denoising loss, undoing a blur, the learning rate, the skip and the noise of a denoiser.
- **Q, spending more compute on one question** (Q1 to Q4): voting, retrying with a checker, loops.
- **H, running the experiment honestly** (H1 to H6): prediction first, metrics, grids, sources.

## What to give the user

1. A short table of the rules checked: label (for example O1), the rule in a few words, the status
   (followed, not followed, does not apply), and the evidence label (proved, measured, argued, recollected).
   Leave out the rules that do not apply unless the user asked for the whole list.
2. **Settings to change**, most important first. For each: the current value, the suggested value, the
   rule and the number that gives it (quote the command or formula). Put the settings that make the run
   diverge or waste compute first (stability, the peak, stopping), and tuning last.
3. **Not decided by the rules**: what has to be measured, such as the sharpness, the noise level or a
   validation curve.

## Honesty rules

These matter because the rules come from a small model and are easy to over-sell.

- Say once that the checklist is from a book still in progress and may have changed since this copy.

- Quote the label of a rule with it: **proved**, **measured**, **argued** or **recollected**. They are
  different strengths of evidence.
- A rule that is **proved** is proved for the model it names. Write "proved for a model linear in its
  weights" (or the model the rule names), never plain "proved". Never say that a rule is a guarantee
  for the user's network. Say that it is a strong hint, and that **argued**, **measured** and
  **recollected** rules are weaker hints.
- Where the verdict is *limits* or *disagrees* with common practice, say so and give the condition.
- A calculated number comes from the model, with the user's inputs. Say which inputs were estimated.
- Adam, depth and batch noise are mostly not in the formulas. Say so when a number is used for them.
- If a rule's page link is wanted, build it from the path in the rule; the pages are in the book on GitHub under `book/`.
