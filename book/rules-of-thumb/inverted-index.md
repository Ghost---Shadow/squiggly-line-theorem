<!-- This page is written by `python scripts/rules_of_thumb.py index --write`. Do not edit it by hand.
`python scripts/rules_of_thumb.py index --check` fails when it is out of date. -->

# Inverted index: from each page of the book to its rules of thumb

The [checklist](README.md) goes from a rule to the pages it comes from. This page goes the other
way: every page of the book, in reading order, with the rules collected from it. It answers two
questions. Has every page been read for rules? And has a page changed since it was read?

- **Pages of the book:** 162.
- **Pages a rule comes from:** 141.
- **Pages with no rule, and the reason given:** 21.
- **Rules:** 93.
- **Pages changed since their rules were collected:** 7.

## Pages changed since their rules were collected

Read these again, change the checklist if their rules changed, and then run
`python scripts/rules_of_thumb.py mark-read` on them.

- [When to stop training: what can be said formally](../notes/supporting/training/when-to-stop.md)
- [Stubbornness and steadfastness: two orders, one ellipse](../notes/supporting/new-inputs/stubborn-and-steadfast.md)
- [Looped transformers, as the wind tunnel in a loop](../notes/connections/looped-transformers.md)
- [Test-time compute: three ways to spend more on one question](../notes/connections/test-time-compute.md)
- [Noise on the double descent curve: three readings](../notes/networks/noise-on-double-descent.md)
- [The two sides of the double descent peak](../notes/networks/double-descent-sides.md)
- [Denoising a dataset with double descent](../notes/networks/denoising-with-double-descent.md)

## Page by page

| Page | Rules of thumb collected from it | Read |
|---|---|---|
| [1. Two distances](../01-two-distances.md) | **S7** Do not expect a bigger model to start with a lower loss; **H3** Size the sampling grid for the steepest curve, and report the vertical error beside any distance | current |
| [3. Slope](../03-slope.md) | **D1** Where the target is steep, plan for more data | current |
| [4. Nearness](../04-nearness.md) | **A12** For a shape, learn the distance field and step by its value; **H3** Size the sampling grid for the steepest curve, and report the vertical error beside any distance | current |
| [5. What the loss cannot see](../05-the-blind-loss.md) | **S7** Do not expect a bigger model to start with a lower loss; **A2** Set the last bias to zero before comparing the starting loss across widths | current |
| [6. The theorem for sines](../06-the-sine.md) | **S7** Do not expect a bigger model to start with a lower loss | current |
| [Training can use the nearness, once the phase matches](../notes/theorem/phase-matching.md) | **S7** Do not expect a bigger model to start with a lower loss | current |
| [7. The theorem for any function](../07-any-function.md) | **S7** Do not expect a bigger model to start with a lower loss; **A14** Treat frequency, bump width, stride and temperature as one dial | current |
| [The squiggly line theorem, without the sines](../notes/theorem/general-theorem.md) | **S7** Do not expect a bigger model to start with a lower loss | current |
| [8. Folds](../08-folds.md) | **S9** Count the squiggles the target needs before choosing depth or width | current |
| [Resolution of the Squiggly Line Conjecture](../notes/RESOLUTION.md) | **S7** Do not expect a bigger model to start with a lower loss; **H2** Check that a metric measures what its name says | current |
| [Experiment Log — full re-run, 19 September 2026](../notes/EXPERIMENT_LOG.md) | **H1** Write the prediction and the stop rule before the run, and report a failed one as failed; **H3** Size the sampling grid for the steepest curve, and report the vertical error beside any distance | current |
| [9. Travel](../09-travel.md) | **S7** Do not expect a bigger model to start with a lower loss | current |
| [What adding parameters changes, in plain words](../notes/networks/fourier-parameters.md) | **S7** Do not expect a bigger model to start with a lower loss | current |
| [A loss that measures travel](../notes/networks/travel-loss.md) | **S7** Do not expect a bigger model to start with a lower loss | current |
| [10. The kernel](../10-the-kernel.md) | **S1** Keep away from "as many parameters as training points"; **E1** Compare two learners by their kernels before their architectures | current |
| [A chain of Markov chains](../notes/networks/chain-of-markov-chains.md) | **A9** Do not expect an averaging layer to add detail | current |
| [The bridge between the Fourier model and the ReLU wind tunnel](../notes/networks/fourier-and-relu-bridge.md) | **S9** Count the squiggles the target needs before choosing depth or width | current |
| [Tent waves and hinges: the two wave families with ReLUs](../notes/networks/relu-tent-families.md) | **S6** Make the fast features small | current |
| [How many different features a ReLU layer has at the training points](../notes/networks/relu-rank.md) | **S9** Count the squiggles the target needs before choosing depth or width | current |
| [11. The lift](../11-the-lift.md) | **D5** Lift the input when the target is squiggly, and choose the top frequency on purpose | current |
| [Squiggly below, flat above: the kernel trick](../notes/networks/kernel-trick.md) | **D5** Lift the input when the target is squiggly, and choose the top frequency on purpose | current |
| [The Fourier lift: Fourier features, position signals and convolution](../notes/networks/fourier-lift.md) | **D5** Lift the input when the target is squiggly, and choose the top frequency on purpose | current |
| [Radial basis functions: the width of a bump is its slope](../notes/networks/radial-basis.md) | **D5** Lift the input when the target is squiggly, and choose the top frequency on purpose; **A14** Treat frequency, bump width, stride and temperature as one dial | current |
| [Position embeddings](../notes/networks/position-embeddings.md) | **X2** For a pattern that should hold at any place, score the gap between positions | current |
| [12. Layers as polarizers](../12-polarizers.md) | **A3** For depth, use skip connections and normalisation together; **A5** Where units die, use a leaky ReLU | current |
| [Three polarizers, and the photon's squiggly line](../notes/networks/three-polarizers.md) | **A3** For depth, use skip connections and normalisation together | current |
| [The wind tunnel, in plain words](../notes/networks/wind-tunnel-and-polarizers.md) | **A3** For depth, use skip connections and normalisation together | current |
| [13. One factor, again and again](../13-one-factor.md) | **O1** Keep the learning rate times the sharpness below 2; **O10** Expect the coarse pattern first, and do not read a plateau as the end | current |
| [14. Three ways to combine slope](../14-combining-slope.md) | **A3** For depth, use skip connections and normalisation together; **A9** Do not expect an averaging layer to add detail | current |
| [15. Averages](../15-averages.md) | **A9** Do not expect an averaging layer to add detail; **X1** Keep skips and feed-forward layers around attention; **G3** Check a diffusion model for copies of its training set | current |
| [16. New inputs](../16-new-inputs.md) | **S10** If you fit noisy labels exactly, have many spare features | current |
| [Insights: what the proofs have in common](../notes/insights.md) | **A9** Do not expect an averaging layer to add detail; **A14** Treat frequency, bump width, stride and temperature as one dial; **R4** With hard labels, give the loss a floor | current |
| [17. The shortest trip](../17-the-shortest-trip.md) | **O11** Choose the starting weights knowing that training ends at the fit nearest to them | current |
| [The trained path as a path of least action](../notes/supporting/training/least-action.md) | **O11** Choose the starting weights knowing that training ends at the fit nearest to them | current |
| [18. Strong directions first](../18-strong-directions-first.md) | **O10** Expect the coarse pattern first, and do not read a plateau as the end; **T5** Trust one stopping step only when the strong patterns carry the signal | current |
| [Spectral bias: strong directions first](../notes/supporting/training/spectral-bias.md) | **O10** Expect the coarse pattern first, and do not read a plateau as the end | current |
| [19. The largest step](../19-the-largest-step.md) | **O1** Keep the learning rate times the sharpness below 2; **O2** If training is slow, look at how uneven the strengths are; **O3** Warm up, and change things in small steps | current |
| [The edge of stability](../notes/supporting/training/edge-of-stability.md) | **O1** Keep the learning rate times the sharpness below 2 | current |
| [20. Weight decay and early stopping](../20-weight-decay-and-early-stopping.md) | **R1** Use weight decay or early stopping as one tool with two handles; **R2** Set the regulariser between the strength of the signal and of the noise; **T1** Ask two questions apart: has training finished, and should it stop early?; **T4** With noisy labels, do not train to the end unless far past the threshold | current |
| [Weight decay, early stopping and spare parameters are one thing](../notes/supporting/training/weight-decay.md) | **R1** Use weight decay or early stopping as one tool with two handles | current |
| [When to stop training: what can be said formally](../notes/supporting/training/when-to-stop.md) | **T1** Ask two questions apart: has training finished, and should it stop early?; **T2** If the noise level is known, stop when the training residual reaches it; **T3** Otherwise set data aside and stop at its lowest error; **T4** With noisy labels, do not train to the end unless far past the threshold; **T5** Trust one stopping step only when the strong patterns carry the signal | changed since read |
| [21. Dropout, noise and other regularisers](../21-dropout-and-noise.md) | **R3** Count dropout as weight decay; **R5** Read input noise as smoothing, and know its charge; **R6** Read mixup, adversarial training and stochastic depth as charges on slope; **F4** Distil from soft labels | current |
| [Dropout is weight decay](../notes/supporting/training/dropout.md) | **R3** Count dropout as weight decay | current |
| [22. Batches, small steps and budgets](../22-batches-steps-and-budgets.md) | **S3** With data to spare, grow the model and the data together; **O3** Warm up, and change things in small steps; **O4** Double the batch and the learning rate together only while the rate is small | current |
| [Batch size and learning rate](../notes/supporting/training/batch-size.md) | **O4** Double the batch and the learning rate together only while the rate is small | current |
| [Many small steps](../notes/supporting/training/small-steps.md) | **O3** Warm up, and change things in small steps | current |
| [Chinchilla: how to split a compute budget](../notes/supporting/training/compute-budget.md) | **S2** With fixed data, go well past the threshold or stay well under it; **S3** With data to spare, grow the model and the data together | current |
| [23. Adam, AdamW and clipping](../23-adam-and-clipping.md) | **O5** With Adam, use AdamW, not an L2 penalty in the loss; **O6** Expect Adam to fit the weak directions, and the noise in them, sooner; **O7** Clip the gradient where one bad step is costly, and count the cost in steps; **O12** When training inside a subspace, expect a longer trip; **F6** Bound the effect of rounding the weights before you quantise | current |
| [Rules for the step: Adam, clipping, low-rank training and rounding](../notes/supporting/training/step-rules.md) | **O5** With Adam, use AdamW, not an L2 penalty in the loss; **O7** Clip the gradient where one bad step is costly, and count the cost in steps; **O12** When training inside a subspace, expect a longer trip; **F6** Bound the effect of rounding the weights before you quantise | current |
| [24. Symmetry: flat minima and normalisation](../24-symmetry.md) | **A4** At depth, prefer pre-norm; **O8** Do not compare models by sharpness alone; **O9** On weights that feed a normalisation, read weight decay as a step-size control | current |
| [Flat minima: flatter is farther](../notes/supporting/training/flat-minima.md) | **O8** Do not compare models by sharpness alone | current |
| [Symmetries: changes to the weights that leave the line alone](../notes/supporting/training/symmetry.md) | **A4** At depth, prefer pre-norm; **O9** On weights that feed a normalisation, read weight decay as a step-size control | current |
| [25. Classification](../25-classification.md) | **R4** With hard labels, give the loss a floor; **F4** Distil from soft labels | current |
| [Cross-entropy: classification in the same picture](../notes/supporting/training/cross-entropy.md) | **R4** With hard labels, give the loss a floor | current |
| [26. The perceptron, XOR and no free lunch](../26-the-perceptron.md) | **D2** Write down the assumption that makes new inputs predictable; **D3** Expect the examples near the boundary to be the slow ones; **D6** When a flat boundary fails, add one lifted feature or one fold | current |
| [The perceptron, XOR and no free lunch: nearness to a boundary](../notes/supporting/training/perceptron.md) | **D2** Write down the assumption that makes new inputs predictable; **D6** When a flat boundary fails, add one lifted feature or one fold | current |
| [27. Two players: the GAN game](../27-two-players.md) | **G1** In a GAN, hold the critic to slope one; **G2** Expect two players that step together to spiral | current |
| [The GAN game: the best critic, and why the players spiral](../notes/supporting/training/gan-game.md) | **G1** In a GAN, hold the critic to slope one; **G2** Expect two players that step together to spiral | current |
| [28. The slope of a network](../28-the-slope-of-a-network.md) | **A1** Initialise for a gain of one per layer; **A11** Hold the slope down where robustness matters | current |
| [How steep a network can be, and what that slope costs](../notes/supporting/network-shape/network-slope.md) | **A11** Hold the slope down where robustness matters; **E5** Calibrate with a temperature after training | current |
| [29. The distance field](../29-the-distance-field.md) | **A12** For a shape, learn the distance field and step by its value | current |
| [Signed distance functions](../notes/supporting/network-shape/signed-distance.md) | **A12** For a shape, learn the distance field and step by its value | current |
| [30. Signals through depth](../30-signals-through-depth.md) | **A1** Initialise for a gain of one per layer; **A5** Where units die, use a leaky ReLU | current |
| [Vanishing and exploding signals](../notes/supporting/network-shape/vanishing-gradients.md) | **A1** Initialise for a gain of one per layer | current |
| [A gain per step: He initialisation and the Bellman update](../notes/supporting/network-shape/gain.md) | **A1** Initialise for a gain of one per layer | current |
| [31. Skips and normalisation](../31-skips-and-normalisation.md) | **A3** For depth, use skip connections and normalisation together | current |
| [Skip connections and normalisation, as polarizers](../notes/supporting/network-shape/skip-and-norm.md) | **A3** For depth, use skip connections and normalisation together | current |
| [32. Depth against width](../32-depth-against-width.md) | **S9** Count the squiggles the target needs before choosing depth or width | current |
| [Depth separation: what a wide, shallow network cannot do cheaply](../notes/supporting/network-shape/depth-separation.md) | **S9** Count the squiggles the target needs before choosing depth or width | current |
| [Universal approximation, and what it costs](../notes/supporting/network-shape/universal-approximation.md) | **S9** Count the squiggles the target needs before choosing depth or width | current |
| [Squiggles per parameter: steps, ramps, leaky ramps, folds and waves](../notes/connections/squiggles-per-parameter.md) | **S9** Count the squiggles the target needs before choosing depth or width | current |
| [33. Convolution](../33-convolution.md) | **A7** Use convolution for local patterns, and count what each stride costs | current |
| [Convolution, stride and upsampling](../notes/supporting/network-shape/convolution.md) | **A7** Use convolution for local patterns, and count what each stride costs | current |
| [34. Capacity and compression](../34-capacity-and-compression.md) | **S2** With fixed data, go well past the threshold or stay well under it; **S8** Count one parameter for each arbitrary label you must store; **A8** Do not make the layer before the scores narrower than the table you want; **E4** Treat a log-loss below the entropy of the data as a bug | current |
| [Storage capacity: what a network can memorise](../notes/supporting/network-shape/capacity.md) | **S8** Count one parameter for each arbitrary label you must store | current |
| [The information bottleneck, by counting](../notes/supporting/network-shape/information-bottleneck.md) | **A8** Do not make the layer before the scores narrower than the table you want | current |
| [Compression: folds, code length and travel](../notes/supporting/network-shape/code-length.md) | **E4** Treat a log-loss below the entropy of the data as a bug | current |
| [35. The landscape: connected fits and collapsed classes](../35-the-landscape.md) | **E3** Line the units up before averaging the weights of two networks | current |
| [Mode connectivity: when two fits are joined by a straight line](../notes/supporting/network-shape/mode-connectivity.md) | **E3** Line the units up before averaging the weights of two networks | current |
| [36. Attention](../36-attention.md) | **X1** Keep skips and feed-forward layers around attention | current |
| [Attention: a weighted average, and one step of training](../notes/supporting/network-shape/attention.md) | **X1** Keep skips and feed-forward layers around attention | current |
| [37. Ensembles and the ideal denoiser](../37-ensembles-and-the-denoiser.md) | **E2** Ensemble when the members disagree, and expect only the noise to fall; **G3** Check a diffusion model for copies of its training set | current |
| [Averages: ensembles, weight averaging and the ideal denoiser](../notes/supporting/new-inputs/averaging.md) | **E2** Ensemble when the members disagree, and expect only the noise to fall; **G3** Check a diffusion model for copies of its training set | current |
| [38. Mixing: graphs, noise schedules and guidance](../38-mixing.md) | **D4** With a few wild labels, use absolute error; **A9** Do not expect an averaging layer to add detail; **G4** Use guidance knowing it is the one step that leaves the examples' span | current |
| [Mixing: graph networks, diffusion schedules, augmentation, guidance](../notes/supporting/new-inputs/mixing.md) | **D4** With a few wild labels, use absolute error; **G4** Use guidance knowing it is the one step that leaves the examples' span | current |
| [39. Hard choices and temperature](../39-hard-choices-and-temperature.md) | **E5** Calibrate with a temperature after training; **G5** Use temperature as the one dial between quality and variety; **G6** Do not trust a straight-through gradient to point the right way | current |
| [40. Neighbours](../40-neighbours.md) | **D1** Where the target is steep, plan for more data | current |
| [Nearness in use: neighbours, k-means, contrastive learning](../notes/supporting/new-inputs/neighbours.md) | **D1** Where the target is steep, plan for more data | current |
| [41. Counting](../41-counting.md) | **A10** Do not ask an average to count | current |
| [Counting: why a model can draw six fingers](../notes/supporting/new-inputs/counting.md) | **A10** Do not ask an average to count | current |
| [42. Same kernel, same predictions](../42-same-kernel.md) | **E1** Compare two learners by their kernels before their architectures | current |
| [Same kernel, same predictions](../notes/supporting/new-inputs/same-kernel.md) | **E1** Compare two learners by their kernels before their architectures | current |
| [43. Bias and variance](../43-bias-and-variance.md) | **R2** Set the regulariser between the strength of the signal and of the noise | current |
| [Bias and variance, and what the dial is](../notes/supporting/new-inputs/bias-variance.md) | **R2** Set the regulariser between the strength of the signal and of the noise | current |
| [44. Benign overfitting](../44-benign-overfitting.md) | **S10** If you fit noisy labels exactly, have many spare features | current |
| [Benign overfitting: fitting the noise without paying for it](../notes/supporting/new-inputs/benign-overfitting.md) | **S10** If you fit noisy labels exactly, have many spare features | current |
| [45. Pruning and forgetting](../45-pruning-and-forgetting.md) | **F1** Fine-tune gently; **F2** To see what later training can disturb least, sort by strength; **F3** Prune the weights that carry no strength in the directions the labels use | current |
| [Catastrophic forgetting: what a new task costs an old one](../notes/supporting/new-inputs/forgetting.md) | **F1** Fine-tune gently | current |
| [Stubbornness and steadfastness: two orders, one ellipse](../notes/supporting/new-inputs/stubborn-and-steadfast.md) | **F2** To see what later training can disturb least, sort by strength | changed since read |
| [Lottery tickets: what pruning costs](../notes/supporting/new-inputs/lottery-ticket.md) | **F3** Prune the weights that carry no strength in the directions the labels use | current |
| [46. The dimpled manifold](../46-the-dimpled-manifold.md) | **A11** Hold the slope down where robustness matters | current |
| [The dimpled manifold, in the squiggly line picture](../notes/supporting/new-inputs/dimpled-manifold.md) | **A11** Hold the slope down where robustness matters | current |
| [Literature Survey: Squiggly Line Conjecture](../notes/literature-survey.md) | **H4** Check a recalled name or number against its source | current |
| [49. Parity is a zigzag](../49-parity-is-a-zigzag.md) | **S9** Count the squiggles the target needs before choosing depth or width | current |
| [The squiggly line and P versus NP](../notes/connections/p-versus-np.md) | **S9** Count the squiggles the target needs before choosing depth or width | current |
| [Amplification and distillation](../notes/connections/amplification.md) | **F5** Distil many steps into one only when each step shrinks distances | current |
| [Looped transformers, as the wind tunnel in a loop](../notes/connections/looped-transformers.md) | **A13** Loop a layer only when the work is one step repeated; **Q3** For a harder question, add loops or steps, not samples | changed since read |
| [Test-time compute: three ways to spend more on one question](../notes/connections/test-time-compute.md) | **E2** Ensemble when the members disagree, and expect only the noise to fall; **Q1** Vote only when one sample is right more than half the time; **Q2** With an exact checker, retry; **Q3** For a harder question, add loops or steps, not samples | changed since read |
| [50. The egg carton](../50-the-egg-carton.md) | **S7** Do not expect a bigger model to start with a lower loss | current |
| [The egg carton: the squiggly line theorem for a surface](../notes/connections/egg-carton.md) | **S7** Do not expect a bigger model to start with a lower loss | current |
| [The egg carton with no dominant term: closer, in distribution](../notes/connections/hyper-egg-carton-reach.md) | **S7** Do not expect a bigger model to start with a lower loss | current |
| [51. Sums of waves and fractal curves](../51-the-wave-series.md) | **S6** Make the fast features small | current |
| [How steep is a sum of waves? Fourier series and fractals, step 1 and 2](../notes/connections/fourier-series.md) | **S6** Make the fast features small | current |
| [Is a Fourier series a fractal?](../notes/connections/fourier-fractal.md) | **S6** Make the fast features small | current |
| [52. Heat: smoothing as a way to be less steep](../52-heat.md) | **R5** Read input noise as smoothing, and know its charge | current |
| [Heat and the squiggly line](../notes/connections/heat-equation.md) | **R5** Read input noise as smoothing, and know its charge | current |
| [53. Gated layers: SwiGLU, products and squiggles](../53-gated-layers.md) | **A6** Where the target needs products, use a gated layer | current |
| [SwiGLU: a gate that multiplies, and a smooth ReLU as the gate](../notes/connections/swiglu.md) | **A6** Where the target needs products, use a gated layer | current |
| [SwiGLU against ReLU: what a product costs, and where the trade turns](../notes/connections/swiglu-trade.md) | **A6** Where the target needs products, use a gated layer | current |
| [54. Positions that carry over](../54-positions-that-carry-over.md) | **X2** For a pattern that should hold at any place, score the gap between positions; **X3** To go past the trained length, stretch only the slow position clocks | current |
| [Long context: stretched positions, slow clocks, and attention as random waves](../notes/connections/long-context-positions.md) | **X3** To go past the trained length, stretch only the slow position clocks | current |
| [55. Attending to less: long context, part 2](../55-attending-to-less.md) | **X4** Before using sparse attention, count its reach in layers; **X5** Before dropping tokens or passages, read off what it costs | current |
| [Long context: five more bounds](../notes/connections/long-context-bounds.md) | **X2** For a pattern that should hold at any place, score the gap between positions; **X4** Before using sparse attention, count its reach in layers; **X8** Repeat an instruction once or twice, not ten times | current |
| [56. Keeping what was computed](../56-keeping-what-was-computed.md) | **X6** Use the key-value cache freely; its price is memory; **X7** Merge stored tokens that have the same value, and add the log of the count | current |
| [Long context: the dropped share and the key-value cache](../notes/connections/long-context.md) | **X5** Before dropping tokens or passages, read off what it costs; **X6** Use the key-value cache freely; its price is memory | current |
| [57. Putting less in](../57-putting-less-in.md) | **X5** Before dropping tokens or passages, read off what it costs; **X10** A summary is safe only for the questions it keeps the answer to | current |
| [Long context: putting less in, and carrying a state](../notes/connections/long-context-state.md) | **X7** Merge stored tokens that have the same value, and add the log of the count; **X9** To remember over `n` steps in a state, keep the forget gate within about `1 / n` of one; **X10** A summary is safe only for the questions it keeps the answer to | current |
| [58. A state instead of a context](../58-a-state-instead-of-a-context.md) | **X9** To remember over `n` steps in a state, keep the forget gate within about `1 / n` of one | current |
| [59. The prompt: saying it again, and working in steps](../59-the-prompt.md) | **X8** Repeat an instruction once or twice, not ten times | current |
| [Long context: the recalled names checked against their sources](../notes/connections/long-context-sources.md) | **H4** Check a recalled name or number against its source | current |
| [60. The egg carton transformer](../60-the-egg-carton-transformer.md) | **X2** For a pattern that should hold at any place, score the gap between positions | current |
| [The egg carton transformer](../notes/connections/egg-carton-transformer.md) | **X2** For a pattern that should hold at any place, score the gap between positions | current |
| [The position-score transformer](../notes/connections/position-score-transformer.md) | **X2** For a pattern that should hold at any place, score the gap between positions | current |
| [A continuous Q, K and V: thinning the keys](../notes/connections/thinned-keys.md) | **X7** Merge stored tokens that have the same value, and add the log of the count | current |
| [An audit of the connections](../notes/connections/README.md) | **H5** Say what kind of connection a claim is | current |
| [61. Double descent](../61-double-descent.md) | **S1** Keep away from "as many parameters as training points"; **S4** Choose the side of the peak by how noisy the labels are; **S5** Under the peak, the best model is well short of the peak; **N1** Read a high peak as noise times an amplification, not as a broken model | current |
| [Double descent, as the travel peak](../notes/networks/double-descent.md) | **S1** Keep away from "as many parameters as training points"; **S2** With fixed data, go well past the threshold or stay well under it; **S6** Make the fast features small | current |
| [Noise on the double descent curve: three readings](../notes/networks/noise-on-double-descent.md) | **N1** Read a high peak as noise times an amplification, not as a broken model | changed since read |
| [The two sides of the double descent peak](../notes/networks/double-descent-sides.md) | **S4** Choose the side of the peak by how noisy the labels are; **S5** Under the peak, the best model is well short of the peak | changed since read |
| [Double descent for the egg carton](../notes/connections/double-descent-egg-carton.md) | **S6** Make the fast features small; **H1** Write the prediction and the stop rule before the run, and report a failed one as failed | current |
| [Denoising a dataset with double descent](../notes/networks/denoising-with-double-descent.md) | **N2** Look for wrong labels with a small model and a large one, never one at the threshold; **N3** Recheck a flagged label. Do not delete the point; **N4** Judge a sample by where its pull lands; **N5** Do not expect distillation to clean the labels | changed since read |

## Pages with no rule of thumb

A page is here on purpose, with the reason. A page with neither a rule nor a reason fails the check.

| Page | Why no rule comes from it | Read |
|---|---|---|
| [The Squiggly Line Theorem: A Guided Tour of the Proofs](../README.md) | the contents page of the book | current |
| [Preface](../00-preface.md) | the preface: what the book is and how it was made | current |
| [Preliminaries: the words, with pictures](../preliminaries.md) | definitions and notation only; the rules that use them cite the chapters | current |
| [2. How to read a proof here](../02-reading-a-proof.md) | how to read a Lean proof; nothing about training | current |
| [Which theorems need no axiom](../notes/lean-axioms.md) | a count of the axioms the proofs use | current |
| [A trained plate between two polarizers](../notes/networks/polarizer-classifier.md) | an optical device, not a training run; its predictions and failures are reported on the page | current |
| [Squeezed rubber discs as plates you can set by hand](../notes/networks/rubber-discs.md) | notes on a video about photoelastic discs; every statement is recalled | current |
| [A plate of squeezed rubber discs: how one disc works](../notes/networks/rubber-disc-plate.md) | the optics of one rubber disc | current |
| [Rubber discs packed in a frame: the pressure comes from the walls](../notes/networks/packed-discs.md) | optical hardware: which settings a plate of packed discs has | current |
| [Neural collapse: why the classes end up on a simplex](../notes/supporting/network-shape/neural-collapse.md) | explains an observation (classes end on a centred simplex); it gives nothing to do | current |
| [47. What is not here](../47-what-is-not-here.md) | a list of what the book does not cover | current |
| [Supporting proofs](../notes/supporting-proofs.md) | a list of the proofs by topic and by paper | current |
| [Wishlist and open problems](../notes/wishlist.md) | a list of what is not proved yet | current |
| [48. The waves of the primes](../48-the-waves-of-the-primes.md) | number theory; no statement about training | current |
| [The squiggly line and the Riemann zeta function](../notes/connections/riemann-hypothesis.md) | number theory; no statement about training | current |
| [Glossary](../glossary.md) | the glossary | current |
| [Theorem index](../notes/theorem-index.md) | written by a script from the Lean sources | not followed |
| [References](../references.md) | the list of references | current |
| [How to cite this book](../how-to-cite.md) | how to cite the book | current |
| [License](../license.md) | the licence | current |
| [Notes (early access)](../notes/README.md) | written by a script: the list of the notes | not followed |

## Run it yourself

```bash
python scripts/rules_of_thumb.py index --check   # is this page up to date, and is every page covered?
python scripts/rules_of_thumb.py stale           # which pages changed since they were read?
```
