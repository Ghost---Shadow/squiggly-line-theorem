# Rules of thumb for generative and shape models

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
  - **Verdict:** agrees, with the factor.
  - **Read:** [29. The distance field](../../connection-to-the-shape-of-a-network/the-distance-field/README.md), [signed distance functions](../../connection-to-the-shape-of-a-network/signed-distance/README.md), [4. Nearness](../../the-squiggly-line-theorem/nearness/README.md)

## Generative models and sampling

- [ ] **G1. In a GAN, hold the critic to slope one.**
  - **Practice:** Wasserstein critics, gradient penalties, spectral normalisation.
  - **Model:** where real and made data do not overlap, the critic's loss asks it to be
    steeper for ever. A critic of slope one reports at most the distance between a real
    sample and a made one. **Proved.**
  - **Verdict:** agrees.
  - **Read:** [27. Two players](../../connection-to-regularisation-losses-and-games/two-players/README.md), [the GAN game](../../connection-to-regularisation-losses-and-games/gan-game/README.md)
- [ ] **G2. Expect two players that step together to spiral.**
  - **Practice:** GAN training oscillates.
  - **Model:** in the simplest game, two players stepping together move away from rest by
    the factor `1 + learning_rate²` per step. A smaller rate slows it and does not stop it.
    **Proved.**
  - **Verdict:** agrees.
  - **Read:** [27. Two players](../../connection-to-regularisation-losses-and-games/two-players/README.md), [the GAN game](../../connection-to-regularisation-losses-and-games/gan-game/README.md)
- [ ] **G3. Check a diffusion model for copies of its training set.**
  - **Practice:** memorisation in diffusion models.
  - **Model:** the ideal denoiser is a weighted average of the training examples, and at low
    noise it returns copies (**proved**, given Bayes' rule). A model that reached its target
    would only blend what it saw. Why real models do not is open.
  - **Verdict:** agrees.
  - **Read:** [37. Ensembles and the ideal denoiser](../../connection-to-ensembles-and-diffusion/ensembles-and-the-denoiser/README.md), [15. Averages](../../a-map/averages/README.md), [averages](../../connection-to-ensembles-and-diffusion/averaging/README.md)
- [ ] **G4. Use guidance knowing it is the one step that leaves the examples' span.**
  - **Practice:** classifier-free guidance with a scale above one.
  - **Model:** every averaging step stays among its inputs. Guidance extrapolates, so it can
    push past them. **Proved.**
  - **Verdict:** agrees.
  - **Read:** [38. Mixing](../../connection-to-ensembles-and-diffusion/mixing/README.md), [the mixing note](../../connection-to-ensembles-and-diffusion/mixing-graphs-diffusion-augmentation/README.md)
- [ ] **G5. Use temperature as the one dial between quality and variety.**
  - **Practice:** lower the temperature for safer samples.
  - **Model:** the colder the sampler, the steeper its scores and the closer to a hard
    choice; the order of the choices never changes. **Proved.**
  - **Verdict:** agrees.
  - **Read:** [39. Hard choices and temperature](../../connection-to-similarity-and-counting/hard-choices-and-temperature/README.md)
- [ ] **G6. Do not trust a straight-through gradient to point the right way.**
  - **Practice:** straight-through estimators and Gumbel-softmax for discrete choices.
  - **Model:** the trick keeps the value of a step and borrows the slope of a line. The
    proofs say that and no more. A cold softmax is within a stated bound of the hard choice.
    **Proved.**
  - **Verdict:** limits.
  - **Read:** [39. Hard choices and temperature](../../connection-to-similarity-and-counting/hard-choices-and-temperature/README.md)

