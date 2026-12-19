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
- **Pages changed since their rules were collected:** 98.
- **Page hash:** twelve hex digits of the page's text, recorded in `pages-read.tsv` when its rules were
  collected. A page whose text no longer has that hash is marked "changed since read"; its rules may need to change.

## Pages changed since their rules were collected

Read these again, change the checklist if their rules changed, and then run
`python scripts/rules_of_thumb.py mark-read` on them.

- [The Squiggly Line Theorem: A Guided Tour of the Proofs](../../README.md): `cf269e82f073` now `9036ee267aff`
- [Preliminaries: the words, with pictures](../../front-and-back-matter/preliminaries/README.md): `7ca31a6f3370` now `5b6bf4655924`
- [1. Two distances](../../the-squiggly-line-theorem/two-distances/README.md): `d9190336ce34` now `8e9cf7d26608`
- [50. The egg carton](../../connection-to-egg-cartons/the-egg-carton/README.md): `5d736adee0a3` now `9081abf9526d`
- [60. The egg carton transformer](../../connection-to-egg-cartons/the-egg-carton-transformer/README.md): `508bf4251d55` now `310c2007cc1b`
- [Double descent for the egg carton](../../connection-to-egg-cartons/double-descent-egg-carton/README.md): `d50f5c67d9b6` now `7da9662e8092`
- [8. Folds](../../connection-to-the-wind-tunnel/folds/README.md): `4f26282bc4fa` now `53fbd6926c39`
- [The wind tunnel, in plain words](../../connection-to-the-wind-tunnel/wind-tunnel-and-polarizers/README.md): `d2ec4820e739` now `d5d868fe3a42`
- [The bridge between the Fourier model and the ReLU wind tunnel](../../connection-to-the-wind-tunnel/fourier-and-relu-bridge/README.md): `72802a1be126` now `3288cbd8cdfe`
- [Tent waves and hinges: the two wave families with ReLUs](../../connection-to-the-wind-tunnel/relu-tent-families/README.md): `e6fe6c482345` now `f29f4794f688`
- [How many different features a ReLU layer has at the training points](../../connection-to-the-wind-tunnel/relu-rank/README.md): `0dd7893708a0` now `6e03339f3af6`
- [61. Double descent](../../connection-to-double-descent/double-descent/README.md): `f00565ea90b6` now `a06e11ef63d9`
- [Noise on the double descent curve: three readings](../../connection-to-double-descent/noise-on-double-descent/README.md): `c8e23492e53a` now `5bc239fac8db`
- [The two sides of the double descent peak](../../connection-to-double-descent/double-descent-sides/README.md): `e9d0eafddcda` now `d0f141fd4429`
- [Denoising a dataset with double descent](../../connection-to-double-descent/denoising-with-double-descent/README.md): `b86f5312b227` now `e394733b2b5d`
- [Amplification and distillation](../../connection-to-double-descent/amplification/README.md): `6e332dc86186` now `39dfe2115318`
- [26. The perceptron, XOR and no free lunch](../../fundamentals-the-perceptron-xor-and-no-free-lunch/the-perceptron/README.md): `6d5ce826353e` now `bac2cea5cc13`
- [25. Classification](../../fundamentals-classification/classification/README.md): `1b3a06429311` now `df7b30d582b7`
- [32. Depth against width](../../fundamentals-depth-against-width/depth-against-width/README.md): `6f63ea93b2c9` now `f52d62c71e6b`
- [30. Signals through depth](../../fundamentals-signals-through-depth/signals-through-depth/README.md): `5414a354dc35` now `d80f5024f0d1`
- [18. Strong directions first](../../fundamentals-strong-directions-first/strong-directions-first/README.md): `1da06ac7e91f` now `d4fa98d1504b`
- [Spectral bias: strong directions first](../../fundamentals-strong-directions-first/spectral-bias/README.md): `c2b8002c9e06` now `5801d5101fee`
- [Bias and variance, and what the dial is](../../fundamentals-bias-and-variance/bias-variance/README.md): `89c47cfeaf22` now `d9ce342f79be`
- [20. Weight decay and early stopping](../../fundamentals-weight-decay-and-early-stopping/weight-decay-and-early-stopping/README.md): `28fed55207eb` now `d04c409bf9ce`
- [When to stop training: what can be said formally](../../fundamentals-weight-decay-and-early-stopping/when-to-stop/README.md): `b7be0bd652a5` now `c8018cc168fa`
- [21. Dropout, noise and other regularisers](../../fundamentals-dropout-noise-and-other-regularisers/dropout-and-noise/README.md): `33ef3e313826` now `93fb9e68309f`
- [22. Batches, small steps and budgets](../../fundamentals-batches-small-steps-and-budgets/batches-steps-and-budgets/README.md): `4bdc80dd17cd` now `7580be41ce0c`
- [Batch size and learning rate](../../fundamentals-batches-small-steps-and-budgets/batch-size/README.md): `6c5a37c9ed30` now `e936e55be550`
- [Many small steps](../../fundamentals-batches-small-steps-and-budgets/small-steps/README.md): `7952af4f9156` now `9014e8cbd631`
- [31. Skips and normalisation](../../fundamentals-skips-and-normalisation/skips-and-normalisation/README.md): `84e74d1d2ba9` now `3962850aa06e`
- [Skip connections and normalisation, as polarizers](../../fundamentals-skips-and-normalisation/skip-and-norm/README.md): `70e4c8830647` now `88334866097f`
- [33. Convolution](../../fundamentals-convolution/convolution/README.md): `8876daea7cb7` now `f1199af0d7cb`
- [Convolution, stride and upsampling](../../fundamentals-convolution/convolution-stride-and-upsampling/README.md): `a0444427b2c1` now `c439317c64ff`
- [36. Attention](../../fundamentals-attention/attention/README.md): `746eaa2bd81f` now `f232f952d1d8`
- [Attention: a weighted average, and one step of training](../../fundamentals-attention/attention-one-step-of-training/README.md): `06b44c636877` now `d48c74024a5b`
- [54. Positions that carry over](../../connection-to-transformers/positions-that-carry-over/README.md): `d228beee3d87` now `c8cb1b95dea4`
- [Long context: stretched positions, slow clocks, and attention as random waves](../../connection-to-transformers/long-context-positions/README.md): `5ca5a4d14fea` now `ce032df13026`
- [55. Attending to less: long context, part 2](../../connection-to-transformers/attending-to-less/README.md): `e8aa34723a24` now `e340f09187ee`
- [Long context: five more bounds](../../connection-to-transformers/long-context-bounds/README.md): `01f950ce778e` now `07ec05649121`
- [57. Putting less in](../../connection-to-transformers/putting-less-in/README.md): `2f2f4f5c7e25` now `c816d9f253fe`
- [Long context: putting less in, and carrying a state](../../connection-to-transformers/long-context-state/README.md): `e65b62a36598` now `b6719b5f48e6`
- [58. A state instead of a context](../../connection-to-transformers/a-state-instead-of-a-context/README.md): `3be76c1eda65` now `51e47e8083cf`
- [59. The prompt: saying it again, and working in steps](../../connection-to-transformers/the-prompt/README.md): `ee8ac04e7709` now `46d6c33d745f`
- [Looped transformers, as the wind tunnel in a loop](../../connection-to-transformers/looped-transformers/README.md): `3232dc255e41` now `7d53e0a0de7d`
- [Test-time compute: three ways to spend more on one question](../../connection-to-transformers/test-time-compute/README.md): `01c6d3ba59ca` now `158a3ff1054a`
- [The edge of stability](../../connection-to-how-training-works/edge-of-stability/README.md): `aef28aa093da` now `00d9d40dc592`
- [44. Benign overfitting](../../connection-to-generalisation-and-robustness/benign-overfitting/README.md): `7379cf1ff583` now `5af3979b2c8b`
- [45. Pruning and forgetting](../../connection-to-generalisation-and-robustness/pruning-and-forgetting/README.md): `7c4e51693f55` now `ce1cada147ec`
- [Stubbornness and steadfastness: two orders, one ellipse](../../connection-to-generalisation-and-robustness/stubborn-and-steadfast/README.md): `a13500ac4978` now `d9e7d3bbc091`
- [46. The dimpled manifold](../../connection-to-generalisation-and-robustness/the-dimpled-manifold/README.md): `2386b5e41468` now `fd9071902f0a`
- [38. Mixing: graphs, noise schedules and guidance](../../connection-to-ensembles-and-diffusion/mixing/README.md): `8ce37aed791a` now `e18297775706`
- [Mixing: graph networks, diffusion schedules, augmentation, guidance](../../connection-to-ensembles-and-diffusion/mixing-graphs-diffusion-augmentation/README.md): `8031eabc7da3` now `2959844131a4`
- [48. The waves of the primes](../../connection-to-famous-problems/the-waves-of-the-primes/README.md): `6f24911036da` now `9681d63f1840`
- [The squiggly line and the Riemann zeta function](../../connection-to-famous-problems/riemann-hypothesis/README.md): `207e73f9be67` now `01cdf5b4a703`
- [49. Parity is a zigzag](../../connection-to-famous-problems/parity-is-a-zigzag/README.md): `5f8b1498f8e8` now `14f72d31a203`
- [11. The lift](../../connection-to-the-shape-of-a-network/the-lift/README.md): `51facb83fe4e` now `7d4308522f06`
- [The Fourier lift: Fourier features, position signals and convolution](../../connection-to-the-shape-of-a-network/fourier-lift/README.md): `b33f2d789c45` now `6172c5dae6e2`
- [Radial basis functions: the width of a bump is its slope](../../connection-to-the-shape-of-a-network/radial-basis/README.md): `c7ada9580c82` now `2bebecb27378`
- [Position embeddings](../../connection-to-the-shape-of-a-network/position-embeddings/README.md): `c8b741592534` now `3035d3cabf3e`
- [How steep a network can be, and what that slope costs](../../connection-to-the-shape-of-a-network/network-slope/README.md): `b469a81e471e` now `3b8c359cb08b`
- [34. Capacity and compression](../../connection-to-the-shape-of-a-network/capacity-and-compression/README.md): `f2b8b98054bd` now `a28d6775e792`
- [Storage capacity: what a network can memorise](../../connection-to-the-shape-of-a-network/capacity/README.md): `542b790634d5` now `453d8197b593`
- [35. The landscape: connected fits and collapsed classes](../../connection-to-the-shape-of-a-network/the-landscape/README.md): `16124c90c15b` now `75721ad50c76`
- [Neural collapse: why the classes end up on a simplex](../../connection-to-the-shape-of-a-network/neural-collapse/README.md): `8b147a8e3e4f` now `5aa12cc9be57`
- [24. Symmetry: flat minima and normalisation](../../connection-to-regularisation-losses-and-games/symmetry/README.md): `139c818712d1` now `a11f0c91b738`
- [27. Two players: the GAN game](../../connection-to-regularisation-losses-and-games/two-players/README.md): `cd10b411b82b` now `a043fd7836e1`
- [39. Hard choices and temperature](../../connection-to-similarity-and-counting/hard-choices-and-temperature/README.md): `8db67dbd6c4f` now `093d19c437b4`
- [40. Neighbours](../../connection-to-similarity-and-counting/neighbours/README.md): `c0e211a38553` now `87d53786086d`
- [41. Counting](../../connection-to-similarity-and-counting/counting/README.md): `fa1ddc72e687` now `8ae596c308db`
- [Counting: why a model can draw six fingers](../../connection-to-similarity-and-counting/counting-six-fingers/README.md): `9bb26463a263` now `0f4867ab749d`
- [42. Same kernel, same predictions](../../connection-to-similarity-and-counting/same-kernel/README.md): `9ebf87d7ce6c` now `e0a617c5c847`
- [51. Sums of waves and fractal curves](../../connection-to-surfaces-and-waves/the-wave-series/README.md): `d79797d79067` now `acff29c0763d`
- [52. Heat: smoothing as a way to be less steep](../../connection-to-heat-and-smoothing/heat/README.md): `26ba72609e9c` now `94764959202e`
- [53. Gated layers: SwiGLU, products and squiggles](../../connection-to-gated-layers/gated-layers/README.md): `27da659619fa` now `933f307bc250`
- [12. Layers as polarizers](../../connection-to-exotic-hardware-light-and-rubber/polarizers/README.md): `499ac0d159ac` now `40050f561c5a`
- [Squeezed rubber discs as plates you can set by hand](../../connection-to-exotic-hardware-light-and-rubber/rubber-discs/README.md): `458728e29c2e` now `809b71bad172`
- [A plate of squeezed rubber discs: how one disc works](../../connection-to-exotic-hardware-light-and-rubber/rubber-disc-plate/README.md): `6626fa1a4ec0` now `30f027930350`
- [Rubber discs packed in a frame: the pressure comes from the walls](../../connection-to-exotic-hardware-light-and-rubber/packed-discs/README.md): `b0c112846d81` now `cd8cef74009a`
- [13. One factor, again and again](../../a-map/one-factor/README.md): `d7cad77d52c1` now `505248d1e4db`
- [14. Three ways to combine slope](../../a-map/combining-slope/README.md): `7cc63ee306b0` now `ae6b09bdb378`
- [15. Averages](../../a-map/averages/README.md): `054e5cfe4647` now `c9db16b1376f`
- [16. New inputs](../../a-map/new-inputs/README.md): `744806aff6d9` now `29fc5382bf6d`
- [Insights: what the proofs have in common](../../a-map/insights/README.md): `c237abcb3728` now `3d10ed24c6de`
- [9. Travel](../../why-networks-obey-it/travel/README.md): `08941da1e809` now `cb919fbdab10`
- [10. The kernel](../../why-networks-obey-it/the-kernel/README.md): `9f65f1046453` now `ff872be1d8ae`
- [Training can use the nearness, once the phase matches](../../details-the-theorem/phase-matching/README.md): `c6f83d1fb185` now `df16d53bcd8b`
- [Resolution of the Squiggly Line Conjecture](../../details-folds/RESOLUTION/README.md): `4574da3bcbf6` now `1d5a2fd97b68`
- [Experiment Log — full re-run, 19 September 2026](../../details-folds/EXPERIMENT_LOG/README.md): `db076d20eeac` now `1ecfda4f45ad`
- [What adding parameters changes, in plain words](../../details-travel/fourier-parameters/README.md): `b0f0ce78872b` now `a28f084f48d4`
- [2. How to read a proof here](../../reading-the-proofs/reading-a-proof/README.md): `9236e23b1daf` now `3545b933e664`
- [Which theorems need no axiom](../../reading-the-proofs/lean-axioms/README.md): `c892d434b488` now `9fddee13e409`
- [47. What is not here](../../what-is-not-here/what-is-not-here/README.md): `d7dc94f86ac9` now `35c0f54c6a48`
- [Supporting proofs](../../what-is-not-here/supporting-proofs/README.md): `44d48946522c` now `9a73bd885ead`
- [Wishlist and open problems](../../what-is-not-here/wishlist/README.md): `179b420e8ce3` now `461ba32489b1`
- [Literature Survey: Squiggly Line Conjecture](../../what-is-not-here/literature-survey/README.md): `b7a57efe6e2f` now `6fec8f1275cc`
- [An audit of the connections](../../what-is-not-here/an-audit-of-the-connections/README.md): `20e47717e67e` now `b2a37fb9b45a`
- [References](../../front-and-back-matter/references/README.md): `6d8336f75832` now `94f4b8a69703`
- [License](../../front-and-back-matter/license/README.md): `ca74891f0d2e` now `1e34d97fe7f5`

## Page by page

| Page | Rules of thumb collected from it | Read | Page hash when read |
|---|---|---|---|
| [1. Two distances](../../the-squiggly-line-theorem/two-distances/README.md) | **S7** Do not expect a bigger model to start with a lower loss; **H3** Size the sampling grid for the steepest curve, and report the vertical error beside any distance | changed since read | `d9190336ce34` now `8e9cf7d26608` |
| [3. Slope](../../the-squiggly-line-theorem/slope/README.md) | **D1** Where the target is steep, plan for more data | current | `904c771a4762` |
| [4. Nearness](../../the-squiggly-line-theorem/nearness/README.md) | **H3** Size the sampling grid for the steepest curve, and report the vertical error beside any distance; **A12** For a shape, learn the distance field and step by its value | current | `bd9f1718e848` |
| [5. What the loss cannot see](../../the-squiggly-line-theorem/the-blind-loss/README.md) | **S7** Do not expect a bigger model to start with a lower loss; **A2** Set the last bias to zero before comparing the starting loss across widths | current | `83ec27b7652c` |
| [6. The theorem for sines](../../the-squiggly-line-theorem/the-sine/README.md) | **S7** Do not expect a bigger model to start with a lower loss | current | `bbe3ba5d4fa2` |
| [7. The theorem for any function](../../the-squiggly-line-theorem/any-function/README.md) | **S7** Do not expect a bigger model to start with a lower loss; **A14** Treat frequency, bump width, stride and temperature as one dial | current | `29d2e7452749` |
| [50. The egg carton](../../connection-to-egg-cartons/the-egg-carton/README.md) | **S7** Do not expect a bigger model to start with a lower loss | changed since read | `5d736adee0a3` now `9081abf9526d` |
| [The egg carton with no dominant term: closer, in distribution](../../connection-to-egg-cartons/hyper-egg-carton-reach/README.md) | **S7** Do not expect a bigger model to start with a lower loss | current | `1279037da18f` |
| [60. The egg carton transformer](../../connection-to-egg-cartons/the-egg-carton-transformer/README.md) | **X2** For a pattern that should hold at any place, score the gap between positions | changed since read | `508bf4251d55` now `310c2007cc1b` |
| [Double descent for the egg carton](../../connection-to-egg-cartons/double-descent-egg-carton/README.md) | **S6** Make the fast features small; **H1** Write the prediction and the stop rule before the run, and report a failed one as failed | changed since read | `d50f5c67d9b6` now `7da9662e8092` |
| [8. Folds](../../connection-to-the-wind-tunnel/folds/README.md) | **S9** Count the squiggles the target needs before choosing depth or width | changed since read | `4f26282bc4fa` now `53fbd6926c39` |
| [The wind tunnel, in plain words](../../connection-to-the-wind-tunnel/wind-tunnel-and-polarizers/README.md) | **A3** For depth, use skip connections and normalisation together | changed since read | `d2ec4820e739` now `d5d868fe3a42` |
| [The bridge between the Fourier model and the ReLU wind tunnel](../../connection-to-the-wind-tunnel/fourier-and-relu-bridge/README.md) | **S9** Count the squiggles the target needs before choosing depth or width | changed since read | `72802a1be126` now `3288cbd8cdfe` |
| [Tent waves and hinges: the two wave families with ReLUs](../../connection-to-the-wind-tunnel/relu-tent-families/README.md) | **S6** Make the fast features small | changed since read | `e6fe6c482345` now `f29f4794f688` |
| [How many different features a ReLU layer has at the training points](../../connection-to-the-wind-tunnel/relu-rank/README.md) | **S9** Count the squiggles the target needs before choosing depth or width | changed since read | `0dd7893708a0` now `6e03339f3af6` |
| [61. Double descent](../../connection-to-double-descent/double-descent/README.md) | **S1** Keep away from "as many parameters as training points"; **S4** Choose the side of the peak by how noisy the labels are; **S5** Under the peak, the best model is well short of the peak; **N1** Read a high peak as noise times an amplification, not as a broken model | changed since read | `f00565ea90b6` now `a06e11ef63d9` |
| [Double descent, as the travel peak](../../connection-to-double-descent/double-descent-as-the-travel-peak/README.md) | **S1** Keep away from "as many parameters as training points"; **S2** With fixed data, go well past the threshold or stay well under it; **S6** Make the fast features small | current | `e1fa2a9ef2c0` |
| [Noise on the double descent curve: three readings](../../connection-to-double-descent/noise-on-double-descent/README.md) | **N1** Read a high peak as noise times an amplification, not as a broken model | changed since read | `c8e23492e53a` now `5bc239fac8db` |
| [The two sides of the double descent peak](../../connection-to-double-descent/double-descent-sides/README.md) | **S4** Choose the side of the peak by how noisy the labels are; **S5** Under the peak, the best model is well short of the peak | changed since read | `e9d0eafddcda` now `d0f141fd4429` |
| [Denoising a dataset with double descent](../../connection-to-double-descent/denoising-with-double-descent/README.md) | **N2** Look for wrong labels with a small model and a large one, never one at the threshold; **N3** Recheck a flagged label. Do not delete the point; **N4** Judge a sample by where its pull lands; **N5** Do not expect distillation to clean the labels | changed since read | `b86f5312b227` now `e394733b2b5d` |
| [Amplification and distillation](../../connection-to-double-descent/amplification/README.md) | **F5** Distil many steps into one only when each step shrinks distances | changed since read | `6e332dc86186` now `39dfe2115318` |
| [26. The perceptron, XOR and no free lunch](../../fundamentals-the-perceptron-xor-and-no-free-lunch/the-perceptron/README.md) | **D2** Write down the assumption that makes new inputs predictable; **D3** Expect the examples near the boundary to be the slow ones; **D6** When a flat boundary fails, add one lifted feature or one fold | changed since read | `6d5ce826353e` now `bac2cea5cc13` |
| [The perceptron, XOR and no free lunch: nearness to a boundary](../../fundamentals-the-perceptron-xor-and-no-free-lunch/perceptron/README.md) | **D2** Write down the assumption that makes new inputs predictable; **D6** When a flat boundary fails, add one lifted feature or one fold | current | `f0fc199d317d` |
| [25. Classification](../../fundamentals-classification/classification/README.md) | **R4** With hard labels, give the loss a floor; **F4** Distil from soft labels | changed since read | `1b3a06429311` now `df7b30d582b7` |
| [Cross-entropy: classification in the same picture](../../fundamentals-classification/cross-entropy/README.md) | **R4** With hard labels, give the loss a floor | current | `f3a7ea46b016` |
| [32. Depth against width](../../fundamentals-depth-against-width/depth-against-width/README.md) | **S9** Count the squiggles the target needs before choosing depth or width | changed since read | `6f63ea93b2c9` now `f52d62c71e6b` |
| [30. Signals through depth](../../fundamentals-signals-through-depth/signals-through-depth/README.md) | **A1** Initialise for a gain of one per layer; **A5** Where units die, use a leaky ReLU | changed since read | `5414a354dc35` now `d80f5024f0d1` |
| [17. The shortest trip](../../fundamentals-the-shortest-trip/the-shortest-trip/README.md) | **O11** Choose the starting weights knowing that training ends at the fit nearest to them | current | `d0f0f56f498a` |
| [The trained path as a path of least action](../../fundamentals-the-shortest-trip/least-action/README.md) | **O11** Choose the starting weights knowing that training ends at the fit nearest to them | current | `64b477fe0b39` |
| [18. Strong directions first](../../fundamentals-strong-directions-first/strong-directions-first/README.md) | **O10** Expect the coarse pattern first, and do not read a plateau as the end; **T5** Trust one stopping step only when the strong patterns carry the signal | changed since read | `1da06ac7e91f` now `d4fa98d1504b` |
| [Spectral bias: strong directions first](../../fundamentals-strong-directions-first/spectral-bias/README.md) | **O10** Expect the coarse pattern first, and do not read a plateau as the end | changed since read | `c2b8002c9e06` now `5801d5101fee` |
| [43. Bias and variance](../../fundamentals-bias-and-variance/bias-and-variance/README.md) | **R2** Set the regulariser between the strength of the signal and of the noise | current | `9bdce261aa17` |
| [Bias and variance, and what the dial is](../../fundamentals-bias-and-variance/bias-variance/README.md) | **R2** Set the regulariser between the strength of the signal and of the noise | changed since read | `89c47cfeaf22` now `d9ce342f79be` |
| [20. Weight decay and early stopping](../../fundamentals-weight-decay-and-early-stopping/weight-decay-and-early-stopping/README.md) | **R1** Use weight decay or early stopping as one tool with two handles; **R2** Set the regulariser between the strength of the signal and of the noise; **T1** Ask two questions apart: has training finished, and should it stop early?; **T4** With noisy labels, do not train to the end unless far past the threshold | changed since read | `28fed55207eb` now `d04c409bf9ce` |
| [When to stop training: what can be said formally](../../fundamentals-weight-decay-and-early-stopping/when-to-stop/README.md) | **T1** Ask two questions apart: has training finished, and should it stop early?; **T2** If the noise level is known, stop when the training residual reaches it; **T3** Otherwise set data aside and stop at its lowest error; **T4** With noisy labels, do not train to the end unless far past the threshold; **T5** Trust one stopping step only when the strong patterns carry the signal | changed since read | `b7be0bd652a5` now `c8018cc168fa` |
| [21. Dropout, noise and other regularisers](../../fundamentals-dropout-noise-and-other-regularisers/dropout-and-noise/README.md) | **R3** Count dropout as weight decay; **R5** Read input noise as smoothing, and know its charge; **R6** Read mixup, adversarial training and stochastic depth as charges on slope; **F4** Distil from soft labels | changed since read | `33ef3e313826` now `93fb9e68309f` |
| [Dropout is weight decay](../../fundamentals-dropout-noise-and-other-regularisers/dropout/README.md) | **R3** Count dropout as weight decay | current | `d4c15a1b4ae2` |
| [22. Batches, small steps and budgets](../../fundamentals-batches-small-steps-and-budgets/batches-steps-and-budgets/README.md) | **S3** With data to spare, grow the model and the data together; **O3** Warm up, and change things in small steps; **O4** Double the batch and the learning rate together only while the rate is small | changed since read | `4bdc80dd17cd` now `7580be41ce0c` |
| [Batch size and learning rate](../../fundamentals-batches-small-steps-and-budgets/batch-size/README.md) | **O4** Double the batch and the learning rate together only while the rate is small | changed since read | `6c5a37c9ed30` now `e936e55be550` |
| [Many small steps](../../fundamentals-batches-small-steps-and-budgets/small-steps/README.md) | **O3** Warm up, and change things in small steps | changed since read | `7952af4f9156` now `9014e8cbd631` |
| [Chinchilla: how to split a compute budget](../../fundamentals-batches-small-steps-and-budgets/compute-budget/README.md) | **S2** With fixed data, go well past the threshold or stay well under it; **S3** With data to spare, grow the model and the data together | current | `cdfa36097d4e` |
| [23. Adam, AdamW and clipping](../../fundamentals-adam-adamw-and-clipping/adam-and-clipping/README.md) | **O5** With Adam, use AdamW, not an L2 penalty in the loss; **O6** Expect Adam to fit the weak directions, and the noise in them, sooner; **O7** Clip the gradient where one bad step is costly, and count the cost in steps; **O12** When training inside a subspace, expect a longer trip; **F6** Bound the effect of rounding the weights before you quantise | current | `1b2bb74e671b` |
| [Rules for the step: Adam, clipping, low-rank training and rounding](../../fundamentals-adam-adamw-and-clipping/step-rules/README.md) | **O5** With Adam, use AdamW, not an L2 penalty in the loss; **O7** Clip the gradient where one bad step is costly, and count the cost in steps; **O12** When training inside a subspace, expect a longer trip; **F6** Bound the effect of rounding the weights before you quantise | current | `8c7f076bae6a` |
| [31. Skips and normalisation](../../fundamentals-skips-and-normalisation/skips-and-normalisation/README.md) | **A3** For depth, use skip connections and normalisation together | changed since read | `84e74d1d2ba9` now `3962850aa06e` |
| [Skip connections and normalisation, as polarizers](../../fundamentals-skips-and-normalisation/skip-and-norm/README.md) | **A3** For depth, use skip connections and normalisation together | changed since read | `70e4c8830647` now `88334866097f` |
| [33. Convolution](../../fundamentals-convolution/convolution/README.md) | **A7** Use convolution for local patterns, and count what each stride costs | changed since read | `8876daea7cb7` now `f1199af0d7cb` |
| [Convolution, stride and upsampling](../../fundamentals-convolution/convolution-stride-and-upsampling/README.md) | **A7** Use convolution for local patterns, and count what each stride costs | changed since read | `a0444427b2c1` now `c439317c64ff` |
| [36. Attention](../../fundamentals-attention/attention/README.md) | **X1** Keep skips and feed-forward layers around attention | changed since read | `746eaa2bd81f` now `f232f952d1d8` |
| [Attention: a weighted average, and one step of training](../../fundamentals-attention/attention-one-step-of-training/README.md) | **X1** Keep skips and feed-forward layers around attention | changed since read | `06b44c636877` now `d48c74024a5b` |
| [54. Positions that carry over](../../connection-to-transformers/positions-that-carry-over/README.md) | **X2** For a pattern that should hold at any place, score the gap between positions; **X3** To go past the trained length, stretch only the slow position clocks | changed since read | `d228beee3d87` now `c8cb1b95dea4` |
| [Long context: stretched positions, slow clocks, and attention as random waves](../../connection-to-transformers/long-context-positions/README.md) | **X3** To go past the trained length, stretch only the slow position clocks | changed since read | `5ca5a4d14fea` now `ce032df13026` |
| [55. Attending to less: long context, part 2](../../connection-to-transformers/attending-to-less/README.md) | **X4** Before using sparse attention, count its reach in layers; **X5** Before dropping tokens or passages, read off what it costs | changed since read | `e8aa34723a24` now `e340f09187ee` |
| [Long context: five more bounds](../../connection-to-transformers/long-context-bounds/README.md) | **X2** For a pattern that should hold at any place, score the gap between positions; **X4** Before using sparse attention, count its reach in layers; **X8** Repeat an instruction once or twice, not ten times | changed since read | `01f950ce778e` now `07ec05649121` |
| [56. Keeping what was computed](../../connection-to-transformers/keeping-what-was-computed/README.md) | **X6** Use the key-value cache freely; its price is memory; **X7** Merge stored tokens that have the same value, and add the log of the count | current | `d5ce14526189` |
| [Long context: the dropped share and the key-value cache](../../connection-to-transformers/long-context/README.md) | **X5** Before dropping tokens or passages, read off what it costs; **X6** Use the key-value cache freely; its price is memory | current | `10918dc32a81` |
| [57. Putting less in](../../connection-to-transformers/putting-less-in/README.md) | **X5** Before dropping tokens or passages, read off what it costs; **X10** A summary is safe only for the questions it keeps the answer to | changed since read | `2f2f4f5c7e25` now `c816d9f253fe` |
| [Long context: putting less in, and carrying a state](../../connection-to-transformers/long-context-state/README.md) | **X7** Merge stored tokens that have the same value, and add the log of the count; **X9** To remember over `n` steps in a state, keep the forget gate within about `1 / n` of one; **X10** A summary is safe only for the questions it keeps the answer to | changed since read | `e65b62a36598` now `b6719b5f48e6` |
| [58. A state instead of a context](../../connection-to-transformers/a-state-instead-of-a-context/README.md) | **X9** To remember over `n` steps in a state, keep the forget gate within about `1 / n` of one | changed since read | `3be76c1eda65` now `51e47e8083cf` |
| [59. The prompt: saying it again, and working in steps](../../connection-to-transformers/the-prompt/README.md) | **X8** Repeat an instruction once or twice, not ten times | changed since read | `ee8ac04e7709` now `46d6c33d745f` |
| [Long context: the recalled names checked against their sources](../../connection-to-transformers/long-context-sources/README.md) | **H4** Check a recalled name or number against its source | current | `83881390e928` |
| [The position-score transformer](../../connection-to-transformers/position-score-transformer/README.md) | **X2** For a pattern that should hold at any place, score the gap between positions | current | `d817079924be` |
| [A continuous Q, K and V: thinning the keys](../../connection-to-transformers/thinned-keys/README.md) | **X7** Merge stored tokens that have the same value, and add the log of the count | current | `5fb8b80febbb` |
| [Looped transformers, as the wind tunnel in a loop](../../connection-to-transformers/looped-transformers/README.md) | **A13** Loop a layer only when the work is one step repeated; **Q3** For a harder question, add loops or steps, not samples | changed since read | `3232dc255e41` now `7d53e0a0de7d` |
| [Test-time compute: three ways to spend more on one question](../../connection-to-transformers/test-time-compute/README.md) | **E2** Ensemble when the members disagree, and expect only the noise to fall; **Q1** Vote only when one sample is right more than half the time; **Q2** With an exact checker, retry; **Q3** For a harder question, add loops or steps, not samples | changed since read | `01c6d3ba59ca` now `158a3ff1054a` |
| [19. The largest step](../../connection-to-how-training-works/the-largest-step/README.md) | **O1** Keep the learning rate times the sharpness below 2; **O2** If training is slow, look at how uneven the strengths are; **O3** Warm up, and change things in small steps | current | `975fe637708c` |
| [The edge of stability](../../connection-to-how-training-works/edge-of-stability/README.md) | **O1** Keep the learning rate times the sharpness below 2 | changed since read | `aef28aa093da` now `00d9d40dc592` |
| [44. Benign overfitting](../../connection-to-generalisation-and-robustness/benign-overfitting/README.md) | **S10** If you fit noisy labels exactly, have many spare features | changed since read | `7379cf1ff583` now `5af3979b2c8b` |
| [Benign overfitting: fitting the noise without paying for it](../../connection-to-generalisation-and-robustness/fitting-the-noise-without-paying/README.md) | **S10** If you fit noisy labels exactly, have many spare features | current | `5236fbdf79d6` |
| [45. Pruning and forgetting](../../connection-to-generalisation-and-robustness/pruning-and-forgetting/README.md) | **F1** Fine-tune gently; **F2** To see what later training can disturb least, sort by strength; **F3** Prune the weights that carry no strength in the directions the labels use | changed since read | `7c4e51693f55` now `ce1cada147ec` |
| [Stubbornness and steadfastness: two orders, one ellipse](../../connection-to-generalisation-and-robustness/stubborn-and-steadfast/README.md) | **F2** To see what later training can disturb least, sort by strength | changed since read | `a13500ac4978` now `d9e7d3bbc091` |
| [Lottery tickets: what pruning costs](../../connection-to-generalisation-and-robustness/lottery-ticket/README.md) | **F3** Prune the weights that carry no strength in the directions the labels use | current | `0ae123032108` |
| [46. The dimpled manifold](../../connection-to-generalisation-and-robustness/the-dimpled-manifold/README.md) | **A11** Hold the slope down where robustness matters | changed since read | `2386b5e41468` now `fd9071902f0a` |
| [The dimpled manifold, in the squiggly line picture](../../connection-to-generalisation-and-robustness/dimpled-manifold/README.md) | **A11** Hold the slope down where robustness matters | current | `bff2613758d8` |
| [37. Ensembles and the ideal denoiser](../../connection-to-ensembles-and-diffusion/ensembles-and-the-denoiser/README.md) | **E2** Ensemble when the members disagree, and expect only the noise to fall; **G3** Check a diffusion model for copies of its training set | current | `fe71c2c1b082` |
| [Averages: ensembles, weight averaging and the ideal denoiser](../../connection-to-ensembles-and-diffusion/averaging/README.md) | **E2** Ensemble when the members disagree, and expect only the noise to fall; **G3** Check a diffusion model for copies of its training set | current | `e2abffbf747a` |
| [38. Mixing: graphs, noise schedules and guidance](../../connection-to-ensembles-and-diffusion/mixing/README.md) | **A9** Do not expect an averaging layer to add detail; **D4** With a few wild labels, use absolute error; **G4** Use guidance knowing it is the one step that leaves the examples' span | changed since read | `8ce37aed791a` now `e18297775706` |
| [Mixing: graph networks, diffusion schedules, augmentation, guidance](../../connection-to-ensembles-and-diffusion/mixing-graphs-diffusion-augmentation/README.md) | **D4** With a few wild labels, use absolute error; **G4** Use guidance knowing it is the one step that leaves the examples' span | changed since read | `8031eabc7da3` now `2959844131a4` |
| [49. Parity is a zigzag](../../connection-to-famous-problems/parity-is-a-zigzag/README.md) | **S9** Count the squiggles the target needs before choosing depth or width | changed since read | `5f8b1498f8e8` now `14f72d31a203` |
| [11. The lift](../../connection-to-the-shape-of-a-network/the-lift/README.md) | **D5** Lift the input when the target is squiggly, and choose the top frequency on purpose | changed since read | `51facb83fe4e` now `7d4308522f06` |
| [Squiggly below, flat above: the kernel trick](../../connection-to-the-shape-of-a-network/kernel-trick/README.md) | **D5** Lift the input when the target is squiggly, and choose the top frequency on purpose | current | `57f0b6428980` |
| [The Fourier lift: Fourier features, position signals and convolution](../../connection-to-the-shape-of-a-network/fourier-lift/README.md) | **D5** Lift the input when the target is squiggly, and choose the top frequency on purpose | changed since read | `b33f2d789c45` now `6172c5dae6e2` |
| [Radial basis functions: the width of a bump is its slope](../../connection-to-the-shape-of-a-network/radial-basis/README.md) | **D5** Lift the input when the target is squiggly, and choose the top frequency on purpose; **A14** Treat frequency, bump width, stride and temperature as one dial | changed since read | `c7ada9580c82` now `2bebecb27378` |
| [Position embeddings](../../connection-to-the-shape-of-a-network/position-embeddings/README.md) | **X2** For a pattern that should hold at any place, score the gap between positions | changed since read | `c8b741592534` now `3035d3cabf3e` |
| [28. The slope of a network](../../connection-to-the-shape-of-a-network/the-slope-of-a-network/README.md) | **A1** Initialise for a gain of one per layer; **A11** Hold the slope down where robustness matters | current | `2a559d7ed971` |
| [How steep a network can be, and what that slope costs](../../connection-to-the-shape-of-a-network/network-slope/README.md) | **A11** Hold the slope down where robustness matters; **E5** Calibrate with a temperature after training | changed since read | `b469a81e471e` now `3b8c359cb08b` |
| [29. The distance field](../../connection-to-the-shape-of-a-network/the-distance-field/README.md) | **A12** For a shape, learn the distance field and step by its value | current | `ee95fc50b455` |
| [Signed distance functions](../../connection-to-the-shape-of-a-network/signed-distance/README.md) | **A12** For a shape, learn the distance field and step by its value | current | `709d6ea68ee0` |
| [34. Capacity and compression](../../connection-to-the-shape-of-a-network/capacity-and-compression/README.md) | **A8** Do not make the layer before the scores narrower than the table you want; **S2** With fixed data, go well past the threshold or stay well under it; **S8** Count one parameter for each arbitrary label you must store; **E4** Treat a log-loss below the entropy of the data as a bug | changed since read | `f2b8b98054bd` now `a28d6775e792` |
| [Storage capacity: what a network can memorise](../../connection-to-the-shape-of-a-network/capacity/README.md) | **S8** Count one parameter for each arbitrary label you must store | changed since read | `542b790634d5` now `453d8197b593` |
| [The information bottleneck, by counting](../../connection-to-the-shape-of-a-network/information-bottleneck/README.md) | **A8** Do not make the layer before the scores narrower than the table you want | current | `f5a4f05de5fb` |
| [Compression: folds, code length and travel](../../connection-to-the-shape-of-a-network/code-length/README.md) | **E4** Treat a log-loss below the entropy of the data as a bug | current | `1e61197d0177` |
| [35. The landscape: connected fits and collapsed classes](../../connection-to-the-shape-of-a-network/the-landscape/README.md) | **E3** Line the units up before averaging the weights of two networks | changed since read | `16124c90c15b` now `75721ad50c76` |
| [Mode connectivity: when two fits are joined by a straight line](../../connection-to-the-shape-of-a-network/mode-connectivity/README.md) | **E3** Line the units up before averaging the weights of two networks | current | `37db6c63dfcf` |
| [Squiggles per parameter: steps, ramps, leaky ramps, folds and waves](../../connection-to-the-shape-of-a-network/squiggles-per-parameter/README.md) | **S9** Count the squiggles the target needs before choosing depth or width | current | `268f14d59339` |
| [24. Symmetry: flat minima and normalisation](../../connection-to-regularisation-losses-and-games/symmetry/README.md) | **A4** At depth, prefer pre-norm; **O8** Do not compare models by sharpness alone; **O9** On weights that feed a normalisation, read weight decay as a step-size control | changed since read | `139c818712d1` now `a11f0c91b738` |
| [Flat minima: flatter is farther](../../connection-to-regularisation-losses-and-games/flat-minima/README.md) | **O8** Do not compare models by sharpness alone | current | `884082c92a15` |
| [Symmetries: changes to the weights that leave the line alone](../../connection-to-regularisation-losses-and-games/symmetries-of-the-weights/README.md) | **A4** At depth, prefer pre-norm; **O9** On weights that feed a normalisation, read weight decay as a step-size control | current | `885df8eddfcb` |
| [27. Two players: the GAN game](../../connection-to-regularisation-losses-and-games/two-players/README.md) | **G1** In a GAN, hold the critic to slope one; **G2** Expect two players that step together to spiral | changed since read | `cd10b411b82b` now `a043fd7836e1` |
| [The GAN game: the best critic, and why the players spiral](../../connection-to-regularisation-losses-and-games/gan-game/README.md) | **G1** In a GAN, hold the critic to slope one; **G2** Expect two players that step together to spiral | current | `0075a71ce6f6` |
| [39. Hard choices and temperature](../../connection-to-similarity-and-counting/hard-choices-and-temperature/README.md) | **E5** Calibrate with a temperature after training; **G5** Use temperature as the one dial between quality and variety; **G6** Do not trust a straight-through gradient to point the right way | changed since read | `8db67dbd6c4f` now `093d19c437b4` |
| [40. Neighbours](../../connection-to-similarity-and-counting/neighbours/README.md) | **D1** Where the target is steep, plan for more data | changed since read | `c0e211a38553` now `87d53786086d` |
| [Nearness in use: neighbours, k-means, contrastive learning](../../connection-to-similarity-and-counting/nearness-in-use/README.md) | **D1** Where the target is steep, plan for more data | current | `9fcc3e1ac076` |
| [41. Counting](../../connection-to-similarity-and-counting/counting/README.md) | **A10** Do not ask an average to count | changed since read | `fa1ddc72e687` now `8ae596c308db` |
| [Counting: why a model can draw six fingers](../../connection-to-similarity-and-counting/counting-six-fingers/README.md) | **A10** Do not ask an average to count | changed since read | `9bb26463a263` now `0f4867ab749d` |
| [42. Same kernel, same predictions](../../connection-to-similarity-and-counting/same-kernel/README.md) | **E1** Compare two learners by their kernels before their architectures | changed since read | `9ebf87d7ce6c` now `e0a617c5c847` |
| [Same kernel, same predictions](../../connection-to-similarity-and-counting/same-kernel-early-access/README.md) | **E1** Compare two learners by their kernels before their architectures | current | `8bce4c6e865f` |
| [51. Sums of waves and fractal curves](../../connection-to-surfaces-and-waves/the-wave-series/README.md) | **S6** Make the fast features small | changed since read | `d79797d79067` now `acff29c0763d` |
| [Is a Fourier series a fractal?](../../connection-to-surfaces-and-waves/fourier-fractal/README.md) | **S6** Make the fast features small | current | `175aa9eadba9` |
| [52. Heat: smoothing as a way to be less steep](../../connection-to-heat-and-smoothing/heat/README.md) | **R5** Read input noise as smoothing, and know its charge | changed since read | `26ba72609e9c` now `94764959202e` |
| [Heat and the squiggly line](../../connection-to-heat-and-smoothing/heat-equation/README.md) | **R5** Read input noise as smoothing, and know its charge | current | `916710357b81` |
| [53. Gated layers: SwiGLU, products and squiggles](../../connection-to-gated-layers/gated-layers/README.md) | **A6** Where the target needs products, use a gated layer | changed since read | `27da659619fa` now `933f307bc250` |
| [12. Layers as polarizers](../../connection-to-exotic-hardware-light-and-rubber/polarizers/README.md) | **A3** For depth, use skip connections and normalisation together; **A5** Where units die, use a leaky ReLU | changed since read | `499ac0d159ac` now `40050f561c5a` |
| [13. One factor, again and again](../../a-map/one-factor/README.md) | **O1** Keep the learning rate times the sharpness below 2; **O10** Expect the coarse pattern first, and do not read a plateau as the end | changed since read | `d7cad77d52c1` now `505248d1e4db` |
| [14. Three ways to combine slope](../../a-map/combining-slope/README.md) | **A9** Do not expect an averaging layer to add detail; **A3** For depth, use skip connections and normalisation together | changed since read | `7cc63ee306b0` now `ae6b09bdb378` |
| [15. Averages](../../a-map/averages/README.md) | **A9** Do not expect an averaging layer to add detail; **X1** Keep skips and feed-forward layers around attention; **G3** Check a diffusion model for copies of its training set | changed since read | `054e5cfe4647` now `c9db16b1376f` |
| [16. New inputs](../../a-map/new-inputs/README.md) | **S10** If you fit noisy labels exactly, have many spare features | changed since read | `744806aff6d9` now `29fc5382bf6d` |
| [Insights: what the proofs have in common](../../a-map/insights/README.md) | **A9** Do not expect an averaging layer to add detail; **A14** Treat frequency, bump width, stride and temperature as one dial; **R4** With hard labels, give the loss a floor | changed since read | `c237abcb3728` now `3d10ed24c6de` |
| [9. Travel](../../why-networks-obey-it/travel/README.md) | **S7** Do not expect a bigger model to start with a lower loss | changed since read | `08941da1e809` now `cb919fbdab10` |
| [10. The kernel](../../why-networks-obey-it/the-kernel/README.md) | **S1** Keep away from "as many parameters as training points"; **E1** Compare two learners by their kernels before their architectures | changed since read | `9f65f1046453` now `ff872be1d8ae` |
| [Training can use the nearness, once the phase matches](../../details-the-theorem/phase-matching/README.md) | **S7** Do not expect a bigger model to start with a lower loss | changed since read | `c6f83d1fb185` now `df16d53bcd8b` |
| [The squiggly line theorem, without the sines](../../details-the-theorem/general-theorem/README.md) | **S7** Do not expect a bigger model to start with a lower loss | current | `9f8d4b8efd50` |
| [Resolution of the Squiggly Line Conjecture](../../details-folds/RESOLUTION/README.md) | **S7** Do not expect a bigger model to start with a lower loss; **H2** Check that a metric measures what its name says | changed since read | `4574da3bcbf6` now `1d5a2fd97b68` |
| [Experiment Log — full re-run, 19 September 2026](../../details-folds/EXPERIMENT_LOG/README.md) | **H1** Write the prediction and the stop rule before the run, and report a failed one as failed; **H3** Size the sampling grid for the steepest curve, and report the vertical error beside any distance | changed since read | `db076d20eeac` now `1ecfda4f45ad` |
| [What adding parameters changes, in plain words](../../details-travel/fourier-parameters/README.md) | **S7** Do not expect a bigger model to start with a lower loss | changed since read | `b0f0ce78872b` now `a28f084f48d4` |
| [A loss that measures travel](../../details-travel/travel-loss/README.md) | **S7** Do not expect a bigger model to start with a lower loss | current | `52b44329c418` |
| [A chain of Markov chains](../../details-the-kernel/chain-of-markov-chains/README.md) | **A9** Do not expect an averaging layer to add detail | current | `bd070b879928` |
| [Literature Survey: Squiggly Line Conjecture](../../what-is-not-here/literature-survey/README.md) | **H4** Check a recalled name or number against its source | changed since read | `b7a57efe6e2f` now `6fec8f1275cc` |
| [An audit of the connections](../../what-is-not-here/an-audit-of-the-connections/README.md) | **H5** Say what kind of connection a claim is | changed since read | `20e47717e67e` now `b2a37fb9b45a` |

## Pages with no rule of thumb

A page is here on purpose, with the reason. A page with neither a rule nor a reason fails the check.

| Page | Why no rule comes from it | Read | Page hash when read |
|---|---|---|---|
| [The Squiggly Line Theorem: A Guided Tour of the Proofs](../../README.md) | the contents page of the book | changed since read | `cf269e82f073` now `9036ee267aff` |
| [Preface](../../front-and-back-matter/preface/README.md) | the preface: what the book is and how it was made | current | `699ce3b7db9d` |
| [Preliminaries: the words, with pictures](../../front-and-back-matter/preliminaries/README.md) | definitions and notation only; the rules that use them cite the chapters | changed since read | `7ca31a6f3370` now `5b6bf4655924` |
| [48. The waves of the primes](../../connection-to-famous-problems/the-waves-of-the-primes/README.md) | number theory; no statement about training | changed since read | `6f24911036da` now `9681d63f1840` |
| [The squiggly line and the Riemann zeta function](../../connection-to-famous-problems/riemann-hypothesis/README.md) | number theory; no statement about training | changed since read | `207e73f9be67` now `01cdf5b4a703` |
| [Neural collapse: why the classes end up on a simplex](../../connection-to-the-shape-of-a-network/neural-collapse/README.md) | explains an observation (classes end on a centred simplex); it gives nothing to do | changed since read | `8b147a8e3e4f` now `5aa12cc9be57` |
| [A trained plate between two polarizers](../../connection-to-exotic-hardware-light-and-rubber/polarizer-classifier/README.md) | an optical device, not a training run; its predictions and failures are reported on the page | current | `9474c199768f` |
| [Squeezed rubber discs as plates you can set by hand](../../connection-to-exotic-hardware-light-and-rubber/rubber-discs/README.md) | notes on a video about photoelastic discs; every statement is recalled | changed since read | `458728e29c2e` now `809b71bad172` |
| [A plate of squeezed rubber discs: how one disc works](../../connection-to-exotic-hardware-light-and-rubber/rubber-disc-plate/README.md) | the optics of one rubber disc | changed since read | `6626fa1a4ec0` now `30f027930350` |
| [Rubber discs packed in a frame: the pressure comes from the walls](../../connection-to-exotic-hardware-light-and-rubber/packed-discs/README.md) | optical hardware: which settings a plate of packed discs has | changed since read | `b0c112846d81` now `cd8cef74009a` |
| [2. How to read a proof here](../../reading-the-proofs/reading-a-proof/README.md) | how to read a Lean proof; nothing about training | changed since read | `9236e23b1daf` now `3545b933e664` |
| [Which theorems need no axiom](../../reading-the-proofs/lean-axioms/README.md) | a count of the axioms the proofs use | changed since read | `c892d434b488` now `9fddee13e409` |
| [47. What is not here](../../what-is-not-here/what-is-not-here/README.md) | a list of what the book does not cover | changed since read | `d7dc94f86ac9` now `35c0f54c6a48` |
| [Supporting proofs](../../what-is-not-here/supporting-proofs/README.md) | a list of the proofs by topic and by paper | changed since read | `44d48946522c` now `9a73bd885ead` |
| [Wishlist and open problems](../../what-is-not-here/wishlist/README.md) | a list of what is not proved yet | changed since read | `179b420e8ce3` now `461ba32489b1` |
| [Glossary](../../front-and-back-matter/glossary/README.md) | the glossary | current | `3b368eb525df` |
| [Theorem index](../../notes/theorem-index.md) | written by a script from the Lean sources | not followed | not followed |
| [References](../../front-and-back-matter/references/README.md) | the list of references | changed since read | `6d8336f75832` now `94f4b8a69703` |
| [How to cite this book](../../front-and-back-matter/how-to-cite/README.md) | how to cite the book | current | `e15b23ae6493` |
| [License](../../front-and-back-matter/license/README.md) | the licence | changed since read | `ca74891f0d2e` now `1e34d97fe7f5` |
| [Early access pages](../../notes/README.md) | written by a script: the list of the notes | not followed | not followed |

## Run it yourself

```bash
python scripts/rules_of_thumb.py index --check   # is this page up to date, and is every page covered?
python scripts/rules_of_thumb.py stale           # which pages changed since they were read?
```
