# Trial C: nanoGPT. Predictions

Written on 23 Dec 2026, before the report of the tool and before any training. Not edited afterwards.

**What had been seen when this was written.** The source of `scripts/calculate.py` had been read,
so what is expected of the tool below is a reading of its code, not a test of the rules. Two
probes had been run on the untrained model (the slopes of the branches and the feature size).
Nothing had been trained.

**The repository.** nanoGPT (commit `fccdeac`), `config/train_shakespeare_char.py`, with
`max_iters=2000`, `lr_decay_iters=2000`, `eval_interval=250`, `eval_iters=100`, `compile=False`,
`always_save_checkpoint=False`. The data is the text of the book's pages at character level.

## What the tool is expected to say for the repository as it is (`settings-C.json`)

| Entry | Expected |
|---|---|
| `learning_rate` | not decided by the rules (O6) |
| `warmup_steps` | left as it was (O14): there is a warm-up of 100 steps; the recollected length is 200 |
| `steps` | left as it was (T3) |
| `optimizer` | left as it was (O5) |
| `weight_decay` | not decided (R1) |
| `dropout` | not decided (R3) |
| `label_smoothing` | left as it was (R4) |
| `parameters` | left as it was (S2): far fewer parameters than numbers to fit |
| initialisation | left as it was (A1): there is normalisation |
| `activation` | not decided (A5 speaks of relu) |
| `clip_norm` | left as it was (O7) |
| `batch_size` | not decided (O4) |
| `residual_branch_scale` | left as it was (A16): there is normalisation |
| `final_norm` | left as it was (X13) |
| `heads` | left as it was (X12): head size 64 |
| `schedule`, `depth`, `skips`, `augmentation`, `normalisation` | not decided |

## The variants

Each breaks one thing. The tool's input is `settings-C-V1.json`, `-V2.json`, `-V3.json`.

| Variant | Change | The tool should say | Hypothesis about training |
|---|---|---|---|
| V1, no warm-up | `warmup_iters=0` | add a warm-up of `2 / (1 - 0.99) = 200` steps (O14) | **H1.** The best validation loss with a warm-up of 200 is lower than with none by at least 0.01. |
| V2, head size one | `n_head=384` | halve the heads, to 192 (X12) | **H2.** The best validation loss with 384 heads is at least 0.02 above that of the run as it is (6 heads). |
| V3, no final normalisation | `ln_f` replaced by `nn.Identity()` | add one (X13) | **H3.** The best validation loss without it is at least 0.02 above that of the run as it is, or the run diverges. |

"Diverges" means: a logged training loss or a validation loss that is not a finite number, or a
last validation loss above the one at step 0.

## Step one of AdamW (no training run)

One batch of the training data, the model as it is in training mode, the gradient clipped at 1 as
the code does, one step of the code's own AdamW (`eps` as the code has it, weight decay as the code
has it). The share of the trained weights that moved by between 0.99 and 1.01 learning rates.

**H4.** Predicted share: 0.995. Held if the share is at least 0.99. (For `eps = 0` the theorem says
all of them.)

## Stop rule

Five runs: as it is, V1, V1 with the tool's warm-up of 200, V2, V3. One seed each (1337, as the
code has it), 2000 iterations. The loss of a run is its lowest validation loss over the
evaluations (steps 0, 250, ..., 2000). The same criterion for every variant; no run is repeated
with another seed or another length to change a verdict. If one run takes more than 15 minutes,
`max_iters` is halved for all runs before the second starts.
