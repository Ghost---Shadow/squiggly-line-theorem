# Fixing the hyperparameters of a repository

> **Why it matters.** Rules are only tested when they are applied to code that runs.
>
> **Where it fits.** A working procedure that applies the rules of the pages before it.

> Given a training repository that runs, find every hyperparameter it sets, check each against
> the rules, change the ones a rule decides, and say of the rest that the rules do not decide
> them. No number is made up.

**Work in progress.** The book is still being written, and this page will change with it.
This copy is of 23 Dec 2026.

**For whom.** A reader, or an agent such as Claude, with [the checklist](../the-checklist/README.md)
and a repository that already trains a model. The checklist answers "is this run sound?".
This page answers "which of its settings should change, and to what?".

**In the repository:** [`scripts/calculate.py`](../scripts/calculate.py) has the command
`repository`, which reads a file of settings and prints the report.
[`scripts/probe.py`](../scripts/probe.py) has the functions that measure what no file of a
repository holds. Both need `torch`. The flow was tried on two public repositories in
[`trial_on_a_repository.ipynb`](trial_on_a_repository.ipynb), and on nanoGPT in
[`trial_on_nanogpt.ipynb`](trial_on_nanogpt.ipynb); the section
[Tried on a repository](#tried-on-a-repository) says what happened. The later runs are in
[`one_change.ipynb`](one_change.ipynb) and [`second_repositories.ipynb`](second_repositories.ipynb).

The rules come from a small model: linear in its weights, trained from zero by gradient
descent on squared error. A rule that is **proved** is proved for that model, or for the
model the rule names. For the network of the repository every change below is a hint, and
the last step of the flow is there to test it.

## The flow

1. **Find what the repository sets.** Read the training script, its configuration files and
   its command-line defaults. The table "What a repository knows" lists what to look for.
   Write each value down with its file and line.
2. **Write the settings file.** One JSON file with the keys of that table. Leave out a key
   the repository does not have. Do not guess a value.
3. **Measure what the rules need and no file holds.** The table "What has to be measured"
   gives one procedure for each such number. Each uses the repository's own model, loss and
   data. A number you cannot measure stays out of the file. With an adaptive optimiser the
   rules decide nothing from the sharpness, so leave that measurement out.
4. **Run the report.**
   `python scripts/calculate.py repository settings.json`
   It prints one entry for each hyperparameter: the old value, then a new value, or "left as
   it was", or "not decided by the rules", with the rule, its label and the formula with the
   numbers in it.
5. **Write the prediction before the changed run.** Say what the change should do to the
   loss on held-out data and to the number of steps, and what result would count as a failure
   (rule H1 of the checklist).
6. **Change, run, compare.** Run the repository as it was and with the changes, with the same
   seed and the same budget. Report both. A worse result is reported as worse.
7. **Run the report again on the changed settings.** The changes act on each other: setting
   data aside lowers `train_examples`, and that moves the size of the model against the
   threshold of S1. Write the settings of the changed repository, measure again what the
   changes moved, and run the report until it changes nothing.

## What a repository knows

These are the keys of the settings file. Every one is a number or a word that a training
repository already holds.

| Key | Meaning | Where it usually is |
|---|---|---|
| `steps` | optimiser steps of the whole run (epochs times batches in an epoch) | the training loop, `--epochs`, `max_steps` |
| `warmup_steps` | steps of warm-up, 0 for none | the scheduler |
| `schedule` | `constant`, `cosine`, `linear`, `step` or `other` | the scheduler |
| `schedule_factor`, `schedule_every` | for `step`: the factor, and the steps between two cuts | `StepLR(step_size, gamma)` |
| `stops_on_held_out_data` | true if the weights kept are chosen on data set aside from training and from the final test | the evaluation loop, the checkpoint code |
| `batch_size` | examples in a batch | the data loader |
| `learning_rate` | the largest learning rate of the schedule | the optimiser |
| `optimizer` | `sgd`, `adam`, `adamw`, `adadelta`, `rmsprop`, `adagrad` or `other` | the optimiser |
| `momentum` | for `sgd`, 0 for none | the optimiser |
| `clip_norm` | the limit on the size of the gradient, absent for none | `clip_grad_norm_` |
| `weight_decay` | 0 for none | the optimiser |
| `dropout` | the chance that a unit is dropped (the largest one in the model), 0 for none | the model |
| `label_smoothing` | 0 for none | the loss |
| `loss` | `cross_entropy`, `squared_error` or `other` | the loss |
| `parameters` | trained numbers of the model | `probe.count_parameters(model)` |
| `depth` | layers with weights, one after another | the model |
| `train_examples` | examples used for training; for a language model, the tokens it is trained to predict | the data set |
| `outputs` | numbers the model gives for one example (classes, or targets); for a language model, the size of the vocabulary | the last layer |
| `activation` | `relu`, `leaky_relu`, `gelu`, `tanh` or `other` (a recurrent cell is `other`) | the model |
| `normalisation` | `none`, `batch`, `layer` or `other` | the model |
| `skips` | true if the model has skip connections | the model |
| `augmentation` | true if the training inputs are changed at random | the data pipeline |
| `recurrent` | true if the model is recurrent (an RNN, an LSTM, a GRU): the same weights act at every position | the model |
| `adam_beta2` | for `adam` and `adamw`: the second of the two `betas` (0.999 if the code gives none) | the optimiser |
| `residual_blocks` | blocks of the form `x + branch(x)`, one after another | the model |
| `residual_branch_scale` | the number each branch is multiplied by at the start, 1 for none | the model, its initialisation |
| `norm_placement` | `pre` (the normalisation is inside the branch, before its layers), `post` (after the sum) or `none` | the block; `norm_first` of `nn.TransformerEncoderLayer` |
| `final_norm` | true if a normalisation follows the last block, before the last layer | the model (`ln_f` in GPT-2) |
| `embedding_size`, `heads` | the width of an attention layer, and its number of heads | `nn.MultiheadAttention(embed_dim, num_heads)` |
| `context_length` | the largest number of tokens a head scores at once | the data pipeline, the position table |
| `lora_rank` | the rank of a low-rank adapter | the adapter (`r` in the `peft` library) |
| `conv_kernel_sizes`, `conv_dilations`, `conv_strides` | one number for each convolution layer on the longest path, in order; dilations and strides may be left out when all are 1 | the model |
| `object_size` | the size, in input positions, of what one output must see (an object, a phrase, a period of the signal) | the data; you say what the task needs |
| `reads_all_positions` | true if a layer after the convolutions reads every position (a fully connected layer over the flattened features, attention) | the model |
| `read_from` | for each key, the file and line its value was read from, such as `{"learning_rate": "main.py:105"}`; the report gives it back with the entry | you write it in step 1 |

## What has to be measured

A repository does not hold these numbers. Each has a procedure, and each procedure is a
function of `scripts/probe.py` that takes the repository's own model, loss and batches.
Put the result in the settings file under the key of the first column.

| Key | What it is | Procedure | Used by |
|---|---|---|---|
| `sharpness_at_start` | the largest eigenvalue of the Hessian of the training loss, before the first step | `probe.get_sharpness(model, loss_fn, batches)`: power iteration with Hessian-vector products, on at least four batches. A model that takes more than its inputs (the state of a recurrent model) is wrapped first, so that `model(inputs)` starts every batch from a zero state | O1, O2, O3 |
| `sharpness_after_start` | the same, after the first epoch of the unchanged run (or its first 200 steps) | the same function on the weights of that moment | O1, O2 |
| `layer_gains` | for each layer with weights, the size of what comes out (after its activation) over the size of what goes in, before the first step. Leave out the last layer, which has no activation. | `probe.get_layer_gains(model, batch)`; if the model calls its activation as a function (`F.relu`), pass it: `activation=torch.relu` (it is not applied after the last layer). Pooling between two layers is in no gain, and the layers inside a recurrent module are not seen: such a model has no gains, and A1 is not decided for it | A1 |
| `dead_unit_share` | the share of ReLU units that give zero for every input of the batches, after the first epoch | `probe.get_dead_unit_share(model, batches)`, on at least 50 batches: with few batches a unit that is rarely alive counts as dead. If the model calls `F.relu` after every layer but the last, pass `relu_after_every_layer=True` | A5 |
| `clipped_share` | with `clip_norm`: the share of the batches whose gradient is longer than the limit, on the weights after the first epoch | `probe.get_clipped_share(model, loss_fn, batches, clip_norm)`, on at least 50 batches | O1, O3 |
| `feature_size` | the mean square of the numbers that enter the dropout layer | `probe.get_feature_size(model, batch)` | R3 |
| `residual_branch_slope` | the largest slope (Lipschitz constant) of a branch of a residual block, as a lower estimate | `max(probe.get_residual_branch_slopes(blocks, batch))`: power iteration on the derivative of `block(x) - x`, at the place where the stream reaches the block | A16 |
| `lora_needed_rank` | the fewest directions that hold nine tenths (margin) of the squared change of the adapted weight matrix under a short full fine-tune | `probe.get_rank_of_change(weight_before, weight_after)`, the largest over the adapted matrices | F11 |
| `lora_used_rank` | after training: the fewest directions that hold nine tenths (margin) of the square of `up @ down` | `probe.get_rank_of_change(torch.zeros_like(up @ down), up @ down)`, the largest over the adapters | F11 |
| `noise_variance` | the variance of the noise on a label; only for squared error, and only if it is known from how the labels were made | not measured here; leave it out if it is not known | T2 |

A recurrent module (`nn.RNN`, `nn.LSTM`, `nn.GRU`) has layers that no hook sees.
`probe.get_recurrent_sizes(model, batch)` runs them one at a time and gives the gain of each
layer and the mean square of what enters the dropout between layers, which is the
`feature_size` of that dropout. The gains are for reading only: A1 is not decided for a
recurrent model.

The size of a batch of numbers is the square root of its mean square. The sharpness of a
network moves while it trains (the page [the edge of stability](../../connection-to-how-training-works/edge-of-stability/README.md)
says what is open there), so it is measured at two moments. Each gives a ceiling for the
learning rate, `2 × (1 + momentum) / sharpness`. The ceiling of the second moment is the one
of the run under way. The ceiling of the first moment matters only for the first steps.

## What each rule decides

"Margin" marks a threshold that this page chose. A margin is not part of a theorem.

A threshold that is barely passed decides like one that is passed by far, so the report says
which it was. When the number that decides is within a factor of 1.25 (margin) of its
threshold, the entry carries `near_threshold`: the size against one half and two, the product of
the gains against the same, the share of dead units and of clipped steps against one tenth, and
the learning rate against the ceiling of O1. The answer is not changed. Measure the number again
with more batches, or run both settings.

| Hyperparameter | Rule | The report says | Label |
|---|---|---|---|
| `learning_rate`, with `sgd` | O1 | Above the ceiling of `sharpness_after_start`: lower it to half that ceiling. With the start measured alone, nothing is decided: `2 / starting sharpness` **failed** as a guess of the largest rate on small networks (one seed; too low under plain descent, not safe under Adam). The report also gives the factor by which the sum of the learning rates falls: a lower rate is not free (R1). **With `clip_norm`:** O1 is proved for steps that are not clipped. If more than one tenth of the steps are clipped (`clipped_share`, margin), or the share is not measured, the rate and the warm-up are not decided by the rules. | **proved** for a model linear in its weights |
| `learning_rate`, with `sgd` | O2 | The best single step lies between half the ceiling and the ceiling. Below a quarter of the smallest measured ceiling (margin): raise it to half that ceiling, as a hint to test: on one network half ended worse than the old rate ([measured](#a-second-repository-half-the-ceiling-was-too-much)). Otherwise: left as it was. | **proved** for a model linear in its weights |
| `learning_rate` and `warmup_steps`, with a recurrent model | | Not decided by the rules. O1 to O3 come from a model that is linear in its weights, and the book has a result for one recurrent weight only, none for a network. The rules for [recurrent and state models](../recurrent-and-state-models/README.md) are about forget gates and summaries, not about the learning rate. | |
| `learning_rate`, with an adaptive optimiser | O6 | Not decided by the rules. O1 and O2 are for gradient descent; an Adam step with no memory has the size of the learning rate whatever the sharpness. For another adaptive optimiser (Adadelta, RMSprop, Adagrad) the checklist has no rule at all, and the report says so. | **proved** for Adam with no memory |
| `warmup_steps`, with `sgd` | O3 | If the learning rate (the new one, if O1 changed it) is above the ceiling of `sharpness_at_start` there is no warm-up, and `sharpness_after_start` is measured and lower than at the start: add one that starts below half that ceiling. A warm-up does not make a rate stable when the sharpness does not fall (**proved** for a fixed sharpness). Its length is not decided by the rules. | **argued** |
| `optimizer` | O5 | `adam` with a weight decay above zero: change to `adamw`. | **proved** for Adam with no memory |
| `weight_decay`, with `sgd` | R1 | The step count alone is a floor of `1 / (sum of the learning rates over the run)`. A weight decay below that floor changes little; the report gives both numbers. The value itself is not decided by the rules: R2 puts it between the strength of the signal and of the noise, and no repository holds those. Choose it on held-out data. | **proved** for a model linear in its weights |
| `weight_decay`, with an adaptive optimiser | R1 | Not decided by the rules: the floor of R1 is in the units of gradient descent. | |
| `dropout` | R3 | Dropout with drop chance `d` acts as a weight decay of `feature_size × d / (1 − d)`, in the units of the book's loss (half the sum of the squared errors). The report gives the number next to the weight decay; with another loss, or a mean in place of the sum, compare the two only roughly. The value is not decided by the rules. | **proved** for squared error |
| `label_smoothing` | R4 | With hard labels and cross-entropy the loss needs a floor. A fixed step count, a weight decay, dropout or label smoothing is one, so a run with a fixed number of steps already has one: left as it was. With none of them (training until the loss stops falling): add label smoothing; its value is not decided by the rules. | **proved**; that the four do the same job is **argued** |
| `steps` and when to stop | T3 | If the kept weights are not chosen on held-out data: set data aside and keep the weights of its lowest loss. The share to set aside is not decided by the rules. | **proved** (the step chosen is within twice the estimate's error of the best) |
| `steps`, squared error with a known `noise_variance` | T2 | Stop when the mean squared training error reaches the noise variance. | **proved** for a model linear in its weights |
| `parameters` | S1, S2 | The numbers to fit are `train_examples × outputs`. With `parameters` between half and twice that (margin): the size is near the threshold. The report gives the band to leave and no new value: which side to go to is not decided without the noise level (S4). With a loss that is not the squared error the count of the numbers to fit is loose, and the report says so. | **proved** for a model linear in its weights; "three parameters for each number" is a rule of thumb |
| initialisation | A1 | With a recurrent model: not decided. With no normalisation: if the product of the `layer_gains` is outside one half to two (margin), initialise for a gain of one per layer (He initialisation for ReLU layers, zero biases) and measure again. With normalisation: left as it was, the layers are rescaled. | the gain product is **proved**; that He initialisation is that choice is **recollected** |
| `activation` | A5 | With `relu` and a `dead_unit_share` above one tenth (margin): change to a leaky ReLU. | **proved** (a leaky ReLU merges no two inputs) |
| `clip_norm`, with `sgd` | O7 | No change. The report gives the farthest the weights can travel, `sum of the learning rates × clip_norm / (1 − momentum)`: with momentum the step is a sum of earlier clipped gradients. Under an adaptive optimiser clipping does not bound the step, and no number is given. | **proved** without momentum; the momentum factor is the sum of a geometric series |
| `batch_size` | O4 | Not decided by the rules on its own. If you change it, change the learning rate by the same factor, up to the ceiling of O1. | **proved** for a model linear in its weights |
| `warmup_steps`, with `adam` or `adamw` | O14 | With no warm-up: add a linear one over `2 / (1 − adam_beta2)` steps (2000 for the default). The report gives how far step one moves the weights without it, `learning_rate × sqrt(parameters)`. With a warm-up: left as it was. | **proved**: with no `eps` the first Adam step moves every weight by the learning rate, whatever its gradient; the length is **recollected** (Ma and Yarats 2021 [@ma2021warmup]) |
| `residual_branch_scale` | A16 | With no normalisation: if `residual_blocks × residual_branch_slope` is above a budget of 1 (margin), multiply every branch by `1 / (blocks × slope)`. With a normalisation: left as it was. With an adaptive optimiser: not decided, since in a trial under Adam the change made the run worse ([measured](#three-more-entries-a-residual-network-a-convolutional-network-a-lora-adapter)). | **proved**: branches of slope `budget / blocks` keep the stack within `e ^ budget` of its input's slope at any depth, and it keeps at least `1 − budget` of every distance; the slope of a branch is a measured lower estimate |
| `final_norm` | X13 | A pre-norm stack with no normalisation after the last block: add one. | **proved**: the stream grows by at most one branch size per block; that the last layer needs the normalisation is **argued** |
| `heads` | X12 | The head size is `embedding_size / heads`, and the report gives it as the largest rank of a head's table of scores. Left as it was: at a head size of one the report adds that the head can rank the tokens only one way. | **proved**: the rank limit, and that a head of size one ranks the tokens in one order or its reverse; that this costs accuracy **failed** on one toy task |
| `lora_rank` | F11 | Below `lora_needed_rank`: raise it to that. With `lora_used_rank` in place of it (after training): below the rank, left as it was, since the rank is not what limits the adapter; equal to the rank, twice the rank. With neither measurement: not decided. | **proved**: an adapter of rank `r` cannot make a change of higher rank; the needed rank is measured, with a margin; doubling a rank that is used up is **argued** |
| `conv_kernel_sizes` | A17 | The window is `1 + sum of (kernel − 1) × dilation × jump`, the jump of a layer being the product of the strides before it. Below `object_size`: add layers like the last one, or a dilation; the report says how many. With `reads_all_positions` true: left as it was. Below `object_size` with that key not given: not decided. | **proved** (`a_stack_with_strides_and_pooling_reads_a_window_of_the_reaches_times_the_jumps`, strides and pooling included): nothing outside the window changes an output |
| `momentum`, `schedule`, augmentation, `depth`, `skips`, `normalisation` | | Not decided by the rules. The checklist has rules that say what each does (O3, R5, R6, A3, A4, S9) and none that gives a value. | |

The sum of the learning rates over the run is `learning_rate × steps` for a constant
schedule and the sum of a geometric series for a step schedule; a warm-up takes half of
`learning_rate × warmup_steps` away from either. For a cosine or a linear schedule that falls
to zero after the warm-up it is about half of `learning_rate × steps`, with or without a
warm-up. The tool computes it from `schedule`, `schedule_factor` and `schedule_every`.

## The report

For each hyperparameter, one entry:

- the **old value**, with the file and line it was read from (the key `read_from`);
- the **new value**, or **left as it was**, or **not decided by the rules**;
- the **rule** (O1, R3, ...) and its **label** (proved for which model, measured, argued,
  recollected);
- the **formula with the numbers in it**, and which of the numbers were measured;
- for "not decided by the rules": the measurement that would decide it, if there is one.

Put the changes that stop a run from diverging first (O1, O3), then the ones that say when to
stop (T3, T2), then the rest.

## What the rules do not decide

Most hyperparameters of a real repository get the answer "not decided by the rules". That is
the honest answer, and it is part of the report:

- **Anything under Adam or another adaptive optimiser** that the rules state for gradient
  descent: the learning rate, the size of the weight decay.
- **Values where a rule gives only a direction:** how long to warm up, how much label
  smoothing, how much data to set aside, how much dropout, which side of the threshold.
- **Values that need the signal and the noise of the labels:** the weight decay (R2), the
  best step to stop at (T4). Held-out data stands in for them (T3).
- **The shape of the model:** depth, width, skips and normalisation.
- **The learning rate of a recurrent model.** The book has one result on it, for one weight and one
  input ([how large a learning rate a recurrent weight allows](../../connection-to-transformers/a-state-instead-of-a-context/README.md#how-large-a-learning-rate-a-recurrent-weight-allows)),
  and none on a whole network. The trial below shows what happens when O1 is applied to one all the same.

## Tried on a repository

The flow was tried on 22 Dec 2026 on two training scripts of the repository `pytorch/examples`
(commit `acc295d`): `mnist/main.py`, a small convolutional network, and
`word_language_model/main.py`, an LSTM on Wikitext-2. A helper model was given this folder and
the two scripts, and nothing else of the book. It followed the six steps as they then stood.
Every number below comes from **one seed** for each run, except where three seeds are named. The notebook is
[`trial_on_a_repository.ipynb`](trial_on_a_repository.ipynb). The settings files, the reports,
the predictions as they were written before the changed runs, the logs of the four runs and
the changes as diffs are in [`trial/`](trial/).

The trial used the tool as it was that morning. It found faults, and the section
[What the trial changed](#what-the-trial-changed) lists what was fixed afterwards. The tables
here show what the tool said then.

### MNIST: a small gain on a first set of three seeds

The script trains for 14 epochs with Adadelta at learning rate 1.0 and keeps the last weights.

| Hyperparameter | Old | New | Rule |
|---|---|---|---|
| which weights are kept | the last ones | set 10,000 training images aside and keep the weights of their lowest loss | T3 |
| `parameters` | 1,199,882 | "change the size"; the helper chose larger (`fc1` from 128 to 256 units) | S1 |
| initialisation | PyTorch's default, product of the gains 0.091 | He initialisation, zero biases; product 0.922 | A1 |
| `activation` | ReLU, dead share 0.116 | leaky ReLU | A5 |
| `label_smoothing` | 0 | left as it was | R4 |
| learning rate, warm-up, optimiser, weight decay, dropout, batch size, schedule | | not decided by the rules | O6, O3, O5, R1, R3, O4 |

The rules give no size for the effect of any of these changes. So the prediction, written
before the changed run, was that nothing moves by more than a margin chosen for one seed: 0.2
points of test accuracy and 0.004 of test loss. All six predictions held.

| | Test loss | Test accuracy |
|---|---|---|
| as it was (the weights of epoch 14) | 0.0267 | 99.17% |
| changed (the kept weights, epoch 6) | 0.0240 | 99.14% |

![Test loss by epoch for the MNIST script as it was and with the changes. Both fall from about 0.045; the changed run is lower from epoch 3 on and ends at 0.025 against 0.027.](trial-mnist.png)

The changed run is lower by 0.003, which is inside the margin. One seed shows that the
changes did no harm, and cannot show a gain. So both scripts were run again with seeds 2
and 3. The criterion for "better" was written before those results were read
([`trial/predictions-A-more-seeds.md`](trial/predictions-A-more-seeds.md)): the changed run
is lower on every seed, and the mean gap is larger than the spread of the runs as they were.

| Seed | Test loss as it was | Test loss changed | Gap | Test accuracy as it was | changed |
|---|---|---|---|---|---|
| 1 | 0.0267 | 0.0240 | 0.0027 | 99.17% | 99.14% |
| 2 | 0.0275 | 0.0269 | 0.0006 | 99.13% | 99.20% |
| 3 | 0.0281 | 0.0251 | 0.0030 | 99.08% | 99.22% |
| mean | 0.0274 | 0.0253 | 0.0021 | 99.13% | 99.19% |

Both parts of the criterion hold: the changed script is lower on each of the three seeds, and
the mean gap of 0.0021 is three times the standard deviation of the unchanged runs, 0.0007.
So on these runs the changes gave a test loss about 8% lower. A second set of runs did not repeat
it (the next section). Three things
limit what this says. Four changes were made at once, so the runs say nothing about any one
of them. One of the four, the wider layer, was the helper's choice and not the report's.
And two rest on thin ground: the size was at 1.9998 parameters for each number to fit,
against a threshold of 2, and the dead share of 0.116 against 0.1 was measured on 8 batches.

### One change at a time: the gain did not come back

The four changes were then made one at a time, and all four together, each with three seeds
([`one_change.ipynb`](one_change.ipynb); predictions in
[`trial/predictions-D-one-change.md`](trial/predictions-D-one-change.md)). The runs are one loop with
the script's network, optimiser and schedule and the images held on the graphics card, because with
the script's own loader a run did not finish in five minutes on a shared card. The criterion for a
gain is the one above.

| Change | Test loss, seeds 1, 2, 3 | Mean | Test accuracy, mean |
|---|---|---|---|
| none | 0.0238, 0.0275, 0.0231 | 0.0248 | 99.22% |
| held-out data (T3) | 0.0291, 0.0280, 0.0269 | 0.0280 | 99.12% |
| wider `fc1` (S1) | 0.0241, 0.0238, 0.0255 | 0.0244 | 99.25% |
| He initialisation (A1) | 0.0286, 0.0261, 0.0277 | 0.0275 | 99.16% |
| leaky ReLU (A5) | 0.0257, 0.0257, 0.0251 | 0.0255 | 99.16% |
| all four | 0.0267, 0.0257, 0.0271 | 0.0265 | 99.16% |

![Test loss of each of the three seeds for the MNIST script as it was, with each of the four changes alone and with all four. The bars of the means lie between 0.024 and 0.028; only the wider layer is as low as the unchanged script.](trial-one-change.png)

**Measured.** No single change gives a gain, **and the four together do not either**: they are
lower on one seed of three, 0.0017 higher in the mean. Predictions 1 and 6 failed; 2 to 5 held. So
the gain of 8% above did not come back. The unchanged runs of this loop spread by 0.0024, against
0.0007 for the three of 22 Dec, so three runs gave too small an idea of the spread, and the
criterion was too easy to pass. **The trial shows no gain on MNIST.**

### The word language model: the change made the run slower

The script trains with plain gradient descent at learning rate 20, clips the gradient at
0.25, and cuts the rate when the validation loss stops falling. Both runs had 6 epochs, not
the 40 of the script.

The sharpness after one epoch was 0.122, so the ceiling of O1 is `2 / 0.122 = 16.4`. The rate
of 20 is above it, and the report lowered it to half the ceiling, 8.18. The report changed
nothing else. The prediction, from O1: the changed run is no worse, at any epoch, by more
than 0.02 of loss.

| Validation perplexity after epoch | 1 | 2 | 3 | 4 | 5 | 6 | Test |
|---|---|---|---|---|---|---|---|
| as it was, rate 20 | 266.5 | 200.7 | 178.7 | 163.6 | 154.8 | 153.7 | 143.6 |
| changed, rate 8.18 | 315.2 | 228.5 | 191.7 | 179.8 | 162.5 | 153.9 | 143.1 |

![Validation loss by epoch for the language model at rate 20 and at rate 8.18. The lower rate is above the higher one at every epoch but the last, where the two meet at 5.03.](trial-word-language-model.png)

**The prediction failed.** The changed run had a higher validation loss after each of the
first five epochs, by up to 0.168 (315 against 267 in perplexity after the first). At the end
the two are level: the test loss differs by 0.004. So the change that O1 asked for made the
run slower and no better. The run at rate 20 never grew, which is what O1 says a rate above
the ceiling does.

O1 is proved for plain gradient steps on a model that is linear in its weights. This script
clips the gradient, and a clipped step has the length `learning rate × clip_norm` whatever
the sharpness. On the weights after one epoch, 41 of 100 sampled gradients were longer than
the limit. That clipping is the cause was not tested.

### Was it the clip

The language model was run again, the script as it was and at rate 8.18, with a clip so large
that no step is clipped. Four epochs in place of six, so that a run stays under five minutes, one
seed (1111). The predictions were written first
([`trial/predictions-F-clipping.md`](trial/predictions-F-clipping.md)).

| Validation loss after epoch | 1 | 2 | 3 | 4 |
|---|---|---|---|---|
| rate 20, clipped | 5.59 | 5.30 | 5.19 | 5.10 |
| rate 20, no clip | 6.33 | 6.21 | 6.15 | 6.12 |
| rate 8.18, clipped | 5.75 | 5.43 | 5.26 | 5.19 |
| rate 8.18, no clip | 43.77 | 28.01 | 25.50 | 32.54 |

![Validation loss by epoch on a log axis for the language model at rate 20 and at rate 8.18, with and without the clip. The two clipped runs fall from about 5.6 to 5.1. Rate 20 without the clip stays near 6.2. Rate 8.18 without the clip is far above, between 25 and 44.](trial-clipping.png)

**Measured.** Without the clip the run at rate 20 is up to 1.02 worse, so the clip is what keeps
rate 20 training well: prediction 1 held. The run at 8.18, **half** the ceiling, is far worse still
without the clip: prediction 2 failed. So the ceiling of O1, computed from the sharpness of this
network, does not describe the unclipped run at all. Why the lower rate breaks and the higher one
only learns badly is **open**.

### A second repository: half the ceiling was too much

`mnist_hogwild` of the same examples trains a small convolutional network by gradient descent with
momentum 0.5 at rate 0.01. It was run with one process in place of two, so that it is gradient
descent, with the images shuffled in memory in place of the script's loader. The ceiling after one
epoch is 0.252, and the report raised the rate to half of it, 0.126 (rule O2). The predictions were
written first ([`trial/predictions-E.md`](trial/predictions-E.md)); three seeds, 10 epochs, notebook
[`second_repositories.ipynb`](second_repositories.ipynb).

| Rate, as a share of the ceiling | as it was (0.04) | 0.25 | 0.5 | 0.75 | 1 | 1.22 | 2 |
|---|---|---|---|---|---|---|---|
| Mean test loss after epoch 10 | 0.050 | 0.040 | 0.059 | 0.121 | 1.60 | 1.48 | 2.30 |

![Two panels. Left: the mean test loss of the small network against the learning rate as a share of the ceiling; lowest at a quarter, above the unchanged run at a half, and broken from the ceiling on. Right: the test loss per image of the autoencoder by epoch with and without a warm-up; the warm-up starts far higher and ends slightly higher.](trial-second-repositories.png)

**Measured.** The rate that O2 gave ended **worse** than the rate the script had, on each of the
three seeds (0.059 against 0.050 in the mean), although it was lower after the first epoch. A
quarter of the ceiling was best. From the ceiling on the runs broke (one seed of three survived at
1 and at 1.22, none at 2; one run at 1.22 gave no finite loss, so the mean of 1.48 there is of two
seeds). Predictions 1, 4 and 5 failed; 2, 3 and 6 held. In the model that is linear in its
weights the best single rate lies between half the ceiling and the ceiling
(`no_learning_rate_shrinks_the_weakest_and_the_strongest_direction_faster_than_the_gap_over_the_sum`,
**proved** for that model), so **for this network the answer to "is half the right place" is no,
it is too high**. One network with one optimiser does not fix another number. The report now says what
that one sweep found at a quarter, as an observation of one trial and not as advice.

### A repository that trains with Adam

`vae` of the same examples trains an autoencoder with Adam at 1e-3. The only entry of the report
about Adam is O14: a warm-up of 2000 steps. Three seeds
([`trial/predictions-G.md`](trial/predictions-G.md)).

| Test loss per image | after epoch 1 | after epoch 10 |
|---|---|---|
| as it was | 127.2 | 105.56 |
| with the warm-up | 188.9 | 106.51 |

**Measured**, and all three predictions held: the warm-up cost 0.9% of loss at the end in the mean,
and between 0.6% and 1.3% on each of the three seeds (prediction 2 allowed 1% for the mean). O14 is proved for the size of the first Adam step, not for a gain in loss, and this
script did not need it. Its learning rate and its weight decay stay not decided.

### Inside the LSTM

`probe.get_recurrent_sizes` on the model of the language script before training: the gains of its
two recurrent layers are 0.53 and 0.97, and the mean square of what enters the dropout between them
is 0.00092 (**measured**, one batch). The report's `feature_size` of 0.057 was the average over the
two dropout places it could hook.

### nanoGPT: three broken copies, each found and each worse

Trial C was run on 23 Dec 2026 on `config/train_shakespeare_char.py` of nanoGPT (commit
`fccdeac`), trained for 2000 steps on the text of this book's pages at character level. The
notebook is [`trial_on_nanogpt.ipynb`](trial_on_nanogpt.ipynb); the predictions, written before
any training, are [`trial/predictions-C.md`](trial/predictions-C.md). One seed for each run.

On the repository as it is the tool changed nothing. Three copies were then broken in one way
each, and the tool named the broken setting in all three and no other. That the tool names them is
no test of the rules: the breaks and the expected answers were written after reading the tool's
code. The test is in the training runs. Each
break also cost validation loss by more than the margin written beforehand:

| Run | Lowest validation loss | Tool says | Hypothesis |
|---|---|---|---|
| as it is | 0.8577 | nothing to change | |
| warm-up of the repository set to 0 | 0.8863 | add a warm-up of 200 steps (O14) | |
| the same with the tool's 200 steps | 0.8395 | | H1: gain of at least 0.01, **held** (0.047) |
| 384 heads, each of size one | 0.9117 | halve the heads (X12) | H2: at least 0.02 worse, **held** (0.054) |
| no final normalisation | 0.9015 | add one (X13) | H3: at least 0.02 worse, **held** (0.044) |

![Validation loss against step for the five nanoGPT runs, the whole run and the second half. The run with the tool's warm-up is lowest, then the repository as it is, then no warm-up, no final normalisation and 384 heads.](trial-nanogpt.png)

The fourth prediction **failed**. It said that the first AdamW step, with the code's `eps` of
1e-8, moves at least 99 percent of the weights by between 0.99 and 1.01 learning rates. It was
90.6 percent. A share of 9.3 percent of the weights had a gradient below 1e-6, where `eps` is
not negligible: with a gradient `g` the step is `|g| / (|g| + eps)` learning rates, the
theorem
`with_a_gradient_that_does_not_change_every_adam_step_is_the_rate_times_the_share_above_eps`
of [Real architectures](../../connection-to-the-shape-of-a-network/real-architectures/README.md).

Two of the runs were not made in one piece. The run with 384 heads was cut by the author and
resumed from its checkpoint at step 750 in chunks of at most five minutes, and the run with no
final normalisation was resumed once at step 1750. A resumed run draws other batches than an
unbroken one. The run with 384 heads also used a padded attention kernel, described in
[`trial/predictions-C-note.md`](trial/predictions-C-note.md). The stored reports of the tool are
those of the morning of 23 Dec; the tool has changed since.

### Three more entries: a residual network, a convolutional network, a LoRA adapter

The entries A16, A17 and F11 had not been tried. They were, on 23 Dec 2026, on three small
MNIST scripts: the class `Net` of `mnist/main.py` for A17, and two scripts written for the trial
for A16 and F11. The notebook is
[`trial_three_entries.ipynb`](trial_three_entries.ipynb), the predictions written beforehand
[`trial/predictions-H-three-entries.md`](trial/predictions-H-three-entries.md). Three seeds; a
hypothesis is held only if it holds on every seed. Test error rates, lowest and highest seed:

| Entry | What the tool said | As it is | Changed | Hypothesis |
|---|---|---|---|---|
| A16: 16 residual blocks, no normalisation, Adam | scale every branch by 0.014 (slope of a branch 4.45) | 4.2 to 5.1 percent | 7.4 to 9.0 percent | H34: no worse, **failed** |
| A17: two 3 by 3 convolutions, object size 28 | add 12 layers like the last one | 1.0 to 1.3 percent | 88.7 percent (chance) | H35: no gain, **held** |
| F11: LoRA of rank 1 on a turned task | raise the rank to 32 | 14.6 to 18.7 percent | 5.0 to 7.4 percent | H36: at least 5 points better, **held** |

![Three panels of test error rates by seed, as it is and changed: A16 rises, A17 goes to chance, F11 falls.](trial-three-entries.png)

- **A16 made this run worse.** The scaled stack is tame in slope, as the theorem says, and it
  learned less in two epochs: unscaled, under Adam, it did not diverge and did not need the
  cure. The entry's own text warns that the budget holds the slope only (**measured**).
- **A17 should not have applied.** The network ends in a fully connected layer that reads every
  position, so no output is blind to any part of the image. The entry counts convolutions only.
  Following it built 14 convolutions without normalisation that did not train at all under
  Adadelta at 1.0 (**measured**). The theorem behind the entry is about convolution and pooling
  layers, and says nothing about a network with a layer that reads all positions.

  ![Schematic: the convolutions see a window of 5, the fully connected layer after them reads every position.](trial-window-and-full-layer.png)

- **F11 did what it said.** The rank of the change under a full fine-tune of 200 steps was 32
  to 34. At that rank the trained adapter used 10 or 11 directions, and the report run again
  left the rank alone. That the adapter of rank 32 then used a third of it says that the needed
  rank of this measurement is generous (**argued**).

### What the trial changed

- **A recurrent model.** The settings have a key `recurrent`. With it the rate and the warm-up are
  "not decided by the rules": the book's results on training are for feed-forward models, and it
  has no theory of training an LSTM (the author, 22 Dec 2026). The trial on the language model is
  therefore a trial outside what the rules were made for, and it is kept as a warning.
- **A clipped run.** The report no longer lowers the rate of a run that clips more than one
  tenth of its steps. It asks for the new measurement `clipped_share`, and says "not decided
  by the rules" for the rate and for the warm-up. On the language model it now changes nothing.
- **A lower rate is not free.** Where O1 lowers the rate, the report gives the factor by
  which the sum of the learning rates falls.
- **The size.** "Change the size" was not a value, and the helper had to choose a side. The
  report now says "not decided by the rules" and gives the band to leave.
- **Adadelta** was answered with the reason and the label of Adam. The report now says that
  no rule is about that optimiser.
- **The flow** has a seventh step: run the report again on the changed settings. On MNIST,
  setting data aside alone moves the size from 2.00 to 2.40 parameters for each number to
  fit, outside the band that asked for the change of size.
- **A16 and A17** (after the trial of three entries). The report no longer scales the branches
  under an adaptive optimiser, and it does not ask for more convolution layers when a later
  layer reads every position (`reads_all_positions`). The tables above show what the tool said
  before.
- **The measurements.** Dead units can be counted for a model that calls `F.relu`. The
  activation is no longer applied after the last layer when the gains are measured. The
  tables say what `train_examples` and `outputs` are for a language model, how many batches a
  measurement needs, and that a recurrent model has no gains.

### What is still open

- No trial so far has shown a gain from a change of the report that came back on a second
  set of runs. A quarter of the ceiling gained in one sweep of three seeds: the report did not
  choose it, it was picked after the runs, and it was not run a second time.
- Half the ceiling was too high on the one network where it was tested. Which share of the
  ceiling is right for a network is **open**: the obstacle is that the sharpness rises during
  training, and the book has no result on how far.
- A decision near its threshold is now named, but the margin of 1.25 is chosen, not measured.
- For a recurrent model no rule decides the rate or the initialisation. The sizes inside it can
  now be measured, and nothing is proved about what they should be.

### Run it yourself

    git clone --depth 1 https://github.com/pytorch/examples.git
    export EXAMPLES=$PWD/examples
    cd book/rules-of-thumb/fixing-a-repository
    patch -o $EXAMPLES/mnist/main_fixed.py $EXAMPLES/mnist/main.py trial/mnist-main.diff
    patch -o $EXAMPLES/word_language_model/main_fixed.py $EXAMPLES/word_language_model/main.py trial/word-language-model-main.diff
    python -m jupyter nbconvert --to notebook --execute --inplace trial_on_a_repository.ipynb

The notebook reads the predictions and the logs from [`trial/`](trial/), so with the logs in
place it trains no network for more than one epoch. Delete the four logs of runs A and B to train
again. It needs a Python with `torch` and `torchvision`, a graphics card and MNIST in
`examples/data` already. The settings and reports it writes go to `trial/today/`: they are what
the tool of today says (run again on 23 Dec 2026), and the files of 22 Dec stay as the record. With
today's tool the report on the language model changes nothing, and the report on MNIST names both
of its thin thresholds as near (1.9998 against 2, 0.116 against 0.1).

The later runs are `one_change.ipynb` and `second_repositories.ipynb`, run the same way with
`EXAMPLES` set. Their results are stored in `trial/`, and they train only what is missing.

## Bibliography

No source is cited on this page. The rules it uses, with their sources, are on
[the page of the general rules](../general-rules/README.md).
