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
- **Page hash:** twelve hex digits of the page's text, recorded in `pages-read.tsv` when its rules were
  collected. A page whose text no longer has that hash is marked "changed since read"; its rules may need to change.

## Pages changed since their rules were collected

Read these again, change the checklist if their rules changed, and then run
`python scripts/rules_of_thumb.py mark-read` on them.

- [The Squiggly Line Theorem: A Guided Tour of the Proofs](../../README.md): `974ff3170c56` now `423ecd6b4e54`
- [Preface](../../front-and-back-matter/preface/README.md): `f396ed245b76` now `515e562289eb`
- [Preliminaries: the words, with pictures](../../front-and-back-matter/preliminaries/README.md): `ae70a48248c7` now `f5f48f35e09d`
- [1. Two distances](../../the-squiggly-line-theorem/two-distances/README.md): `d79c91714fbb` now `133691bc8c5c`
- [3. Slope](../../the-squiggly-line-theorem/slope/README.md): `17f32c81b37c` now `5c0cb918dd05`
- [4. Nearness](../../the-squiggly-line-theorem/nearness/README.md): `16fec4939389` now `66a0f456a898`
- [5. What the loss cannot see](../../the-squiggly-line-theorem/the-blind-loss/README.md): `0b9aaa2de776` now `5c7fc9961c86`
- [6. The theorem for sines](../../the-squiggly-line-theorem/the-sine/README.md): `f46572eb5f6a` now `fdce69e2be57`
- [7. The theorem for any function](../../the-squiggly-line-theorem/any-function/README.md): `e294a9f8bd8a` now `766ca19991bb`
- [50. The egg carton](../../connection-to-egg-cartons/the-egg-carton/README.md): `26ae933d9566` now `a142b95057b8`
- [The egg carton with no dominant term: closer, in distribution](../../connection-to-egg-cartons/hyper-egg-carton-reach/README.md): `99373411d3fb` now `98fb1df956f5`
- [60. The egg carton transformer](../../connection-to-egg-cartons/the-egg-carton-transformer/README.md): `5737e27ab31e` now `7e252ecb26a0`
- [Double descent for the egg carton](../../connection-to-egg-cartons/double-descent-egg-carton/README.md): `5a07cce20afd` now `9faea719c6bc`
- [8. Folds](../../connection-to-the-wind-tunnel/folds/README.md): `8befa08b9c7a` now `617fcd481c98`
- [The wind tunnel, in plain words](../../connection-to-the-wind-tunnel/wind-tunnel-and-polarizers/README.md): `885286ea339f` now `bf0ee3826696`
- [The bridge between the Fourier model and the ReLU wind tunnel](../../connection-to-the-wind-tunnel/fourier-and-relu-bridge/README.md): `d568de4be153` now `575273bc8de9`
- [Tent waves and hinges: the two wave families with ReLUs](../../connection-to-the-wind-tunnel/relu-tent-families/README.md): `2bbf0737b0b8` now `d1d37609bd74`
- [How many different features a ReLU layer has at the training points](../../connection-to-the-wind-tunnel/relu-rank/README.md): `371f72014519` now `e64522be1fac`
- [61. Double descent](../../connection-to-double-descent/double-descent/README.md): `fdfb7822df0b` now `b12f6b128c59`
- [Double descent, as the travel peak](../../connection-to-double-descent/double-descent-as-the-travel-peak/README.md): `f464a8c057e5` now `23abfb4fd551`
- [Noise on the double descent curve: three readings](../../connection-to-double-descent/noise-on-double-descent/README.md): `97426b60d7fa` now `b8058523d6b5`
- [The two sides of the double descent peak](../../connection-to-double-descent/double-descent-sides/README.md): `4684fee39e30` now `93c1c1a8f2fe`
- [Denoising a dataset with double descent](../../connection-to-double-descent/denoising-with-double-descent/README.md): `de12534be8a9` now `3858e8a10482`
- [Amplification and distillation](../../connection-to-double-descent/amplification/README.md): `d8de36aac972` now `301263433ff0`
- [26. The perceptron, XOR and no free lunch](../../fundamentals-the-perceptron-xor-and-no-free-lunch/the-perceptron/README.md): `18a79a334da7` now `55f598392b8c`
- [The perceptron, XOR and no free lunch: nearness to a boundary](../../fundamentals-the-perceptron-xor-and-no-free-lunch/perceptron/README.md): `74a3659ffff6` now `fdf9aed9ab1a`
- [25. Classification](../../fundamentals-classification/classification/README.md): `02f99b5e6f35` now `fa0dcefb1eef`
- [Cross-entropy: classification in the same picture](../../fundamentals-classification/cross-entropy/README.md): `1703d258623b` now `a741c0ae45ee`
- [32. Depth against width](../../fundamentals-depth-against-width/depth-against-width/README.md): `be776c566c07` now `d8732b6d0cb1`
- [30. Signals through depth](../../fundamentals-signals-through-depth/signals-through-depth/README.md): `89e65838db14` now `68664d3be8cc`
- [17. The shortest trip](../../fundamentals-the-shortest-trip/the-shortest-trip/README.md): `c1d9c426c8fe` now `b87f36181d6d`
- [The trained path as a path of least action](../../fundamentals-the-shortest-trip/least-action/README.md): `3f30dcf60972` now `6485c5b91c9f`
- [18. Strong directions first](../../fundamentals-strong-directions-first/strong-directions-first/README.md): `482f517daaf8` now `3feb1b07f6fe`
- [Spectral bias: strong directions first](../../fundamentals-strong-directions-first/spectral-bias/README.md): `beda00efd485` now `677f5512e501`
- [43. Bias and variance](../../fundamentals-bias-and-variance/bias-and-variance/README.md): `246e5a49262c` now `53d61da97e88`
- [Bias and variance, and what the dial is](../../fundamentals-bias-and-variance/bias-variance/README.md): `af2ce9744254` now `8d77d628248c`
- [20. Weight decay and early stopping](../../fundamentals-weight-decay-and-early-stopping/weight-decay-and-early-stopping/README.md): `cc3b3f16392d` now `7749633eac32`
- [When to stop training: what can be said formally](../../fundamentals-weight-decay-and-early-stopping/when-to-stop/README.md): `f4a1ea0f53d5` now `e5ff7abbf52f`
- [21. Dropout, noise and other regularisers](../../fundamentals-dropout-noise-and-other-regularisers/dropout-and-noise/README.md): `187982900167` now `eb4daad0eeb3`
- [Dropout is weight decay](../../fundamentals-dropout-noise-and-other-regularisers/dropout/README.md): `e0dfaa29964b` now `bb3998bcff71`
- [22. Batches, small steps and budgets](../../fundamentals-batches-small-steps-and-budgets/batches-steps-and-budgets/README.md): `e4f4fa64be02` now `934e69126654`
- [Batch size and learning rate](../../fundamentals-batches-small-steps-and-budgets/batch-size/README.md): `be30ec426568` now `a5d80424b89b`
- [Many small steps](../../fundamentals-batches-small-steps-and-budgets/small-steps/README.md): `ae3dc2a65cdc` now `eb7c35499145`
- [Chinchilla: how to split a compute budget](../../fundamentals-batches-small-steps-and-budgets/compute-budget/README.md): `490f515804ca` now `7419ce199c12`
- [23. Adam, AdamW and clipping](../../fundamentals-adam-adamw-and-clipping/adam-and-clipping/README.md): `6220364fbcde` now `c07cdad436ae`
- [Rules for the step: Adam, clipping, low-rank training and rounding](../../fundamentals-adam-adamw-and-clipping/step-rules/README.md): `3b8d91c081de` now `c826ee120598`
- [31. Skips and normalisation](../../fundamentals-skips-and-normalisation/skips-and-normalisation/README.md): `30f173080a9a` now `c6fa53859c51`
- [Skip connections and normalisation, as polarizers](../../fundamentals-skips-and-normalisation/skip-and-norm/README.md): `e6274a43a243` now `6a20770c1747`
- [33. Convolution](../../fundamentals-convolution/convolution/README.md): `47d96be5c461` now `ffe54d6ad463`
- [Convolution, stride and upsampling](../../fundamentals-convolution/convolution-stride-and-upsampling/README.md): `7eaac4b04153` now `6e189312f0fa`
- [36. Attention](../../fundamentals-attention/attention/README.md): `49de0a4a915c` now `7a62a053e8b9`
- [Attention: a weighted average, and one step of training](../../fundamentals-attention/attention-one-step-of-training/README.md): `ec4bbf2be329` now `73005628993c`
- [54. Positions that carry over](../../connection-to-transformers/positions-that-carry-over/README.md): `fedfbfe80861` now `022b19c31c63`
- [Long context: stretched positions, slow clocks, and attention as random waves](../../connection-to-transformers/long-context-positions/README.md): `50043d87fa0d` now `b6cd27f3cfe6`
- [55. Attending to less: long context, part 2](../../connection-to-transformers/attending-to-less/README.md): `2edc1132d987` now `8b6cedcc9eef`
- [Long context: five more bounds](../../connection-to-transformers/long-context-bounds/README.md): `85bf425ab4ca` now `665f50ddb3ba`
- [56. Keeping what was computed](../../connection-to-transformers/keeping-what-was-computed/README.md): `6a3868d57b62` now `7c533fef5af2`
- [Long context: the dropped share and the key-value cache](../../connection-to-transformers/long-context/README.md): `a3519cad2cff` now `11b0543605c6`
- [57. Putting less in](../../connection-to-transformers/putting-less-in/README.md): `f685c8344e70` now `e49b6f0f371a`
- [Long context: putting less in, and carrying a state](../../connection-to-transformers/long-context-state/README.md): `fb68d29a6a34` now `106c96953861`
- [58. A state instead of a context](../../connection-to-transformers/a-state-instead-of-a-context/README.md): `3e9301e4bc57` now `5bb0ba93a33a`
- [59. The prompt: saying it again, and working in steps](../../connection-to-transformers/the-prompt/README.md): `c26a84807386` now `9347579cb5c7`
- [Long context: the recalled names checked against their sources](../../connection-to-transformers/long-context-sources/README.md): `ce06595655ef` now `0a2c1643c015`
- [The position-score transformer](../../connection-to-transformers/position-score-transformer/README.md): `31f5afb18ce1` now `0d4ac7e4b86d`
- [A continuous Q, K and V: thinning the keys](../../connection-to-transformers/thinned-keys/README.md): `9cba481dfeff` now `f32b5a079215`
- [Looped transformers, as the wind tunnel in a loop](../../connection-to-transformers/looped-transformers/README.md): `1466902ee80f` now `303ed32d2ce3`
- [Test-time compute: three ways to spend more on one question](../../connection-to-transformers/test-time-compute/README.md): `f5878c312940` now `aab74bd0efa5`
- [19. The largest step](../../connection-to-how-training-works/the-largest-step/README.md): `90f397c78bad` now `d06970ce7a61`
- [The edge of stability](../../connection-to-how-training-works/edge-of-stability/README.md): `cbc7c46e1dd8` now `f66503bf680b`
- [44. Benign overfitting](../../connection-to-generalisation-and-robustness/benign-overfitting/README.md): `c1c2b298b4ee` now `eda11745af1c`
- [Benign overfitting: fitting the noise without paying for it](../../connection-to-generalisation-and-robustness/fitting-the-noise-without-paying/README.md): `5bbcdc889c42` now `18a45a2705b9`
- [45. Pruning and forgetting](../../connection-to-generalisation-and-robustness/pruning-and-forgetting/README.md): `45964fd37612` now `cde364a1d3ef`
- [Stubbornness and steadfastness: two orders, one ellipse](../../connection-to-generalisation-and-robustness/stubborn-and-steadfast/README.md): `c94d81fffdf0` now `b89e9bae58d8`
- [Lottery tickets: what pruning costs](../../connection-to-generalisation-and-robustness/lottery-ticket/README.md): `db7ffbfb1aca` now `8b2ea3c58204`
- [46. The dimpled manifold](../../connection-to-generalisation-and-robustness/the-dimpled-manifold/README.md): `fac0550ffe64` now `5ea438dce38c`
- [The dimpled manifold, in the squiggly line picture](../../connection-to-generalisation-and-robustness/dimpled-manifold/README.md): `01c513ad004c` now `ee4a09531e5b`
- [37. Ensembles and the ideal denoiser](../../connection-to-ensembles-and-diffusion/ensembles-and-the-denoiser/README.md): `12220179b0f2` now `bf6b3e8adb75`
- [Averages: ensembles, weight averaging and the ideal denoiser](../../connection-to-ensembles-and-diffusion/averaging/README.md): `681a6348b504` now `c47190585b8a`
- [38. Mixing: graphs, noise schedules and guidance](../../connection-to-ensembles-and-diffusion/mixing/README.md): `d18ee51bace5` now `d4104382f42c`
- [Mixing: graph networks, diffusion schedules, augmentation, guidance](../../connection-to-ensembles-and-diffusion/mixing-graphs-diffusion-augmentation/README.md): `f859e9a1f543` now `c64cc1044472`
- [48. The waves of the primes](../../connection-to-famous-problems/the-waves-of-the-primes/README.md): `10d4d76e6781` now `8fcb747c7b4d`
- [The squiggly line and the Riemann zeta function](../../connection-to-famous-problems/riemann-hypothesis/README.md): `0322ae268a7d` now `5a476953c1b5`
- [49. Parity is a zigzag](../../connection-to-famous-problems/parity-is-a-zigzag/README.md): `edc4a633cc32` now `e0bdcf2926c9`
- [11. The lift](../../connection-to-the-shape-of-a-network/the-lift/README.md): `82f4a6e2504e` now `08263bc2de3b`
- [Squiggly below, flat above: the kernel trick](../../connection-to-the-shape-of-a-network/kernel-trick/README.md): `6a92bb4f868b` now `9346c50bef93`
- [The Fourier lift: Fourier features, position signals and convolution](../../connection-to-the-shape-of-a-network/fourier-lift/README.md): `4402c612455c` now `98935fc7c0e7`
- [Radial basis functions: the width of a bump is its slope](../../connection-to-the-shape-of-a-network/radial-basis/README.md): `5506a463c771` now `863651ca54e7`
- [Position embeddings](../../connection-to-the-shape-of-a-network/position-embeddings/README.md): `e22e0b4aa995` now `74f1be7eb341`
- [28. The slope of a network](../../connection-to-the-shape-of-a-network/the-slope-of-a-network/README.md): `674d620ecaa4` now `f0e993969b8d`
- [How steep a network can be, and what that slope costs](../../connection-to-the-shape-of-a-network/network-slope/README.md): `6d0141be938f` now `e062466c831e`
- [29. The distance field](../../connection-to-the-shape-of-a-network/the-distance-field/README.md): `5f396729009c` now `7a784390c566`
- [Signed distance functions](../../connection-to-the-shape-of-a-network/signed-distance/README.md): `abaa00cd6ec3` now `6973f38ecb4a`
- [34. Capacity and compression](../../connection-to-the-shape-of-a-network/capacity-and-compression/README.md): `9b4235930bc8` now `e55c892cab05`
- [Storage capacity: what a network can memorise](../../connection-to-the-shape-of-a-network/capacity/README.md): `664b5e54834d` now `a1318c4509d5`
- [The information bottleneck, by counting](../../connection-to-the-shape-of-a-network/information-bottleneck/README.md): `aacf8edd7d10` now `7e84f2ce9b1d`
- [Compression: folds, code length and travel](../../connection-to-the-shape-of-a-network/code-length/README.md): `69e5748a7e6d` now `7adf616de198`
- [35. The landscape: connected fits and collapsed classes](../../connection-to-the-shape-of-a-network/the-landscape/README.md): `086fe374442c` now `fa22e8924732`
- [Mode connectivity: when two fits are joined by a straight line](../../connection-to-the-shape-of-a-network/mode-connectivity/README.md): `d25a74fda0e7` now `9400ba5f6d52`
- [Neural collapse: why the classes end up on a simplex](../../connection-to-the-shape-of-a-network/neural-collapse/README.md): `923168f402bb` now `04dd3452fd73`
- [Squiggles per parameter: steps, ramps, leaky ramps, folds and waves](../../connection-to-the-shape-of-a-network/squiggles-per-parameter/README.md): `49a9b321c587` now `75d41dac508c`
- [24. Symmetry: flat minima and normalisation](../../connection-to-regularisation-losses-and-games/symmetry/README.md): `f9f4301fdd04` now `0d46d19dfde5`
- [Flat minima: flatter is farther](../../connection-to-regularisation-losses-and-games/flat-minima/README.md): `84397e6fea8c` now `121a4c2b67da`
- [Symmetries: changes to the weights that leave the line alone](../../connection-to-regularisation-losses-and-games/symmetries-of-the-weights/README.md): `e7ec5eb046b4` now `239d568bb306`
- [27. Two players: the GAN game](../../connection-to-regularisation-losses-and-games/two-players/README.md): `bad946df8356` now `02ef6b97c51f`
- [The GAN game: the best critic, and why the players spiral](../../connection-to-regularisation-losses-and-games/gan-game/README.md): `8547eb228aa7` now `7f2e3f2457aa`
- [39. Hard choices and temperature](../../connection-to-similarity-and-counting/hard-choices-and-temperature/README.md): `1d617672971c` now `029c7abc8900`
- [40. Neighbours](../../connection-to-similarity-and-counting/neighbours/README.md): `33b5cc1eb62a` now `9224c34f5f73`
- [Nearness in use: neighbours, k-means, contrastive learning](../../connection-to-similarity-and-counting/nearness-in-use/README.md): `1870073e6aa3` now `e94b1aeb4e84`
- [41. Counting](../../connection-to-similarity-and-counting/counting/README.md): `9110f19614df` now `99b1a2067fa0`
- [Counting: why a model can draw six fingers](../../connection-to-similarity-and-counting/counting-six-fingers/README.md): `9e6b09a0d7f2` now `d10f0afa43fd`
- [42. Same kernel, same predictions](../../connection-to-similarity-and-counting/same-kernel/README.md): `4e6953422aef` now `1b7f0aff08f0`
- [Same kernel, same predictions](../../connection-to-similarity-and-counting/same-kernel-early-access/README.md): `9590fafc23dc` now `eb774d89c1c1`
- [51. Sums of waves and fractal curves](../../connection-to-surfaces-and-waves/the-wave-series/README.md): `a7e7b105b851` now `1e2fae0e83f9`
- [Is a Fourier series a fractal?](../../connection-to-surfaces-and-waves/fourier-fractal/README.md): `aa4f3a9a4062` now `e1dbc8320ecb`
- [52. Heat: smoothing as a way to be less steep](../../connection-to-heat-and-smoothing/heat/README.md): `cd9e478b8c54` now `bfab3906c536`
- [Heat and the squiggly line](../../connection-to-heat-and-smoothing/heat-equation/README.md): `5f137f120914` now `caed1ca63f78`
- [53. Gated layers: SwiGLU, products and squiggles](../../connection-to-gated-layers/gated-layers/README.md): `e69d08b6c56c` now `bd71c22d89a7`
- [12. Layers as polarizers](../../connection-to-exotic-hardware-light-and-rubber/polarizers/README.md): `00dcc4b382d3` now `1eae6d96677f`
- [A trained plate between two polarizers](../../connection-to-exotic-hardware-light-and-rubber/polarizer-classifier/README.md): `b8bcb54279ec` now `9af93df6ec16`
- [Squeezed rubber discs as plates you can set by hand](../../connection-to-exotic-hardware-light-and-rubber/rubber-discs/README.md): `24ea8de8a87b` now `4ac58c781a7a`
- [A plate of squeezed rubber discs: how one disc works](../../connection-to-exotic-hardware-light-and-rubber/rubber-disc-plate/README.md): `4c939626f940` now `35eb643cac8e`
- [Rubber discs packed in a frame: the pressure comes from the walls](../../connection-to-exotic-hardware-light-and-rubber/packed-discs/README.md): `55988121a9b1` now `f9b7818cf0dd`
- [13. One factor, again and again](../../a-map/one-factor/README.md): `00e3702f1ad4` now `21f5abb73fb8`
- [14. Three ways to combine slope](../../a-map/combining-slope/README.md): `550cf52e7fa0` now `bfb336424e5d`
- [15. Averages](../../a-map/averages/README.md): `f14383769399` now `53e4593174c1`
- [16. New inputs](../../a-map/new-inputs/README.md): `2b202f798de0` now `d1fae3436137`
- [Insights: what the proofs have in common](../../a-map/insights/README.md): `c237abcb3728` now `71e83f0c0b7c`
- [9. Travel](../../why-networks-obey-it/travel/README.md): `e0e444aa1b81` now `39b5b02af819`
- [10. The kernel](../../why-networks-obey-it/the-kernel/README.md): `eb025804ad20` now `57df386d3d72`
- [Training can use the nearness, once the phase matches](../../details-the-theorem/phase-matching/README.md): `8aa872b88e1f` now `268affaf4c62`
- [The squiggly line theorem, without the sines](../../details-the-theorem/general-theorem/README.md): `8f2ceeafba9b` now `37aaaad2defe`
- [Resolution of the Squiggly Line Conjecture](../../details-folds/RESOLUTION/README.md): `fdfd1177e31c` now `e7b083a1f1d0`
- [Experiment Log — full re-run, 19 September 2026](../../details-folds/EXPERIMENT_LOG/README.md): `3a87256a10ce` now `9427cc04d255`
- [What adding parameters changes, in plain words](../../details-travel/fourier-parameters/README.md): `75d376878eae` now `d0fe022beda6`
- [A loss that measures travel](../../details-travel/travel-loss/README.md): `97ebc46eae71` now `22f01e1d3ce9`
- [A chain of Markov chains](../../details-the-kernel/chain-of-markov-chains/README.md): `bae7d9ae003e` now `223f916eb644`
- [2. How to read a proof here](../../reading-the-proofs/reading-a-proof/README.md): `fbfa7c62f67a` now `aad241066d3a`
- [Which theorems need no axiom](../../reading-the-proofs/lean-axioms/README.md): `ff76ce51bce7` now `93c593b3890c`
- [47. What is not here](../../what-is-not-here/what-is-not-here/README.md): `eb936e256022` now `27430733c713`
- [Supporting proofs](../../what-is-not-here/supporting-proofs/README.md): `138b6d7f49cf` now `804571657460`
- [Wishlist and open problems](../../what-is-not-here/wishlist/README.md): `d54fec56809c` now `6e6fbbe555f9`
- [Literature Survey: Squiggly Line Conjecture](../../what-is-not-here/literature-survey/README.md): `754acf41a9c0` now `ea008182b941`
- [An audit of the connections](../../what-is-not-here/an-audit-of-the-connections/README.md): `20e47717e67e` now `0afe80be1c2a`
- [Glossary](../../front-and-back-matter/glossary/README.md): `5231579a512a` now `df34d5c8a8d1`
- [References](../../front-and-back-matter/references/README.md): `04bf6bd10c9f` now `cf65d75cda17`
- [How to cite this book](../../front-and-back-matter/how-to-cite/README.md): `bb8ebaa067d3` now `8136a5447c21`
- [License](../../front-and-back-matter/license/README.md): `0e4b9ae6ec55` now `9ed5fff1251c`

## Page by page

| Page | Rules of thumb collected from it | Read | Page hash when read |
|---|---|---|---|
| [1. Two distances](../../the-squiggly-line-theorem/two-distances/README.md) | **S7** Do not expect a bigger model to start with a lower loss; **H3** Size the sampling grid for the steepest curve, and report the vertical error beside any distance | changed since read | `d79c91714fbb` now `133691bc8c5c` |
| [3. Slope](../../the-squiggly-line-theorem/slope/README.md) | **D1** Where the target is steep, plan for more data | changed since read | `17f32c81b37c` now `5c0cb918dd05` |
| [4. Nearness](../../the-squiggly-line-theorem/nearness/README.md) | **H3** Size the sampling grid for the steepest curve, and report the vertical error beside any distance; **A12** For a shape, learn the distance field and step by its value | changed since read | `16fec4939389` now `66a0f456a898` |
| [5. What the loss cannot see](../../the-squiggly-line-theorem/the-blind-loss/README.md) | **S7** Do not expect a bigger model to start with a lower loss; **A2** Set the last bias to zero before comparing the starting loss across widths | changed since read | `0b9aaa2de776` now `5c7fc9961c86` |
| [6. The theorem for sines](../../the-squiggly-line-theorem/the-sine/README.md) | **S7** Do not expect a bigger model to start with a lower loss | changed since read | `f46572eb5f6a` now `fdce69e2be57` |
| [7. The theorem for any function](../../the-squiggly-line-theorem/any-function/README.md) | **S7** Do not expect a bigger model to start with a lower loss; **A14** Treat frequency, bump width, stride and temperature as one dial | changed since read | `e294a9f8bd8a` now `766ca19991bb` |
| [50. The egg carton](../../connection-to-egg-cartons/the-egg-carton/README.md) | **S7** Do not expect a bigger model to start with a lower loss | changed since read | `26ae933d9566` now `a142b95057b8` |
| [The egg carton with no dominant term: closer, in distribution](../../connection-to-egg-cartons/hyper-egg-carton-reach/README.md) | **S7** Do not expect a bigger model to start with a lower loss | changed since read | `99373411d3fb` now `98fb1df956f5` |
| [60. The egg carton transformer](../../connection-to-egg-cartons/the-egg-carton-transformer/README.md) | **X2** For a pattern that should hold at any place, score the gap between positions | changed since read | `5737e27ab31e` now `7e252ecb26a0` |
| [Double descent for the egg carton](../../connection-to-egg-cartons/double-descent-egg-carton/README.md) | **S6** Make the fast features small; **H1** Write the prediction and the stop rule before the run, and report a failed one as failed | changed since read | `5a07cce20afd` now `9faea719c6bc` |
| [8. Folds](../../connection-to-the-wind-tunnel/folds/README.md) | **S9** Count the squiggles the target needs before choosing depth or width | changed since read | `8befa08b9c7a` now `617fcd481c98` |
| [The wind tunnel, in plain words](../../connection-to-the-wind-tunnel/wind-tunnel-and-polarizers/README.md) | **A3** For depth, use skip connections and normalisation together | changed since read | `885286ea339f` now `bf0ee3826696` |
| [The bridge between the Fourier model and the ReLU wind tunnel](../../connection-to-the-wind-tunnel/fourier-and-relu-bridge/README.md) | **S9** Count the squiggles the target needs before choosing depth or width | changed since read | `d568de4be153` now `575273bc8de9` |
| [Tent waves and hinges: the two wave families with ReLUs](../../connection-to-the-wind-tunnel/relu-tent-families/README.md) | **S6** Make the fast features small | changed since read | `2bbf0737b0b8` now `d1d37609bd74` |
| [How many different features a ReLU layer has at the training points](../../connection-to-the-wind-tunnel/relu-rank/README.md) | **S9** Count the squiggles the target needs before choosing depth or width | changed since read | `371f72014519` now `e64522be1fac` |
| [61. Double descent](../../connection-to-double-descent/double-descent/README.md) | **S1** Keep away from "as many parameters as training points"; **S4** Choose the side of the peak by how noisy the labels are; **S5** Under the peak, the best model is well short of the peak; **N1** Read a high peak as noise times an amplification, not as a broken model | changed since read | `fdfb7822df0b` now `b12f6b128c59` |
| [Double descent, as the travel peak](../../connection-to-double-descent/double-descent-as-the-travel-peak/README.md) | **S1** Keep away from "as many parameters as training points"; **S2** With fixed data, go well past the threshold or stay well under it; **S6** Make the fast features small | changed since read | `f464a8c057e5` now `23abfb4fd551` |
| [Noise on the double descent curve: three readings](../../connection-to-double-descent/noise-on-double-descent/README.md) | **N1** Read a high peak as noise times an amplification, not as a broken model | changed since read | `97426b60d7fa` now `b8058523d6b5` |
| [The two sides of the double descent peak](../../connection-to-double-descent/double-descent-sides/README.md) | **S4** Choose the side of the peak by how noisy the labels are; **S5** Under the peak, the best model is well short of the peak | changed since read | `4684fee39e30` now `93c1c1a8f2fe` |
| [Denoising a dataset with double descent](../../connection-to-double-descent/denoising-with-double-descent/README.md) | **N2** Look for wrong labels with a small model and a large one, never one at the threshold; **N3** Recheck a flagged label. Do not delete the point; **N4** Judge a sample by where its pull lands; **N5** Do not expect distillation to clean the labels | changed since read | `de12534be8a9` now `3858e8a10482` |
| [Amplification and distillation](../../connection-to-double-descent/amplification/README.md) | **F5** Distil many steps into one only when each step shrinks distances | changed since read | `d8de36aac972` now `301263433ff0` |
| [26. The perceptron, XOR and no free lunch](../../fundamentals-the-perceptron-xor-and-no-free-lunch/the-perceptron/README.md) | **D2** Write down the assumption that makes new inputs predictable; **D3** Expect the examples near the boundary to be the slow ones; **D6** When a flat boundary fails, add one lifted feature or one fold | changed since read | `18a79a334da7` now `55f598392b8c` |
| [The perceptron, XOR and no free lunch: nearness to a boundary](../../fundamentals-the-perceptron-xor-and-no-free-lunch/perceptron/README.md) | **D2** Write down the assumption that makes new inputs predictable; **D6** When a flat boundary fails, add one lifted feature or one fold | changed since read | `74a3659ffff6` now `fdf9aed9ab1a` |
| [25. Classification](../../fundamentals-classification/classification/README.md) | **R4** With hard labels, give the loss a floor; **F4** Distil from soft labels | changed since read | `02f99b5e6f35` now `fa0dcefb1eef` |
| [Cross-entropy: classification in the same picture](../../fundamentals-classification/cross-entropy/README.md) | **R4** With hard labels, give the loss a floor | changed since read | `1703d258623b` now `a741c0ae45ee` |
| [32. Depth against width](../../fundamentals-depth-against-width/depth-against-width/README.md) | **S9** Count the squiggles the target needs before choosing depth or width | changed since read | `be776c566c07` now `d8732b6d0cb1` |
| [30. Signals through depth](../../fundamentals-signals-through-depth/signals-through-depth/README.md) | **A1** Initialise for a gain of one per layer; **A5** Where units die, use a leaky ReLU | changed since read | `89e65838db14` now `68664d3be8cc` |
| [17. The shortest trip](../../fundamentals-the-shortest-trip/the-shortest-trip/README.md) | **O11** Choose the starting weights knowing that training ends at the fit nearest to them | changed since read | `c1d9c426c8fe` now `b87f36181d6d` |
| [The trained path as a path of least action](../../fundamentals-the-shortest-trip/least-action/README.md) | **O11** Choose the starting weights knowing that training ends at the fit nearest to them | changed since read | `3f30dcf60972` now `6485c5b91c9f` |
| [18. Strong directions first](../../fundamentals-strong-directions-first/strong-directions-first/README.md) | **O10** Expect the coarse pattern first, and do not read a plateau as the end; **T5** Trust one stopping step only when the strong patterns carry the signal | changed since read | `482f517daaf8` now `3feb1b07f6fe` |
| [Spectral bias: strong directions first](../../fundamentals-strong-directions-first/spectral-bias/README.md) | **O10** Expect the coarse pattern first, and do not read a plateau as the end | changed since read | `beda00efd485` now `677f5512e501` |
| [43. Bias and variance](../../fundamentals-bias-and-variance/bias-and-variance/README.md) | **R2** Set the regulariser between the strength of the signal and of the noise | changed since read | `246e5a49262c` now `53d61da97e88` |
| [Bias and variance, and what the dial is](../../fundamentals-bias-and-variance/bias-variance/README.md) | **R2** Set the regulariser between the strength of the signal and of the noise | changed since read | `af2ce9744254` now `8d77d628248c` |
| [20. Weight decay and early stopping](../../fundamentals-weight-decay-and-early-stopping/weight-decay-and-early-stopping/README.md) | **R1** Use weight decay or early stopping as one tool with two handles; **R2** Set the regulariser between the strength of the signal and of the noise; **T1** Ask two questions apart: has training finished, and should it stop early?; **T4** With noisy labels, do not train to the end unless far past the threshold | changed since read | `cc3b3f16392d` now `7749633eac32` |
| [When to stop training: what can be said formally](../../fundamentals-weight-decay-and-early-stopping/when-to-stop/README.md) | **T1** Ask two questions apart: has training finished, and should it stop early?; **T2** If the noise level is known, stop when the training residual reaches it; **T3** Otherwise set data aside and stop at its lowest error; **T4** With noisy labels, do not train to the end unless far past the threshold; **T5** Trust one stopping step only when the strong patterns carry the signal | changed since read | `f4a1ea0f53d5` now `e5ff7abbf52f` |
| [21. Dropout, noise and other regularisers](../../fundamentals-dropout-noise-and-other-regularisers/dropout-and-noise/README.md) | **R3** Count dropout as weight decay; **R5** Read input noise as smoothing, and know its charge; **R6** Read mixup, adversarial training and stochastic depth as charges on slope; **F4** Distil from soft labels | changed since read | `187982900167` now `eb4daad0eeb3` |
| [Dropout is weight decay](../../fundamentals-dropout-noise-and-other-regularisers/dropout/README.md) | **R3** Count dropout as weight decay | changed since read | `e0dfaa29964b` now `bb3998bcff71` |
| [22. Batches, small steps and budgets](../../fundamentals-batches-small-steps-and-budgets/batches-steps-and-budgets/README.md) | **S3** With data to spare, grow the model and the data together; **O3** Warm up, and change things in small steps; **O4** Double the batch and the learning rate together only while the rate is small | changed since read | `e4f4fa64be02` now `934e69126654` |
| [Batch size and learning rate](../../fundamentals-batches-small-steps-and-budgets/batch-size/README.md) | **O4** Double the batch and the learning rate together only while the rate is small | changed since read | `be30ec426568` now `a5d80424b89b` |
| [Many small steps](../../fundamentals-batches-small-steps-and-budgets/small-steps/README.md) | **O3** Warm up, and change things in small steps | changed since read | `ae3dc2a65cdc` now `eb7c35499145` |
| [Chinchilla: how to split a compute budget](../../fundamentals-batches-small-steps-and-budgets/compute-budget/README.md) | **S2** With fixed data, go well past the threshold or stay well under it; **S3** With data to spare, grow the model and the data together | changed since read | `490f515804ca` now `7419ce199c12` |
| [23. Adam, AdamW and clipping](../../fundamentals-adam-adamw-and-clipping/adam-and-clipping/README.md) | **O5** With Adam, use AdamW, not an L2 penalty in the loss; **O6** Expect Adam to fit the weak directions, and the noise in them, sooner; **O7** Clip the gradient where one bad step is costly, and count the cost in steps; **O12** When training inside a subspace, expect a longer trip; **F6** Bound the effect of rounding the weights before you quantise | changed since read | `6220364fbcde` now `c07cdad436ae` |
| [Rules for the step: Adam, clipping, low-rank training and rounding](../../fundamentals-adam-adamw-and-clipping/step-rules/README.md) | **O5** With Adam, use AdamW, not an L2 penalty in the loss; **O7** Clip the gradient where one bad step is costly, and count the cost in steps; **O12** When training inside a subspace, expect a longer trip; **F6** Bound the effect of rounding the weights before you quantise | changed since read | `3b8d91c081de` now `c826ee120598` |
| [31. Skips and normalisation](../../fundamentals-skips-and-normalisation/skips-and-normalisation/README.md) | **A3** For depth, use skip connections and normalisation together | changed since read | `30f173080a9a` now `c6fa53859c51` |
| [Skip connections and normalisation, as polarizers](../../fundamentals-skips-and-normalisation/skip-and-norm/README.md) | **A3** For depth, use skip connections and normalisation together | changed since read | `e6274a43a243` now `6a20770c1747` |
| [33. Convolution](../../fundamentals-convolution/convolution/README.md) | **A7** Use convolution for local patterns, and count what each stride costs | changed since read | `47d96be5c461` now `ffe54d6ad463` |
| [Convolution, stride and upsampling](../../fundamentals-convolution/convolution-stride-and-upsampling/README.md) | **A7** Use convolution for local patterns, and count what each stride costs | changed since read | `7eaac4b04153` now `6e189312f0fa` |
| [36. Attention](../../fundamentals-attention/attention/README.md) | **X1** Keep skips and feed-forward layers around attention | changed since read | `49de0a4a915c` now `7a62a053e8b9` |
| [Attention: a weighted average, and one step of training](../../fundamentals-attention/attention-one-step-of-training/README.md) | **X1** Keep skips and feed-forward layers around attention | changed since read | `ec4bbf2be329` now `73005628993c` |
| [54. Positions that carry over](../../connection-to-transformers/positions-that-carry-over/README.md) | **X2** For a pattern that should hold at any place, score the gap between positions; **X3** To go past the trained length, stretch only the slow position clocks | changed since read | `fedfbfe80861` now `022b19c31c63` |
| [Long context: stretched positions, slow clocks, and attention as random waves](../../connection-to-transformers/long-context-positions/README.md) | **X3** To go past the trained length, stretch only the slow position clocks | changed since read | `50043d87fa0d` now `b6cd27f3cfe6` |
| [55. Attending to less: long context, part 2](../../connection-to-transformers/attending-to-less/README.md) | **X4** Before using sparse attention, count its reach in layers; **X5** Before dropping tokens or passages, read off what it costs | changed since read | `2edc1132d987` now `8b6cedcc9eef` |
| [Long context: five more bounds](../../connection-to-transformers/long-context-bounds/README.md) | **X2** For a pattern that should hold at any place, score the gap between positions; **X4** Before using sparse attention, count its reach in layers; **X8** Repeat an instruction once or twice, not ten times | changed since read | `85bf425ab4ca` now `665f50ddb3ba` |
| [56. Keeping what was computed](../../connection-to-transformers/keeping-what-was-computed/README.md) | **X6** Use the key-value cache freely; its price is memory; **X7** Merge stored tokens that have the same value, and add the log of the count | changed since read | `6a3868d57b62` now `7c533fef5af2` |
| [Long context: the dropped share and the key-value cache](../../connection-to-transformers/long-context/README.md) | **X5** Before dropping tokens or passages, read off what it costs; **X6** Use the key-value cache freely; its price is memory | changed since read | `a3519cad2cff` now `11b0543605c6` |
| [57. Putting less in](../../connection-to-transformers/putting-less-in/README.md) | **X5** Before dropping tokens or passages, read off what it costs; **X10** A summary is safe only for the questions it keeps the answer to | changed since read | `f685c8344e70` now `e49b6f0f371a` |
| [Long context: putting less in, and carrying a state](../../connection-to-transformers/long-context-state/README.md) | **X7** Merge stored tokens that have the same value, and add the log of the count; **X9** To remember over `n` steps in a state, keep the forget gate within about `1 / n` of one; **X10** A summary is safe only for the questions it keeps the answer to | changed since read | `fb68d29a6a34` now `106c96953861` |
| [58. A state instead of a context](../../connection-to-transformers/a-state-instead-of-a-context/README.md) | **X9** To remember over `n` steps in a state, keep the forget gate within about `1 / n` of one | changed since read | `3e9301e4bc57` now `5bb0ba93a33a` |
| [59. The prompt: saying it again, and working in steps](../../connection-to-transformers/the-prompt/README.md) | **X8** Repeat an instruction once or twice, not ten times | changed since read | `c26a84807386` now `9347579cb5c7` |
| [Long context: the recalled names checked against their sources](../../connection-to-transformers/long-context-sources/README.md) | **H4** Check a recalled name or number against its source | changed since read | `ce06595655ef` now `0a2c1643c015` |
| [The position-score transformer](../../connection-to-transformers/position-score-transformer/README.md) | **X2** For a pattern that should hold at any place, score the gap between positions | changed since read | `31f5afb18ce1` now `0d4ac7e4b86d` |
| [A continuous Q, K and V: thinning the keys](../../connection-to-transformers/thinned-keys/README.md) | **X7** Merge stored tokens that have the same value, and add the log of the count | changed since read | `9cba481dfeff` now `f32b5a079215` |
| [Looped transformers, as the wind tunnel in a loop](../../connection-to-transformers/looped-transformers/README.md) | **A13** Loop a layer only when the work is one step repeated; **Q3** For a harder question, add loops or steps, not samples | changed since read | `1466902ee80f` now `303ed32d2ce3` |
| [Test-time compute: three ways to spend more on one question](../../connection-to-transformers/test-time-compute/README.md) | **E2** Ensemble when the members disagree, and expect only the noise to fall; **Q1** Vote only when one sample is right more than half the time; **Q2** With an exact checker, retry; **Q3** For a harder question, add loops or steps, not samples | changed since read | `f5878c312940` now `aab74bd0efa5` |
| [19. The largest step](../../connection-to-how-training-works/the-largest-step/README.md) | **O1** Keep the learning rate times the sharpness below 2; **O2** If training is slow, look at how uneven the strengths are; **O3** Warm up, and change things in small steps | changed since read | `90f397c78bad` now `d06970ce7a61` |
| [The edge of stability](../../connection-to-how-training-works/edge-of-stability/README.md) | **O1** Keep the learning rate times the sharpness below 2 | changed since read | `cbc7c46e1dd8` now `f66503bf680b` |
| [44. Benign overfitting](../../connection-to-generalisation-and-robustness/benign-overfitting/README.md) | **S10** If you fit noisy labels exactly, have many spare features | changed since read | `c1c2b298b4ee` now `eda11745af1c` |
| [Benign overfitting: fitting the noise without paying for it](../../connection-to-generalisation-and-robustness/fitting-the-noise-without-paying/README.md) | **S10** If you fit noisy labels exactly, have many spare features | changed since read | `5bbcdc889c42` now `18a45a2705b9` |
| [45. Pruning and forgetting](../../connection-to-generalisation-and-robustness/pruning-and-forgetting/README.md) | **F1** Fine-tune gently; **F2** To see what later training can disturb least, sort by strength; **F3** Prune the weights that carry no strength in the directions the labels use | changed since read | `45964fd37612` now `cde364a1d3ef` |
| [Stubbornness and steadfastness: two orders, one ellipse](../../connection-to-generalisation-and-robustness/stubborn-and-steadfast/README.md) | **F2** To see what later training can disturb least, sort by strength | changed since read | `c94d81fffdf0` now `b89e9bae58d8` |
| [Lottery tickets: what pruning costs](../../connection-to-generalisation-and-robustness/lottery-ticket/README.md) | **F3** Prune the weights that carry no strength in the directions the labels use | changed since read | `db7ffbfb1aca` now `8b2ea3c58204` |
| [46. The dimpled manifold](../../connection-to-generalisation-and-robustness/the-dimpled-manifold/README.md) | **A11** Hold the slope down where robustness matters | changed since read | `fac0550ffe64` now `5ea438dce38c` |
| [The dimpled manifold, in the squiggly line picture](../../connection-to-generalisation-and-robustness/dimpled-manifold/README.md) | **A11** Hold the slope down where robustness matters | changed since read | `01c513ad004c` now `ee4a09531e5b` |
| [37. Ensembles and the ideal denoiser](../../connection-to-ensembles-and-diffusion/ensembles-and-the-denoiser/README.md) | **E2** Ensemble when the members disagree, and expect only the noise to fall; **G3** Check a diffusion model for copies of its training set | changed since read | `12220179b0f2` now `bf6b3e8adb75` |
| [Averages: ensembles, weight averaging and the ideal denoiser](../../connection-to-ensembles-and-diffusion/averaging/README.md) | **E2** Ensemble when the members disagree, and expect only the noise to fall; **G3** Check a diffusion model for copies of its training set | changed since read | `681a6348b504` now `c47190585b8a` |
| [38. Mixing: graphs, noise schedules and guidance](../../connection-to-ensembles-and-diffusion/mixing/README.md) | **D4** With a few wild labels, use absolute error; **A9** Do not expect an averaging layer to add detail; **G4** Use guidance knowing it is the one step that leaves the examples' span | changed since read | `d18ee51bace5` now `d4104382f42c` |
| [Mixing: graph networks, diffusion schedules, augmentation, guidance](../../connection-to-ensembles-and-diffusion/mixing-graphs-diffusion-augmentation/README.md) | **D4** With a few wild labels, use absolute error; **G4** Use guidance knowing it is the one step that leaves the examples' span | changed since read | `f859e9a1f543` now `c64cc1044472` |
| [49. Parity is a zigzag](../../connection-to-famous-problems/parity-is-a-zigzag/README.md) | **S9** Count the squiggles the target needs before choosing depth or width | changed since read | `edc4a633cc32` now `e0bdcf2926c9` |
| [11. The lift](../../connection-to-the-shape-of-a-network/the-lift/README.md) | **D5** Lift the input when the target is squiggly, and choose the top frequency on purpose | changed since read | `82f4a6e2504e` now `08263bc2de3b` |
| [Squiggly below, flat above: the kernel trick](../../connection-to-the-shape-of-a-network/kernel-trick/README.md) | **D5** Lift the input when the target is squiggly, and choose the top frequency on purpose | changed since read | `6a92bb4f868b` now `9346c50bef93` |
| [The Fourier lift: Fourier features, position signals and convolution](../../connection-to-the-shape-of-a-network/fourier-lift/README.md) | **D5** Lift the input when the target is squiggly, and choose the top frequency on purpose | changed since read | `4402c612455c` now `98935fc7c0e7` |
| [Radial basis functions: the width of a bump is its slope](../../connection-to-the-shape-of-a-network/radial-basis/README.md) | **D5** Lift the input when the target is squiggly, and choose the top frequency on purpose; **A14** Treat frequency, bump width, stride and temperature as one dial | changed since read | `5506a463c771` now `863651ca54e7` |
| [Position embeddings](../../connection-to-the-shape-of-a-network/position-embeddings/README.md) | **X2** For a pattern that should hold at any place, score the gap between positions | changed since read | `e22e0b4aa995` now `74f1be7eb341` |
| [28. The slope of a network](../../connection-to-the-shape-of-a-network/the-slope-of-a-network/README.md) | **A1** Initialise for a gain of one per layer; **A11** Hold the slope down where robustness matters | changed since read | `674d620ecaa4` now `f0e993969b8d` |
| [How steep a network can be, and what that slope costs](../../connection-to-the-shape-of-a-network/network-slope/README.md) | **A11** Hold the slope down where robustness matters; **E5** Calibrate with a temperature after training | changed since read | `6d0141be938f` now `e062466c831e` |
| [29. The distance field](../../connection-to-the-shape-of-a-network/the-distance-field/README.md) | **A12** For a shape, learn the distance field and step by its value | changed since read | `5f396729009c` now `7a784390c566` |
| [Signed distance functions](../../connection-to-the-shape-of-a-network/signed-distance/README.md) | **A12** For a shape, learn the distance field and step by its value | changed since read | `abaa00cd6ec3` now `6973f38ecb4a` |
| [34. Capacity and compression](../../connection-to-the-shape-of-a-network/capacity-and-compression/README.md) | **S2** With fixed data, go well past the threshold or stay well under it; **S8** Count one parameter for each arbitrary label you must store; **E4** Treat a log-loss below the entropy of the data as a bug; **A8** Do not make the layer before the scores narrower than the table you want | changed since read | `9b4235930bc8` now `e55c892cab05` |
| [Storage capacity: what a network can memorise](../../connection-to-the-shape-of-a-network/capacity/README.md) | **S8** Count one parameter for each arbitrary label you must store | changed since read | `664b5e54834d` now `a1318c4509d5` |
| [The information bottleneck, by counting](../../connection-to-the-shape-of-a-network/information-bottleneck/README.md) | **A8** Do not make the layer before the scores narrower than the table you want | changed since read | `aacf8edd7d10` now `7e84f2ce9b1d` |
| [Compression: folds, code length and travel](../../connection-to-the-shape-of-a-network/code-length/README.md) | **E4** Treat a log-loss below the entropy of the data as a bug | changed since read | `69e5748a7e6d` now `7adf616de198` |
| [35. The landscape: connected fits and collapsed classes](../../connection-to-the-shape-of-a-network/the-landscape/README.md) | **E3** Line the units up before averaging the weights of two networks | changed since read | `086fe374442c` now `fa22e8924732` |
| [Mode connectivity: when two fits are joined by a straight line](../../connection-to-the-shape-of-a-network/mode-connectivity/README.md) | **E3** Line the units up before averaging the weights of two networks | changed since read | `d25a74fda0e7` now `9400ba5f6d52` |
| [Squiggles per parameter: steps, ramps, leaky ramps, folds and waves](../../connection-to-the-shape-of-a-network/squiggles-per-parameter/README.md) | **S9** Count the squiggles the target needs before choosing depth or width | changed since read | `49a9b321c587` now `75d41dac508c` |
| [24. Symmetry: flat minima and normalisation](../../connection-to-regularisation-losses-and-games/symmetry/README.md) | **A4** At depth, prefer pre-norm; **O8** Do not compare models by sharpness alone; **O9** On weights that feed a normalisation, read weight decay as a step-size control | changed since read | `f9f4301fdd04` now `0d46d19dfde5` |
| [Flat minima: flatter is farther](../../connection-to-regularisation-losses-and-games/flat-minima/README.md) | **O8** Do not compare models by sharpness alone | changed since read | `84397e6fea8c` now `121a4c2b67da` |
| [Symmetries: changes to the weights that leave the line alone](../../connection-to-regularisation-losses-and-games/symmetries-of-the-weights/README.md) | **A4** At depth, prefer pre-norm; **O9** On weights that feed a normalisation, read weight decay as a step-size control | changed since read | `e7ec5eb046b4` now `239d568bb306` |
| [27. Two players: the GAN game](../../connection-to-regularisation-losses-and-games/two-players/README.md) | **G1** In a GAN, hold the critic to slope one; **G2** Expect two players that step together to spiral | changed since read | `bad946df8356` now `02ef6b97c51f` |
| [The GAN game: the best critic, and why the players spiral](../../connection-to-regularisation-losses-and-games/gan-game/README.md) | **G1** In a GAN, hold the critic to slope one; **G2** Expect two players that step together to spiral | changed since read | `8547eb228aa7` now `7f2e3f2457aa` |
| [39. Hard choices and temperature](../../connection-to-similarity-and-counting/hard-choices-and-temperature/README.md) | **E5** Calibrate with a temperature after training; **G5** Use temperature as the one dial between quality and variety; **G6** Do not trust a straight-through gradient to point the right way | changed since read | `1d617672971c` now `029c7abc8900` |
| [40. Neighbours](../../connection-to-similarity-and-counting/neighbours/README.md) | **D1** Where the target is steep, plan for more data | changed since read | `33b5cc1eb62a` now `9224c34f5f73` |
| [Nearness in use: neighbours, k-means, contrastive learning](../../connection-to-similarity-and-counting/nearness-in-use/README.md) | **D1** Where the target is steep, plan for more data | changed since read | `1870073e6aa3` now `e94b1aeb4e84` |
| [41. Counting](../../connection-to-similarity-and-counting/counting/README.md) | **A10** Do not ask an average to count | changed since read | `9110f19614df` now `99b1a2067fa0` |
| [Counting: why a model can draw six fingers](../../connection-to-similarity-and-counting/counting-six-fingers/README.md) | **A10** Do not ask an average to count | changed since read | `9e6b09a0d7f2` now `d10f0afa43fd` |
| [42. Same kernel, same predictions](../../connection-to-similarity-and-counting/same-kernel/README.md) | **E1** Compare two learners by their kernels before their architectures | changed since read | `4e6953422aef` now `1b7f0aff08f0` |
| [Same kernel, same predictions](../../connection-to-similarity-and-counting/same-kernel-early-access/README.md) | **E1** Compare two learners by their kernels before their architectures | changed since read | `9590fafc23dc` now `eb774d89c1c1` |
| [51. Sums of waves and fractal curves](../../connection-to-surfaces-and-waves/the-wave-series/README.md) | **S6** Make the fast features small | changed since read | `a7e7b105b851` now `1e2fae0e83f9` |
| [Is a Fourier series a fractal?](../../connection-to-surfaces-and-waves/fourier-fractal/README.md) | **S6** Make the fast features small | changed since read | `aa4f3a9a4062` now `e1dbc8320ecb` |
| [52. Heat: smoothing as a way to be less steep](../../connection-to-heat-and-smoothing/heat/README.md) | **R5** Read input noise as smoothing, and know its charge | changed since read | `cd9e478b8c54` now `bfab3906c536` |
| [Heat and the squiggly line](../../connection-to-heat-and-smoothing/heat-equation/README.md) | **R5** Read input noise as smoothing, and know its charge | changed since read | `5f137f120914` now `caed1ca63f78` |
| [53. Gated layers: SwiGLU, products and squiggles](../../connection-to-gated-layers/gated-layers/README.md) | **A6** Where the target needs products, use a gated layer | changed since read | `e69d08b6c56c` now `bd71c22d89a7` |
| [12. Layers as polarizers](../../connection-to-exotic-hardware-light-and-rubber/polarizers/README.md) | **A3** For depth, use skip connections and normalisation together; **A5** Where units die, use a leaky ReLU | changed since read | `00dcc4b382d3` now `1eae6d96677f` |
| [13. One factor, again and again](../../a-map/one-factor/README.md) | **O1** Keep the learning rate times the sharpness below 2; **O10** Expect the coarse pattern first, and do not read a plateau as the end | changed since read | `00e3702f1ad4` now `21f5abb73fb8` |
| [14. Three ways to combine slope](../../a-map/combining-slope/README.md) | **A3** For depth, use skip connections and normalisation together; **A9** Do not expect an averaging layer to add detail | changed since read | `550cf52e7fa0` now `bfb336424e5d` |
| [15. Averages](../../a-map/averages/README.md) | **A9** Do not expect an averaging layer to add detail; **X1** Keep skips and feed-forward layers around attention; **G3** Check a diffusion model for copies of its training set | changed since read | `f14383769399` now `53e4593174c1` |
| [16. New inputs](../../a-map/new-inputs/README.md) | **S10** If you fit noisy labels exactly, have many spare features | changed since read | `2b202f798de0` now `d1fae3436137` |
| [Insights: what the proofs have in common](../../a-map/insights/README.md) | **A14** Treat frequency, bump width, stride and temperature as one dial; **R4** With hard labels, give the loss a floor; **A9** Do not expect an averaging layer to add detail | changed since read | `c237abcb3728` now `71e83f0c0b7c` |
| [9. Travel](../../why-networks-obey-it/travel/README.md) | **S7** Do not expect a bigger model to start with a lower loss | changed since read | `e0e444aa1b81` now `39b5b02af819` |
| [10. The kernel](../../why-networks-obey-it/the-kernel/README.md) | **S1** Keep away from "as many parameters as training points"; **E1** Compare two learners by their kernels before their architectures | changed since read | `eb025804ad20` now `57df386d3d72` |
| [Training can use the nearness, once the phase matches](../../details-the-theorem/phase-matching/README.md) | **S7** Do not expect a bigger model to start with a lower loss | changed since read | `8aa872b88e1f` now `268affaf4c62` |
| [The squiggly line theorem, without the sines](../../details-the-theorem/general-theorem/README.md) | **S7** Do not expect a bigger model to start with a lower loss | changed since read | `8f2ceeafba9b` now `37aaaad2defe` |
| [Resolution of the Squiggly Line Conjecture](../../details-folds/RESOLUTION/README.md) | **S7** Do not expect a bigger model to start with a lower loss; **H2** Check that a metric measures what its name says | changed since read | `fdfd1177e31c` now `e7b083a1f1d0` |
| [Experiment Log — full re-run, 19 September 2026](../../details-folds/EXPERIMENT_LOG/README.md) | **H1** Write the prediction and the stop rule before the run, and report a failed one as failed; **H3** Size the sampling grid for the steepest curve, and report the vertical error beside any distance | changed since read | `3a87256a10ce` now `9427cc04d255` |
| [What adding parameters changes, in plain words](../../details-travel/fourier-parameters/README.md) | **S7** Do not expect a bigger model to start with a lower loss | changed since read | `75d376878eae` now `d0fe022beda6` |
| [A loss that measures travel](../../details-travel/travel-loss/README.md) | **S7** Do not expect a bigger model to start with a lower loss | changed since read | `97ebc46eae71` now `22f01e1d3ce9` |
| [A chain of Markov chains](../../details-the-kernel/chain-of-markov-chains/README.md) | **A9** Do not expect an averaging layer to add detail | changed since read | `bae7d9ae003e` now `223f916eb644` |
| [Literature Survey: Squiggly Line Conjecture](../../what-is-not-here/literature-survey/README.md) | **H4** Check a recalled name or number against its source | changed since read | `754acf41a9c0` now `ea008182b941` |
| [An audit of the connections](../../what-is-not-here/an-audit-of-the-connections/README.md) | **H5** Say what kind of connection a claim is | changed since read | `20e47717e67e` now `0afe80be1c2a` |

## Pages with no rule of thumb

A page is here on purpose, with the reason. A page with neither a rule nor a reason fails the check.

| Page | Why no rule comes from it | Read | Page hash when read |
|---|---|---|---|
| [The Squiggly Line Theorem: A Guided Tour of the Proofs](../../README.md) | the contents page of the book | changed since read | `974ff3170c56` now `423ecd6b4e54` |
| [Preface](../../front-and-back-matter/preface/README.md) | the preface: what the book is and how it was made | changed since read | `f396ed245b76` now `515e562289eb` |
| [Preliminaries: the words, with pictures](../../front-and-back-matter/preliminaries/README.md) | definitions and notation only; the rules that use them cite the chapters | changed since read | `ae70a48248c7` now `f5f48f35e09d` |
| [48. The waves of the primes](../../connection-to-famous-problems/the-waves-of-the-primes/README.md) | number theory; no statement about training | changed since read | `10d4d76e6781` now `8fcb747c7b4d` |
| [The squiggly line and the Riemann zeta function](../../connection-to-famous-problems/riemann-hypothesis/README.md) | number theory; no statement about training | changed since read | `0322ae268a7d` now `5a476953c1b5` |
| [Neural collapse: why the classes end up on a simplex](../../connection-to-the-shape-of-a-network/neural-collapse/README.md) | explains an observation (classes end on a centred simplex); it gives nothing to do | changed since read | `923168f402bb` now `04dd3452fd73` |
| [A trained plate between two polarizers](../../connection-to-exotic-hardware-light-and-rubber/polarizer-classifier/README.md) | an optical device, not a training run; its predictions and failures are reported on the page | changed since read | `b8bcb54279ec` now `9af93df6ec16` |
| [Squeezed rubber discs as plates you can set by hand](../../connection-to-exotic-hardware-light-and-rubber/rubber-discs/README.md) | notes on a video about photoelastic discs; every statement is recalled | changed since read | `24ea8de8a87b` now `4ac58c781a7a` |
| [A plate of squeezed rubber discs: how one disc works](../../connection-to-exotic-hardware-light-and-rubber/rubber-disc-plate/README.md) | the optics of one rubber disc | changed since read | `4c939626f940` now `35eb643cac8e` |
| [Rubber discs packed in a frame: the pressure comes from the walls](../../connection-to-exotic-hardware-light-and-rubber/packed-discs/README.md) | optical hardware: which settings a plate of packed discs has | changed since read | `55988121a9b1` now `f9b7818cf0dd` |
| [2. How to read a proof here](../../reading-the-proofs/reading-a-proof/README.md) | how to read a Lean proof; nothing about training | changed since read | `fbfa7c62f67a` now `aad241066d3a` |
| [Which theorems need no axiom](../../reading-the-proofs/lean-axioms/README.md) | a count of the axioms the proofs use | changed since read | `ff76ce51bce7` now `93c593b3890c` |
| [47. What is not here](../../what-is-not-here/what-is-not-here/README.md) | a list of what the book does not cover | changed since read | `eb936e256022` now `27430733c713` |
| [Supporting proofs](../../what-is-not-here/supporting-proofs/README.md) | a list of the proofs by topic and by paper | changed since read | `138b6d7f49cf` now `804571657460` |
| [Wishlist and open problems](../../what-is-not-here/wishlist/README.md) | a list of what is not proved yet | changed since read | `d54fec56809c` now `6e6fbbe555f9` |
| [Glossary](../../front-and-back-matter/glossary/README.md) | the glossary | changed since read | `5231579a512a` now `df34d5c8a8d1` |
| [Theorem index](../../notes/theorem-index.md) | written by a script from the Lean sources | not followed | not followed |
| [References](../../front-and-back-matter/references/README.md) | the list of references | changed since read | `04bf6bd10c9f` now `cf65d75cda17` |
| [How to cite this book](../../front-and-back-matter/how-to-cite/README.md) | how to cite the book | changed since read | `bb8ebaa067d3` now `8136a5447c21` |
| [License](../../front-and-back-matter/license/README.md) | the licence | changed since read | `0e4b9ae6ec55` now `9ed5fff1251c` |
| [Early access pages](../../notes/README.md) | written by a script: the list of the notes | not followed | not followed |

## Run it yourself

```bash
python scripts/rules_of_thumb.py index --check   # is this page up to date, and is every page covered?
python scripts/rules_of_thumb.py stale           # which pages changed since they were read?
```
