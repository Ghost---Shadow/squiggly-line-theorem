# Rules of thumb for looped models and test-time compute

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
  - **Verdict:** sharpens.
  - **Read:** [looped transformers](../../connection-to-transformers/looped-transformers/README.md)

## Spending more compute on one question

- [ ] **Q1. Vote only when one sample is right more than half the time.**
  - **Practice:** self-consistency; majority vote over samples.
  - **Model:** voting helps exactly when one sample beats a coin. Below that it makes the
    answer worse. **Proved.**
  - **Verdict:** limits.
  - **Read:** [test-time compute](../../connection-to-transformers/test-time-compute/README.md)
- [ ] **Q2. With an exact checker, retry.**
  - **Practice:** generate and verify.
  - **Model:** the chance that all `k` tries fail is `(1 − p)^k`. Questions of mixed
    difficulty fall more slowly than the average chance says. **Proved.**
  - **Verdict:** sharpens.
  - **Read:** [test-time compute](../../connection-to-transformers/test-time-compute/README.md)
- [ ] **Q3. For a harder question, add loops or steps, not samples.**
  - **Practice:** think longer, in tokens or in a recurrent block run more times at test time
    (**recollected**: Geiping and others 2025).
  - **Model:** samples that are averaged lose noise and keep bias. Loops and steps are the
    only forms that can add squiggles, and a folding loop pays for them in slope, so input
    errors double too. **Proved**; the comparison is **argued**.
  - **Verdict:** sharpens.
  - **Read:** [test-time compute](../../connection-to-transformers/test-time-compute/README.md), [looped transformers](../../connection-to-transformers/looped-transformers/README.md)

