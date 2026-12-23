# Fixing the hyperparameters of a repository

> Given a training repository that runs, find every hyperparameter it sets, check each against
> the rules, change the ones a rule decides, and say of the rest that the rules do not decide
> them. No number is made up.

**Work in progress.** The book is still being written, and this page will change with it.
This copy is of 22 Dec 2026.

**For whom.** A reader, or an agent such as Claude, with [the checklist](../the-checklist/README.md)
and a repository that already trains a model. The checklist answers "is this run sound?".
This page answers "which of its settings should change, and to what?".

**In the repository:** [`scripts/calculate.py`](../scripts/calculate.py) has the command
`repository`, which reads a file of settings and prints the report.
[`scripts/probe.py`](../scripts/probe.py) has the functions that measure what no file of a
repository holds. Both need `torch`. The flow was tried on two public repositories in
[`trial_on_a_repository.ipynb`](trial_on_a_repository.ipynb); the section
[Tried on a repository](#tried-on-a-repository) says what happened.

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

The size of a batch of numbers is the square root of its mean square. The sharpness of a
network moves while it trains (the page [the edge of stability](../../connection-to-how-training-works/edge-of-stability/README.md)
says what is open there), so it is measured at two moments. Each gives a ceiling for the
learning rate, `2 × (1 + momentum) / sharpness`. The ceiling of the second moment is the one
of the run under way. The ceiling of the first moment matters only for the first steps.

## What each rule decides

"Margin" marks a threshold that this page chose. A margin is not part of a theorem.

| Hyperparameter | Rule | The report says | Label |
|---|---|---|---|
| `learning_rate`, with `sgd` | O1 | Above the ceiling of `sharpness_after_start`: lower it to half that ceiling. With the start measured alone, the ceiling of the start is used, and the report says that a warm-up may be enough. The report also gives the factor by which the sum of the learning rates falls: a lower rate is not free (R1). **With `clip_norm`:** O1 is proved for steps that are not clipped. If more than one tenth of the steps are clipped (`clipped_share`, margin), or the share is not measured, the rate and the warm-up are not decided by the rules. | **proved** for a model linear in its weights |
| `learning_rate`, with `sgd` | O2 | The best single step lies between half the ceiling and the ceiling. Below a quarter of the smallest measured ceiling (margin): raise it to half that ceiling. Otherwise: left as it was. | **proved** for a model linear in its weights |
| `learning_rate` and `warmup_steps`, with a recurrent model | | Not decided by the rules. O1 to O3 come from a model that is linear in its weights, and the book has no result on the training of a recurrent model. The rules for [recurrent and state models](../recurrent-and-state-models/README.md) are about forget gates and summaries, not about the learning rate. | |
| `learning_rate`, with an adaptive optimiser | O6 | Not decided by the rules. O1 and O2 are for gradient descent; an Adam step with no memory has the size of the learning rate whatever the sharpness. For another adaptive optimiser (Adadelta, RMSprop, Adagrad) the checklist has no rule at all, and the report says so. | **proved** for Adam with no memory |
| `warmup_steps`, with `sgd` | O3 | If the learning rate (the new one, if O1 changed it) is above the ceiling of `sharpness_at_start` and there is no warm-up: add one that starts below half that ceiling. Its length is not decided by the rules. | **argued** |
| `optimizer` | O5 | `adam` with a weight decay above zero: change to `adamw`. | **proved** for Adam with no memory |
| `weight_decay`, with `sgd` | R1 | The step count alone is a floor of `1 / (sum of the learning rates over the run)`. A weight decay below that floor changes little; the report gives both numbers. The value itself is not decided by the rules: R2 puts it between the strength of the signal and of the noise, and no repository holds those. Choose it on held-out data. | **proved** for a model linear in its weights |
| `weight_decay`, with an adaptive optimiser | R1 | Not decided by the rules: the floor of R1 is in the units of gradient descent. | |
| `dropout` | R3 | Dropout with drop chance `d` acts as a weight decay of `feature_size × d / (1 − d)`, in the units of the book's loss (half the sum of the squared errors). The report gives the number next to the weight decay; with another loss, or a mean in place of the sum, compare the two only roughly. The value is not decided by the rules. | **proved** for squared error |
| `label_smoothing` | R4 | With hard labels and cross-entropy the loss needs a floor. A fixed step count, a weight decay, dropout or label smoothing is one, so a run with a fixed number of steps already has one: left as it was. With none of them (training until the loss stops falling): add label smoothing; its value is not decided by the rules. | **proved**; that the four do the same job is **argued** |
| `steps` and when to stop | T3 | If the kept weights are not chosen on held-out data: set data aside and keep the weights of its lowest loss. The share to set aside is not decided by the rules. | **proved** (the step chosen is within twice the estimate's error of the best) |
| `steps`, squared error with a known `noise_variance` | T2 | Stop when the mean squared training error reaches the noise variance. | **proved** for a model linear in its weights |
| `parameters` | S1, S2 | The numbers to fit are `train_examples × outputs`. With `parameters` between half and twice that (margin): the size is near the threshold. The report gives the band to leave and no new value: which side to go to is not decided without the noise level (S4). With a loss that is not the squared error the count of the numbers to fit is loose, and the report says so. | **proved** for a model linear in its weights; "three parameters for each number" is a rule of thumb |
| initialisation | A1 | With no normalisation: if the product of the `layer_gains` is outside one half to two (margin), initialise for a gain of one per layer (He initialisation for ReLU layers, zero biases) and measure again. With normalisation: left as it was, the layers are rescaled. | the gain product is **proved**; that He initialisation is that choice is **recollected** |
| `activation` | A5 | With `relu` and a `dead_unit_share` above one tenth (margin): change to a leaky ReLU. | **proved** (a leaky ReLU merges no two inputs) |
| `clip_norm`, with `sgd` | O7 | No change. The report gives the farthest the weights can travel, `sum of the learning rates × clip_norm / (1 − momentum)`: with momentum the step is a sum of earlier clipped gradients. Under an adaptive optimiser clipping does not bound the step, and no number is given. | **proved** without momentum; the momentum factor is the sum of a geometric series |
| `batch_size` | O4 | Not decided by the rules on its own. If you change it, change the learning rate by the same factor, up to the ceiling of O1. | **proved** for a model linear in its weights |
| `warmup_steps`, with `adam` or `adamw` | O14 | With no warm-up: add a linear one over `2 / (1 − adam_beta2)` steps (2000 for the default). The report gives how far step one moves the weights without it, `learning_rate × sqrt(parameters)`. With a warm-up: left as it was. | **proved**: with no `eps` the first Adam step moves every weight by the learning rate, whatever its gradient; the length is **recollected** (Ma and Yarats 2021) |
| `residual_branch_scale` | A16 | With no normalisation: if `residual_blocks × residual_branch_slope` is above a budget of 1 (margin), multiply every branch by `1 / (blocks × slope)`. With a normalisation: left as it was. | **proved**: branches of slope `budget / blocks` keep the stack within `e ^ budget` of its input's slope at any depth, and it keeps at least `1 − budget` of every distance; the slope of a branch is a measured lower estimate |
| `final_norm` | X13 | A pre-norm stack with no normalisation after the last block: add one. | **proved**: the stream grows by at most one branch size per block; that the last layer needs the normalisation is **argued** |
| `heads` | X12 | The head size is `embedding_size / heads`, and the report gives it as the largest rank of a head's table of scores. Left as it was: at a head size of one the report adds that the head can rank the tokens only one way. | **proved**: the rank limit, and that a head of size one ranks the tokens in one order or its reverse; that this costs accuracy **failed** on one toy task |
| `lora_rank` | F11 | Below `lora_needed_rank`: raise it to that. With `lora_used_rank` in place of it (after training): below the rank, left as it was, since the rank is not what limits the adapter; equal to the rank, twice the rank. With neither measurement: not decided. | **proved**: an adapter of rank `r` cannot make a change of higher rank; the needed rank is measured, with a margin; doubling a rank that is used up is **argued** |
| `conv_kernel_sizes` | A17 | The window is `1 + sum of (kernel − 1) × dilation × jump`, the jump of a layer being the product of the strides before it. Below `object_size`: add layers like the last one, or a dilation; the report says how many. | **proved** for stride one and odd kernels; with strides the arithmetic is **recollected** |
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
- **The learning rate of a recurrent model.** The book has little theory of recurrent networks, and none of
  their training. The trial below shows what happens when O1 is applied to one all the same.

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

### MNIST: a small gain, on three seeds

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
So on this feed-forward network the changes gave a test loss about 8% lower. Three things
limit what this says. Four changes were made at once, so the runs say nothing about any one
of them. One of the four, the wider layer, was the helper's choice and not the report's.
And two rest on thin ground: the size was at 1.9998 parameters for each number to fit,
against a threshold of 2, and the dead share of 0.116 against 0.1 was measured on 8 batches.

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
- **The measurements.** Dead units can be counted for a model that calls `F.relu`. The
  activation is no longer applied after the last layer when the gains are measured. The
  tables say what `train_examples` and `outputs` are for a language model, how many batches a
  measurement needs, and that a recurrent model has no gains.

### What is still open

- MNIST is the one repository where the changes made a run better, by a small amount, and
  with four changes at once. Which of the four does the work is not known.
- When O1 does lower a rate, it lowers it to half the ceiling. A rate 22% above the ceiling
  is cut by 59%. Whether half is the right place is not tested.
- A threshold that is barely passed (the size, the dead share) decides as firmly as one that
  is passed by far.
- For a recurrent model the initialisation cannot be checked, and dropout inside a recurrent
  module is not seen.

### Run it yourself

    git clone --depth 1 https://github.com/pytorch/examples.git
    export EXAMPLES=$PWD/examples
    cp book/rules-of-thumb/fixing-a-repository/trial/* .
    patch -o examples/mnist/main_fixed.py examples/mnist/main.py mnist-main.diff
    patch -o examples/word_language_model/main_fixed.py examples/word_language_model/main.py word-language-model-main.diff
    python -m jupyter nbconvert --to notebook --execute --inplace book/rules-of-thumb/fixing-a-repository/trial_on_a_repository.ipynb

The notebook reads the predictions and the logs from the folder that holds the clone, which is
why the files of `trial/` are copied there. With the logs in place it trains nothing; delete
the four `log-*.txt` files to train again. It needs a Python with `torch` and `torchvision`
and a graphics card. The notebook runs the tool of today, so its report for the language
model will differ from the stored one, and the cells after it expect the old report: the
stored outputs are the record of the trial.

## Bibliography

No source is cited on this page. The rules it uses, with their sources, are on
[the page of the general rules](../general-rules/README.md).
