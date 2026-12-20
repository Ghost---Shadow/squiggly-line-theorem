# Rules of thumb for convolutional networks

> Rules for a network built from convolutions: local patterns, strides, upsampling, and what a local layer cannot do. Read [the general checklist](../the-checklist/README.md) first: its rules hold for every
> network, and it says how to read a rule (Practice, Model, Verdict, Read) and what the labels
> proved, measured, argued and recollected mean. The rules of the other kinds of model are listed on
> [the same page](../the-checklist/README.md#the-rules-by-kind-of-model).

## Architecture and initialisation

- [ ] **A7. Use convolution for local patterns, and count what each stride costs.**
  - **Practice:** convolutional networks; downsample, then upsample.
  - **Model:** the slope a convolution can add is bounded by a few numbers that do not grow
    with the length of the signal, and a pattern is made from a window of the input. Each
    stride doubles the slope, and so the frequency, that later layers see (**proved**).
  - **Verdict:** sharpens.
  - **Read:** [33. Convolution](../../fundamentals-convolution/convolution/README.md), [convolution, stride and upsampling](../../fundamentals-convolution/convolution-stride-and-upsampling/README.md)
- [ ] **A10. Do not ask an average to count.**
  - **Practice:** image models draw six fingers.
  - **Model:** between two counts an average gives a value that is neither; telling two close
    images apart sharply takes a large slope; a local layer does not see the whole picture.
    Three separate reasons. **Proved** for the model.
  - **Verdict:** agrees, and says why.
  - **Read:** [41. Counting](../../connection-to-similarity-and-counting/counting/README.md), [the counting note](../../connection-to-similarity-and-counting/counting-six-fingers/README.md)
