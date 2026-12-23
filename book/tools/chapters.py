"""The chapter files of the book and the number each has in the reading order.

The file names carry no number (renamed on 18 Dec 2026). The number is the place of the chapter in this list, and this list is the order that the PDF and the web
version follow. The title carries no number (removed 19 Dec 2026, so that the order can be changed here alone). A new chapter
is added here.

A page that goes back to early access leaves this list, and its number stays unused, so that the numbers of the
other chapters, which dated records hold, do not move: 2 and 51 since 23 Dec 2026.
"""

CHAPTERS = [
    (0, "front-and-back-matter/preface/README.md"),
    (1, "the-squiggly-line-theorem/the-sine/README.md"),
    (3, "the-squiggly-line-theorem/two-distances/README.md"),
    (4, "reading-the-proofs/reading-a-proof/README.md"),
    (5, "the-squiggly-line-theorem/slope/README.md"),
    (6, "the-squiggly-line-theorem/nearness/README.md"),
    (7, "the-squiggly-line-theorem/the-blind-loss/README.md"),
    (8, "the-squiggly-line-theorem/any-function/README.md"),
    (9, "connection-to-the-wind-tunnel/folds/README.md"),
    (10, "why-networks-obey-it/travel/README.md"),
    (11, "why-networks-obey-it/the-kernel/README.md"),
    (12, "connection-to-the-shape-of-a-network/the-lift/README.md"),
    (13, "connection-to-exotic-hardware-light-and-rubber/polarizers/README.md"),
    (14, "a-map/one-factor/README.md"),
    (15, "a-map/combining-slope/README.md"),
    (16, "a-map/averages/README.md"),
    (17, "a-map/new-inputs/README.md"),
    (18, "fundamentals-the-shortest-trip/the-shortest-trip/README.md"),
    (19, "fundamentals-strong-directions-first/strong-directions-first/README.md"),
    (20, "connection-to-how-training-works/the-largest-step/README.md"),
    (21, "fundamentals-weight-decay-and-early-stopping/weight-decay-and-early-stopping/README.md"),
    (22, "fundamentals-dropout-noise-and-other-regularisers/dropout-and-noise/README.md"),
    (23, "fundamentals-batches-small-steps-and-budgets/batches-steps-and-budgets/README.md"),
    (24, "fundamentals-adam-adamw-and-clipping/adam-and-clipping/README.md"),
    (25, "connection-to-regularisation-losses-and-games/symmetry/README.md"),
    (26, "fundamentals-classification/classification/README.md"),
    (27, "fundamentals-the-perceptron-xor-and-no-free-lunch/the-perceptron/README.md"),
    (28, "connection-to-regularisation-losses-and-games/two-players/README.md"),
    (29, "connection-to-the-shape-of-a-network/the-slope-of-a-network/README.md"),
    (30, "connection-to-the-shape-of-a-network/the-distance-field/README.md"),
    (31, "fundamentals-signals-through-depth/signals-through-depth/README.md"),
    (32, "fundamentals-skips-and-normalisation/skips-and-normalisation/README.md"),
    (33, "fundamentals-depth-against-width/depth-against-width/README.md"),
    (34, "fundamentals-convolution/convolution/README.md"),
    (35, "connection-to-the-shape-of-a-network/capacity-and-compression/README.md"),
    (36, "connection-to-the-shape-of-a-network/the-landscape/README.md"),
    (37, "fundamentals-attention/attention/README.md"),
    (38, "connection-to-ensembles-and-diffusion/ensembles-and-the-denoiser/README.md"),
    (39, "connection-to-ensembles-and-diffusion/mixing/README.md"),
    (40, "connection-to-similarity-and-counting/hard-choices-and-temperature/README.md"),
    (41, "connection-to-similarity-and-counting/neighbours/README.md"),
    (42, "connection-to-similarity-and-counting/counting/README.md"),
    (43, "connection-to-similarity-and-counting/same-kernel/README.md"),
    (44, "fundamentals-bias-and-variance/bias-and-variance/README.md"),
    (45, "connection-to-generalisation-and-robustness/benign-overfitting/README.md"),
    (46, "connection-to-generalisation-and-robustness/pruning-and-forgetting/README.md"),
    (47, "connection-to-generalisation-and-robustness/the-dimpled-manifold/README.md"),
    (48, "what-is-not-here/what-is-not-here/README.md"),
    (49, "connection-to-famous-problems/the-waves-of-the-primes/README.md"),
    (50, "connection-to-famous-problems/parity-is-a-zigzag/README.md"),
    (52, "connection-to-surfaces-and-waves/the-wave-series/README.md"),
    (53, "connection-to-heat-and-smoothing/heat/README.md"),
    (54, "connection-to-gated-layers/gated-layers/README.md"),
    (55, "connection-to-transformers/positions-that-carry-over/README.md"),
    (56, "connection-to-transformers/attending-to-less/README.md"),
    (57, "connection-to-transformers/keeping-what-was-computed/README.md"),
    (58, "connection-to-transformers/putting-less-in/README.md"),
    (59, "connection-to-transformers/a-state-instead-of-a-context/README.md"),
    (60, "connection-to-transformers/the-prompt/README.md"),
    (61, "connection-to-egg-cartons/the-egg-carton-transformer/README.md"),
    (62, "connection-to-double-descent/double-descent/README.md"),
]

NUMBER_OF = {name: number for number, name in CHAPTERS}
FILE_OF = {number: name for number, name in CHAPTERS}
