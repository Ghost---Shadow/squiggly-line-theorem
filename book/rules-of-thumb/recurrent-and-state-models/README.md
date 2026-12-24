# Rules of thumb for recurrent and state models

> **Why it matters.** A model that carries a state has a memory to set, which the other models do not.
>
> **Where it fits.** Rules for one kind of model, read after [Rules of thumb for any
> network](../general-rules/README.md).

> Rules for a model that carries a state forward instead of looking back at every input: forget gates and summaries. Read [the general checklist](../the-checklist/README.md) first: its rules hold for every
> network, and it says how to read a rule (Practice, Model, Verdict, Read) and what the labels
> proved, measured, argued and recollected mean. The rules of the other kinds of model are listed on
> [the same page](../the-checklist/README.md#the-rules-by-kind-of-model).

## Transformers, long context and prompts

- [ ] **X9. To remember over `n` steps in a state, keep the forget gate within about `1 / n` of one.**
  - **Practice:** chrono initialisation; forget-gate bias set high.
  - **Model:** a gate that keeps a share per step leaves that share to the power `n` after
    `n` steps, so to keep 0.37 of a memory the gate must be within about `1 / n` of one
    (**proved** for one gate). Chrono initialisation matches this scale at the start, with zero input and state: every
    shortfall `1 − gate` lies between `1 / longest` and 1/2, a share
    `(longest − n) / (longest − 2)` of the units starts within `1 / n` of one, and the unit
    drawn at `n − 1` keeps between `exp(−n / (n − 1))` and `1/e` after `n` steps
    (**proved**). That the method helps training is not shown.
    An `nn.LSTM` memory grows by at most 1 at each step (**proved**), and its slope through
    time is not the product of its forget gates: 230 times that in one network
    (**measured**). For one recurrent weight with a target above 1, the largest stable rate
    falls geometrically with the number of steps, and a forget-gate bias is stable at every
    rate below 2 (**proved** for a one-cell model; nothing about a whole network).
  - **Verdict:** agrees.
  - **Read:** [A state instead of a context](../../connection-to-transformers/a-state-instead-of-a-context/README.md), [putting less in, and carrying a state](../../connection-to-transformers/long-context-state/README.md), [real architectures](../../connection-to-the-shape-of-a-network/real-architectures/README.md)
- [ ] **X10. A summary is safe only for the questions it keeps the answer to.**
  - **Practice:** summarise or compact a long context.
  - **Model:** nothing is lost for questions that depend only on what the summary keeps.
    For the others the loss is a count of contexts that can no longer be told apart, not a
    small error (**proved**, by counting).
  - **Verdict:** limits.
  - **Read:** [Putting less in](../../connection-to-transformers/putting-less-in/README.md), [putting less in, and carrying a state](../../connection-to-transformers/long-context-state/README.md)

