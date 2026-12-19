<!-- This page is written by `python scripts/rules_of_thumb.py index --write`. Do not edit it by hand.
`python scripts/rules_of_thumb.py index --check` fails when it is out of date. -->

# Inverted index: from each page of the book to its rules of thumb

The [checklist](../the-checklist/README.md), and the pages of the rules for each kind of model next to it,
go from a rule to the pages it comes from. This page goes the other
way: every page of the book, in reading order, with the rules collected from it. It answers two
questions. Has every page been read for rules? And has a page changed since it was read?

- **Pages of the book:** 149.
- **Pages a rule comes from:** 128.
- **Pages with no rule, and the reason given:** 21.
- **Rules:** 93.
- **Pages changed since their rules were collected:** 147.

## Pages changed since their rules were collected

Read these again, change the checklist if their rules changed, and then run
`python scripts/rules_of_thumb.py mark-read` on them.

- [The Squiggly Line Theorem: A Guided Tour of the Proofs](../../README.md)
- [Preface](../../front-and-back-matter/preface/README.md)
- [Preliminaries: the words, with pictures](../../front-and-back-matter/preliminaries/README.md)
- [1. Two distances](../../the-squiggly-line-theorem/two-distances/README.md)
- [3. Slope](../../the-squiggly-line-theorem/slope/README.md)
- [4. Nearness](../../the-squiggly-line-theorem/nearness/README.md)
- [5. What the loss cannot see](../../the-squiggly-line-theorem/the-blind-loss/README.md)
- [6. The theorem for sines](../../the-squiggly-line-theorem/the-sine/README.md)
- [7. The theorem for any function](../../the-squiggly-line-theorem/any-function/README.md)
- [50. The egg carton](../../connection-to-egg-cartons/the-egg-carton/README.md)
- [The egg carton with no dominant term: closer, in distribution](../../connection-to-egg-cartons/hyper-egg-carton-reach/README.md)
- [60. The egg carton transformer](../../connection-to-egg-cartons/the-egg-carton-transformer/README.md)
- [Double descent for the egg carton](../../connection-to-egg-cartons/double-descent-egg-carton/README.md)
- [8. Folds](../../connection-to-the-wind-tunnel/folds/README.md)
- [The wind tunnel, in plain words](../../connection-to-the-wind-tunnel/wind-tunnel-and-polarizers/README.md)
- [The bridge between the Fourier model and the ReLU wind tunnel](../../connection-to-the-wind-tunnel/fourier-and-relu-bridge/README.md)
- [Tent waves and hinges: the two wave families with ReLUs](../../connection-to-the-wind-tunnel/relu-tent-families/README.md)
- [How many different features a ReLU layer has at the training points](../../connection-to-the-wind-tunnel/relu-rank/README.md)
- [61. Double descent](../../connection-to-double-descent/double-descent/README.md)
- [Double descent, as the travel peak](../../connection-to-double-descent/double-descent-as-the-travel-peak/README.md)
- [Noise on the double descent curve: three readings](../../connection-to-double-descent/noise-on-double-descent/README.md)
- [The two sides of the double descent peak](../../connection-to-double-descent/double-descent-sides/README.md)
- [Denoising a dataset with double descent](../../connection-to-double-descent/denoising-with-double-descent/README.md)
- [Amplification and distillation](../../connection-to-double-descent/amplification/README.md)
- [26. The perceptron, XOR and no free lunch](../../fundamentals-the-perceptron-xor-and-no-free-lunch/the-perceptron/README.md)
- [The perceptron, XOR and no free lunch: nearness to a boundary](../../fundamentals-the-perceptron-xor-and-no-free-lunch/perceptron/README.md)
- [25. Classification](../../fundamentals-classification/classification/README.md)
- [Cross-entropy: classification in the same picture](../../fundamentals-classification/cross-entropy/README.md)
- [32. Depth against width](../../fundamentals-depth-against-width/depth-against-width/README.md)
- [30. Signals through depth](../../fundamentals-signals-through-depth/signals-through-depth/README.md)
- [17. The shortest trip](../../fundamentals-the-shortest-trip/the-shortest-trip/README.md)
- [The trained path as a path of least action](../../fundamentals-the-shortest-trip/least-action/README.md)
- [18. Strong directions first](../../fundamentals-strong-directions-first/strong-directions-first/README.md)
- [Spectral bias: strong directions first](../../fundamentals-strong-directions-first/spectral-bias/README.md)
- [43. Bias and variance](../../fundamentals-bias-and-variance/bias-and-variance/README.md)
- [Bias and variance, and what the dial is](../../fundamentals-bias-and-variance/bias-variance/README.md)
- [20. Weight decay and early stopping](../../fundamentals-weight-decay-and-early-stopping/weight-decay-and-early-stopping/README.md)
- [When to stop training: what can be said formally](../../fundamentals-weight-decay-and-early-stopping/when-to-stop/README.md)
- [21. Dropout, noise and other regularisers](../../fundamentals-dropout-noise-and-other-regularisers/dropout-and-noise/README.md)
- [Dropout is weight decay](../../fundamentals-dropout-noise-and-other-regularisers/dropout/README.md)
- [22. Batches, small steps and budgets](../../fundamentals-batches-small-steps-and-budgets/batches-steps-and-budgets/README.md)
- [Batch size and learning rate](../../fundamentals-batches-small-steps-and-budgets/batch-size/README.md)
- [Many small steps](../../fundamentals-batches-small-steps-and-budgets/small-steps/README.md)
- [Chinchilla: how to split a compute budget](../../fundamentals-batches-small-steps-and-budgets/compute-budget/README.md)
- [23. Adam, AdamW and clipping](../../fundamentals-adam-adamw-and-clipping/adam-and-clipping/README.md)
- [Rules for the step: Adam, clipping, low-rank training and rounding](../../fundamentals-adam-adamw-and-clipping/step-rules/README.md)
- [31. Skips and normalisation](../../fundamentals-skips-and-normalisation/skips-and-normalisation/README.md)
- [Skip connections and normalisation, as polarizers](../../fundamentals-skips-and-normalisation/skip-and-norm/README.md)
- [33. Convolution](../../fundamentals-convolution/convolution/README.md)
- [Convolution, stride and upsampling](../../fundamentals-convolution/convolution-stride-and-upsampling/README.md)
- [36. Attention](../../fundamentals-attention/attention/README.md)
- [Attention: a weighted average, and one step of training](../../fundamentals-attention/attention-one-step-of-training/README.md)
- [54. Positions that carry over](../../connection-to-transformers/positions-that-carry-over/README.md)
- [Long context: stretched positions, slow clocks, and attention as random waves](../../connection-to-transformers/long-context-positions/README.md)
- [55. Attending to less: long context, part 2](../../connection-to-transformers/attending-to-less/README.md)
- [Long context: five more bounds](../../connection-to-transformers/long-context-bounds/README.md)
- [56. Keeping what was computed](../../connection-to-transformers/keeping-what-was-computed/README.md)
- [Long context: the dropped share and the key-value cache](../../connection-to-transformers/long-context/README.md)
- [57. Putting less in](../../connection-to-transformers/putting-less-in/README.md)
- [Long context: putting less in, and carrying a state](../../connection-to-transformers/long-context-state/README.md)
- [58. A state instead of a context](../../connection-to-transformers/a-state-instead-of-a-context/README.md)
- [59. The prompt: saying it again, and working in steps](../../connection-to-transformers/the-prompt/README.md)
- [Long context: the recalled names checked against their sources](../../connection-to-transformers/long-context-sources/README.md)
- [The position-score transformer](../../connection-to-transformers/position-score-transformer/README.md)
- [A continuous Q, K and V: thinning the keys](../../connection-to-transformers/thinned-keys/README.md)
- [Looped transformers, as the wind tunnel in a loop](../../connection-to-transformers/looped-transformers/README.md)
- [Test-time compute: three ways to spend more on one question](../../connection-to-transformers/test-time-compute/README.md)
- [19. The largest step](../../connection-to-how-training-works/the-largest-step/README.md)
- [The edge of stability](../../connection-to-how-training-works/edge-of-stability/README.md)
- [44. Benign overfitting](../../connection-to-generalisation-and-robustness/benign-overfitting/README.md)
- [Benign overfitting: fitting the noise without paying for it](../../connection-to-generalisation-and-robustness/fitting-the-noise-without-paying/README.md)
- [45. Pruning and forgetting](../../connection-to-generalisation-and-robustness/pruning-and-forgetting/README.md)
- [Stubbornness and steadfastness: two orders, one ellipse](../../connection-to-generalisation-and-robustness/stubborn-and-steadfast/README.md)
- [Lottery tickets: what pruning costs](../../connection-to-generalisation-and-robustness/lottery-ticket/README.md)
- [46. The dimpled manifold](../../connection-to-generalisation-and-robustness/the-dimpled-manifold/README.md)
- [The dimpled manifold, in the squiggly line picture](../../connection-to-generalisation-and-robustness/dimpled-manifold/README.md)
- [37. Ensembles and the ideal denoiser](../../connection-to-ensembles-and-diffusion/ensembles-and-the-denoiser/README.md)
- [Averages: ensembles, weight averaging and the ideal denoiser](../../connection-to-ensembles-and-diffusion/averaging/README.md)
- [38. Mixing: graphs, noise schedules and guidance](../../connection-to-ensembles-and-diffusion/mixing/README.md)
- [Mixing: graph networks, diffusion schedules, augmentation, guidance](../../connection-to-ensembles-and-diffusion/mixing-graphs-diffusion-augmentation/README.md)
- [48. The waves of the primes](../../connection-to-famous-problems/the-waves-of-the-primes/README.md)
- [The squiggly line and the Riemann zeta function](../../connection-to-famous-problems/riemann-hypothesis/README.md)
- [49. Parity is a zigzag](../../connection-to-famous-problems/parity-is-a-zigzag/README.md)
- [11. The lift](../../connection-to-the-shape-of-a-network/the-lift/README.md)
- [Squiggly below, flat above: the kernel trick](../../connection-to-the-shape-of-a-network/kernel-trick/README.md)
- [The Fourier lift: Fourier features, position signals and convolution](../../connection-to-the-shape-of-a-network/fourier-lift/README.md)
- [Radial basis functions: the width of a bump is its slope](../../connection-to-the-shape-of-a-network/radial-basis/README.md)
- [Position embeddings](../../connection-to-the-shape-of-a-network/position-embeddings/README.md)
- [28. The slope of a network](../../connection-to-the-shape-of-a-network/the-slope-of-a-network/README.md)
- [How steep a network can be, and what that slope costs](../../connection-to-the-shape-of-a-network/network-slope/README.md)
- [29. The distance field](../../connection-to-the-shape-of-a-network/the-distance-field/README.md)
- [Signed distance functions](../../connection-to-the-shape-of-a-network/signed-distance/README.md)
- [34. Capacity and compression](../../connection-to-the-shape-of-a-network/capacity-and-compression/README.md)
- [Storage capacity: what a network can memorise](../../connection-to-the-shape-of-a-network/capacity/README.md)
- [The information bottleneck, by counting](../../connection-to-the-shape-of-a-network/information-bottleneck/README.md)
- [Compression: folds, code length and travel](../../connection-to-the-shape-of-a-network/code-length/README.md)
- [35. The landscape: connected fits and collapsed classes](../../connection-to-the-shape-of-a-network/the-landscape/README.md)
- [Mode connectivity: when two fits are joined by a straight line](../../connection-to-the-shape-of-a-network/mode-connectivity/README.md)
- [Neural collapse: why the classes end up on a simplex](../../connection-to-the-shape-of-a-network/neural-collapse/README.md)
- [Squiggles per parameter: steps, ramps, leaky ramps, folds and waves](../../connection-to-the-shape-of-a-network/squiggles-per-parameter/README.md)
- [24. Symmetry: flat minima and normalisation](../../connection-to-regularisation-losses-and-games/symmetry/README.md)
- [Flat minima: flatter is farther](../../connection-to-regularisation-losses-and-games/flat-minima/README.md)
- [Symmetries: changes to the weights that leave the line alone](../../connection-to-regularisation-losses-and-games/symmetries-of-the-weights/README.md)
- [27. Two players: the GAN game](../../connection-to-regularisation-losses-and-games/two-players/README.md)
- [The GAN game: the best critic, and why the players spiral](../../connection-to-regularisation-losses-and-games/gan-game/README.md)
- [39. Hard choices and temperature](../../connection-to-similarity-and-counting/hard-choices-and-temperature/README.md)
- [40. Neighbours](../../connection-to-similarity-and-counting/neighbours/README.md)
- [Nearness in use: neighbours, k-means, contrastive learning](../../connection-to-similarity-and-counting/nearness-in-use/README.md)
- [41. Counting](../../connection-to-similarity-and-counting/counting/README.md)
- [Counting: why a model can draw six fingers](../../connection-to-similarity-and-counting/counting-six-fingers/README.md)
- [42. Same kernel, same predictions](../../connection-to-similarity-and-counting/same-kernel/README.md)
- [Same kernel, same predictions](../../connection-to-similarity-and-counting/same-kernel-early-access/README.md)
- [51. Sums of waves and fractal curves](../../connection-to-surfaces-and-waves/the-wave-series/README.md)
- [Is a Fourier series a fractal?](../../connection-to-surfaces-and-waves/fourier-fractal/README.md)
- [52. Heat: smoothing as a way to be less steep](../../connection-to-heat-and-smoothing/heat/README.md)
- [Heat and the squiggly line](../../connection-to-heat-and-smoothing/heat-equation/README.md)
- [53. Gated layers: SwiGLU, products and squiggles](../../connection-to-gated-layers/gated-layers/README.md)
- [12. Layers as polarizers](../../connection-to-exotic-hardware-light-and-rubber/polarizers/README.md)
- [A trained plate between two polarizers](../../connection-to-exotic-hardware-light-and-rubber/polarizer-classifier/README.md)
- [Squeezed rubber discs as plates you can set by hand](../../connection-to-exotic-hardware-light-and-rubber/rubber-discs/README.md)
- [A plate of squeezed rubber discs: how one disc works](../../connection-to-exotic-hardware-light-and-rubber/rubber-disc-plate/README.md)
- [Rubber discs packed in a frame: the pressure comes from the walls](../../connection-to-exotic-hardware-light-and-rubber/packed-discs/README.md)
- [13. One factor, again and again](../../a-map/one-factor/README.md)
- [14. Three ways to combine slope](../../a-map/combining-slope/README.md)
- [15. Averages](../../a-map/averages/README.md)
- [16. New inputs](../../a-map/new-inputs/README.md)
- [Insights: what the proofs have in common](../../a-map/insights/README.md)
- [9. Travel](../../why-networks-obey-it/travel/README.md)
- [10. The kernel](../../why-networks-obey-it/the-kernel/README.md)
- [Training can use the nearness, once the phase matches](../../details-the-theorem/phase-matching/README.md)
- [The squiggly line theorem, without the sines](../../details-the-theorem/general-theorem/README.md)
- [Resolution of the Squiggly Line Conjecture](../../details-folds/RESOLUTION/README.md)
- [Experiment Log — full re-run, 19 September 2026](../../details-folds/EXPERIMENT_LOG/README.md)
- [What adding parameters changes, in plain words](../../details-travel/fourier-parameters/README.md)
- [A loss that measures travel](../../details-travel/travel-loss/README.md)
- [A chain of Markov chains](../../details-the-kernel/chain-of-markov-chains/README.md)
- [2. How to read a proof here](../../reading-the-proofs/reading-a-proof/README.md)
- [Which theorems need no axiom](../../reading-the-proofs/lean-axioms/README.md)
- [47. What is not here](../../what-is-not-here/what-is-not-here/README.md)
- [Supporting proofs](../../what-is-not-here/supporting-proofs/README.md)
- [Wishlist and open problems](../../what-is-not-here/wishlist/README.md)
- [Literature Survey: Squiggly Line Conjecture](../../what-is-not-here/literature-survey/README.md)
- [An audit of the connections](../../what-is-not-here/an-audit-of-the-connections/README.md)
- [Glossary](../../front-and-back-matter/glossary/README.md)
- [References](../../front-and-back-matter/references/README.md)
- [How to cite this book](../../front-and-back-matter/how-to-cite/README.md)
- [License](../../front-and-back-matter/license/README.md)

## Page by page

| Page | Rules of thumb collected from it | Read |
|---|---|---|
| [1. Two distances](../../the-squiggly-line-theorem/two-distances/README.md) | **S7** Do not expect a bigger model to start with a lower loss; **H3** Size the sampling grid for the steepest curve, and report the vertical error beside any distance | changed since read |
| [3. Slope](../../the-squiggly-line-theorem/slope/README.md) | **D1** Where the target is steep, plan for more data | changed since read |
| [4. Nearness](../../the-squiggly-line-theorem/nearness/README.md) | **H3** Size the sampling grid for the steepest curve, and report the vertical error beside any distance; **A12** For a shape, learn the distance field and step by its value | changed since read |
| [5. What the loss cannot see](../../the-squiggly-line-theorem/the-blind-loss/README.md) | **S7** Do not expect a bigger model to start with a lower loss; **A2** Set the last bias to zero before comparing the starting loss across widths | changed since read |
| [6. The theorem for sines](../../the-squiggly-line-theorem/the-sine/README.md) | **S7** Do not expect a bigger model to start with a lower loss | changed since read |
| [7. The theorem for any function](../../the-squiggly-line-theorem/any-function/README.md) | **S7** Do not expect a bigger model to start with a lower loss; **A14** Treat frequency, bump width, stride and temperature as one dial | changed since read |
| [50. The egg carton](../../connection-to-egg-cartons/the-egg-carton/README.md) | **S7** Do not expect a bigger model to start with a lower loss | changed since read |
| [The egg carton with no dominant term: closer, in distribution](../../connection-to-egg-cartons/hyper-egg-carton-reach/README.md) | **S7** Do not expect a bigger model to start with a lower loss | changed since read |
| [60. The egg carton transformer](../../connection-to-egg-cartons/the-egg-carton-transformer/README.md) | **X2** For a pattern that should hold at any place, score the gap between positions | changed since read |
| [Double descent for the egg carton](../../connection-to-egg-cartons/double-descent-egg-carton/README.md) | **S6** Make the fast features small; **H1** Write the prediction and the stop rule before the run, and report a failed one as failed | changed since read |
| [8. Folds](../../connection-to-the-wind-tunnel/folds/README.md) | **S9** Count the squiggles the target needs before choosing depth or width | changed since read |
| [The wind tunnel, in plain words](../../connection-to-the-wind-tunnel/wind-tunnel-and-polarizers/README.md) | **A3** For depth, use skip connections and normalisation together | changed since read |
| [The bridge between the Fourier model and the ReLU wind tunnel](../../connection-to-the-wind-tunnel/fourier-and-relu-bridge/README.md) | **S9** Count the squiggles the target needs before choosing depth or width | changed since read |
| [Tent waves and hinges: the two wave families with ReLUs](../../connection-to-the-wind-tunnel/relu-tent-families/README.md) | **S6** Make the fast features small | changed since read |
| [How many different features a ReLU layer has at the training points](../../connection-to-the-wind-tunnel/relu-rank/README.md) | **S9** Count the squiggles the target needs before choosing depth or width | changed since read |
| [61. Double descent](../../connection-to-double-descent/double-descent/README.md) | **S1** Keep away from "as many parameters as training points"; **S4** Choose the side of the peak by how noisy the labels are; **S5** Under the peak, the best model is well short of the peak; **N1** Read a high peak as noise times an amplification, not as a broken model | changed since read |
| [Double descent, as the travel peak](../../connection-to-double-descent/double-descent-as-the-travel-peak/README.md) | **S1** Keep away from "as many parameters as training points"; **S2** With fixed data, go well past the threshold or stay well under it; **S6** Make the fast features small | changed since read |
| [Noise on the double descent curve: three readings](../../connection-to-double-descent/noise-on-double-descent/README.md) | **N1** Read a high peak as noise times an amplification, not as a broken model | changed since read |
| [The two sides of the double descent peak](../../connection-to-double-descent/double-descent-sides/README.md) | **S4** Choose the side of the peak by how noisy the labels are; **S5** Under the peak, the best model is well short of the peak | changed since read |
| [Denoising a dataset with double descent](../../connection-to-double-descent/denoising-with-double-descent/README.md) | **N2** Look for wrong labels with a small model and a large one, never one at the threshold; **N3** Recheck a flagged label. Do not delete the point; **N4** Judge a sample by where its pull lands; **N5** Do not expect distillation to clean the labels | changed since read |
| [Amplification and distillation](../../connection-to-double-descent/amplification/README.md) | **F5** Distil many steps into one only when each step shrinks distances | changed since read |
| [26. The perceptron, XOR and no free lunch](../../fundamentals-the-perceptron-xor-and-no-free-lunch/the-perceptron/README.md) | **D2** Write down the assumption that makes new inputs predictable; **D3** Expect the examples near the boundary to be the slow ones; **D6** When a flat boundary fails, add one lifted feature or one fold | changed since read |
| [The perceptron, XOR and no free lunch: nearness to a boundary](../../fundamentals-the-perceptron-xor-and-no-free-lunch/perceptron/README.md) | **D2** Write down the assumption that makes new inputs predictable; **D6** When a flat boundary fails, add one lifted feature or one fold | changed since read |
| [25. Classification](../../fundamentals-classification/classification/README.md) | **R4** With hard labels, give the loss a floor; **F4** Distil from soft labels | changed since read |
| [Cross-entropy: classification in the same picture](../../fundamentals-classification/cross-entropy/README.md) | **R4** With hard labels, give the loss a floor | changed since read |
| [32. Depth against width](../../fundamentals-depth-against-width/depth-against-width/README.md) | **S9** Count the squiggles the target needs before choosing depth or width | changed since read |
| [30. Signals through depth](../../fundamentals-signals-through-depth/signals-through-depth/README.md) | **A1** Initialise for a gain of one per layer; **A5** Where units die, use a leaky ReLU | changed since read |
| [17. The shortest trip](../../fundamentals-the-shortest-trip/the-shortest-trip/README.md) | **O11** Choose the starting weights knowing that training ends at the fit nearest to them | changed since read |
| [The trained path as a path of least action](../../fundamentals-the-shortest-trip/least-action/README.md) | **O11** Choose the starting weights knowing that training ends at the fit nearest to them | changed since read |
| [18. Strong directions first](../../fundamentals-strong-directions-first/strong-directions-first/README.md) | **O10** Expect the coarse pattern first, and do not read a plateau as the end; **T5** Trust one stopping step only when the strong patterns carry the signal | changed since read |
| [Spectral bias: strong directions first](../../fundamentals-strong-directions-first/spectral-bias/README.md) | **O10** Expect the coarse pattern first, and do not read a plateau as the end | changed since read |
| [43. Bias and variance](../../fundamentals-bias-and-variance/bias-and-variance/README.md) | **R2** Set the regulariser between the strength of the signal and of the noise | changed since read |
| [Bias and variance, and what the dial is](../../fundamentals-bias-and-variance/bias-variance/README.md) | **R2** Set the regulariser between the strength of the signal and of the noise | changed since read |
| [20. Weight decay and early stopping](../../fundamentals-weight-decay-and-early-stopping/weight-decay-and-early-stopping/README.md) | **R1** Use weight decay or early stopping as one tool with two handles; **R2** Set the regulariser between the strength of the signal and of the noise; **T1** Ask two questions apart: has training finished, and should it stop early?; **T4** With noisy labels, do not train to the end unless far past the threshold | changed since read |
| [When to stop training: what can be said formally](../../fundamentals-weight-decay-and-early-stopping/when-to-stop/README.md) | **T1** Ask two questions apart: has training finished, and should it stop early?; **T2** If the noise level is known, stop when the training residual reaches it; **T3** Otherwise set data aside and stop at its lowest error; **T4** With noisy labels, do not train to the end unless far past the threshold; **T5** Trust one stopping step only when the strong patterns carry the signal | changed since read |
| [21. Dropout, noise and other regularisers](../../fundamentals-dropout-noise-and-other-regularisers/dropout-and-noise/README.md) | **R3** Count dropout as weight decay; **R5** Read input noise as smoothing, and know its charge; **R6** Read mixup, adversarial training and stochastic depth as charges on slope; **F4** Distil from soft labels | changed since read |
| [Dropout is weight decay](../../fundamentals-dropout-noise-and-other-regularisers/dropout/README.md) | **R3** Count dropout as weight decay | changed since read |
| [22. Batches, small steps and budgets](../../fundamentals-batches-small-steps-and-budgets/batches-steps-and-budgets/README.md) | **S3** With data to spare, grow the model and the data together; **O3** Warm up, and change things in small steps; **O4** Double the batch and the learning rate together only while the rate is small | changed since read |
| [Batch size and learning rate](../../fundamentals-batches-small-steps-and-budgets/batch-size/README.md) | **O4** Double the batch and the learning rate together only while the rate is small | changed since read |
| [Many small steps](../../fundamentals-batches-small-steps-and-budgets/small-steps/README.md) | **O3** Warm up, and change things in small steps | changed since read |
| [Chinchilla: how to split a compute budget](../../fundamentals-batches-small-steps-and-budgets/compute-budget/README.md) | **S2** With fixed data, go well past the threshold or stay well under it; **S3** With data to spare, grow the model and the data together | changed since read |
| [23. Adam, AdamW and clipping](../../fundamentals-adam-adamw-and-clipping/adam-and-clipping/README.md) | **O5** With Adam, use AdamW, not an L2 penalty in the loss; **O6** Expect Adam to fit the weak directions, and the noise in them, sooner; **O7** Clip the gradient where one bad step is costly, and count the cost in steps; **O12** When training inside a subspace, expect a longer trip; **F6** Bound the effect of rounding the weights before you quantise | changed since read |
| [Rules for the step: Adam, clipping, low-rank training and rounding](../../fundamentals-adam-adamw-and-clipping/step-rules/README.md) | **O5** With Adam, use AdamW, not an L2 penalty in the loss; **O7** Clip the gradient where one bad step is costly, and count the cost in steps; **O12** When training inside a subspace, expect a longer trip; **F6** Bound the effect of rounding the weights before you quantise | changed since read |
| [31. Skips and normalisation](../../fundamentals-skips-and-normalisation/skips-and-normalisation/README.md) | **A3** For depth, use skip connections and normalisation together | changed since read |
| [Skip connections and normalisation, as polarizers](../../fundamentals-skips-and-normalisation/skip-and-norm/README.md) | **A3** For depth, use skip connections and normalisation together | changed since read |
| [33. Convolution](../../fundamentals-convolution/convolution/README.md) | **A7** Use convolution for local patterns, and count what each stride costs | changed since read |
| [Convolution, stride and upsampling](../../fundamentals-convolution/convolution-stride-and-upsampling/README.md) | **A7** Use convolution for local patterns, and count what each stride costs | changed since read |
| [36. Attention](../../fundamentals-attention/attention/README.md) | **X1** Keep skips and feed-forward layers around attention | changed since read |
| [Attention: a weighted average, and one step of training](../../fundamentals-attention/attention-one-step-of-training/README.md) | **X1** Keep skips and feed-forward layers around attention | changed since read |
| [54. Positions that carry over](../../connection-to-transformers/positions-that-carry-over/README.md) | **X2** For a pattern that should hold at any place, score the gap between positions; **X3** To go past the trained length, stretch only the slow position clocks | changed since read |
| [Long context: stretched positions, slow clocks, and attention as random waves](../../connection-to-transformers/long-context-positions/README.md) | **X3** To go past the trained length, stretch only the slow position clocks | changed since read |
| [55. Attending to less: long context, part 2](../../connection-to-transformers/attending-to-less/README.md) | **X4** Before using sparse attention, count its reach in layers; **X5** Before dropping tokens or passages, read off what it costs | changed since read |
| [Long context: five more bounds](../../connection-to-transformers/long-context-bounds/README.md) | **X2** For a pattern that should hold at any place, score the gap between positions; **X4** Before using sparse attention, count its reach in layers; **X8** Repeat an instruction once or twice, not ten times | changed since read |
| [56. Keeping what was computed](../../connection-to-transformers/keeping-what-was-computed/README.md) | **X6** Use the key-value cache freely; its price is memory; **X7** Merge stored tokens that have the same value, and add the log of the count | changed since read |
| [Long context: the dropped share and the key-value cache](../../connection-to-transformers/long-context/README.md) | **X5** Before dropping tokens or passages, read off what it costs; **X6** Use the key-value cache freely; its price is memory | changed since read |
| [57. Putting less in](../../connection-to-transformers/putting-less-in/README.md) | **X5** Before dropping tokens or passages, read off what it costs; **X10** A summary is safe only for the questions it keeps the answer to | changed since read |
| [Long context: putting less in, and carrying a state](../../connection-to-transformers/long-context-state/README.md) | **X7** Merge stored tokens that have the same value, and add the log of the count; **X9** To remember over `n` steps in a state, keep the forget gate within about `1 / n` of one; **X10** A summary is safe only for the questions it keeps the answer to | changed since read |
| [58. A state instead of a context](../../connection-to-transformers/a-state-instead-of-a-context/README.md) | **X9** To remember over `n` steps in a state, keep the forget gate within about `1 / n` of one | changed since read |
| [59. The prompt: saying it again, and working in steps](../../connection-to-transformers/the-prompt/README.md) | **X8** Repeat an instruction once or twice, not ten times | changed since read |
| [Long context: the recalled names checked against their sources](../../connection-to-transformers/long-context-sources/README.md) | **H4** Check a recalled name or number against its source | changed since read |
| [The position-score transformer](../../connection-to-transformers/position-score-transformer/README.md) | **X2** For a pattern that should hold at any place, score the gap between positions | changed since read |
| [A continuous Q, K and V: thinning the keys](../../connection-to-transformers/thinned-keys/README.md) | **X7** Merge stored tokens that have the same value, and add the log of the count | changed since read |
| [Looped transformers, as the wind tunnel in a loop](../../connection-to-transformers/looped-transformers/README.md) | **A13** Loop a layer only when the work is one step repeated; **Q3** For a harder question, add loops or steps, not samples | changed since read |
| [Test-time compute: three ways to spend more on one question](../../connection-to-transformers/test-time-compute/README.md) | **E2** Ensemble when the members disagree, and expect only the noise to fall; **Q1** Vote only when one sample is right more than half the time; **Q2** With an exact checker, retry; **Q3** For a harder question, add loops or steps, not samples | changed since read |
| [19. The largest step](../../connection-to-how-training-works/the-largest-step/README.md) | **O1** Keep the learning rate times the sharpness below 2; **O2** If training is slow, look at how uneven the strengths are; **O3** Warm up, and change things in small steps | changed since read |
| [The edge of stability](../../connection-to-how-training-works/edge-of-stability/README.md) | **O1** Keep the learning rate times the sharpness below 2 | changed since read |
| [44. Benign overfitting](../../connection-to-generalisation-and-robustness/benign-overfitting/README.md) | **S10** If you fit noisy labels exactly, have many spare features | changed since read |
| [Benign overfitting: fitting the noise without paying for it](../../connection-to-generalisation-and-robustness/fitting-the-noise-without-paying/README.md) | **S10** If you fit noisy labels exactly, have many spare features | changed since read |
| [45. Pruning and forgetting](../../connection-to-generalisation-and-robustness/pruning-and-forgetting/README.md) | **F1** Fine-tune gently; **F2** To see what later training can disturb least, sort by strength; **F3** Prune the weights that carry no strength in the directions the labels use | changed since read |
| [Stubbornness and steadfastness: two orders, one ellipse](../../connection-to-generalisation-and-robustness/stubborn-and-steadfast/README.md) | **F2** To see what later training can disturb least, sort by strength | changed since read |
| [Lottery tickets: what pruning costs](../../connection-to-generalisation-and-robustness/lottery-ticket/README.md) | **F3** Prune the weights that carry no strength in the directions the labels use | changed since read |
| [46. The dimpled manifold](../../connection-to-generalisation-and-robustness/the-dimpled-manifold/README.md) | **A11** Hold the slope down where robustness matters | changed since read |
| [The dimpled manifold, in the squiggly line picture](../../connection-to-generalisation-and-robustness/dimpled-manifold/README.md) | **A11** Hold the slope down where robustness matters | changed since read |
| [37. Ensembles and the ideal denoiser](../../connection-to-ensembles-and-diffusion/ensembles-and-the-denoiser/README.md) | **E2** Ensemble when the members disagree, and expect only the noise to fall; **G3** Check a diffusion model for copies of its training set | changed since read |
| [Averages: ensembles, weight averaging and the ideal denoiser](../../connection-to-ensembles-and-diffusion/averaging/README.md) | **E2** Ensemble when the members disagree, and expect only the noise to fall; **G3** Check a diffusion model for copies of its training set | changed since read |
| [38. Mixing: graphs, noise schedules and guidance](../../connection-to-ensembles-and-diffusion/mixing/README.md) | **D4** With a few wild labels, use absolute error; **A9** Do not expect an averaging layer to add detail; **G4** Use guidance knowing it is the one step that leaves the examples' span | changed since read |
| [Mixing: graph networks, diffusion schedules, augmentation, guidance](../../connection-to-ensembles-and-diffusion/mixing-graphs-diffusion-augmentation/README.md) | **D4** With a few wild labels, use absolute error; **G4** Use guidance knowing it is the one step that leaves the examples' span | changed since read |
| [49. Parity is a zigzag](../../connection-to-famous-problems/parity-is-a-zigzag/README.md) | **S9** Count the squiggles the target needs before choosing depth or width | changed since read |
| [11. The lift](../../connection-to-the-shape-of-a-network/the-lift/README.md) | **D5** Lift the input when the target is squiggly, and choose the top frequency on purpose | changed since read |
| [Squiggly below, flat above: the kernel trick](../../connection-to-the-shape-of-a-network/kernel-trick/README.md) | **D5** Lift the input when the target is squiggly, and choose the top frequency on purpose | changed since read |
| [The Fourier lift: Fourier features, position signals and convolution](../../connection-to-the-shape-of-a-network/fourier-lift/README.md) | **D5** Lift the input when the target is squiggly, and choose the top frequency on purpose | changed since read |
| [Radial basis functions: the width of a bump is its slope](../../connection-to-the-shape-of-a-network/radial-basis/README.md) | **D5** Lift the input when the target is squiggly, and choose the top frequency on purpose; **A14** Treat frequency, bump width, stride and temperature as one dial | changed since read |
| [Position embeddings](../../connection-to-the-shape-of-a-network/position-embeddings/README.md) | **X2** For a pattern that should hold at any place, score the gap between positions | changed since read |
| [28. The slope of a network](../../connection-to-the-shape-of-a-network/the-slope-of-a-network/README.md) | **A1** Initialise for a gain of one per layer; **A11** Hold the slope down where robustness matters | changed since read |
| [How steep a network can be, and what that slope costs](../../connection-to-the-shape-of-a-network/network-slope/README.md) | **A11** Hold the slope down where robustness matters; **E5** Calibrate with a temperature after training | changed since read |
| [29. The distance field](../../connection-to-the-shape-of-a-network/the-distance-field/README.md) | **A12** For a shape, learn the distance field and step by its value | changed since read |
| [Signed distance functions](../../connection-to-the-shape-of-a-network/signed-distance/README.md) | **A12** For a shape, learn the distance field and step by its value | changed since read |
| [34. Capacity and compression](../../connection-to-the-shape-of-a-network/capacity-and-compression/README.md) | **S2** With fixed data, go well past the threshold or stay well under it; **S8** Count one parameter for each arbitrary label you must store; **E4** Treat a log-loss below the entropy of the data as a bug; **A8** Do not make the layer before the scores narrower than the table you want | changed since read |
| [Storage capacity: what a network can memorise](../../connection-to-the-shape-of-a-network/capacity/README.md) | **S8** Count one parameter for each arbitrary label you must store | changed since read |
| [The information bottleneck, by counting](../../connection-to-the-shape-of-a-network/information-bottleneck/README.md) | **A8** Do not make the layer before the scores narrower than the table you want | changed since read |
| [Compression: folds, code length and travel](../../connection-to-the-shape-of-a-network/code-length/README.md) | **E4** Treat a log-loss below the entropy of the data as a bug | changed since read |
| [35. The landscape: connected fits and collapsed classes](../../connection-to-the-shape-of-a-network/the-landscape/README.md) | **E3** Line the units up before averaging the weights of two networks | changed since read |
| [Mode connectivity: when two fits are joined by a straight line](../../connection-to-the-shape-of-a-network/mode-connectivity/README.md) | **E3** Line the units up before averaging the weights of two networks | changed since read |
| [Squiggles per parameter: steps, ramps, leaky ramps, folds and waves](../../connection-to-the-shape-of-a-network/squiggles-per-parameter/README.md) | **S9** Count the squiggles the target needs before choosing depth or width | changed since read |
| [24. Symmetry: flat minima and normalisation](../../connection-to-regularisation-losses-and-games/symmetry/README.md) | **A4** At depth, prefer pre-norm; **O8** Do not compare models by sharpness alone; **O9** On weights that feed a normalisation, read weight decay as a step-size control | changed since read |
| [Flat minima: flatter is farther](../../connection-to-regularisation-losses-and-games/flat-minima/README.md) | **O8** Do not compare models by sharpness alone | changed since read |
| [Symmetries: changes to the weights that leave the line alone](../../connection-to-regularisation-losses-and-games/symmetries-of-the-weights/README.md) | **A4** At depth, prefer pre-norm; **O9** On weights that feed a normalisation, read weight decay as a step-size control | changed since read |
| [27. Two players: the GAN game](../../connection-to-regularisation-losses-and-games/two-players/README.md) | **G1** In a GAN, hold the critic to slope one; **G2** Expect two players that step together to spiral | changed since read |
| [The GAN game: the best critic, and why the players spiral](../../connection-to-regularisation-losses-and-games/gan-game/README.md) | **G1** In a GAN, hold the critic to slope one; **G2** Expect two players that step together to spiral | changed since read |
| [39. Hard choices and temperature](../../connection-to-similarity-and-counting/hard-choices-and-temperature/README.md) | **E5** Calibrate with a temperature after training; **G5** Use temperature as the one dial between quality and variety; **G6** Do not trust a straight-through gradient to point the right way | changed since read |
| [40. Neighbours](../../connection-to-similarity-and-counting/neighbours/README.md) | **D1** Where the target is steep, plan for more data | changed since read |
| [Nearness in use: neighbours, k-means, contrastive learning](../../connection-to-similarity-and-counting/nearness-in-use/README.md) | **D1** Where the target is steep, plan for more data | changed since read |
| [41. Counting](../../connection-to-similarity-and-counting/counting/README.md) | **A10** Do not ask an average to count | changed since read |
| [Counting: why a model can draw six fingers](../../connection-to-similarity-and-counting/counting-six-fingers/README.md) | **A10** Do not ask an average to count | changed since read |
| [42. Same kernel, same predictions](../../connection-to-similarity-and-counting/same-kernel/README.md) | **E1** Compare two learners by their kernels before their architectures | changed since read |
| [Same kernel, same predictions](../../connection-to-similarity-and-counting/same-kernel-early-access/README.md) | **E1** Compare two learners by their kernels before their architectures | changed since read |
| [51. Sums of waves and fractal curves](../../connection-to-surfaces-and-waves/the-wave-series/README.md) | **S6** Make the fast features small | changed since read |
| [Is a Fourier series a fractal?](../../connection-to-surfaces-and-waves/fourier-fractal/README.md) | **S6** Make the fast features small | changed since read |
| [52. Heat: smoothing as a way to be less steep](../../connection-to-heat-and-smoothing/heat/README.md) | **R5** Read input noise as smoothing, and know its charge | changed since read |
| [Heat and the squiggly line](../../connection-to-heat-and-smoothing/heat-equation/README.md) | **R5** Read input noise as smoothing, and know its charge | changed since read |
| [53. Gated layers: SwiGLU, products and squiggles](../../connection-to-gated-layers/gated-layers/README.md) | **A6** Where the target needs products, use a gated layer | changed since read |
| [12. Layers as polarizers](../../connection-to-exotic-hardware-light-and-rubber/polarizers/README.md) | **A3** For depth, use skip connections and normalisation together; **A5** Where units die, use a leaky ReLU | changed since read |
| [13. One factor, again and again](../../a-map/one-factor/README.md) | **O1** Keep the learning rate times the sharpness below 2; **O10** Expect the coarse pattern first, and do not read a plateau as the end | changed since read |
| [14. Three ways to combine slope](../../a-map/combining-slope/README.md) | **A3** For depth, use skip connections and normalisation together; **A9** Do not expect an averaging layer to add detail | changed since read |
| [15. Averages](../../a-map/averages/README.md) | **A9** Do not expect an averaging layer to add detail; **X1** Keep skips and feed-forward layers around attention; **G3** Check a diffusion model for copies of its training set | changed since read |
| [16. New inputs](../../a-map/new-inputs/README.md) | **S10** If you fit noisy labels exactly, have many spare features | changed since read |
| [Insights: what the proofs have in common](../../a-map/insights/README.md) | **A14** Treat frequency, bump width, stride and temperature as one dial; **R4** With hard labels, give the loss a floor; **A9** Do not expect an averaging layer to add detail | changed since read |
| [9. Travel](../../why-networks-obey-it/travel/README.md) | **S7** Do not expect a bigger model to start with a lower loss | changed since read |
| [10. The kernel](../../why-networks-obey-it/the-kernel/README.md) | **S1** Keep away from "as many parameters as training points"; **E1** Compare two learners by their kernels before their architectures | changed since read |
| [Training can use the nearness, once the phase matches](../../details-the-theorem/phase-matching/README.md) | **S7** Do not expect a bigger model to start with a lower loss | changed since read |
| [The squiggly line theorem, without the sines](../../details-the-theorem/general-theorem/README.md) | **S7** Do not expect a bigger model to start with a lower loss | changed since read |
| [Resolution of the Squiggly Line Conjecture](../../details-folds/RESOLUTION/README.md) | **S7** Do not expect a bigger model to start with a lower loss; **H2** Check that a metric measures what its name says | changed since read |
| [Experiment Log — full re-run, 19 September 2026](../../details-folds/EXPERIMENT_LOG/README.md) | **H1** Write the prediction and the stop rule before the run, and report a failed one as failed; **H3** Size the sampling grid for the steepest curve, and report the vertical error beside any distance | changed since read |
| [What adding parameters changes, in plain words](../../details-travel/fourier-parameters/README.md) | **S7** Do not expect a bigger model to start with a lower loss | changed since read |
| [A loss that measures travel](../../details-travel/travel-loss/README.md) | **S7** Do not expect a bigger model to start with a lower loss | changed since read |
| [A chain of Markov chains](../../details-the-kernel/chain-of-markov-chains/README.md) | **A9** Do not expect an averaging layer to add detail | changed since read |
| [Literature Survey: Squiggly Line Conjecture](../../what-is-not-here/literature-survey/README.md) | **H4** Check a recalled name or number against its source | changed since read |
| [An audit of the connections](../../what-is-not-here/an-audit-of-the-connections/README.md) | **H5** Say what kind of connection a claim is | changed since read |

## Pages with no rule of thumb

A page is here on purpose, with the reason. A page with neither a rule nor a reason fails the check.

| Page | Why no rule comes from it | Read |
|---|---|---|
| [The Squiggly Line Theorem: A Guided Tour of the Proofs](../../README.md) | the contents page of the book | changed since read |
| [Preface](../../front-and-back-matter/preface/README.md) | the preface: what the book is and how it was made | changed since read |
| [Preliminaries: the words, with pictures](../../front-and-back-matter/preliminaries/README.md) | definitions and notation only; the rules that use them cite the chapters | changed since read |
| [48. The waves of the primes](../../connection-to-famous-problems/the-waves-of-the-primes/README.md) | number theory; no statement about training | changed since read |
| [The squiggly line and the Riemann zeta function](../../connection-to-famous-problems/riemann-hypothesis/README.md) | number theory; no statement about training | changed since read |
| [Neural collapse: why the classes end up on a simplex](../../connection-to-the-shape-of-a-network/neural-collapse/README.md) | explains an observation (classes end on a centred simplex); it gives nothing to do | changed since read |
| [A trained plate between two polarizers](../../connection-to-exotic-hardware-light-and-rubber/polarizer-classifier/README.md) | an optical device, not a training run; its predictions and failures are reported on the page | changed since read |
| [Squeezed rubber discs as plates you can set by hand](../../connection-to-exotic-hardware-light-and-rubber/rubber-discs/README.md) | notes on a video about photoelastic discs; every statement is recalled | changed since read |
| [A plate of squeezed rubber discs: how one disc works](../../connection-to-exotic-hardware-light-and-rubber/rubber-disc-plate/README.md) | the optics of one rubber disc | changed since read |
| [Rubber discs packed in a frame: the pressure comes from the walls](../../connection-to-exotic-hardware-light-and-rubber/packed-discs/README.md) | optical hardware: which settings a plate of packed discs has | changed since read |
| [2. How to read a proof here](../../reading-the-proofs/reading-a-proof/README.md) | how to read a Lean proof; nothing about training | changed since read |
| [Which theorems need no axiom](../../reading-the-proofs/lean-axioms/README.md) | a count of the axioms the proofs use | changed since read |
| [47. What is not here](../../what-is-not-here/what-is-not-here/README.md) | a list of what the book does not cover | changed since read |
| [Supporting proofs](../../what-is-not-here/supporting-proofs/README.md) | a list of the proofs by topic and by paper | changed since read |
| [Wishlist and open problems](../../what-is-not-here/wishlist/README.md) | a list of what is not proved yet | changed since read |
| [Glossary](../../front-and-back-matter/glossary/README.md) | the glossary | changed since read |
| [Theorem index](../../notes/theorem-index.md) | written by a script from the Lean sources | not followed |
| [References](../../front-and-back-matter/references/README.md) | the list of references | changed since read |
| [How to cite this book](../../front-and-back-matter/how-to-cite/README.md) | how to cite the book | changed since read |
| [License](../../front-and-back-matter/license/README.md) | the licence | changed since read |
| [Early access pages](../../notes/README.md) | written by a script: the list of the notes | not followed |

## Run it yourself

```bash
python scripts/rules_of_thumb.py index --check   # is this page up to date, and is every page covered?
python scripts/rules_of_thumb.py stale           # which pages changed since they were read?
```
