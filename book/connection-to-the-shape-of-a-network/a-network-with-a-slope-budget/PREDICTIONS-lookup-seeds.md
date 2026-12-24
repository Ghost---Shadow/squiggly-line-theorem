# The look-up by key over three seeds: predictions

Written on 23 Dec 2026, before the run of [`lookup_by_key_seeds.ipynb`](lookup_by_key_seeds.ipynb). It reruns L1 to L3
of [`PREDICTIONS-4.md`](PREDICTIONS-4.md) (that file and its thresholds are unchanged). In the first run, one seed, the
transformer and the attention stack both changed at exactly the last of 25 evaluations (step 2500). The models, the task,
the optimiser and the batch size are the same. Seeds 0, 1 and 2 set the initial weights and the training batches; seed 0
repeats the first run. The held-out batches are the same as before. Evaluations every 100 steps go on to step 3000 or
until a time cap per model (transformer 28 s, attention stack 50 s, plain stack 10 s), because the whole run has five
minutes. The proved attention block (L4) is not rerun. Graphics card.

## What I expect

- **S1.** The plain stack is below 60 percent at every evaluation on every seed.
- **S2.** The attention stack reaches 95 percent by step 500 on every seed.
- **S3.** The fall of the attention stack at step 2500 is a passing event of the run and not a feature of the model: at
  step 2500 at least two of the three seeds read 90 percent or more.
- **S4.** The transformer reaches 90 percent within the run on at least two seeds, and the step at which it first does
  differs between seeds (it is not the same step on all three).

## What would make an earlier verdict an artefact

- **L1** (transformer above 90 percent at step 2500) is an artefact of the one seed if fewer than two of the three seeds
  are above 90 percent at step 2500.
- **The size of the gap in L3** (47.4 against 15.8, about 32 points) is an artefact if at step 2500 (or at the last step
  reached, if the cap comes first) at least two seeds have a gap above 60 points.
- **L3 itself** (a gap of at least 20 points) is an artefact if at that step at least two seeds have a gap below 20.

**Stop rule.** One run of the notebook. No setting is changed after it.
