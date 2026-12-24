# Rules of thumb for looped models and test-time compute

> **Why it matters.** Spending more compute on one question helps only in some ways.
>
> **Where it fits.** Rules for one kind of model, read after [Rules of thumb for any
> network](../general-rules/README.md).

> Rules for repeating a layer, and for spending more compute on one question by voting, retrying or looping. Read [the general checklist](../the-checklist/README.md) first: its rules hold for every
> network, and it says how to read a rule (Practice, Model, Verdict, Read) and what the labels
> proved, measured, argued and recollected mean. The rules of the other kinds of model are listed on
> [the same page](../the-checklist/README.md#the-rules-by-kind-of-model).

## Architecture and initialisation

- [ ] **A13. Loop a layer only when the work is one step repeated.**
  - **Practice:** weight-tied and looped networks save parameters. A `k`-layer transformer looped `L`
    times is reported to nearly match a `kL`-layer one on reasoning tasks that have an iterative
    solution (**recollected**: Saunshi and others 2025), and a looped transformer with an adaptive number of
    steps to handle longer inputs than it was trained on (**recollected**: Fan and others 2024).
  - **Model:** a loop is a stack with tied weights. A loop that folds doubles the squiggles
    and the slope with each pass. A loop that shrinks takes a fixed factor off the distance
    to its answer with each pass. A loop of attention alone merges the tokens, and mixing the
    input back in keeps them apart. **Proved**, with numbers **measured**.
    Feed the input back in at every loop, and stop on the size of the last step, which bounds
    the distance still to go (**proved**). Measure the slope of one pass before adding loops:
    below 1 more loops are safe, above 1 each can double the effect of an input error
    (**proved**; that one measured pass tells which you have is **argued**).
    A loop of attention with the input mixed in, on number tokens of size at most `R` with
    scores `β × tᵢ × tⱼ`, shrinks while `mix × (1 + 2βR²) < 1` (**proved**, sufficient;
    vector tokens not covered). Four small trained looped transformers stretched some
    direction by a median factor of 2.1 to 3.4 in one pass, so do not assume a trained loop shrinks
    (**measured**, one seed).
  - **Verdict:** sharpens.
  - **Read:** [looped transformers](../../connection-to-transformers/looped-transformers/README.md)

## Spending more compute on one question

- [ ] **Q1. Vote only when one sample is right more than half the time.**
  - **Practice:** self-consistency; majority vote over samples.
  - **Model:** voting helps exactly when one sample beats a coin. Below that it makes the
    answer worse. **Proved** for three samples. For `k` independent samples each right with chance
    `p ≥ 1/2`, the majority is not right with chance at most `exp(−2k (p − 1/2)²)`
    (**proved**); that below one half it goes to being wrong is **argued**.
  - **Verdict:** limits.
  - **Read:** [test-time compute](../../connection-to-transformers/test-time-compute/README.md)
- [ ] **Q2. With an exact checker, retry.**
  - **Practice:** generate and verify.
  - **Model:** the chance that all `k` tries fail is `(1 − p)^k`. Questions of mixed
    difficulty fall more slowly than the average chance says. **Proved.**
    At 16 tries the failures were 1.35 times the pooled formula, and a noisy checker kept
    70% of the gain (**measured**, one seed).
    A checker with bell-curve noise `τ`, on bell-curve qualities, picks a candidate worth
    the exact checker's pick divided by `√(1 + τ²)` (**proved**).
  - **Verdict:** sharpens.
  - **Read:** [test-time compute](../../connection-to-transformers/test-time-compute/README.md)
- [ ] **Q3. For a harder question, do not average more samples: add loops or steps, or use a checker.**
  - **Practice:** think longer, in tokens or in a recurrent block run more times at test time
    (**recollected**: Geiping and others 2025).
  - **Model:** samples that are averaged lose noise and keep bias (**proved**). Loops and steps
    can add squiggles, and a folding loop pays for them in slope, so input errors double too
    (**proved**). An average is no steeper than its steepest member (**proved**). That loops
    and steps are the only forms that add squiggles **failed** (proved false): a checker over
    flat samples `0, 1/count, ..., 1` follows any curve in `[0, 1]` within
    `1 / (2 × count)`; a vote of three answers that each change once can change three times;
    and the average of a rising and a falling curve can turn twice. The comparison of cost
    between the forms is **argued**.
    With a fixed budget of passes, a loop that shrinks by `K` and samples with fixed noise
    `v`, one more loop per sample pays exactly while `v / budget < start² K^(2t) (1 − K²)`:
    what the loop removes is more than the noise it lets back in (**proved**).
  - **Verdict:** limits: averaging does not cure bias; a vote or a checker can add turns,
    and a checker must itself hold the shape of the target.
  - **Read:** [test-time compute](../../connection-to-transformers/test-time-compute/README.md), [looped transformers](../../connection-to-transformers/looped-transformers/README.md)
- [ ] **Q4. If the loop count will differ at test time, vary it in training.**
  - **Practice:** looped models are run for more steps at test time than in training.
  - **Model:** on a regression task a looped transformer trained at 4 loops only was best at
    4 and had 90 to 150 times that error at 8. On pointer chasing a model trained with 1 to
    4 loops carried on to 8 hops; the prediction that it would not **failed** (**measured**,
    one seed). The two differ in the task as well as in the training, so that the varied
    count is the reason is **argued**.
  - **Verdict:** limits.
  - **Read:** [looped transformers](../../connection-to-transformers/looped-transformers/README.md)

