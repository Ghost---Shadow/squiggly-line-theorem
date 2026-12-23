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
    For a signal on real positions, `k` strides are a squeeze by `2^k`: the signal passes
    within `reach / 2^k` of every data point and a warp of that size fits any target
    (**proved**). On sampled positions no theorem here covers it, and the samples left
    after a stride are twice as far apart: **measured** with 1024 samples to a period, the
    bound held up to 3 strides and broke from 4 on, with 64 samples to a period left (one
    signal, one seed). So the nearness a stride buys ends well before the samples run out.
  - **Verdict:** sharpens.
  - **Read:** [33. Convolution](../../fundamentals-convolution/convolution/README.md), [convolution, stride and upsampling](../../fundamentals-convolution/convolution-stride-and-upsampling/README.md)
- [ ] **A10. Do not ask an average to count.**
  - **Practice:** image models draw six fingers.
  - **Model:** between two counts an average gives a value that is neither; telling two close
    images apart sharply takes a large slope; a local layer does not see the whole picture.
    Three separate reasons. **Proved** for the model.
  - **Verdict:** agrees, and says why.
  - **Read:** [41. Counting](../../connection-to-similarity-and-counting/counting/README.md), [the counting note](../../connection-to-similarity-and-counting/counting-six-fingers/README.md)
