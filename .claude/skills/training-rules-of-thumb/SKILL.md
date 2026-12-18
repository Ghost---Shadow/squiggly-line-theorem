---
name: training-rules-of-thumb
description: A checklist of 93 rules of thumb for training neural networks, each labelled proved, measured, argued or recalled, plus formulas that compute a setting instead of guessing it. Use it whenever the user is planning, reviewing or debugging a training run, or asks how to choose the learning rate, weight decay, batch size, warm-up, model size or width, depth, initialisation, dropout, when to stop training, how to deal with noisy or wrong labels, why test error rises (double descent), how to fine-tune, prune, distil or quantise, how to compare or ensemble models, long-context, attention, prompt-repetition or sampling-temperature settings, or how many samples or retries to spend on one question. Use it even if the user does not ask for "rules of thumb" and only says that a run diverged, overfits, plateaus or got worse with a bigger model.
---

# Rules of thumb for a training run

A checklist of 93 rules in 13 groups. Each rule gives the **Practice** (what people say), the **Model**
(what a small, exactly solvable model says, with a label), a **Verdict** (agrees, sharpens, limits,
disagrees, new) and a page to read. A second file has the formulas, so that a setting can be computed
from other settings. The model is mostly one that is linear in its weights, trained from zero by gradient
descent on squared error. That is why the rules are checkable, and also why they are hints for a real
network and not guarantees.

**Work in progress.** The book these rules come from is still being written (early access). Rules and
formulas will be added, reworded and withdrawn over time. The copies in `references/` say which day they
are from. Tell the user this once when you use the skill, and point to the book on GitHub for the
current version.

## The files

- `references/checklist.md`: the rules, 775 lines. Do not read it whole. Find the groups with
  `grep -n "^## " references/checklist.md` and read only the groups that apply. A rule starts with
  `- [ ] **O1. ...**`, so `grep -n "O1\." references/checklist.md` finds one.
- `references/formulas.md`: the one-factor formula, the tables that turn one setting into another, and
  the Python behind them. Read it when you need a number.
- `scripts/calculate.py`: a command-line tool around those formulas. Needs `torch`. Run
  `python scripts/calculate.py --help` for every command.
- `scripts/formulas.py`: the Python of `formulas.md`, importable.

## How to work through it

1. **Learn the run.** What is trained (model, data size, number of parameters), with which settings
   (learning rate, batch size, optimiser, weight decay, steps), how the labels were made, and what went
   wrong or what is to be decided. Ask for a missing number only if no rule can be checked without it.
2. **Pick the groups that apply.** Use the list below. Most runs need groups 2, 4, 5 and 6, and 13 if
   results will be reported. Skip a group the run has nothing to do with.
3. **For every rule in those groups**, say one of: *followed*, *not followed, because ...* (a reason, and
   whether the departure is a problem), or *does not apply* (and why). Do not skip a rule silently.
4. **Compute, do not guess.** When a rule gives a formula, run it with the user's numbers. Example:
   `python scripts/calculate.py report --strongest 2 --patterns 1 --signal 0.4 --noise-variance 0.04 --learning-rate 0.01 --steps 80`
   gives the share learned, the best step to stop at, the matching weight decay and whether the learning
   rate is stable. The "strengths" are the eigenvalues of `features @ features.T`; the sharpness is the
   largest one. For a real network, estimate the sharpness from the training run (for example with power
   iteration on the Hessian) and say that it is an estimate.
5. **Give the answer** in the form below.

## The 13 groups

- **1. Data and labels** (D1 to D6): how much data a steep target needs, outlier labels, lifting the input.
- **2. How big a model** (S1 to S10): double descent, the peak at parameters = points, width against noise.
- **3. Architecture and initialisation** (A1 to A14): gain per layer, skips and norms, activations, strides.
- **4. Learning rate, batch and optimiser** (O1 to O12): stability limit, warm-up, batch scaling, Adam, clipping.
- **5. Regularisation** (R1 to R6): weight decay, dropout, label floors, input noise, mixup.
- **6. When to stop** (T1 to T5): early stopping, noise-level stopping, validation, noisy labels.
- **7. Noisy labels and cleaning a data set** (N1 to N5): reading the peak as noise, flagging wrong labels.
- **8. Reading results and comparing models** (E1 to E5): kernels, ensembles, weight averaging, calibration.
- **9. Fine-tuning, pruning and distillation** (F1 to F6): gentle fine-tuning, pruning, quantising.
- **10. Transformers, long context and prompts** (X1 to X10): attention, position, caches, repeated instructions.
- **11. Generative models and sampling** (G1 to G6): GANs, diffusion, guidance, temperature.
- **12. Spending more compute on one question** (Q1 to Q3): voting, retrying with a checker, loops.
- **13. Running the experiment honestly** (H1 to H5): prediction first, metrics, grids, sources.

## What to give the user

1. A short table of the rules checked: label (for example O1), the rule in a few words, the status
   (followed, not followed, does not apply), and the evidence label (proved, measured, argued, recalled).
   Leave out the rules that do not apply unless the user asked for the whole list.
2. **Settings to change**, most important first. For each: the current value, the suggested value, the
   rule and the number that gives it (quote the command or formula). Put the settings that make the run
   diverge or waste compute first (stability, the peak, stopping), and tuning last.
3. **Not decided by the rules**: what has to be measured, such as the sharpness, the noise level or a
   validation curve.

## Honesty rules

These matter because the rules come from a small model and are easy to over-sell.

- Say once that the checklist is from a book still in progress and may have changed since this copy.

- Quote the label of a rule with it: **proved**, **measured**, **argued** or **recalled**. They are
  different strengths of evidence.
- A rule that is **proved** is proved for the model it names. Write "proved for a model linear in its
  weights" (or the model the rule names), never plain "proved". Never say that a rule is a guarantee
  for the user's network. Say that it is a strong hint, and that **argued**, **measured** and
  **recalled** rules are weaker hints.
- Where the verdict is *limits* or *disagrees* with common practice, say so and give the condition.
- A calculated number comes from the model, with the user's inputs. Say which inputs were estimated.
- Adam, depth and batch noise are mostly not in the formulas. Say so when a number is used for them.
- If a rule's page link is wanted, use the link in the checklist; they point to the book on GitHub.
