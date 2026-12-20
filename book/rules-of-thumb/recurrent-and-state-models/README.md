# Rules of thumb for recurrent and state models

> Rules for a model that carries a state forward instead of looking back at every input: forget gates and summaries. Read [the general checklist](../the-checklist/README.md) first: its rules hold for every
> network, and it says how to read a rule (Practice, Model, Verdict, Read) and what the labels
> proved, measured, argued and recollected mean. The rules of the other kinds of model are listed on
> [the same page](../the-checklist/README.md#the-rules-by-kind-of-model).

## Transformers, long context and prompts

- [ ] **X9. To remember over `n` steps in a state, keep the forget gate within about `1 / n` of one.**
  - **Practice:** chrono initialisation; forget-gate bias set high.
  - **Model:** a gate that keeps a share per step leaves that share to the power `n` after
    `n` steps, so to keep 0.37 of a memory the gate must be within about `1 / n` of one
    (**proved** for one gate). That chrono initialisation matches this scale is **argued**.
  - **Verdict:** agrees.
  - **Read:** [58. A state instead of a context](../../connection-to-transformers/a-state-instead-of-a-context/README.md), [putting less in, and carrying a state](../../connection-to-transformers/long-context-state/README.md)
- [ ] **X10. A summary is safe only for the questions it keeps the answer to.**
  - **Practice:** summarise or compact a long context.
  - **Model:** nothing is lost for questions that depend only on what the summary keeps.
    For the others the loss is a count of contexts that can no longer be told apart, not a
    small error (**proved**, by counting).
  - **Verdict:** limits.
  - **Read:** [57. Putting less in](../../connection-to-transformers/putting-less-in/README.md), [putting less in, and carrying a state](../../connection-to-transformers/long-context-state/README.md)

