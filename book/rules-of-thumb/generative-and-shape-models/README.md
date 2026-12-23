# Rules of thumb for generative and shape models

> **Why it matters.** Models that make samples or learn shapes fail in their own ways.
>
> **Where it fits.** Rules for one kind of model, read after [Rules of thumb for any
> network](../general-rules/README.md).

> Rules for GANs, diffusion models, sampling, and models that learn a shape as a distance field. Read [the general checklist](../the-checklist/README.md) first: its rules hold for every
> network, and it says how to read a rule (Practice, Model, Verdict, Read) and what the labels
> proved, measured, argued and recollected mean. The rules of the other kinds of model are listed on
> [the same page](../the-checklist/README.md#the-rules-by-kind-of-model).

## Architecture and initialisation

- [ ] **A12. For a shape, learn the distance field and step by its value.**
  - **Practice:** signed distance functions and sphere tracing.
  - **Model:** the distance field of any curve has slope at most one, however squiggly the
    curve. The safe step is as long as the field. When only the height above the curve is
    known, dividing it by `√(1 + slope_limit²)` is safe. **Proved.**
    Do not step a learned field by its full value: rays still passed through on 40% of
    crossings. Subtract an error margin and keep rays where it was measured (safe where the bound
    holds, **proved**; then none passed through, **measured**, one seed).
  - **Verdict:** agrees, with the factor.
  - **Read:** [The distance field](../../connection-to-the-shape-of-a-network/the-distance-field/README.md), [signed distance functions](../../connection-to-the-shape-of-a-network/signed-distance/README.md), [Nearness](../../the-squiggly-line-theorem/nearness/README.md)

## Generative models and sampling

- [ ] **G1. In a GAN, hold the critic to slope one.**
  - **Practice:** Wasserstein critics, gradient penalties, spectral normalisation.
  - **Model:** where real and made data do not overlap, the critic's loss asks it to be
    steeper for ever. A critic of slope one reports at most the distance between a real
    sample and a made one. **Proved.**
    Where the data separates, the critic's scores have no best value (**proved**), so do not
    train it to convergence.
  - **Verdict:** agrees.
  - **Read:** [Two players](../../connection-to-regularisation-losses-and-games/two-players/README.md), [the GAN game](../../connection-to-regularisation-losses-and-games/gan-game/README.md)
- [ ] **G2. Expect two players that step together to spiral.**
  - **Practice:** GAN training oscillates.
  - **Model:** in the simplest game, two players stepping together move away from rest by
    the factor `1 + learning_rate²` per step. A smaller rate slows it and does not stop it.
    **Proved.**
    Taking turns keeps the players at a bounded distance below rate 2 and does not settle
    them; extragradient at a rate below one settles; two different rates alone still spiral
    (**proved** for `x × y`). A penalty on the critic's slope above the maker's rate settled it,
    and clipping alone did not (**argued**, **measured**).
    Optimism (step with twice the new slope minus the old) settles when `3 × rate² < 1`, and
    with a penalty on the critic the players converge exactly when the maker's rate is below
    the penalty and `critic rate × (2 × penalty − maker rate) < 4` (**proved** for `x × y`).
  - **Verdict:** agrees.
  - **Read:** [Two players](../../connection-to-regularisation-losses-and-games/two-players/README.md), [the GAN game](../../connection-to-regularisation-losses-and-games/gan-game/README.md)
- [ ] **G3. Check a diffusion model for copies of its training set.**
  - **Practice:** memorisation in diffusion models.
  - **Model:** the ideal denoiser is a weighted average of the training examples, and at low
    noise it returns copies (**proved**, given Bayes' rule). A model that reached its target
    would only blend what it saw. To reach it between two training points a model needs the
    slope `(half_gap / noise)²`, and a model with a lower slope limit misses it by half the
    shortfall (**proved**). One small network stayed far under that slope, and 40% of its
    samples were within 0.05 of a training point where all of the ideal denoiser's were
    (**measured**, one seed). A small data set closes the gap (**recollected**).
    More training steps on 8 points did not reliably make a network copy: with three times
    the steps one of three seeds reached 91% of samples within 0.05 of a training point
    (**measured**, the prediction of copying **failed**). Do not use the step count alone to
    judge the risk.
  - **Verdict:** agrees.
  - **Read:** [Ensembles and the ideal denoiser](../../connection-to-ensembles-and-diffusion/ensembles-and-the-denoiser/README.md), [Averages](../../a-map/averages/README.md), [averages](../../connection-to-ensembles-and-diffusion/averaging/README.md), [a denoiser that runs heat backwards](../../connection-to-heat-and-smoothing/a-denoiser-that-runs-heat-backwards/README.md)
- [ ] **G4. Read the guidance scale as a multiplier, and measure where the samples go.**
  - **Practice:** classifier-free guidance with a scale above one.
  - **Model:** one guided prediction moves `1 + w` times as far as the prompt does and, for
    `w > 0`, lies off the stretch between the two predictions (**proved**). Over a whole run
    this did not decide whether samples leave the region of the examples: two predictions that
    they would **failed**, and it depended on the denoiser (**measured**). Measure what you care
    about, such as the distance to the other class, at several `w`.
  - **Verdict:** limits.
  - **Read:** [Mixing](../../connection-to-ensembles-and-diffusion/mixing/README.md), [the mixing note](../../connection-to-ensembles-and-diffusion/mixing-graphs-diffusion-augmentation/README.md)
- [ ] **G5. Use temperature as the one dial between quality and variety.**
  - **Practice:** lower the temperature for safer samples.
  - **Model:** the colder the sampler, the steeper its scores and the closer to a hard
    choice; the order of the choices never changes. **Proved.**
  - **Verdict:** agrees.
  - **Read:** [Hard choices and temperature](../../connection-to-similarity-and-counting/hard-choices-and-temperature/README.md)
- [ ] **G6. Do not trust a straight-through gradient to point the right way.**
  - **Practice:** straight-through estimators and Gumbel-softmax for discrete choices.
  - **Model:** the trick keeps the value of a step and borrows the slope of a line. The
    proofs say that and no more. A cold softmax is within a stated bound of the hard choice.
    **Proved.**
  - **Verdict:** limits.
  - **Read:** [Hard choices and temperature](../../connection-to-similarity-and-counting/hard-choices-and-temperature/README.md)
- [ ] **G7. Compare a denoising loss with its floor, one noise level at a time.**
  - **Practice:** the loss of a diffusion model is reported as one number, and it stops falling early.
  - **Model:** at each noise level the least possible error is the average spread of the
    training points around the ideal output, which is the noise squared times the average
    slope of the ideal denoiser (**proved** on the line). For two points it is 0.45 at a
    noise of one half gap and 0.94 at four half gaps, and a trained network sat on it
    (**measured**, one seed). At low noise the floor is near zero and so is the charge for
    a wrong shape: a network with a slope of 3.8 where the ideal slope is 100 paid 0.0002
    (**measured**). So a low loss at low noise does not show that the shape is right.
  - **Verdict:** adds a rule.
  - **Read:** [a denoiser that runs heat backwards](../../connection-to-heat-and-smoothing/a-denoiser-that-runs-heat-backwards/README.md)
- [ ] **G8. Set the noise levels against the gaps in the data, and rescale both together.**
  - **Practice:** noise schedules are tuned for each data set and each resolution.
  - **Model:** scaling the training points, the input and the noise level by one number
    scales the ideal denoiser by that number, so only the gap over the noise counts. For
    two training points, lowering the noise by a factor squeezes the denoiser by the factor
    squared, and the smallest change of the input that changes its answer is divided by
    the same number. **Proved.**
    Compute the share of signal left at the last step, the product of `1 − β`, again whenever
    the number of steps changes (**proved** for a constant rate; with the same end rates 1 000
    steps left `4e-5` and 100 left 0.36, from the formula).
  - **Verdict:** agrees, with the factor.
  - **Read:** [a denoiser that runs heat backwards](../../connection-to-heat-and-smoothing/a-denoiser-that-runs-heat-backwards/README.md), [the mixing note](../../connection-to-ensembles-and-diffusion/mixing-graphs-diffusion-augmentation/README.md)
- [ ] **G9. Do not sharpen a blurred signal without a limit on its detail.**
  - **Practice:** deconvolution is regularised (Wiener filter, Tikhonov), and a restored image is not treated as a measurement.
  - **Model:** heat fades a wave of frequency `k` by `exp(−k² × time)`, so undoing it
    multiplies an error at that frequency by `exp(k² × time)`: an error of 0.001 at the
    frequency 10 becomes 22 after undoing a heat time of 0.1. Two curves within any
    tolerance after heat can be any distance apart before it. **Proved.** Detail that a
    model adds to a blurred input is an average over its training set (**proved** for the
    ideal denoiser), so it comes from the training data and not from the input.
  - **Verdict:** agrees.
  - **Read:** [a denoiser that runs heat backwards](../../connection-to-heat-and-smoothing/a-denoiser-that-runs-heat-backwards/README.md), [smoothing](../../connection-to-heat-and-smoothing/heat/README.md)
- [ ] **G10. Set a denoiser's learning rate by its noisiest level, or scale every level to the same sharpness.**
  - **Practice:** the loss of a diffusion model is weighted by the noise level and the output of the network is scaled, and training without that is unstable at high noise.
  - **Model:** a denoiser with one gain in each direction of the data has the sharpness
    `2 × (spread + noise²)`, and gradient descent on it converges exactly when
    `learning_rate × sharpness < 2`. Noise also brings the clocks of the directions
    nearer: the ratio of two sharpnesses is `(strong + noise²) / (weak + noise²)`, below
    `strong / weak`. **Proved**, for the linear denoiser. A small network reached 10% above
    its floor in 20 steps at the noises 0.5 to 2 and in 60 at the noise 0.25
    (**measured**, one seed).
  - **Verdict:** agrees, with the formula.
  - **Read:** [a denoiser that runs heat backwards](../../connection-to-heat-and-smoothing/a-denoiser-that-runs-heat-backwards/README.md)
- [ ] **G11. Weight the skip of a denoiser by `spread / (spread + noise²)`, and tell it the noise level.**
  - **Practice:** a diffusion network predicts the noise at low noise levels and the clean point at high ones, later designs blend the two with a weight that depends on the noise level, and the noise level is an input.
  - **Model:** from a start at zero the linear part travels `noise² / (spread + noise²)`
    with a plain skip and `spread / (spread + noise²)` without one, so a plain skip is
    the shorter trip exactly when `noise² < spread`. The weight `spread / (spread +
    noise²)` is the best gain, so with it the trip is zero at every level. One gain for
    two noise levels is the best gain of neither, and moving it costs the other level
    `(spread + noise²) × move²`. **Proved**, for the linear denoiser. In a small network
    a plain skip won at the noise 0.1 and lost at the noise 3 (**measured**, one seed).
  - **Verdict:** agrees, with the formula.
  - **Read:** [a denoiser that runs heat backwards](../../connection-to-heat-and-smoothing/a-denoiser-that-runs-heat-backwards/README.md)
- [ ] **G12. Draw fresh noise at every step, and do not tune weight decay in place of noise.**
  - **Practice:** noise is drawn anew for every batch, and diffusion models trained on few examples overfit.
  - **Model:** with the loss averaged over the noise, `noise²` is added to every spread
    before anything is divided by it, so a gain fitted on a small sample costs at most
    `(sample_spread − spread)² / (spread + noise²)` extra. **Proved**, for the linear
    denoiser. In 40 dimensions a linear denoiser fitted to one stored noisy copy of each
    point had a test loss at 40 points that was 225 times its loss at 200, and with
    fresh noise there was no peak (**measured**). For the linear denoiser weight decay
    is exactly more noise (**proved**), but in a small tanh network it did not act like
    more noise (the prediction **failed**, one seed).
    With the decay on the last layer only, five seeds, the matched noise moved by 3% and the
    predicted 20% **failed**. In 16 dimensions three ReLU layers had half the excess loss of
    one, and layer normalisation lowered it to between 0.50 and 0.88 of that (three seeds,
    **measured**).
  - **Verdict:** agrees, and limits the trade of weight decay for noise.
  - **Read:** [a denoiser that runs heat backwards](../../connection-to-heat-and-smoothing/a-denoiser-that-runs-heat-backwards/README.md)

