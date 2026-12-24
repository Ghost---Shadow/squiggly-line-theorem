# Rules of thumb for convolutional networks

> **Why it matters.** A convolution has its own limits, and the advice for it differs from the general
> one.
>
> **Where it fits.** Rules for one kind of model, read after [Rules of thumb for any
> network](../general-rules/README.md).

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
    `L` layers of width `n` see `L × (n − 1) + 1` inputs (**proved** for one linear kernel
    repeated); if the label needs inputs farther apart, no weights can use them. The blur `[1, 2,
    1] / 4` before a stride keeps `cos²(π f)` of a wave of `f` cycles per sample (**proved**). A
    stride of two passes every even shift exactly (**proved**) and not an odd one: where a
    kernel's weights at even and at odd offsets have different sums, one signal shifted by
    one has no matching output shift (**proved**; how large the change is elsewhere is
    **measured**). A wave of `f` cycles per sample below one half comes out of a stride as
    the wave of `|2f − round(2f)|` cycles (**proved**; aliasing). So test with odd shifts, and carry fine detail round a bottleneck with a skip
    (**measured**).
    On sampled signals a stride helps the upper bound only until the sampling error
    dominates (**proved** upper bound, **measured** turn).
  - **Verdict:** sharpens.
  - **Read:** [Convolution](../../fundamentals-convolution/convolution/README.md), [convolution, stride and upsampling](../../fundamentals-convolution/convolution-stride-and-upsampling/README.md)
- [ ] **A10. Do not ask an average to count.**
  - **Practice:** image models draw six fingers.
  - **Model:** between two counts an average gives a value that is neither; telling two close
    images apart sharply takes a large slope; a local layer does not see the whole picture.
    Three separate reasons. **Proved** for the model.
    An exact ideal denoiser drew only whole counts, so a small network's miscounts were its
    own errors (**measured**, **argued**). Count samples with a separate counter rather than by
    eye, and do not turn guidance up to fix a count: it raised blur, not accuracy (**measured**,
    one toy network, one seed).
    In the ideal denoiser a rare count is pulled below half way exactly above the noise `gap
    / √(2 ln(common / rare))` (**proved**): a rare count needs a low noise level.
  - **Verdict:** agrees, and says why.
  - **Read:** [Counting](../../connection-to-similarity-and-counting/counting/README.md), [the counting note](../../connection-to-similarity-and-counting/counting-six-fingers/README.md)
- [ ] **A17. Count the window of a convolution stack before you train it.**
  - **Practice:** receptive-field arithmetic; dilated convolutions for long range.
  - **Model:** an output of a stack of convolutions, with any function applied position by
    position between them, depends only on the inputs within the sum of the radii of the
    layers: nothing farther away can change it (**proved**; the standard name of the window is the receptive field). A dilation multiplies the radius of
    its layer. In positions, `window = 1 + sum of (kernel − 1) × dilation × jump`, the jump of a
    layer being the product of the strides before it (**proved**, strides and pooling included). If
    the window is smaller than what one output must see, no training can make up for it: add
    layers, a dilation or a stride. Leave a margin: the gradient of an output gathers near the
    centre of its window, 89.5 percent of it within half the window of a 10-layer stack
    (**measured**; the guess of at least 90 **failed** narrowly; the standard name is the
    effective receptive field, **recollected**).
    **Do not apply the rule when a layer after the convolutions reads every position** (a
    fully connected layer, attention): no output is then blind to any input. In a trial on
    the MNIST `Net` of `pytorch/examples`, which ends in such a layer, adding the 12 layers
    the rule asked for took the test error from 1.0 to 1.3 percent to 88.7 percent, chance
    (three seeds, **measured**). A window that is wide enough is also not enough: on a
    key-value look-up a plain stack of convolutions reached 15.8 percent, one with attention
    from channel groups 47.4 at its last step, and a transformer 99.2 (one seed, **measured**; the jumps to 47.4 and 99.2 both came at the last of 25
    evaluations, so the two numbers and the size of the gap are unsettled). Over three seeds cut short by time, the
    plain stack stayed below 18 percent and the attention one was above 95 from step 100; the
    transformer's 99.2 was not tested again (**measured**). So the look-up verdicts are
    still not settled: the gap held at steps 300 to 600 (83 to 85 points), the prediction that
    the transformer would reach 90 percent within the run on two seeds **failed** (none did),
    and whether the fall at the last step repeats was not tested. More channels do not widen the window, and at a fixed kernel width no
    single layer, with any number of channels, computes what two or more layers do
    (**proved**).
  - **Verdict:** agrees.
  - **Read:** [real architectures](../../connection-to-the-shape-of-a-network/real-architectures/README.md), [the trials](../fixing-a-repository/README.md), [convolution](../../fundamentals-convolution/convolution/README.md), [a network with a slope budget](../../connection-to-the-shape-of-a-network/a-network-with-a-slope-budget/README.md)
