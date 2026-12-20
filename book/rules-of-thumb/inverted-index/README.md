<!-- This page is written by `python scripts/rules_of_thumb.py index --write`. Do not edit it by hand.
`python scripts/rules_of_thumb.py index --check` fails when it is out of date. -->

# Inverted index: from each page of the book to its rules of thumb

The [checklist](../the-checklist/README.md), and the pages of the rules for each kind of model next to it,
go from a rule to the pages it comes from. This page goes the other
way: every page of the book, in reading order, with the rules collected from it. It answers two
questions. Has every page been read for rules? And has a page changed since it was read?

- **Pages of the book:** 149.
- **Pages a rule comes from:** 127.
- **Pages with no rule, and the reason given:** 22.
- **Rules:** 93.
- **Pages changed since their rules were collected:** 0.
- **Page hash:** twelve hex digits of the page's text, recorded in `pages-read.tsv` when its rules were
  collected. A page whose text no longer has that hash is marked "changed since read"; its rules may need to change.

## Pages changed since their rules were collected

None.

## Page by page

| Page | Rules of thumb collected from it | Read | Page hash when read |
|---|---|---|---|
| [The theorem for sines](../../the-squiggly-line-theorem/the-sine/README.md) | **S7** Do not expect a bigger model to start with a lower loss | current | `04f74cca2bca` |
| [Two distances](../../the-squiggly-line-theorem/two-distances/README.md) | **S7** Do not expect a bigger model to start with a lower loss; **H3** Size the sampling grid for the steepest curve, and report the vertical error beside any distance | current | `3d307ed983d3` |
| [Slope](../../the-squiggly-line-theorem/slope/README.md) | **D1** Where the target is steep, plan for more data | current | `c0c55c1dbd81` |
| [Nearness](../../the-squiggly-line-theorem/nearness/README.md) | **H3** Size the sampling grid for the steepest curve, and report the vertical error beside any distance; **A12** For a shape, learn the distance field and step by its value | current | `b8df283bf4ff` |
| [What the loss cannot see](../../the-squiggly-line-theorem/the-blind-loss/README.md) | **S7** Do not expect a bigger model to start with a lower loss; **A2** Set the last bias to zero before comparing the starting loss across widths | current | `2bb352849985` |
| [The theorem for any function](../../the-squiggly-line-theorem/any-function/README.md) | **S7** Do not expect a bigger model to start with a lower loss; **A14** Treat frequency, bump width, stride and temperature as one dial | current | `807df4ea99ba` |
| [The egg carton](../../connection-to-egg-cartons/the-egg-carton/README.md) | **S7** Do not expect a bigger model to start with a lower loss | current | `7b7fdda50719` |
| [The egg carton with no dominant term: closer, in distribution](../../connection-to-egg-cartons/hyper-egg-carton-reach/README.md) | **S7** Do not expect a bigger model to start with a lower loss | current | `e5a9c44df730` |
| [The egg carton transformer](../../connection-to-egg-cartons/the-egg-carton-transformer/README.md) | **X2** For a pattern that should hold at any place, score the gap between positions | current | `30e3e6b8bb1e` |
| [Double descent for the egg carton](../../connection-to-egg-cartons/double-descent-egg-carton/README.md) | **S6** Make the fast features small; **H1** Write the prediction and the stop rule before the run, and report a failed one as failed | current | `23d778bb8aeb` |
| [Folds](../../connection-to-the-wind-tunnel/folds/README.md) | **S9** Count the squiggles the target needs before choosing depth or width | current | `4e348d0c4f27` |
| [The wind tunnel, in plain words](../../connection-to-the-wind-tunnel/wind-tunnel-and-polarizers/README.md) | **A3** For depth, use skip connections and normalisation together | current | `0e490be38622` |
| [The bridge between the Fourier model and the ReLU wind tunnel](../../connection-to-the-wind-tunnel/fourier-and-relu-bridge/README.md) | **S9** Count the squiggles the target needs before choosing depth or width | current | `6711ea2666d6` |
| [Tent waves and hinges: the two wave families with ReLUs](../../connection-to-the-wind-tunnel/relu-tent-families/README.md) | **S6** Make the fast features small | current | `f29f4794f688` |
| [How many different features a ReLU layer has at the training points](../../connection-to-the-wind-tunnel/relu-rank/README.md) | **S9** Count the squiggles the target needs before choosing depth or width | current | `4646e77a08aa` |
| [Double descent](../../connection-to-double-descent/double-descent/README.md) | **S1** Keep away from "as many parameters as training points"; **S4** Choose the side of the peak by how noisy the labels are; **S5** Under the peak, the best model is well short of the peak; **N1** Read a high peak as noise times an amplification, not as a broken model | current | `66fb237da330` |
| [Double descent, as the travel peak](../../connection-to-double-descent/double-descent-as-the-travel-peak/README.md) | **S1** Keep away from "as many parameters as training points"; **S2** With fixed data, go well past the threshold or stay well under it; **S6** Make the fast features small | current | `ead263c8b649` |
| [Noise on the double descent curve: three readings](../../connection-to-double-descent/noise-on-double-descent/README.md) | **N1** Read a high peak as noise times an amplification, not as a broken model | current | `03e6ccddbe5d` |
| [The two sides of the double descent peak](../../connection-to-double-descent/double-descent-sides/README.md) | **S4** Choose the side of the peak by how noisy the labels are; **S5** Under the peak, the best model is well short of the peak | current | `c1be5b35d647` |
| [Denoising a dataset with double descent](../../connection-to-double-descent/denoising-with-double-descent/README.md) | **N2** Look for wrong labels with a small model and a large one, never one at the threshold; **N3** Recheck a flagged label. Do not delete the point; **N4** Judge a sample by where its pull lands; **N5** Do not expect distillation to clean the labels | current | `397f3e569ae2` |
| [Amplification and distillation](../../connection-to-double-descent/amplification/README.md) | **F5** Distil many steps into one only when each step shrinks distances | current | `e41c4b7023f8` |
| [The perceptron, XOR and no free lunch](../../fundamentals-the-perceptron-xor-and-no-free-lunch/the-perceptron/README.md) | **D2** Write down the assumption that makes new inputs predictable; **D3** Expect the examples near the boundary to be the slow ones; **D6** When a flat boundary fails, add one lifted feature or one fold | current | `4ef4cca88797` |
| [The perceptron, XOR and no free lunch: nearness to a boundary](../../fundamentals-the-perceptron-xor-and-no-free-lunch/perceptron/README.md) | **D2** Write down the assumption that makes new inputs predictable; **D6** When a flat boundary fails, add one lifted feature or one fold | current | `02a29b9e3cab` |
| [Classification](../../fundamentals-classification/classification/README.md) | **R4** With hard labels, give the loss a floor; **F4** Distil from soft labels | current | `a4892e1decf8` |
| [Cross-entropy: classification in the same picture](../../fundamentals-classification/cross-entropy/README.md) | **R4** With hard labels, give the loss a floor | current | `6f8fa14d93e4` |
| [Depth against width](../../fundamentals-depth-against-width/depth-against-width/README.md) | **S9** Count the squiggles the target needs before choosing depth or width | current | `324407c266ce` |
| [Signals through depth](../../fundamentals-signals-through-depth/signals-through-depth/README.md) | **A1** Initialise for a gain of one per layer; **A5** Where units die, use a leaky ReLU | current | `8862bc480fc2` |
| [The shortest trip](../../fundamentals-the-shortest-trip/the-shortest-trip/README.md) | **O11** Choose the starting weights knowing that training ends at the fit nearest to them | current | `0e099d5eb20f` |
| [The trained path as a path of least action](../../fundamentals-the-shortest-trip/least-action/README.md) | **O11** Choose the starting weights knowing that training ends at the fit nearest to them | current | `4122db476453` |
| [Strong directions first](../../fundamentals-strong-directions-first/strong-directions-first/README.md) | **O10** Expect the coarse pattern first, and do not read a plateau as the end; **T5** Trust one stopping step only when the strong patterns carry the signal | current | `e97aac2fbd31` |
| [Spectral bias: strong directions first](../../fundamentals-strong-directions-first/spectral-bias/README.md) | **O10** Expect the coarse pattern first, and do not read a plateau as the end | current | `01a6f9849dcd` |
| [Bias and variance](../../fundamentals-bias-and-variance/bias-and-variance/README.md) | **R2** Set the regulariser between the strength of the signal and of the noise | current | `3903f3b17dc0` |
| [Bias and variance, and what the dial is](../../fundamentals-bias-and-variance/bias-variance/README.md) | **R2** Set the regulariser between the strength of the signal and of the noise | current | `bb4fd6bed7ed` |
| [Weight decay and early stopping](../../fundamentals-weight-decay-and-early-stopping/weight-decay-and-early-stopping/README.md) | **R1** Use weight decay or early stopping as one tool with two handles; **R2** Set the regulariser between the strength of the signal and of the noise; **T1** Ask two questions apart: has training finished, and should it stop early?; **T4** With noisy labels, do not train to the end unless far past the threshold | current | `c0aff72c9f70` |
| [When to stop training: what can be said formally](../../fundamentals-weight-decay-and-early-stopping/when-to-stop/README.md) | **T1** Ask two questions apart: has training finished, and should it stop early?; **T2** If the noise level is known, stop when the training residual reaches it; **T3** Otherwise set data aside and stop at its lowest error; **T4** With noisy labels, do not train to the end unless far past the threshold; **T5** Trust one stopping step only when the strong patterns carry the signal | current | `4a82f0f6783a` |
| [Dropout, noise and other regularisers](../../fundamentals-dropout-noise-and-other-regularisers/dropout-and-noise/README.md) | **R3** Count dropout as weight decay; **R5** Read input noise as smoothing, and know its charge; **R6** Read mixup, adversarial training and stochastic depth as charges on slope; **F4** Distil from soft labels | current | `0bdb64f9d185` |
| [Dropout is weight decay](../../fundamentals-dropout-noise-and-other-regularisers/dropout/README.md) | **R3** Count dropout as weight decay | current | `8de3160bc703` |
| [Batches, small steps and budgets](../../fundamentals-batches-small-steps-and-budgets/batches-steps-and-budgets/README.md) | **S3** With data to spare, grow the model and the data together; **O3** Warm up, and change things in small steps; **O4** Double the batch and the learning rate together only while the rate is small | current | `1cad022b3f51` |
| [Batch size and learning rate](../../fundamentals-batches-small-steps-and-budgets/batch-size/README.md) | **O4** Double the batch and the learning rate together only while the rate is small | current | `8a4729bf8913` |
| [Many small steps](../../fundamentals-batches-small-steps-and-budgets/small-steps/README.md) | **O3** Warm up, and change things in small steps | current | `2673d3dcd64b` |
| [Chinchilla: how to split a compute budget](../../fundamentals-batches-small-steps-and-budgets/compute-budget/README.md) | **S2** With fixed data, go well past the threshold or stay well under it; **S3** With data to spare, grow the model and the data together | current | `cc14e5fae83d` |
| [Adam, AdamW and clipping](../../fundamentals-adam-adamw-and-clipping/adam-and-clipping/README.md) | **O5** With Adam, use AdamW, not an L2 penalty in the loss; **O6** Expect Adam to fit the weak directions, and the noise in them, sooner; **O7** Clip the gradient where one bad step is costly, and count the cost in steps; **O12** When training inside a subspace, expect a longer trip; **F6** Bound the effect of rounding the weights before you quantise | current | `86abc9bc0812` |
| [Rules for the step: Adam, clipping, low-rank training and rounding](../../fundamentals-adam-adamw-and-clipping/step-rules/README.md) | **O5** With Adam, use AdamW, not an L2 penalty in the loss; **O7** Clip the gradient where one bad step is costly, and count the cost in steps; **O12** When training inside a subspace, expect a longer trip; **F6** Bound the effect of rounding the weights before you quantise | current | `07457269fb1c` |
| [Skips and normalisation](../../fundamentals-skips-and-normalisation/skips-and-normalisation/README.md) | **A3** For depth, use skip connections and normalisation together | current | `36a5e442d024` |
| [Skip connections and normalisation, as polarizers](../../fundamentals-skips-and-normalisation/skip-and-norm/README.md) | **A3** For depth, use skip connections and normalisation together | current | `7fc35ce09bbd` |
| [Convolution](../../fundamentals-convolution/convolution/README.md) | **A7** Use convolution for local patterns, and count what each stride costs | current | `25ca6c45b9ad` |
| [Convolution, stride and upsampling](../../fundamentals-convolution/convolution-stride-and-upsampling/README.md) | **A7** Use convolution for local patterns, and count what each stride costs | current | `65559d8cb6ad` |
| [Attention](../../fundamentals-attention/attention/README.md) | **X1** Keep skips and feed-forward layers around attention | current | `b1b2a340a214` |
| [Attention: a weighted average, and one step of training](../../fundamentals-attention/attention-one-step-of-training/README.md) | **X1** Keep skips and feed-forward layers around attention | current | `d763c05ffaad` |
| [Positions that carry over](../../connection-to-transformers/positions-that-carry-over/README.md) | **X2** For a pattern that should hold at any place, score the gap between positions; **X3** To go past the trained length, stretch only the slow position clocks | current | `45d44187d095` |
| [Long context: stretched positions, slow clocks, and attention as random waves](../../connection-to-transformers/long-context-positions/README.md) | **X3** To go past the trained length, stretch only the slow position clocks | current | `ce032df13026` |
| [Attending to less: long context, part 2](../../connection-to-transformers/attending-to-less/README.md) | **X4** Before using sparse attention, count its reach in layers; **X5** Before dropping tokens or passages, read off what it costs | current | `b529dc61d3b6` |
| [Long context: five more bounds](../../connection-to-transformers/long-context-bounds/README.md) | **X2** For a pattern that should hold at any place, score the gap between positions; **X4** Before using sparse attention, count its reach in layers; **X8** Repeat an instruction once or twice, not ten times | current | `07ec05649121` |
| [Keeping what was computed](../../connection-to-transformers/keeping-what-was-computed/README.md) | **X6** Use the key-value cache freely; its price is memory; **X7** Merge stored tokens that have the same value, and add the log of the count | current | `a8528a5b8467` |
| [Long context: the dropped share and the key-value cache](../../connection-to-transformers/long-context/README.md) | **X5** Before dropping tokens or passages, read off what it costs; **X6** Use the key-value cache freely; its price is memory | current | `10918dc32a81` |
| [Putting less in](../../connection-to-transformers/putting-less-in/README.md) | **X5** Before dropping tokens or passages, read off what it costs; **X10** A summary is safe only for the questions it keeps the answer to | current | `0c9f2ac20d14` |
| [Long context: putting less in, and carrying a state](../../connection-to-transformers/long-context-state/README.md) | **X7** Merge stored tokens that have the same value, and add the log of the count; **X9** To remember over `n` steps in a state, keep the forget gate within about `1 / n` of one; **X10** A summary is safe only for the questions it keeps the answer to | current | `b6719b5f48e6` |
| [A state instead of a context](../../connection-to-transformers/a-state-instead-of-a-context/README.md) | **X9** To remember over `n` steps in a state, keep the forget gate within about `1 / n` of one | current | `a241f9cb669b` |
| [The prompt: saying it again, and working in steps](../../connection-to-transformers/the-prompt/README.md) | **X8** Repeat an instruction once or twice, not ten times | current | `984b506073d5` |
| [Long context: the recollected names checked against their sources](../../connection-to-transformers/long-context-sources/README.md) | **H4** Check a recollected name or number against its source | current | `ee6847a2c247` |
| [The position-score transformer](../../connection-to-transformers/position-score-transformer/README.md) | **X2** For a pattern that should hold at any place, score the gap between positions | current | `42cc52d96377` |
| [A continuous Q, K and V: thinning the keys](../../connection-to-transformers/thinned-keys/README.md) | **X7** Merge stored tokens that have the same value, and add the log of the count | current | `60a14f6f17ee` |
| [Looped transformers, as the wind tunnel in a loop](../../connection-to-transformers/looped-transformers/README.md) | **A13** Loop a layer only when the work is one step repeated; **Q3** For a harder question, add loops or steps, not samples | current | `21275a2a4894` |
| [Test-time compute: three ways to spend more on one question](../../connection-to-transformers/test-time-compute/README.md) | **E2** Ensemble when the members disagree, and expect only the noise to fall; **Q1** Vote only when one sample is right more than half the time; **Q2** With an exact checker, retry; **Q3** For a harder question, add loops or steps, not samples | current | `44646f5f5b8d` |
| [The largest step](../../connection-to-how-training-works/the-largest-step/README.md) | **O1** Keep the learning rate times the sharpness below 2; **O2** If training is slow, look at how uneven the strengths are; **O3** Warm up, and change things in small steps | current | `c04818997e25` |
| [The edge of stability](../../connection-to-how-training-works/edge-of-stability/README.md) | **O1** Keep the learning rate times the sharpness below 2 | current | `6d23c39c3c42` |
| [Benign overfitting](../../connection-to-generalisation-and-robustness/benign-overfitting/README.md) | **S10** If you fit noisy labels exactly, have many spare features | current | `509a972f2ac0` |
| [Benign overfitting: fitting the noise without paying for it](../../connection-to-generalisation-and-robustness/fitting-the-noise-without-paying/README.md) | **S10** If you fit noisy labels exactly, have many spare features | current | `f1b5abec2adb` |
| [Pruning and forgetting](../../connection-to-generalisation-and-robustness/pruning-and-forgetting/README.md) | **F1** Fine-tune gently; **F2** To see what later training can disturb least, sort by strength; **F3** Prune the weights that carry no strength in the directions the labels use | current | `6ace7b3b033d` |
| [Stubbornness and steadfastness: two orders, one ellipse](../../connection-to-generalisation-and-robustness/stubborn-and-steadfast/README.md) | **F2** To see what later training can disturb least, sort by strength | current | `3ff8c5de9fb5` |
| [Lottery tickets: what pruning costs](../../connection-to-generalisation-and-robustness/lottery-ticket/README.md) | **F3** Prune the weights that carry no strength in the directions the labels use | current | `24d7fbded947` |
| [The dimpled manifold](../../connection-to-generalisation-and-robustness/the-dimpled-manifold/README.md) | **A11** Hold the slope down where robustness matters | current | `5821d25cd48e` |
| [The dimpled manifold, in the squiggly line picture](../../connection-to-generalisation-and-robustness/dimpled-manifold/README.md) | **A11** Hold the slope down where robustness matters | current | `101da5f90fb6` |
| [Ensembles and the ideal denoiser](../../connection-to-ensembles-and-diffusion/ensembles-and-the-denoiser/README.md) | **E2** Ensemble when the members disagree, and expect only the noise to fall; **G3** Check a diffusion model for copies of its training set | current | `65fed2e1f704` |
| [Averages: ensembles, weight averaging and the ideal denoiser](../../connection-to-ensembles-and-diffusion/averaging/README.md) | **E2** Ensemble when the members disagree, and expect only the noise to fall; **G3** Check a diffusion model for copies of its training set | current | `f08ecacfbe12` |
| [Mixing: graphs, noise schedules and guidance](../../connection-to-ensembles-and-diffusion/mixing/README.md) | **A9** Do not expect an averaging layer to add detail; **D4** With a few wild labels, use absolute error; **G4** Use guidance knowing it is the one step that leaves the examples' span | current | `5697203a459f` |
| [Mixing: graph networks, diffusion schedules, augmentation, guidance](../../connection-to-ensembles-and-diffusion/mixing-graphs-diffusion-augmentation/README.md) | **D4** With a few wild labels, use absolute error; **G4** Use guidance knowing it is the one step that leaves the examples' span | current | `bcd99b9368f1` |
| [Parity is a zigzag](../../connection-to-famous-problems/parity-is-a-zigzag/README.md) | **S9** Count the squiggles the target needs before choosing depth or width | current | `2c7a7169a028` |
| [The lift](../../connection-to-the-shape-of-a-network/the-lift/README.md) | **D5** Lift the input when the target is squiggly, and choose the top frequency on purpose | current | `ed12fcf10bd6` |
| [Squiggly below, flat above: the kernel trick](../../connection-to-the-shape-of-a-network/kernel-trick/README.md) | **D5** Lift the input when the target is squiggly, and choose the top frequency on purpose | current | `100c5c46c453` |
| [The Fourier lift: Fourier features, position signals and convolution](../../connection-to-the-shape-of-a-network/fourier-lift/README.md) | **D5** Lift the input when the target is squiggly, and choose the top frequency on purpose | current | `7fe67e86fd0b` |
| [Radial basis functions: the width of a bump is its slope](../../connection-to-the-shape-of-a-network/radial-basis/README.md) | **D5** Lift the input when the target is squiggly, and choose the top frequency on purpose; **A14** Treat frequency, bump width, stride and temperature as one dial | current | `32561c7a6c29` |
| [Position embeddings](../../connection-to-the-shape-of-a-network/position-embeddings/README.md) | **X2** For a pattern that should hold at any place, score the gap between positions | current | `9b6c69b4fc0a` |
| [The slope of a network](../../connection-to-the-shape-of-a-network/the-slope-of-a-network/README.md) | **A1** Initialise for a gain of one per layer; **A11** Hold the slope down where robustness matters | current | `73d769ff0b30` |
| [How steep a network can be, and what that slope costs](../../connection-to-the-shape-of-a-network/network-slope/README.md) | **A11** Hold the slope down where robustness matters; **E5** Calibrate with a temperature after training | current | `3aa89f3d3f88` |
| [The distance field](../../connection-to-the-shape-of-a-network/the-distance-field/README.md) | **A12** For a shape, learn the distance field and step by its value | current | `357166e013f2` |
| [Signed distance functions](../../connection-to-the-shape-of-a-network/signed-distance/README.md) | **A12** For a shape, learn the distance field and step by its value | current | `c7a0ac9decc7` |
| [Capacity and compression](../../connection-to-the-shape-of-a-network/capacity-and-compression/README.md) | **A8** Do not make the layer before the scores narrower than the table you want; **S2** With fixed data, go well past the threshold or stay well under it; **S8** Count one parameter for each arbitrary label you must store; **E4** Treat a log-loss below the entropy of the data as a bug | current | `63b97f2fd17c` |
| [Storage capacity: what a network can memorise](../../connection-to-the-shape-of-a-network/capacity/README.md) | **S8** Count one parameter for each arbitrary label you must store | current | `eca6e00b0c62` |
| [The information bottleneck, by counting](../../connection-to-the-shape-of-a-network/information-bottleneck/README.md) | **A8** Do not make the layer before the scores narrower than the table you want | current | `07284d8f158f` |
| [Compression: folds, code length and travel](../../connection-to-the-shape-of-a-network/code-length/README.md) | **E4** Treat a log-loss below the entropy of the data as a bug | current | `b1b9e076b748` |
| [The landscape: connected fits and collapsed classes](../../connection-to-the-shape-of-a-network/the-landscape/README.md) | **E3** Line the units up before averaging the weights of two networks | current | `70294205f410` |
| [Mode connectivity: when two fits are joined by a straight line](../../connection-to-the-shape-of-a-network/mode-connectivity/README.md) | **E3** Line the units up before averaging the weights of two networks | current | `40fd396e10ad` |
| [Squiggles per parameter: steps, ramps, leaky ramps, folds and waves](../../connection-to-the-shape-of-a-network/squiggles-per-parameter/README.md) | **S9** Count the squiggles the target needs before choosing depth or width | current | `fffef3fe31e8` |
| [Symmetry: flat minima and normalisation](../../connection-to-regularisation-losses-and-games/symmetry/README.md) | **A4** At depth, prefer pre-norm; **O8** Do not compare models by sharpness alone; **O9** On weights that feed a normalisation, read weight decay as a step-size control | current | `49ff7fbda6a0` |
| [Flat minima: flatter is farther](../../connection-to-regularisation-losses-and-games/flat-minima/README.md) | **O8** Do not compare models by sharpness alone | current | `ae0e20060638` |
| [Symmetries: changes to the weights that leave the line alone](../../connection-to-regularisation-losses-and-games/symmetries-of-the-weights/README.md) | **A4** At depth, prefer pre-norm; **O9** On weights that feed a normalisation, read weight decay as a step-size control | current | `eb34d5ab6fe0` |
| [Two players: the GAN game](../../connection-to-regularisation-losses-and-games/two-players/README.md) | **G1** In a GAN, hold the critic to slope one; **G2** Expect two players that step together to spiral | current | `66d3ee77ad70` |
| [The GAN game: the best critic, and why the players spiral](../../connection-to-regularisation-losses-and-games/gan-game/README.md) | **G1** In a GAN, hold the critic to slope one; **G2** Expect two players that step together to spiral | current | `e04e54a96fc1` |
| [Hard choices and temperature](../../connection-to-similarity-and-counting/hard-choices-and-temperature/README.md) | **E5** Calibrate with a temperature after training; **G5** Use temperature as the one dial between quality and variety; **G6** Do not trust a straight-through gradient to point the right way | current | `01326e49fafd` |
| [Neighbours](../../connection-to-similarity-and-counting/neighbours/README.md) | **D1** Where the target is steep, plan for more data | current | `8815831ad1eb` |
| [Nearness in use: neighbours, k-means, contrastive learning](../../connection-to-similarity-and-counting/nearness-in-use/README.md) | **D1** Where the target is steep, plan for more data | current | `a6f4c0e0c23a` |
| [Counting](../../connection-to-similarity-and-counting/counting/README.md) | **A10** Do not ask an average to count | current | `ad634db0fd03` |
| [Counting: why a model can draw six fingers](../../connection-to-similarity-and-counting/counting-six-fingers/README.md) | **A10** Do not ask an average to count | current | `522354f1b88e` |
| [Same kernel, same predictions](../../connection-to-similarity-and-counting/same-kernel/README.md) | **E1** Compare two learners by their kernels before their architectures | current | `760ce3192cf6` |
| [Same kernel, same predictions (early access)](../../connection-to-similarity-and-counting/same-kernel-early-access/README.md) | **E1** Compare two learners by their kernels before their architectures | current | `d79c851cceed` |
| [Sums of waves and fractal curves](../../connection-to-surfaces-and-waves/the-wave-series/README.md) | **S6** Make the fast features small | current | `4aa5defea55f` |
| [Is a Fourier series a fractal?](../../connection-to-surfaces-and-waves/fourier-fractal/README.md) | **S6** Make the fast features small | current | `175aa9eadba9` |
| [Heat: smoothing as a way to be less steep](../../connection-to-heat-and-smoothing/heat/README.md) | **R5** Read input noise as smoothing, and know its charge | current | `e115bbeafcdc` |
| [Heat and the squiggly line](../../connection-to-heat-and-smoothing/heat-equation/README.md) | **R5** Read input noise as smoothing, and know its charge | current | `52709f0a7421` |
| [Gated layers: SwiGLU, products and squiggles](../../connection-to-gated-layers/gated-layers/README.md) | **A6** Where the target needs products, use a gated layer | current | `31fe664d5ffd` |
| [Layers as polarizers](../../connection-to-exotic-hardware-light-and-rubber/polarizers/README.md) | **A3** For depth, use skip connections and normalisation together; **A5** Where units die, use a leaky ReLU | current | `cac7a350649a` |
| [One factor, again and again](../../a-map/one-factor/README.md) | **O1** Keep the learning rate times the sharpness below 2; **O10** Expect the coarse pattern first, and do not read a plateau as the end | current | `ac1299af59ce` |
| [Three ways to combine slope](../../a-map/combining-slope/README.md) | **A9** Do not expect an averaging layer to add detail; **A3** For depth, use skip connections and normalisation together | current | `d9b9c09f3e6b` |
| [Averages](../../a-map/averages/README.md) | **A9** Do not expect an averaging layer to add detail; **X1** Keep skips and feed-forward layers around attention; **G3** Check a diffusion model for copies of its training set | current | `8671cc4edbd4` |
| [New inputs](../../a-map/new-inputs/README.md) | **S10** If you fit noisy labels exactly, have many spare features | current | `33f5823ffdeb` |
| [Insights: what the proofs have in common](../../a-map/insights/README.md) | **A9** Do not expect an averaging layer to add detail; **A14** Treat frequency, bump width, stride and temperature as one dial; **R4** With hard labels, give the loss a floor | current | `41e3ce10e81f` |
| [Travel](../../why-networks-obey-it/travel/README.md) | **S7** Do not expect a bigger model to start with a lower loss | current | `a5df1653666a` |
| [The kernel](../../why-networks-obey-it/the-kernel/README.md) | **S1** Keep away from "as many parameters as training points"; **E1** Compare two learners by their kernels before their architectures | current | `9ea88d89751e` |
| [Training can use the nearness, once the phase matches](../../details-the-theorem/phase-matching/README.md) | **S7** Do not expect a bigger model to start with a lower loss | current | `df16d53bcd8b` |
| [Resolution of the Squiggly Line Conjecture](../../details-folds/RESOLUTION/README.md) | **S7** Do not expect a bigger model to start with a lower loss; **H2** Check that a metric measures what its name says | current | `1d5a2fd97b68` |
| [Experiment Log — full re-run, 19 September 2026](../../details-folds/EXPERIMENT_LOG/README.md) | **H1** Write the prediction and the stop rule before the run, and report a failed one as failed; **H3** Size the sampling grid for the steepest curve, and report the vertical error beside any distance | current | `1ecfda4f45ad` |
| [What adding parameters changes, in plain words](../../details-travel/fourier-parameters/README.md) | **S7** Do not expect a bigger model to start with a lower loss | current | `e8174466c7ca` |
| [A loss that measures travel](../../details-travel/travel-loss/README.md) | **S7** Do not expect a bigger model to start with a lower loss | current | `2829efef8deb` |
| [A chain of Markov chains](../../details-the-kernel/chain-of-markov-chains/README.md) | **A9** Do not expect an averaging layer to add detail | current | `caac7916d82e` |
| [Literature Survey: Squiggly Line Conjecture](../../what-is-not-here/literature-survey/README.md) | **H4** Check a recollected name or number against its source | current | `6fec8f1275cc` |
| [An audit of the connections](../../what-is-not-here/an-audit-of-the-connections/README.md) | **H5** Say what kind of connection a claim is | current | `b2a37fb9b45a` |

## Pages with no rule of thumb

A page is here on purpose, with the reason. A page with neither a rule nor a reason fails the check.

| Page | Why no rule comes from it | Read | Page hash when read |
|---|---|---|---|
| [The Squiggly Line Theorem: A Guided Tour of the Proofs](../../README.md) | the contents page of the book | current | `dec11224a426` |
| [Preface](../../front-and-back-matter/preface/README.md) | the preface: what the book is and how it was made | current | `b3a19801db86` |
| [Preliminaries: the words, with pictures](../../front-and-back-matter/preliminaries/README.md) | definitions and notation only; the rules that use them cite the chapters | current | `a355242e8ffb` |
| [A model that learns](../../the-squiggly-line-theorem/a-model-that-learns/README.md) | it restates the claims of the theorem for sines (and the width theorem of the blind loss) for a sum of sines that trains; the rule about scaling output weights by 1/width is already in the checklist | current | `9321794e99dd` |
| [The waves of the primes](../../connection-to-famous-problems/the-waves-of-the-primes/README.md) | number theory; no statement about training | current | `0254a90704a3` |
| [The squiggly line and the Riemann zeta function](../../connection-to-famous-problems/riemann-hypothesis/README.md) | number theory; no statement about training | current | `10ec7676fe1b` |
| [Neural collapse: why the classes end up on a simplex](../../connection-to-the-shape-of-a-network/neural-collapse/README.md) | explains an observation (classes end on a centred simplex); it gives nothing to do | current | `0e015f553ef5` |
| [A trained plate between two polarizers](../../connection-to-exotic-hardware-light-and-rubber/polarizer-classifier/README.md) | an optical device, not a training run; its predictions and failures are reported on the page | current | `2889577a3add` |
| [Squeezed rubber discs as plates you can set by hand](../../connection-to-exotic-hardware-light-and-rubber/rubber-discs/README.md) | notes on a video about photoelastic discs; every statement is recollected | current | `2530d7062074` |
| [A plate of squeezed rubber discs: how one disc works](../../connection-to-exotic-hardware-light-and-rubber/rubber-disc-plate/README.md) | the optics of one rubber disc | current | `2966eb7f92f0` |
| [Rubber discs packed in a frame: the pressure comes from the walls](../../connection-to-exotic-hardware-light-and-rubber/packed-discs/README.md) | optical hardware: which settings a plate of packed discs has | current | `a924fc3aaaa0` |
| [How to read a proof here](../../reading-the-proofs/reading-a-proof/README.md) | how to read a Lean proof; nothing about training | current | `8277592be006` |
| [Which theorems need no axiom](../../reading-the-proofs/lean-axioms/README.md) | a count of the axioms the proofs use | current | `5eff6f3d5789` |
| [What is not here](../../what-is-not-here/what-is-not-here/README.md) | a list of what the book does not cover | current | `d12a2a34750e` |
| [Supporting proofs](../../what-is-not-here/supporting-proofs/README.md) | a list of the proofs by topic and by paper | current | `17791a7272cc` |
| [Wishlist and open problems](../../what-is-not-here/wishlist/README.md) | a list of what is not proved yet | current | `17d4c2b4c99e` |
| [Glossary](../../front-and-back-matter/glossary/README.md) | the glossary | current | `3b368eb525df` |
| [Theorem index](../../notes/theorem-index.md) | written by a script from the Lean sources | not followed | not followed |
| [References](../../front-and-back-matter/references/README.md) | the list of references | not followed | not followed |
| [How to cite this book](../../front-and-back-matter/how-to-cite/README.md) | how to cite the book | current | `e15b23ae6493` |
| [License](../../front-and-back-matter/license/README.md) | the licence | current | `1e34d97fe7f5` |
| [Early access pages](../../notes/README.md) | written by a script: the list of the notes | not followed | not followed |

## Run it yourself

```bash
python scripts/rules_of_thumb.py index --check   # is this page up to date, and is every page covered?
python scripts/rules_of_thumb.py stale           # which pages changed since they were read?
```
