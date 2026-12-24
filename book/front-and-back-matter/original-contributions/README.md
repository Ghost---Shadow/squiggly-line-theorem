# Our contributions

> This page is made by `python scripts/make_contributions_page.py --write` from the section
> "Our contributions" at the end of every page. Do not edit it by hand.

Most of this book restates known results in one picture. This page lists what the book adds,
grouped by kind and, inside a kind, by status and then in reading order.

Read "new" with care. A result or a model is called new only when a search did not find it
stated elsewhere. The searches were short, and a search is not a literature review. Each such
item says what was looked for. If you know an earlier source for an item, the item is wrong
and should be changed to "known". A source that a page names under "Known" without a
citation is **recollected**: it was not read again for this page.

| Kind | What it means | Items |
|---|---|---|
| [New results](#new-results) | A statement, proved or measured, that a search did not find stated elsewhere. | 0 |
| [New models](#new-models) | A model or a construction made for this book. | 2 |
| [Negative results](#negative-results) | A prediction written before a run that failed, or a claim proved false. | 143 |
| [New links](#new-links) | Two known things tied together here: a known result read as a case of the squiggly line. | 10 |
| [New measurements](#new-measurements) | A known effect measured here, with the number. | 98 |
| [New proofs in Lean](#new-proofs-in-lean) | A known result whose proof is checked by Lean here. | 179 |

153 pages were read. 125 have at least one item, and 28 have none.

No page claims a new result: no statement in the book was judged to be both more than a known
theorem in other words and absent from a search. What the book adds is of the other kinds.

## New results

A statement, proved or measured, that a search did not find stated elsewhere.

None.

## New models

A model or a construction made for this book.

### New models: proved

- [A tent stack on a clock](../../why-networks-obey-it/a-tent-stack-on-a-clock/README.md)
  - Fixed tent layers on a clock of whole numbers, each wave in two phases, with a skip to the only trained layer, and chosen so that every cell of its row in the table of variants can be proved. **proved**. Looked for: "fixed tent map features on integers modulo n with trained linear readout, every training property proved, toy model double descent grokking Lean" and "solvable model modular addition fixed triangle wave features linear readout frequency multiplier residual skip double descent weight decay analysis"; the searches found solvable models of modular arithmetic and accounts of grokking with learned features, and not this construction.

### New models: measured

- [Rubber discs packed in a frame: the pressure comes from the walls](../../connection-to-exotic-hardware-light-and-rubber/packed-discs/README.md)
  - A trainable optical plate made of packed photoelastic discs, in which the only trained numbers are the pushes on the walls of the frame, simulated with one to three plates on the MNIST digits. **measured**. Looked for: "photoelastic discs optical neural network trainable squeezed discs diffractive classifier boundary forces" and "mechanically reconfigurable photoelastic waveplate array diffractive deep neural network stress-induced birefringence training MNIST"; the searches found photoelastic force sensing read by neural networks and other reconfigurable diffractive networks, and no plate trained through wall forces.

## Negative results

A prediction written before a run that failed, or a claim proved false.

### Negative results: proved

- [What the loss cannot see](../../the-squiggly-line-theorem/the-blind-loss/README.md)
  - The Learning claim of the squiggly line conjecture, that a bigger, squigglier model starts with a smaller loss, is proved false for random-phase sines and any loss of `label − output`. **proved**.
- [The theorem for any function](../../the-squiggly-line-theorem/any-function/README.md)
  - "A squeezed model starts nearer, so it learns faster" is false in general: a squeeze can make two inputs with different labels collide, and then the loss has a floor that no weights get under. **proved**.
- [The lift](../../connection-to-the-shape-of-a-network/the-lift/README.md)
  - The claim that a single Gaussian bump is an instance of the theorem for any function is proved false: it does not reach every label from far away, and the distance from a data point off its centre does not vanish as the bump narrows (it stays at least the smaller of half the offset and about 0.86). **proved**.
- [Heat and the squiggly line](../../connection-to-heat-and-smoothing/heat-equation/README.md)
  - The proposal's claim that the best smoothing time is where the slope term and the movement term balance does not hold for curves known only by a bound and a slope limit: the capped bound at any time is never below the better of no smoothing and full smoothing. **proved**.
- [A tent stack on a clock](../../why-networks-obey-it/a-tent-stack-on-a-clock/README.md)
  - Past the threshold the noise part of the error of the shortest fit need not fall as features are added when their amplitudes fall, shown on 4 waves and 7 places (`past_the_threshold_with_falling_amplitudes_the_noise_part_of_the_error_can_rise`). **proved**.

### Negative results: measured

- [A network with a slope budget](../../connection-to-the-shape-of-a-network/a-network-with-a-slope-budget/README.md)
  - Removing the cap on the solved matrix was predicted to leave the character model above 1.837 nats, and it did: it reached 2.386, one seed. **measured**.

### Negative results: failed

- [A model that learns](../../the-squiggly-line-theorem/a-model-that-learns/README.md)
  - The prediction, written before the run, that the 95th percentile of the shift needed to hit a label stays below `3 × π / n` for sums of `n` sines: it lay between `3.4 × π / n` and `4.3 × π / n` for 8 to 128 terms. **failed**.
- [Slope](../../the-squiggly-line-theorem/slope/README.md)
  - For trained networks whose slopes barely differed, the predictions that the nearest distance ranks with the slope (correlation −0.14, at most −0.8 predicted) and that the smallest move against the slope under weight decay has a log-log slope between −1.25 and −0.75 (it was −0.59) did not hold (one seed). **failed**.
  - The prediction that training reaches the error floor of a slope limit to within 0.02 at every limit: at limit 0 the error was 1.0 against a floor of 0.5, because that network could only answer 0. **failed**.
- [What the loss cannot see](../../the-squiggly-line-theorem/the-blind-loss/README.md)
  - The prediction that absolute error at step zero would differ across eight networks by more than 0.05: the spread was 0.040. **failed**.
  - The prediction that ReLU networks of different shapes would still differ by more than 0.1 at step 100 on the smooth target: all five were between 0.007 and 0.051. **failed**.
- [The theorem for any function](../../the-squiggly-line-theorem/any-function/README.md)
  - The prediction that, with 16 weights, the squeeze with the largest test error is the one whose number of distinct inputs is nearest to 16, in at least 14 of 20 draws: it was so in 10. **failed**.
- [The egg carton transformer](../../connection-to-egg-cartons/the-egg-carton-transformer/README.md)
  - The prediction that the nearest distance falls with the squeeze failed on whole-number positions: 2.44, 2.52, 4.21, 6.54, 6.39 and 3.49 at squeezes 1 to 32. **failed**.
  - The prediction that a trained head travels less from a more squeezed start failed: the travel was 6.3, 5.6 and 9.5 at squeezes 1, 2 and 4 (means of 5 seeds), and at squeeze 8 no seed learned the task in 2000 steps. **failed**.
- [Double descent for the egg carton](../../connection-to-egg-cartons/double-descent-egg-carton/README.md)
  - With two inputs, the prediction that sine waves scaled by 1/j times 1/k end at a test error of 0.05 or less failed: it was 0.109, and a later run to a million parameters levelled off near 0.095. **failed**.
  - The prediction that sine waves scaled by 1/(j+k) end worse than the product scaling and rise again failed in the first run (0.100, with a best of 0.099). A run to a million parameters, predicted before it ran, then showed the rise. **failed**.
- [Folds](../../connection-to-the-wind-tunnel/folds/README.md)
  - The prediction that the sine, ramp and bump targets always need more than half of the warp bound of 1 / 2^L failed in one case: the bump at one layer needs 0.445 of it. **failed**.
- [The wind tunnel, in plain words](../../connection-to-the-wind-tunnel/wind-tunnel-and-polarizers/README.md)
  - The first conjecture of the project, that squiggliness helps the loss at a random start, is false there. **failed**.
- [Tent waves and hinges: the two wave families with ReLUs](../../connection-to-the-wind-tunnel/relu-tent-families/README.md)
  - The prediction that tent waves of height 1/k reach a test error of at most 0.05 held on the data set drawn (0.030) and failed on the median of 300 data sets (0.079). **failed**.
  - The prediction that plain ReLU hinges reach a test error of at most 0.1 failed: 0.105 on the data set drawn and 0.579 in the median of 300. **failed**.
- [How many different features a ReLU layer has at the training points](../../connection-to-the-wind-tunnel/relu-rank/README.md)
  - The prediction that the fall-off of the kernel's eigenvalues orders the test error of four feature families at 513 columns failed (two places of four). **failed**.
- [Double descent, as the travel peak](../../connection-to-double-descent/double-descent-as-the-travel-peak/README.md)
  - The prediction that random ReLU features peak at 19 to 21 features, for 20 points, failed: the test error was largest at 129 and the travel at 65 (300 data sets). **failed**.
  - With both layers of a one-hidden-layer ReLU network trained on 20 noisy points, neither Adam nor Levenberg-Marquardt reached the labels at any width up to 256, and the predicted peak near the first fitting width was not seen (50 data sets, one seed). **failed**.
  - The prediction that without noise the peak stays, at least 100 times the error at 9 parameters, failed: it is 5 times for waves of one height, and for waves scaled by 1/k the largest error is at 3 parameters. **failed**.
- [Noise on the double descent curve: three readings](../../connection-to-double-descent/noise-on-double-descent/README.md)
  - The prediction that the noise estimate from one data set is steady away from the threshold failed: at 10 features 622 of 2000 estimates were negative. **failed**.
  - The residual estimate of the noise on the page's 20 inputs was predicted to have bias under half the noise variance; with 10 features it has 2.3 times the noise variance. **failed**.
- [The two sides of the double descent peak](../../connection-to-double-descent/double-descent-sides/README.md)
  - The prediction that with waves scaled by 1/k the large model wins in more than 60% of 300 draws failed: it wins in 55%. **failed**.
  - For the egg carton with 40 points the best share of features was predicted to lie between 0.20 and 0.45, and it was 0.025: the best small model is the constant alone. **failed**.
  - Four predictions on the reason for the third failed, among them that the longest hole of a draw ranks its error with correlation above 0.6 (0.56 and 0.54). **failed**.
- [Denoising a dataset with double descent](../../connection-to-double-descent/denoising-with-double-descent/README.md)
  - The prediction that the large model counts a correct hard sample on a narrow bump as harmful in at least 80% of data sets failed: it was 32%. **failed**.
  - With the correct sample exactly at the tip of a bump of width 0.01, the large model counted it as harmful in 76% of 300 data sets (one seed), still short of the 80% predicted. **failed**.
  - The prediction that five held-out labels decide between a wrong label and a hard sample at least as well as one failed: five were worse by 6 and 7 points. **failed**.
  - The prediction that a small student distilled from the large model would be worse than its teacher failed: its median test error was 0.066 against 0.069 (one seed). **failed**.
- [Two labels, one input](../../connection-to-double-descent/contradicting-labels/README.md)
  - Predictions written before the runs said that the network's score at a doubled input would stay within 0.05 of zero (it was +1.14 at step 2 000), that the weight norm of the wave fit would grow 5 to 20 times for each tenfold shrink of the gap (it grew 1.34 times from 0.1 to 0.01), and that the network with weight decay would already give up at a gap of 0.01 (it fitted both labels there, with a slope of 94). **failed**.
  - Three more predictions were wrong: near copies would show no second peak at 10 features (the error there was 4.6 to 11.4 times the error at 8), the slope rule would flag only the five planted pairs (it also flagged about 61 others a draw), and ridge of strength 0.001 would come within a factor of two of merging (it was 13 and 148 times worse). **failed**.
  - Follow-up predictions that failed: an eighth of the rate would swing less than a tenth as much and reach the floor in 20 000 steps (it had not arrived), a stronger weight decay would give up at a larger gap (the largest gaps were 0.006, 0.003 and 0.006), 5 000 steps were enough for the giving up at 0.003 (with 20 000 the network fitted both labels), and the difference-based noise estimate would be 0.035 to 0.1 (it was 0.112). **failed**.
- [Amplification and distillation](../../connection-to-double-descent/amplification/README.md)
  - The prediction that width is what runs out failed: at slope limit 2 a student of width 256 did no better than one of width 16 (error 0.227 against 0.250, three seeds), although 31 units are the proved floor for one round. **failed**.
  - The prediction about the loop counted turns and expected fewer than 256; the count came out in the thousands, because the target had collapsed to a flat line and the turns were rounding noise. **failed**.
- [The perceptron, XOR and no free lunch: nearness to a boundary](../../fundamentals-the-perceptron-xor-and-no-free-lunch/perceptron/README.md)
  - The first control predicted that over the labellings a flat boundary can make, some fixed guess would agree with more than half; the largest share was exactly 0.5. **failed**.
- [Depth against width](../../fundamentals-depth-against-width/depth-against-width/README.md)
  - Deep ReLU networks were predicted to fit zigzags of 2 and 4 pieces below 0.05 and to beat shallow ones at 32 and 64 pieces. At 4 pieces the width 4 network scored 0.169, and at 32 and 64 pieces neither deep width had half the shallow error (0.289 against 0.265 at 32 for width 4; one seed). **failed**.
- [Signals through depth](../../fundamentals-signals-through-depth/signals-through-depth/README.md)
  - Gain one was predicted to train 100 layers within 1 500 steps; ReLU reached 0.23 and tanh 0.68, and ReLU reached only 0.49 with 6 000 steps. Tanh at gain 1.1 reached 0.88 where 0.9 was asked (one seed). **failed**.
  - The size of the tanh output at layer 100 was predicted to be the square root of the mean field fixed point, within 10 per cent; it failed at gains 1.3 and 1.5. **failed**.
- [Spectral bias: strong directions first](../../fundamentals-strong-directions-first/spectral-bias/README.md)
  - A random-features model with three groups of strengths was predicted to end at least 5% below its middle peak, as a down, up and down curve. It ended 26% above it (mean of 50 draws). **failed**.
  - In a model with one weak direction, the error at new inputs was predicted to be above 90% of its start at step 100. The squared error was 81.9% (one run); the page says the prediction was written for the error and not its square. **failed**.
- [Bias and variance, and what the dial is](../../fundamentals-bias-and-variance/bias-variance/README.md)
  - With 1 000 random features the label noise was predicted to move the answer by more than the noise level on less than a fifth of test inputs. It did so on 36%. **failed**.
  - In a tanh network the squared bias was predicted not to fall, and the variance not to rise, as weight decay grew. The squared bias fell from no decay to decay 1e-4, and the variance rose from 0.012 to 0.016 at the largest decay (one seed for the initial weights, 64 noise draws). **failed**.
- [Many small steps](../../fundamentals-batches-small-steps-and-budgets/small-steps/README.md)
  - A linear warm-up over 100 steps was predicted to let a small tanh network train at a learning rate at least 1.5 times larger. The median ratio over 5 seeds was 1.000. **failed**.
- [Chinchilla: how to split a compute budget](../../fundamentals-batches-small-steps-and-budgets/compute-budget/README.md)
  - The two-term loss, fitted on small budgets for ridge regression on random ReLU features, was predicted to give the best split of larger budgets. The best parameter count was off by 2.5 to 4 times on 4 of 4 held-out budgets, and the predicted split lost 26% to 54% (5 seeds). **failed**.
  - In the same sweep the best parameter count was predicted to grow with the budget with slope within 0.15 of 0.205. The slope was 0.560. **failed**.
- [Rules for the step: Adam, clipping, low-rank training and rounding](../../fundamentals-adam-adamw-and-clipping/step-rules/README.md)
  - The prediction, written before the run, that training rank-4 factors with 16 training inputs in 32 dimensions would have at most a tenth of the test error of the nearest full fit **failed**: the relative test error was 0.64 against 0.51 (median of 5 seeds).
- [Positions that carry over](../../connection-to-transformers/positions-that-carry-over/README.md)
  - The prediction, written before the run, that a head reading the fixed prefix of a sequence would give a different output after a shift in at least 99 per cent of 3200 pairs **failed**: it did in 98.3 per cent.
- [Long context: stretched positions, slow clocks, and attention as random waves](../../connection-to-transformers/long-context-positions/README.md)
  - The prediction that stretching only the slow position clocks would beat stretching every clock by 0.05 at twice the trained length **failed**: 0.998 against 0.992 on one small model and task, 3 seeds.
- [Attending to less: long context, part 2](../../connection-to-transformers/attending-to-less/README.md)
  - The prediction, written before the run, that every position inside the reach would change the output by more than 1e-12 in at least 99 per cent of weight draws **failed**: the smallest fraction was 0.9167, for a global token with 2 layers.
- [The position-score transformer](../../connection-to-transformers/position-score-transformer/README.md)
  - The prediction of no clear win and no clear loss against regular transformers **failed**: the position-score model needed 7 times as many steps as the best regular one on task A and 16 times as many on task B (three seeds).
  - The prediction that training would turn the bumps of the position score into the ridge along the diagonal that task B needs **failed**: no head on any seed showed one (three seeds).
- [A continuous Q, K and V: thinning the keys](../../connection-to-transformers/thinned-keys/README.md)
  - The prediction that the bound would stay within 30% when frequencies are slowed and keys thinned together **failed**: it doubled, from 0.16 to 0.31, because the farthest move in a run is not proportional to the run length.
- [Looped transformers, as the wind tunnel in a loop](../../connection-to-transformers/looped-transformers/README.md)
  - The prediction that a looped transformer trained on at most 4 hops of pointer chasing would fall below 0.5 accuracy at 8 hops **failed**: 0.94 and 1.00.
  - The prediction that a tent fold after each attention layer would keep the tokens apart at sharpness 64 **failed**: they collapsed in 6 loops, and in 20 of 20 other token sets.
  - The prediction of a fitted slope between 2.5 and 3.5 for the collapse of plain attention **failed** by its own rule, because the fitting window left one pair of points.
- [Test-time compute: three ways to spend more on one question](../../connection-to-transformers/test-time-compute/README.md)
  - The prediction that the share of questions failing all 16 tries would be at least 3 times the figure from the average success chance **failed**: it was 1.35 times (one data set, one run).
- [The edge of stability](../../connection-to-how-training-works/edge-of-stability/README.md)
  - The prediction that a product model started past the edge would end between 0.5 and 1.0 times the edge **failed**: the start at 1.5 times the edge ended at 0.22 times.
  - The prediction that with momentum 0.9 the median sharpness of a tanh network would stay within 20% of the momentum edge of 60.8 **failed**: it was 31.4 (one seed, 800 steps).
  - The prediction that all 60 fits over the edge would end with a different strength **failed** as written: 30 of them ran off to infinity and had no end strength.
  - With momentum over 16 000 steps the three seeds rested or drifted at 1.00, 0.93 and 0.53 of `3.8 / lr`; the predictions that none would pass 0.8 and that all would rest near `2 / lr` **failed**.
- [Benign overfitting](../../connection-to-generalisation-and-robustness/benign-overfitting/README.md)
  - The first prediction was that junk features would cut the mean error against the trend by a factor of 100. The fall was 23 for the whole error and 33 for the noise part alone, in one model on a line. **failed**.
- [Benign overfitting: fitting the noise without paying for it](../../connection-to-generalisation-and-robustness/fitting-the-noise-without-paying/README.md)
  - A control of the cap on the damage was predicted to break the cap for more than 80% of new inputs. It broke it for 32.8%. **failed**.
  - Its first layer was predicted to move at least ten times its start and moved 7.8 to 9.3 times; in two dimensions the control could not fit the flipped labels. **failed**.
- [Pruning and forgetting](../../connection-to-generalisation-and-robustness/pruning-and-forgetting/README.md)
  - The prediction was that the change of the old outputs in a small network would stay under 0.5 of the ceiling (size of the old features times distance moved). It reached 0.579 (one seed). **failed**.
- [Stubbornness and steadfastness: two orders, one ellipse](../../connection-to-generalisation-and-robustness/stubborn-and-steadfast/README.md)
  - The prediction that `√K[i, i]` orders the damage of magnitude pruning across points (rank correlation above 0.3) failed: 0.13 and 0.12 (200 seeds). **failed**.
- [Lottery tickets: what pruning costs](../../connection-to-generalisation-and-robustness/lottery-ticket/README.md)
  - The prediction was that deleting by lowest `strength × weight²` (with the Fisher diagonal as the strength) leaves a lower loss than deleting by size when 50% of the weights are cut at once. The size order was lower, 0.0184 against 0.0195 (one seed). **failed**.
  - With the exact diagonal of the Hessian and five seeds, the cost order was predicted to be lower at 50% and at 80% deleted in at least four seeds. It was lower in two and in one. **failed**.
- [The dimpled manifold: what training does to the slope off the data](../../connection-to-generalisation-and-robustness/dimpled-manifold-under-training/README.md)
  - The prediction was that one half over the local slope across gives the smallest step off the sheet within a factor 2 for at least 80% of the points. It did so for 70.0% (one network, one seed). **failed**.
  - The prediction was that after plain training more than half of the squared gradient lies off the sheet. The median share was 0.30 (one seed). **failed**.
  - With data off the sheet, the weight decay formula for the slope across was predicted to be off by more than 10%. It was off by 5.4%. **failed**.
  - On a circle, the worst step in any direction was predicted to beat the flat formula by more than 0.1 for half of the points. Only 15% did. **failed**.
  - For a classifier, more than half of the squared gradient was predicted to lie off the sheet. The median share was 0.05 to 0.08 (five seeds). **failed**.
- [Averages: ensembles, weight averaging and the ideal denoiser](../../connection-to-ensembles-and-diffusion/averaging/README.md)
  - The average of 20 fitted networks was predicted to be at most 0.9 times as steep as a member on average. It was 0.95 times as steep. **failed**.
  - A moving average with decay 0.99 was predicted to have at most 0.8 times the test error of the last weights. It had 0.84 times (medians of 10 seeds). **failed**.
  - A control for the denoiser, weights not divided by their sum, was predicted to leave the interval of the examples in more than half of 3 000 cases. It left it in one third. **failed**.
- [Mixing: graph networks, diffusion schedules, augmentation, guidance](../../connection-to-ensembles-and-diffusion/mixing-graphs-diffusion-augmentation/README.md)
  - The prediction that guidance at strength 3 pushes samples of an ideal denoiser out of the region of the examples **failed**: none of the samples left the convex hull. With a smoothed denoiser the prediction of at least 10 points more outside than without guidance also **failed**: 28% at strength 0 against 24% at strength 3.
  - The prediction that mixup lowers the steepest slope of a small random-feature model **failed**: with a ridge penalty the largest gradient length rose from 2.2 to 11.5.
- [Waves fitted to the primes](../../connection-to-famous-problems/waves-fitted-to-the-primes/README.md)
  - The first run, with that smooth part left in, spent three waves below the first zero. **failed**.
- [Parity is a zigzag](../../connection-to-famous-problems/parity-is-a-zigzag/README.md)
  - The prediction that gradient descent from 200 random starts finds a one-hidden-layer parity network for 8 bits with 7 and with 8 units **failed**: no start succeeded, although such a network exists.
- [Squiggly below, flat above: the kernel trick](../../connection-to-the-shape-of-a-network/kernel-trick/README.md)
  - The prediction that the width and ridge penalty picked by leave-one-out have a median test error at most 1.5 times the best on the grid **failed**: the median was 1.55, and one draw in ten was 4 times the best or worse.
  - Three predicted thresholds for controls **failed**: the hand example did not miss the label at 0, one gap had a median of 0.0041 against a predicted 0.01, and the smallest difference for a mismatched ridge penalty was `2.9e-4` against a predicted `1e-3`.
- [Radial basis functions: the width of a bump is its slope](../../connection-to-the-shape-of-a-network/radial-basis/README.md)
  - The prediction that k-means centres give at most 0.8 times the error of random data points as centres **failed**: the ratio was 0.93 on a smooth target and 1.17 on a second target in a follow-up run (30 data sets).
  - The prediction that the median distance between inputs, used as the width, is within 1.5 times the best error in every dimension tried **failed**: it was 5.2 times the best with one coordinate.
- [How steep a network can be, and what that slope costs](../../connection-to-the-shape-of-a-network/network-slope/README.md)
  - The certificate of a plain digit network was predicted to be at least 3 times below what an attack finds. It was 2.04 times below (one seed). **failed**.
  - Spectral normalisation was predicted to raise the median certified radius at least 5 times. It raised it 2.3 times, with accuracy up by 2.2 points (one seed). **failed**.
  - Weight decay of 0.1 was predicted to double the certificate. It gave 0.99 times the plain one (one seed). **failed**.
- [Signed distance functions](../../connection-to-the-shape-of-a-network/signed-distance/README.md)
  - A network fitting the signed distance was predicted to have at most 0.8 times the error of one fitting the height, for `sin(kx)` at `k` = 4 and 8. It had 2.1 times and 0.86 times (one seed). **failed**.
  - With distance labels, the eikonal term was predicted to halve the error in the gradient length. It went from 0.077 to 0.051, and the field error rose four times (one seed). **failed**.
  - Tracing a learned field with the 99.9th percentile of its error as a margin was predicted to pass through on at most 0.1 per cent of rays. With rays allowed to leave the training box it was 6.0 per cent (one seed). **failed**.
- [Storage capacity: what a network can memorise](../../connection-to-the-shape-of-a-network/capacity/README.md)
  - A classical Hopfield network of 500 units was predicted to have an overlap of at most 0.60 at 0.20 patterns per unit. It was 0.621 (one seed). **failed**.
- [The information bottleneck, by counting](../../connection-to-the-shape-of-a-network/information-bottleneck/README.md)
  - ReLU networks were predicted not to compress, with every drop of the binned entropy below 0.5 bit in each seed. The largest drops were 0.00, 0.85 and 0.46 bits (3 seeds; the seed with no drop never learned). **failed**.
- [Compression: folds, code length and travel](../../connection-to-the-shape-of-a-network/code-length/README.md)
  - Random features of the same average size were predicted to miss the formula for orthogonal features by more than 5 per cent at every strength. The smallest miss was 3.1 per cent. **failed**.
  - Structured labels were predicted to cost below 0.7 bits a label in the prequential code. They cost 0.94 (one seed). **failed**.
  - The training loss was predicted to have a rank correlation below 0.3 with the test log-loss across six weight decays. It was 0.60 (medians of 3 seeds). **failed**.
- [Mode connectivity: when two fits are joined by a straight line](../../connection-to-the-shape-of-a-network/mode-connectivity/README.md)
  - After lining up the hidden units, the hill at width 512 was predicted to be at most half of the hill at width 32. It was 0.027 against 0.053, a ratio of 0.51 (one seed). **failed**. With five pairs the median share was 0.43.
  - The lined-up hill was predicted to be at most half at width 2 048 of what it is at width 32, and to fall at every width. The share was 0.98 and the hill rose beyond width 256 (five pairs). **failed**.
- [Neural collapse: why the classes end up on a simplex](../../connection-to-the-shape-of-a-network/neural-collapse/README.md)
  - A network with 284 weights was predicted to collapse to a simplex after reaching zero training error, with all cosines within 0.1 of -1/3. The worst gaps were 0.56, 0.56 and 0.53 (3 seeds), and the predictions on the spread within a class and on the alignment of the classifier weights also failed. **failed**.
  - Without weight decay the spread within a class was predicted to be at least 3 times larger. The ratios were 7.1, 2.9 and 0.18 (3 seeds). **failed**.
  - The cosine of the two close classes was predicted to fall to -1/3 while that pair kept most test errors. It ended at 0.21, 0.23 and 0.20, with 89 to 93 per cent of the errors (3 seeds). **failed**.
- [Real architectures: questions the proofs answer](../../connection-to-the-shape-of-a-network/real-architectures/README.md)
  - With the loss on the network's output, a LoRA adapter was predicted to come within 1.5 times the Eckart-Young floor in weight error. At ranks 1, 2 and 4 it was 6.0, 3.7 and 1.7 times the floor, one network and one seed. **failed**.
  - A small sorting transformer was predicted to lose at least 5 points of token accuracy from 8 heads to 64 heads (head size 1). It lost 0.3 points, one seed. **failed**.
  - Each of four repairs of a depth 64 stack was predicted to reach half the error of the linear model. Only Adam did, one seed. **failed**.
  - At least 90 percent of the gradient of the centre output of a convolution stack was predicted to lie within half the window. It was 89.5 percent, one seed. **failed**.
  - An untrained tied-weight model of GPT-2's kind was predicted to give the input token the largest logit at 90 percent of positions or more. It was 19 percent, one seed. **failed**.
- [A network with a slope budget](../../connection-to-the-shape-of-a-network/a-network-with-a-slope-budget/README.md)
  - At certified radius 0.5, 1.0 and 1.58 on MNIST, a budget above 0 was predicted to beat the linear model (budget 0) by 1 point. None did: at 1.58 the best certified 0.253 against 0.318, one seed. **failed**.
  - The character model with slope limits, trained by Adam, was predicted to end within 0.15 nats of its twin with no limits. It ended 0.32 nats behind, one seed. **failed**.
  - The character model trained by one solve per block was predicted to reach a validation loss below 2.337 nats. The mean of three seeds was 2.615. **failed**.
  - The largest measured change of a log-probability was predicted to be below 1 percent of its proved limit for every budget. It was 23 percent at budget 1. **failed**.
  - A plain stack of fold convolutions was predicted to stay below 70 percent on a look-up task meant to need attention. It reached 99.2 percent, one seed. **failed**.
- [Scaling laws: which exponents are known before a run](../../connection-to-the-shape-of-a-network/scaling-laws/README.md)
  - For random inputs, the exponent of the largest nearest distance was predicted to lie in 0.25 to 0.35 in three dimensions and 0.19 to 0.26 in four. It was 0.356 and 0.265, mean of five seeds. **failed**.
- [Squiggles per parameter: steps, ramps, leaky ramps, folds and waves](../../connection-to-the-shape-of-a-network/squiggles-per-parameter/README.md)
  - At 16 units and on data with no pattern, fitted sines were predicted to have an error below 1.0 outside the training range. It was 2.87, one seed. **failed**.
  - On the same data, the exact best step functions were predicted to have a training error no more than 0.01 above the sines at every number of units. At 1 and 2 units they were more than 0.01 above (0.315 against 0.301 at 1 unit), one seed. **failed**.
  - On a smooth wave, sines were predicted to fit below 0.05 and each of the other three models above 0.3. The sines did, but the exact best step functions reached 0.294, one seed. **failed**.
- [Flat minima: flatter is farther](../../connection-to-regularisation-losses-and-games/flat-minima/README.md)
  - The sharpness of twelve trained networks was predicted to have a rank correlation of at least +0.3 with the gap between test and training loss. It was -0.73, one seed. **failed**.
- [Symmetries: changes to the weights that leave the line alone](../../connection-to-regularisation-losses-and-games/symmetries-of-the-weights/README.md)
  - Without weight decay, the angle turned per step by a normalised layer was predicted to at least halve over 6000 steps. It fell only from 0.31 to 0.26 degrees, one seed. **failed**.
- [Nearness in use: neighbours, k-means, contrastive learning](../../connection-to-similarity-and-counting/nearness-in-use/README.md)
  - The prediction, written before the run, that a noise spread of 100 would push the error of 15 nearest neighbours above 0.4 did not hold: the error was 0.187, one seed. **failed**.
- [Counting: why a model can draw six fingers](../../connection-to-similarity-and-counting/counting-six-fingers/README.md)
  - Predictions written before the run failed on a small trained network: the rare count six, 10% of the data, would be drawn less than 0.08 of the time (it was 0.22); told the count, the network would draw it 80% of the time (47% for six); with balanced data it would draw six at least 35% of the time (33%). One seed. **failed**.
  - Two fixes predicted after the first run did not work: guidance at strength 4 was to reach 70% sixes (it gave 37%, and more blurry samples), and feeding in the sum of the noisy slots was to halve the counts no training picture has (28.9% against 28.5% without). **failed**.
- [Same kernel, same predictions (early access)](../../connection-to-similarity-and-counting/same-kernel-early-access/README.md)
  - The prediction, written before the run, that the alignment of the last layers (CKA) of 14 small networks would rank how much their outputs differ, with a rank correlation of at least 0.5, failed: it was 0.33. One seed. **failed**.
- [Smoothing: what blurring a curve buys and what it costs](../../connection-to-heat-and-smoothing/heat/README.md)
  - The prediction, written before the run, that the curve with the steepest slope after smoothing found by a linear programme would be the ramp cut off at the bound failed on that clause: the programme returned the ramp shifted by up to 0.586 of the bound. **failed**.
- [A denoiser that runs heat backwards](../../connection-to-heat-and-smoothing/a-denoiser-that-runs-heat-backwards/README.md)
  - The prediction that weight decay would make a trained tanh network act like the ideal denoiser of a higher noise failed: the matched noise went from 0.478 to 0.459 as the decay rose from 0 to 0.03. One seed. **failed**.
  - Two further predictions written before a run failed: samples of a network trained on `sin(12x)` were to lie at least 3 times as far from their line as for `sin(3x)` (2.93), and with fresh noise the test loss at 40 points was to be under 1.5 times the loss at 200 (6.2 times). **failed**.
  - Follow-up predictions written before a run failed: decay on the last layer alone moved the matched noise by 3% and not 20%, 1 024 training points did not give a network the line `sin(12x)` (vertical error 0.59 to 0.72), and a network on 8 points did not copy them in the median of three seeds. **failed**.
- [The false vacuum: a wave in two valleys](../../connection-to-heat-and-smoothing/a-wave-in-two-valleys/README.md)
  - The prediction, written before the run, that the wave is squiggliest at the hump, as a reading of the picture as double descent would have it. Of the 44 waves above the hump it was squiggliest there in none and least squiggly there in all 44. **failed**.
  - The prediction that the logarithm of what gets through the smooth hump, against minus the summed decay rate, has a slope between 0.7 and 1.3. The slope was 0.55; the page traces this to where the amplitude was read. **failed**.
- [Gated layers: SwiGLU, products and squiggles](../../connection-to-gated-layers/gated-layers/README.md)
  - The prediction that the best fitted error of a ReLU layer on a product falls like the unit count to the power -p, with p between 1.5 and 2.6. The measured p was 1.239, although a constructed layer reaches 2.000. **failed**.
- [A trained plate between two polarizers](../../connection-to-exotic-hardware-light-and-rubber/polarizer-classifier/README.md)
  - The prediction that rounding the three plates to four angles after training loses more than 0.10 of accuracy. It lost 0.015 to 0.037. **failed**.
  - The prediction that the stack reads at least 0.92 with four angles, shifted plates and 5° of error all at once. It read 0.912 to 0.915. **failed**.
  - The prediction that a plate trained with its angles rounded to 45° and 135° would learn. It stayed at chance, because the slope used in training is zero at both angles. **failed**.
- [Rubber discs packed in a frame: the pressure comes from the walls](../../connection-to-exotic-hardware-light-and-rubber/packed-discs/README.md)
  - The prediction that a honeycomb packing reads the digits better than a square packing. With one plate, not turned, the honeycomb scored 0.147 (0.179 when turned an eighth of a turn) and the square packing turned by an eighth of a turn scored 0.539. **failed**.
  - The prediction that a stack of wall-pressed plates stays at least 0.05 below the printed plate. Three square plates scored 0.891 against 0.879 (one seed for the stack). **failed**.
- [Travel](../../why-networks-obey-it/travel/README.md)
  - The prediction that the slope of log travel against log size, over 129 to 1 025 weights, lies between −0.6 and −0.45. It was −0.6002. **failed**.
- [A tent stack on a clock](../../why-networks-obey-it/a-tent-stack-on-a-clock/README.md)
  - The prediction that the mean nearest distance on the clock is least within a factor 3 of the squeeze √(n / 2). The best squeezes were 27, 25 and 4 239 against 7.1, 22.5 and 70.7: the distance stays level past that point. **failed**.
  - The first model had waves in one phase, and the test error was predicted to peak between 38 and 42 features. It peaked at 37, because the model could not tell a place from its mirror place. **failed**.
  - The prediction of a delay of at least 20 times between the training error and the error over the clock from a large start (6 times), and of at most 5 times from a zero start (10 times). **failed**.
- [Resolution of the Squiggly Line Conjecture](../../details-folds/RESOLUTION/README.md)
  - The learning claim of the conjecture, that a smaller nearest distance means a smaller loss at the start, is false for random-phase sines: from frequency 0.25 to 64 the mean distance fell about 30 times and the mean vertical residual stayed between 0.6649 and 0.6688. **failed**.
  - The prediction that the frequency where the distance stops falling grows in proportion to the number of points (slope 1.0) was rejected: the slope was -0.000 by one criterion and -0.003 by the other, for 10 to 1000 points. The distance is a mean over points, so it cannot depend on their number. **failed**.
- [Experiment Log — full re-run, 19 September 2026](../../details-folds/EXPERIMENT_LOG/README.md)
  - Conclusions that older scripts printed as fixed text were contradicted by their own runs: for example a claimed quantum advantage was 1.00 times at every qubit count, and a claimed fall in distance through training was a rise from 0.752 to 0.790. **failed**.
- [A loss that measures travel](../../details-travel/travel-loss/README.md)
  - The prediction that a wide ReLU network travels what its starting tangent kernel predicts, within 10%, failed: at width 4096 the kernel moved 2%, but the weights travelled about 7.1 against 2.49, and the gap did not shrink with width (3 seeds). **failed**.

## New links

Two known things tied together here: a known result read as a case of the squiggly line.

### New links: proved

- [The theorem for sines](../../the-squiggly-line-theorem/the-sine/README.md)
  - A high frequency brings a sine within half a wave of every height in its band, and a uniform random phase keeps the distribution of its output at each input the same. Put together: the curve gets nearer to the data and steeper, with no lower expected loss at the start. **proved**.
- [The wind tunnel, in plain words](../../connection-to-the-wind-tunnel/wind-tunnel-and-polarizers/README.md)
  - A ReLU layer turned a little at each step keeps the share cos(step)^N of a point's length over N steps, the rule for light through a row of polarizers. **proved**.
- [Amplification and distillation](../../connection-to-double-descent/amplification/README.md)
  - Iterated distillation of a folding step is read here as a case of depth separation: after each round of amplifying, a student with one hidden layer needs exponentially more units to draw the tent. **proved**.
- [A continuous Q, K and V: thinning the keys](../../connection-to-transformers/thinned-keys/README.md)
  - The change of a softmax average when its scores move, read as the price of thinning the keys: moving every key by at most `spacing` costs at most `(exp(2 × L × spacing) - 1)` of the range of the values, where `L` is the slope limit of the score. **proved**.
- [The dimpled manifold](../../connection-to-generalisation-and-robustness/the-dimpled-manifold/README.md)
  - The adversarial step straight off the data sheet, read through the squiggly line: at a data point the nearest distance to the curve lies between the vertical error over `√(1 + (total slope limit)²)` and the vertical error over the slope across the sheet. **proved**.
- [The waves of the primes](../../connection-to-famous-problems/the-waves-of-the-primes/README.md)
  - Kronecker's theorem for the frequencies of two primes is read here as the covering condition of this book, so the covering bound, the warp theorem and the slope limit apply to the sum of the two waves. The reach has no number, and nothing follows about the Riemann hypothesis. **proved**.
- [Smoothing: what blurring a curve buys and what it costs](../../connection-to-heat-and-smoothing/heat/README.md)
  - Gaussian smoothing turns a sine with a random phase into the same sine with a smaller amplitude, so the claims of [the theorem for sines](../../the-squiggly-line-theorem/the-sine/README.md) hold in a narrower band when the smoothing shrinks with the wavelength and some fail when it is fixed. **proved**.
- [A denoiser that runs heat backwards](../../connection-to-heat-and-smoothing/a-denoiser-that-runs-heat-backwards/README.md)
  - Lowering the noise of the ideal denoiser of two training points is the squeeze of the book by the factor squared, so it gets nearer and steeper together. **proved**.
- [The false vacuum: a wave in two valleys](../../connection-to-heat-and-smoothing/a-wave-in-two-valleys/README.md)
  - The wave on the flat floor of a valley is a sine, so the squiggly line theorem for sines applies to it as it stands, and a deeper valley gives a squigglier wave. **proved**.

### New links: argued

- [Double descent, as the travel peak](../../connection-to-double-descent/double-descent-as-the-travel-peak/README.md)
  - The peak of double descent is read as a peak of the travel to the nearest fit, which is largest where the weakest pattern is weakest. **argued**.

## New measurements

A known effect measured here, with the number.

### New measurements: measured

- [A model that learns](../../the-squiggly-line-theorem/a-model-that-learns/README.md)
  - The mean nearest distance of random sine models to the data falls with the number of terms with a log-log slope of −0.77, from 0.51 at one term to 0.025 at 128 (60 random models of each size). **measured**.
  - The median number of gradient descent steps to a loss of 0.05 was 186 with one term and 19 with 64, and did not fall steadily in between (five runs of each size, one learning rate). **measured**.
- [Slope](../../the-squiggly-line-theorem/slope/README.md)
  - In a second design, written down before it ran, the steepest slope of a small network rose 18 times, its median smallest move fell 22 times and it came 13 times nearer to random dots, while its error on the true curve grew (one seed). **measured**.
- [What the loss cannot see](../../the-squiggly-line-theorem/the-blind-loss/README.md)
  - In the first gradient step a sine network of frequency 1 lowered its loss by 0.0836 and one of frequency 12 by 0.0088, from the same loss at step zero (512 draws, one seed). **measured**.
- [The theorem for any function](../../the-squiggly-line-theorem/any-function/README.md)
  - The peak of double descent on 16 points was 743 on a grid of 240 and 0.39 on a grid of 20 (20 draws); the prediction that the number of points alone moves it by less than tenfold failed (about 500 times). **measured**.
  - After training, the median smallest class-changing move at squeeze 16 was 0.84 to 1.10 of that at squeeze 1 over 18 cells (two data sets, three networks, three seeds). **measured**.
  - On gridded inputs the test error of a squeezed Fourier series peaked within 2 of the number of inputs the squeezed model can tell apart, not of the number of points, in 79 of 80 runs (four squeezes, 20 draws of the inputs). **measured**.
- [The egg carton transformer](../../connection-to-egg-cartons/the-egg-carton-transformer/README.md)
  - Keeping a 16 by 16 block of the lowest frequencies of two 256 by 256 matrices gives a relative product error of 1.5e-15 (median) for smooth pairs, 0.967 for two look-back matrices and 1.000 for two random ones. **measured**.
  - One causal head whose score is stored as 16 waves was trained on the waves to look 5 tokens back: held-out accuracy 1.000, and at most `2.8e-14` from the table route on the trained weights (one seed). **measured**.
- [Double descent for the egg carton](../../connection-to-egg-cartons/double-descent-egg-carton/README.md)
  - With 121 noisy points on the egg carton, test error and travel peak at 121 parameters for sine and tent waves, and the best model is below the peak (0.087 at 25 parameters). Medians of 50 data sets, one seed. **measured**.
- [Folds](../../connection-to-the-wind-tunnel/folds/README.md)
  - The arc length of random ReLU networks of width 32 changed by -14%, -3% and -11% from depth 1 to 16 with He scaling (three bias scales), and grew from 3.0 to 27 with 1.5 times that variance. Averages over 60 networks. **measured**.
- [Tent waves and hinges: the two wave families with ReLUs](../../connection-to-the-wind-tunnel/relu-tent-families/README.md)
  - With 513 parameters and 20 noisy points, the median test error over 300 data sets is 0.310 for tent waves of height 1, 0.079 for height 1/k and 0.579 for hinges. **measured**.
- [How many different features a ReLU layer has at the training points](../../connection-to-the-wind-tunnel/relu-rank/README.md)
  - With 20 training points, the median rank of 20 ReLU units is 14 for bends spread over the data and 10 for the standard start; rank 20 is reached at 97 and 257 units. Medians of 300 data sets. **measured**.
  - The number of units with the largest median test error is 0.95 to 1.00 times the number at which the median rank is full for 2 to 20 inputs, and 0.53 to 0.64 times it on one input (20 points, 300 data sets, one seed). **measured**.
- [Double descent, as the travel peak](../../connection-to-double-descent/double-descent-as-the-travel-peak/README.md)
  - More data can hurt: with 41 waves the median test error was 0.82 at 20 points, largest at 41 and 0.17 at 80 (300 data sets). **measured**.
  - For random ReLU features and 20 points, the median test error sorted by rank was largest at rank 19 (300 data sets, one seed); the prediction that the peak of a draw lies within a factor of 2 of the first size of full rank failed (42 per cent). **measured**.
- [Noise on the double descent curve: three readings](../../connection-to-double-descent/noise-on-double-descent/README.md)
  - For one draw of 20 inputs, the noise amplification is 1.98 at 9 features, 102 million at 20 and 0.68 at 513, and the peak's height gives the noise variance from one data set only within a factor of about 30 (2000 noise draws). **measured**.
- [The two sides of the double descent peak](../../connection-to-double-descent/double-descent-sides/README.md)
  - For waves at random inputs the best model below the peak uses 0.35, 0.33 and 0.31 of the points for 20, 40 and 80 points (clean labels, medians of 300 draws). **measured**.
  - Gaussian features with the waves' energies put the best model near half way (0.46 to 0.55 of the points), and waves with one random input per cell at 0.63 and 0.69, so the third of the way comes from the holes of uniform random inputs (300 draws). **measured**.
- [Denoising a dataset with double descent](../../connection-to-double-descent/denoising-with-double-descent/README.md)
  - With 2 labels of 20 wrong by 1.0, rechecking the 2 points that the small model misses most lowers the median test error of the large model from 0.113 to 0.074; 2 random points give 0.105 (1000 data sets). **measured**.
- [Two labels, one input](../../connection-to-double-descent/contradicting-labels/README.md)
  - With each of 10 inputs given twice, the test error of least squares on waves peaks at 10 features, the number of different inputs, in 30 of 30 draws of the inputs. With 60 features and copies 0.003 apart, keeping the pairs gave a median error of 13.9 and merging them 0.446 (30 draws of the inputs, 200 of the noise). **measured**.
  - At rate 0.01 the swing of the score at a contradicted input sits at rate × sharpness 1.97, and at half the rate the two points reach `2 log 2` to 0.00003. **measured**.
  - A network told the source of each answer, on 20 planted contradictions among 40 inputs: error 0.0016 against 0.115 when the second source follows another rule, 0.0095 against 0.127 when it makes random errors, and no gain from a tag decided by a coin (0.170; median of 10 draws). **measured**.
- [Amplification and distillation](../../connection-to-double-descent/amplification/README.md)
  - Distilling 5 steps into a one-layer student of 64 units: error at most 1.8e-4 for slope limits 0.5 and 0.8, and 0.248 in the first round for slope limit 2 (three seeds). **measured**.
- [The perceptron, XOR and no free lunch: nearness to a boundary](../../fundamentals-the-perceptron-xor-and-no-free-lunch/perceptron/README.md)
  - Full-batch gradient descent solved XOR from 31 per cent of 500 starts with two hidden ReLU units, 97 per cent with eight and 99 per cent with sixteen (one seed, squared error, step 0.1, 3 000 steps). **measured**.
- [Cross-entropy: classification in the same picture](../../fundamentals-classification/cross-entropy/README.md)
  - On a linear toy made to overfit, mean confidence rose from 0.863 at 100 steps to 0.988 at 100 000 and test loss from 0.81 to 8.80; one fitted temperature of 46 brought the test loss to 0.60 (one seed). **measured**.
- [Depth against width](../../fundamentals-depth-against-width/depth-against-width/README.md)
  - At 16 pieces a constant scores 0.289: the deep network of width 4 scored 0.289 and the shallow one of the same size 0.133, although weights set by hand fit the target (Adam, 30 000 steps, best of three rates, one seed). **measured**.
- [Signals through depth](../../fundamentals-signals-through-depth/signals-through-depth/README.md)
  - At width 64 and 50 ReLU layers with He's variance the mean of the log of the signal size was -0.992, against an argued -0.977 (400 draws). **measured**.
- [Spectral bias: strong directions first](../../fundamentals-strong-directions-first/spectral-bias/README.md)
  - Spectral bias in a ReLU network: the error along the low frequency reached 10% of its start at step 44 and along the high frequency at step 1 633 (one seed). **measured**.
  - With momentum 0.9, three directions with strengths a hundred times apart got under 1% within 7 steps of each other, so the strong ones no longer finished first. **measured**.
  - On addition modulo 97 the network linearised at its start reached 0% test accuracy and the trained one 100% (one seed). **measured**.
- [Weight decay and early stopping](../../fundamentals-weight-decay-and-early-stopping/weight-decay-and-early-stopping/README.md)
  - On a small tanh network, early stopping and the matched weight decay, at the step chosen on held-out data, had test errors 1% apart (0.0225 against 0.0226, one seed). **measured**.
- [When to stop training: what can be said formally](../../fundamentals-weight-decay-and-early-stopping/when-to-stop/README.md)
  - On a wave-feature model, the discrepancy principle stopped at a median of 0.36 of the best step and paid 1.33 times the best in-sample error; never stopping paid 2.44 times (300 data sets, one run). **measured**.
- [Dropout is weight decay](../../fundamentals-dropout-noise-and-other-regularisers/dropout/README.md)
  - The drop rate with the lowest test error was within 0.014 of the rate that standard ridge regression predicts, in six settings of noise and sample size (400 data sets each). **measured**.
- [Batch size and learning rate](../../fundamentals-batches-small-steps-and-budgets/batch-size/README.md)
  - On MNIST with a small ReLU network, scaling the learning rate with the batch held up to 256 examples, missed narrowly at 512 and collapsed at 1024, from a base rate of 0.05 at batch 32 (one seed). **measured**.
  - For cosine and sine features, the correction term between two far-apart batches fell to 0.006 times its size as the top frequency rose from 1 to 64 (100 draws, one seed). **measured**.
- [Adam, AdamW and clipping](../../fundamentals-adam-adamw-and-clipping/adam-and-clipping/README.md)
  - Real Adam reached half of a weak direction 17 times later with the weights turned by 45 degrees than with the weak direction along a weight (a two-weight loss, one run). **measured**.
- [Rules for the step: Adam, clipping, low-rank training and rounding](../../fundamentals-adam-adamw-and-clipping/step-rules/README.md)
  - On a quadratic with strengths 100, 1 and 0.01, the steps to close a gap grew 544 times from the strongest to the weakest direction under gradient descent and 1.0 times under Adam. With the directions turned at random (10 rotations) Adam needed a median of 59 times as many steps for the weakest. **measured**.
  - When 90 per cent of a signal of two slow waves was fitted, gradient descent had fitted 2 per cent of the fast noise and Adam 63 per cent (medians over 20 noise draws, one setting of the rates). **measured**.
  - After one gradient 1,000 times as long as usual, real Adam made 0.02 of the progress of a run without it over the next 100 steps, and 0.97 when gradients were clipped to twice the usual length (median of 20 seeds, a toy problem). **measured**.
- [Skip connections and normalisation, as polarizers](../../fundamentals-skips-and-normalisation/skip-and-norm/README.md)
  - At initialisation, activations of a 32-layer ReLU network with skips and no normalisation grew 9.9 million times from layer 1 to layer 32, against 15 times with skips and normalisation (3 seeds). **measured**.
  - At depth 64 the test mean squared error was 0.082 for a plain network and 0.018 with skips and normalisation, but the plain mean is large because one seed of three did not learn; at depth 4 the plain network was best (3 seeds, one small task). **measured**.
- [Convolution, stride and upsampling](../../fundamentals-convolution/convolution-stride-and-upsampling/README.md)
  - In 200 random linear stacks of twenty layers of width 3, the middle 21 of the 41 positions in the window held a median 99.9 per cent of the summed squared weights (the lowest was 82 per cent). **measured**.
  - For stacks of eight layers of width 3 with Gaussian weights, the true worst case was a median 0.081 of the product of the layer bounds (200 stacks). **measured**.
  - A shift of the input by one sample changed the output of a stride-2 layer by a median relative 1.41, and by 0.86 with a small blur before the stride (white noise, 200 random kernels). **measured**.
- [Attention: a weighted average, and one step of training](../../fundamentals-attention/attention-one-step-of-training/README.md)
  - One head with trained query and key matrices, trained on linear regression prompts with 5 inputs and 20 examples, learned 0.0384 times the identity, against a best single step of 0.0385 (one seed, a linear head). **measured**.
- [The position-score transformer](../../connection-to-transformers/position-score-transformer/README.md)
  - Trained at length 48 and tested at length 96 on task B, accuracy was 0.997 with rotary positions, 0.56 with sinusoidal, 0.50 with the position score and 0.49 with learned positions (three seeds, two layers, one recipe). **measured**.
- [Looped transformers, as the wind tunnel in a loop](../../connection-to-transformers/looped-transformers/README.md)
  - With every loop's output of the tent kept and a linear readout trained on 20 noisy points, the median test error over 300 draws peaks at "loops + 2 = training points" (0.74 at 18 loops), and past the peak scaling output `t` by `1/t` gives 0.017 at 100 loops against 0.110 with no scale and 0.26 with `1/2^t`. **measured**.
  - Four small trained looped transformers: one pass stretched some direction of the state by a median factor of 2.1 to 3.4, pointer chasing with the input fed in kept 0.99 accuracy at 10 hops after training on at most 4, and a regression model trained at 4 loops was 90 to 150 times worse at 8 loops (one seed). **measured**.
- [Test-time compute: three ways to spend more on one question](../../connection-to-transformers/test-time-compute/README.md)
  - A checker whose noise is as large as the spread of the candidates kept 70% of an exact checker's gain at 16 samples, against 71% from a bell-curve derivation (one data set, one run). **measured**.
- [The edge of stability](../../connection-to-how-training-works/edge-of-stability/README.md)
  - A tanh network's sharpness rose from 12.1 to 121.6 with a small learning rate, and with two larger ones its median sat at 1.000 and 0.992 times `2 / learning rate` (one seed). **measured**.
- [Benign overfitting: fitting the noise without paying for it](../../connection-to-generalisation-and-robustness/fitting-the-noise-without-paying/README.md)
  - Spare features that move together do not protect: with 3 200 random ReLU features of a one-dimensional input the median damage of fitted noise was 36.9 times the noise variance, against 0.016 for independent Gaussian junk (200 draws, one seed). **measured**.
  - A part of the junk that every input shares raised the damage of fitted noise from 0.016 to 0.036 at 3 200 features, near `1 / n + n / (D − n − 1)` (200 draws, one seed). **measured**.
  - A two-layer network fitted 4 to 10 flipped labels of 50 in 2 000 dimensions and made no error on 10 000 clean test points (five seeds). **measured**.
- [Pruning and forgetting](../../connection-to-generalisation-and-robustness/pruning-and-forgetting/README.md)
  - In the same network, three learning rates run to the same loss on the new task moved the same distance (1.61 to 1.62) and changed the old outputs by the same amount (23.62 to 23.63), with plain full-batch gradient descent and one seed. **measured**.
  - The change of an old output per unit of correction on one new image matched the similarity ratio computed from the network's slopes, with correlation 0.996 over 300 pairs (one seed). **measured**.
  - On MNIST with a harder second task, replay, the diagonal penalty and projection left 9, 10 and 16 per cent of the plain forgetting (five seeds). **measured**.
  - A linearised network forgets less when wider, while the features of the first task move as much at every width (five seeds). **measured**.
  - Along the move of plain training the full curvature was 9.9 times the diagonal one, and 0.99 times with random signs, which the proof requires to be near 1 (five seeds). **measured**.
- [Stubbornness and steadfastness: two orders, one ellipse](../../connection-to-generalisation-and-robustness/stubborn-and-steadfast/README.md)
  - With random waves, the share of seeds in which the 3 most steadfast of 12 points are the same set at 2 000 and 4 000 features was 0.158, against 0.153 from a Gaussian model with no free number (400 seeds). **measured**.
- [Lottery tickets: what pruning costs](../../connection-to-generalisation-and-robustness/lottery-ticket/README.md)
  - At 3.5% of the hidden weights of an MNIST ticket left, the signs of the start with new sizes won back 90% of the gap to new random weights, and the sizes with new signs none (three seeds). **measured**.
  - A rescaling of the units that changes no output took the accuracy left after cutting the 80% smallest weights of a trained MNIST network from 95.52% to 71.02% (one seed). **measured**.
- [The dimpled manifold: what training does to the slope off the data](../../connection-to-generalisation-and-robustness/dimpled-manifold-under-training/README.md)
  - Multiplying the labels by 0.25, 1 and 4 moved the median slope across of the trained network from about 0.5 to 1.5 to 4.5, with the later layers growing with it (three seeds). **measured**.
  - On a circle of radius 2, noise in every direction left a best slope across of 0.243 rather than zero, near `1 / (2 × radius)` (one seed). **measured**.
- [Averages: ensembles, weight averaging and the ideal denoiser](../../connection-to-ensembles-and-diffusion/averaging/README.md)
  - Averaging the weights of two trained networks raised the test error from 0.066 to 0.343 with independent starts, and left it at 0.063 against 0.069 when the two shared their first 500 steps (medians of 10 pairs). **measured**.
- [Mixing: graph networks, diffusion schedules, augmentation, guidance](../../connection-to-ensembles-and-diffusion/mixing-graphs-diffusion-augmentation/README.md)
  - After 16 and more smoothing layers on two-community graphs, a readout on the raw features fell to 0.49 accuracy and rescaling each column brought it back to 0.99 (medians over 20 random graphs, one seed). **measured**.
- [The squiggly line and the Riemann zeta function](../../connection-to-famous-problems/riemann-hypothesis/README.md)
  - The median first height at which the clocks of the first 2, 3, 4 and 5 primes all come within 0.3 of a random target was 16.8, 213, 7,037 and 69,775, a factor of about 10 to 33 for each added prime (40 targets, one seed). **measured**.
- [Waves fitted to the primes](../../connection-to-famous-problems/waves-fitted-to-the-primes/README.md)
  - With the smooth part taken off, ten fitted waves matched the first ten zeros of the zeta function to 0.021 and predicted the primes above the training range about as well as the zeros themselves. **measured**.
  - The test error of a fit of the sizes peaked where the fitted numbers met the 40 data points. **measured**.
- [The Fourier lift: Fourier features, position signals and convolution](../../connection-to-the-shape-of-a-network/fourier-lift/README.md)
  - With 256 random frequencies and no label noise, the held-out error was `4.0e-8` when the width of the frequency spread was half the top frequency of the target, against 0.12 at a sixteenth of it and 0.49 at sixteen times it (medians of 5 draws, one target). **measured**.
- [Position embeddings](../../connection-to-the-shape-of-a-network/position-embeddings/README.md)
  - On a task of copying the token 3 places back, trained at length 32 and tested on positions 32 to 63, accuracy was 1.00 for rotary and relative bias, 0.39 for the sinusoidal signal and 0.13 for the learned table (one head, one seed). **measured**.
- [Storage capacity: what a network can memorise](../../connection-to-the-shape-of-a-network/capacity/README.md)
  - One-hidden-layer ReLU networks of 177 to 1,409 parameters fitted coin-flip labels on 20 inputs at 2.0 to 2.5 points per parameter (one seed). **measured**.
- [The information bottleneck, by counting](../../connection-to-the-shape-of-a-network/information-bottleneck/README.md)
  - The measured size of the compression depended on the estimator: the drop was 2.26 bits with 4 bins and 9.59 bits with 1,000 bins. **measured**.
- [Compression: folds, code length and travel](../../connection-to-the-shape-of-a-network/code-length/README.md)
  - On random labels the training loss was 0.0003 bits a label and the prequential code length 6.17 bits a label (one seed). **measured**.
- [Mode connectivity: when two fits are joined by a straight line](../../connection-to-the-shape-of-a-network/mode-connectivity/README.md)
  - On MNIST with one hidden layer, lining up the units left 8 to 13 per cent of the loss barrier, and two runs from the same start had none (widths 32, 128 and 512, one seed). **measured**.
- [Real architectures: questions the proofs answer](../../connection-to-the-shape-of-a-network/real-architectures/README.md)
  - Forty-eight pre-norm layers copied from one layer by `nn.TransformerEncoder` ended with a mean token size of 163, against 20 for layers initialised one by one, at initialisation and with one seed. **measured**.
  - A stack of 32 copied pre-norm layers trained on MNIST rows had a higher test error than 32 layers initialised one by one, on each of three seeds (mean gap 0.7 points), and the mean cosine between the layers' pushes was still 0.5 after 1000 steps against 0.25. **measured**.
- [A network with a slope budget](../../connection-to-the-shape-of-a-network/a-network-with-a-slope-budget/README.md)
  - A window attention block built from pieces that each spend no slope measured 9.7 times its allowed scale, so its certificates are not valid. One seed. **measured**.
  - Rules on held-out error fixed the depth (stop at 24 blocks) and the budget (4 at 8 blocks); a width rule did not stop up to 4096. One seed. **measured**.
- [Scaling laws: which exponents are known before a run](../../connection-to-the-shape-of-a-network/scaling-laws/README.md)
  - On MNIST the nearest training distance fits an intrinsic dimension of about 15, and the test error falls with exponent 0.33 for one nearest neighbour and 0.32 for ridge regression on random folds, far above `1 / 15`. One seed. **measured**.
- [Flat minima: flatter is farther](../../connection-to-regularisation-losses-and-games/flat-minima/README.md)
  - In a repeat with five seeds, training to a loss under 5e-5 and starts of four sizes, the sharpness had a median rank correlation of 0.96 with the gap over 24 networks per seed; the size of the start drives much of it. **measured**.
  - In a trained ReLU network, scaling one layer by 10 and the next by 1/10 changed no output and made the loss 56 times sharper, while the relative sharpness did not move. One seed. **measured**.
  - Across the twelve networks the final sharpness had a rank correlation of -0.97 with the learning rate. One seed. **measured**.
- [Symmetries: changes to the weights that leave the line alone](../../connection-to-regularisation-losses-and-games/symmetries-of-the-weights/README.md)
  - With plain gradient descent and weight decay, the angle per step at rest matched the formula in the product of learning rate and decay to a ratio of 0.995 to 1.001, in the rerun written down after a first run that failed. Six settings, one seed. **measured**.
- [Counting: why a model can draw six fingers](../../connection-to-similarity-and-counting/counting-six-fingers/README.md)
  - A network of three layers of 256 units gave a count that no training picture has in 28.5% of 4,000 samples, while the exact ideal denoiser gave only clean whole counts. One seed. **measured**.
- [Same kernel, same predictions (early access)](../../connection-to-similarity-and-counting/same-kernel-early-access/README.md)
  - A model and a rotation of its features, which have one kernel, stayed together to 1.1e-15 under momentum, weight decay and minibatches and parted by up to 1.04 under Adam. One seed. **measured**.
  - A wave model and a ReLU model of equal rank shared 0.98 of their 10 nearest neighbours at the threshold while their fitted curves were furthest apart there (distance 261, against 0.77 at 513 features); their centred alignment was 0.22. 200 data sets, one seed. **measured**.
- [A denoiser that runs heat backwards](../../connection-to-heat-and-smoothing/a-denoiser-that-runs-heat-backwards/README.md)
  - A trained network of two training points had a slope of 3.8 half way between them at the noise 0.1, where the ideal denoiser has 100, at a mean squared gap from it of 0.00022 over noisy points. One seed. **measured**.
- [The false vacuum: a wave in two valleys](../../connection-to-heat-and-smoothing/a-wave-in-two-valleys/README.md)
  - The mean time for noisy descent to leave the shallow valley was 56.5, against 50.2 from the wave problem and 52.9 from Kramers' formula (4 000 walkers, one seed). **measured**.
- [Layers as polarizers](../../connection-to-exotic-hardware-light-and-rubber/polarizers/README.md)
  - In simulation, a plate of squeezed discs read the MNIST digits at 0.869 with a direction per disc, 0.890 with a force per disc and 0.923 with both, against 0.879 for a printed polarizer plate (means of 3 seeds). The page says that these plates cannot be built as trained. **measured**.
- [A trained plate between two polarizers](../../connection-to-exotic-hardware-light-and-rubber/polarizer-classifier/README.md)
  - In simulation, three trained polarizer plates read the MNIST digits at 0.975, against 0.916 for a plain linear classifier on the pixels; trained with four angle levels they read 0.966 to 0.967, and under an ordinary lamp 0.814 to 0.819 (3 seeds). **measured**.
- [Rubber discs packed in a frame: the pressure comes from the walls](../../connection-to-exotic-hardware-light-and-rubber/packed-discs/README.md)
  - A square packing trained through 192 wall pushes read the digits at 0.539 (3 seeds), two plates at 0.806 (2 seeds) and three at 0.891 (one seed). **measured**.
- [Travel](../../why-networks-obey-it/travel/README.md)
  - In nested Fourier models on 20 points with random labels, the median travel fell from 1 290 at 21 weights to 0.198 at 1 025 (40 seeds). **measured**.
- [A deep network in its kernel regime](../../why-networks-obey-it/a-deep-network-in-its-kernel-regime/README.md)
  - Depth raised, and skips lowered, the strength of a high frequency of the tangent kernel relative to a low one, at width 2048 on a circle (one seed). **measured**.
- [Resolution of the Squiggly Line Conjecture](../../details-folds/RESOLUTION/README.md)
  - With a sine band that covers the labels, the nearest distance times the frequency was 0.2965 at frequency 256, against the calculated limit (2 - 8/π²)/4 = 0.2974. **measured**.
- [What adding parameters changes, in plain words](../../details-travel/fourier-parameters/README.md)
  - With 20 points and random labels, the travel from the random start to a fit fell from 448 at 21 parameters to 0.23 at 513, and the gradient steps from 188,000,000 to 3, while the loss at the start stayed about 2/3 (20 data sets with 20 starts each). **measured**.
- [A loss that measures travel](../../details-travel/travel-loss/README.md)
  - A squigglier sine start is nearer to the data and no nearer to a fit: from frequency 1 to 16 the mean nearest distance fell about ten times, while the mean travel loss became 1.05 to 86 times larger (20 training points, 400 phases, two fixed sets of features). **measured**.
- [Which theorems need no axiom](../../reading-the-proofs/lean-axioms/README.md)
  - Of the 1005 theorems of the library on 18 Dec 2026, 981 have statements that already name all three of Lean's standard axioms, because they are about real numbers, and 17 theorems use none. **measured**.

## New proofs in Lean

A known result whose proof is checked by Lean here.

### New proofs in Lean: proved

- [The theorem for sines](../../the-squiggly-line-theorem/the-sine/README.md)
  - The covering bound, the Lipschitz bound and the stationarity of a random-phase sine; the proof checked by Lean (`squiggly_line_theorem`) that joins the four claims was written for this book. **proved**.
- [A model that learns](../../the-squiggly-line-theorem/a-model-that-learns/README.md)
  - The Lipschitz bound of a sum of sines and the distance bound that follows; the proof checked by Lean (`nearest_distance_of_a_sine_model_is_at_least_the_slope_bound`) was written for this book. **proved**.
- [Slope](../../the-squiggly-line-theorem/slope/README.md)
  - A function with Lipschitz constant `L` has vertical error at most `√(1 + L²)` times the distance to its graph; the proof checked by Lean (`vertical_error_is_at_most_stretch_times_nearest_distance`) was written for this book. **proved**.
- [Nearness](../../the-squiggly-line-theorem/nearness/README.md)
  - The mean distance from a random point to a set equals the uncovered mass added up over all radii; the proof checked by Lean (`mean_distance_equals_uncovered_mass_over_all_radii`) was written for this book. **proved**.
- [What the loss cannot see](../../the-squiggly-line-theorem/the-blind-loss/README.md)
  - For one hidden layer with independent mean-zero output weights of variance proportional to one over the width, the expected squared error does not depend on the width; the proof checked by Lean (`expected_squared_error_at_start_has_no_width`) was written for this book. **proved**.
  - Equal first two moments give equal expected squared error; a ReLU network of any depth has expected squared output `2 |x|² / d_in` (He et al. 2015); a mean-zero independent output bias adds its mean square. **proved**.
- [The theorem for any function](../../the-squiggly-line-theorem/any-function/README.md)
  - On inputs drawn uniformly on the circle, a squeezed model trains in law as the model trains on the target without the squeeze (`on_random_inputs_a_squeeze_changes_the_target_and_not_the_law_of_training`); the fact behind it, that a whole multiple of a uniform angle is uniform, is classical. **proved**.
  - The effect of an input rescaling on the covering radius, the Lipschitz constant, the one-point marginals and what a Fourier series can learn; the proofs checked by Lean (`squiggly_line_theorem_general`, `squeezed_fourier_series_never_learns_a_frequency_that_the_squeeze_does_not_divide`) were written for this book. **proved**.
- [The egg carton](../../connection-to-egg-cartons/the-egg-carton/README.md)
  - The theorem for sines for a random-phase sum of products of two sines with one dominant term; the proof checked by Lean (`squiggly_line_theorem_for_the_egg_carton`) was written for this book. **proved**.
- [The egg carton with no dominant term: closer, in distribution](../../connection-to-egg-cartons/hyper-egg-carton-reach/README.md)
  - The theorem for sines for a random-phase sum of products of sines with one dominant term, for any finite number of inputs; the proof checked by Lean (`squiggly_line_theorem_for_the_hyper_egg_carton`) was written for this book. **proved**.
- [The egg carton transformer](../../connection-to-egg-cartons/the-egg-carton-transformer/README.md)
  - Orthogonality of sines and the convolution theorem, applied to an attention head; the proofs checked by Lean (`sinusoidal_score_is_an_egg_carton`, `head_that_reads_the_gap_keeps_each_wave`) were written for this book. **proved**.
- [Folds](../../connection-to-the-wind-tunnel/folds/README.md)
  - Covering by composed tent maps and depth separation; the proofs checked by Lean (`nearest_distance_of_tent_layers_is_at_most_one_over_two_to_the_layers`, `depth_separation`) were written for this book. **proved**.
- [Double descent, as the travel peak](../../connection-to-double-descent/double-descent-as-the-travel-peak/README.md)
  - The smallest eigenvalue falls up to the interpolation threshold and rises after it; the proof checked by Lean (`weakest_strength_falls_until_the_threshold_and_rises_after`) was written for this book. **proved**.
- [Noise on the double descent curve: three readings](../../connection-to-double-descent/noise-on-double-descent/README.md)
  - The bias and variance split of a linear smoother, with a floor and a ceiling for its variance; the proofs checked by Lean (`amplification_is_at_least_use_squared_over_strength`, `amplification_is_at_most_feature_length_squared_over_kernel_floor`) were written for this book. **proved**.
  - The amplification as the sum of use squared over strength over all patterns; the proof checked by Lean (`amplification_past_the_threshold_is_the_sum_of_use_squared_over_strength`) was written for this book. **proved**.
- [The two sides of the double descent peak](../../connection-to-double-descent/double-descent-sides/README.md)
  - When one more feature lowers the risk in the Gaussian-features formula; the proofs checked by Lean (for example `next_feature_helps_exactly_when_its_energy_is_above_the_noise_per_point_left`) were written for this book, with the formula itself taken as a definition. **proved**.
- [Denoising a dataset with double descent](../../connection-to-double-descent/denoising-with-double-descent/README.md)
  - A wrong label and a correct label on a sharp curve give the same data; the proofs checked by Lean (`no_score_of_the_labels_alone_tells_a_wrong_label_from_a_sharp_curve`, `two_labels_too_far_apart_for_the_slope_limit_cannot_both_be_nearly_right`) were written for this book. **proved**.
- [Two labels, one input](../../connection-to-double-descent/contradicting-labels/README.md)
  - The split of squared loss into the loss against the mean label and the spread within inputs, and the lower bound for two labels a gap apart; the proofs checked by Lean (`loss_on_repeated_inputs_is_the_loss_against_the_mean_labels_plus_the_spread`, `two_labels_a_gap_apart_cost_at_least_half_the_square_of_what_the_slope_cannot_cover`) were written for this book. **proved**.
- [The perceptron, XOR and no free lunch](../../fundamentals-the-perceptron-xor-and-no-free-lunch/the-perceptron/README.md)
  - The perceptron mistake bound and the failure of every flat boundary on XOR; the proofs checked by Lean (`perceptron_mistake_bound`, `no_flat_boundary_splits_xor`) were written for this book. **proved**.
- [The perceptron, XOR and no free lunch: nearness to a boundary](../../fundamentals-the-perceptron-xor-and-no-free-lunch/perceptron/README.md)
  - The mistake bound, the margin as a distance to the boundary, and that two ReLU units split XOR where one cannot; the proofs checked by Lean (`perceptron_mistake_bound`, `margin_is_a_distance_to_the_boundary`) and the others on this page were written for this book. **proved**.
  - No free lunch for a learner that sees the other labels, the exact distance to a flat boundary, unchanged perceptron mistakes under scaling, and a sure label with a loss as small as wished; the proofs checked by Lean (`no_free_lunch_for_a_learner_that_sees_the_other_labels`, `scaling_every_example_leaves_the_perceptron_mistakes_alone`) were written for this book. **proved**.
- [Classification](../../fundamentals-classification/classification/README.md)
  - The gradient of cross-entropy with respect to the scores is prediction minus label; the proof checked by Lean (`cross_entropy_slope_is_prediction_minus_label`) was written for this book. **proved**.
  - With hard labels, weight decay and early stopping give a larger lead to a larger input while label smoothing gives every input the same lead; the proofs checked by Lean (`weight_decay_gives_a_larger_lead_to_a_larger_input`, `stopping_early_gives_a_finite_lead_that_is_larger_for_a_larger_input`, `label_smoothing_gives_every_input_the_same_lead`) were written for this book. **proved**. The facts are elementary.
- [Cross-entropy: classification in the same picture](../../fundamentals-classification/cross-entropy/README.md)
  - That two models with the same kernel give the same outputs under any loss, and that the cross-entropy of a linear classifier has no hill between two settings; the proofs checked by Lean (`same_kernel_gives_same_outputs_for_any_loss`, `no_hill_between_two_settings`) were written for this book. **proved**.
- [Depth against width](../../fundamentals-depth-against-width/depth-against-width/README.md)
  - Depth separation for stacked tent maps, with one unit for every inner grid point; the proofs checked by Lean (`depth_separation_one_unit_per_inner_grid_point`, `one_unit_per_crossing_less_one`) were written for this book. **proved**.
- [Signals through depth](../../fundamentals-signals-through-depth/signals-through-depth/README.md)
  - That a sweep of value updates has slope at most the discount, and that taking the maximum of two functions adds no slope; the proofs checked by Lean (`sweep_slope_is_at_most_the_discount`, `pooling_never_steepens`) were written for this book. **proved**.
  - The mean square of one unit, before and after a ReLU; the bound `g ^ depth` on output and gradient for layers of norm at most `g`; and the bound `(w / 4) ^ depth` for weighted sigmoid stacks. All are textbook facts. **proved**.
- [The shortest trip](../../fundamentals-the-shortest-trip/the-shortest-trip/README.md)
  - That a fit reached by gradient descent on a linear model is the fit nearest the start, and that equal turns keep the most light; the proofs checked by Lean (`gradient_descent_fit_is_the_nearest_fit`, `equal_turns_keep_the_most`) were written for this book. **proved**.
  - That the angles of a stack of plates can only come to rest with equal turns, and that gradient descent on the total turn keeps the differences between turns (`where_training_the_plates_rests_every_turn_is_the_same`, `gradient_descent_on_the_total_turn_keeps_the_differences_between_turns`). **proved**.
- [Strong directions first](../../fundamentals-strong-directions-first/strong-directions-first/README.md)
  - The error along each eigendirection of the kernel, and that sampled waves are eigendirections on evenly spaced inputs; the proofs checked by Lean (`spectral_bias`, `fourier_direction_is_stretched`) were written for this book. **proved**.
- [Spectral bias: strong directions first](../../fundamentals-strong-directions-first/spectral-bias/README.md)
  - Early stopping as a regulariser and the frequency bias of a Fourier-feature kernel; the proofs checked by Lean (`stopping_early_keeps_the_signal_and_skips_the_noise`, `fourier_spectral_bias`) were written for this book. **proved**.
  - A sufficient condition for the error at new inputs to turn twice (`the_error_turns_twice_when_the_clocks_are_far_apart`), and the closed form and wave strengths of the ReLU kernel on a circle (`an_even_wave_is_stretched_by_the_relu_kernel_by_four_over_square`). **proved**.
- [Bias and variance, and what the dial is](../../fundamentals-bias-and-variance/bias-variance/README.md)
  - The best ridge penalty for one weight, and the fact that a small enough penalty beats none; the proofs checked by Lean (`the_expected_squared_error_of_a_readout_weight_is_least_at_the_decay_noise_squared_over_target_squared`, `a_small_enough_floor_beats_no_floor`) were written for this book. **proved**.
- [Weight decay and early stopping](../../fundamentals-weight-decay-and-early-stopping/weight-decay-and-early-stopping/README.md)
  - Early stopping against ridge regression, direction by direction: stopping leaves no more error than the matched penalty, and at most a half less; the proofs checked by Lean (`early_stopping_leaves_at_most_what_weight_decay_leaves`, `early_stopping_and_its_matching_weight_decay_differ_by_at_most_a_half`) were written for this book. **proved**.
  - Descent with decay tends to the ridge fit, tight spare features answer as ridge for any labels, and the kept share is within a factor of two of `min(strength / decay, 1)`. All are textbook facts. **proved**.
- [When to stop training: what can be said formally](../../fundamentals-weight-decay-and-early-stopping/when-to-stop/README.md)
  - The bound for one step count over many patterns, and the guarantee for choosing the step on held-out data; the proofs checked by Lean (`one_step_count_for_all_patterns_costs_at_most_unlearned_signal_plus_noise_let_in`, `step_chosen_on_held_out_data_is_within_twice_the_estimate_error_of_the_best_step`) were written for this book. **proved**.
  - With one threshold for the whole residual, no earlier step is better by more than a factor of two and a later one can be better by any factor; the proofs checked by Lean (`no_earlier_step_beats_the_noise_level_stop_by_more_than_two`, `with_one_threshold_a_later_step_can_be_better_by_any_factor`) were written for this book. **proved**.
- [Dropout, noise and other regularisers](../../fundamentals-dropout-noise-and-other-regularisers/dropout-and-noise/README.md)
  - Dropout as an added penalty and input noise as a penalty on slope; the proofs checked by Lean (`dropout_adds_a_penalty`, `input_noise_is_a_charge_on_slope`) were written for this book. **proved**.
- [Dropout is weight decay](../../fundamentals-dropout-noise-and-other-regularisers/dropout/README.md)
  - Dropout on a linear model as weight decay, and its loss unchanged when a feature is rescaled; the proofs checked by Lean (`dropout_is_weight_decay_for_equal_features`, `dropout_loss_does_not_see_a_rescaling_of_a_feature`) were written for this book. **proved**.
- [Batches, small steps and budgets](../../fundamentals-batches-small-steps-and-budgets/batches-steps-and-budgets/README.md)
  - The gap between two gradient steps and one, and the balanced split of a two-term loss; the proofs checked by Lean (`two_small_steps_against_one_big_step`, `balanced_is_optimal`) were written for this book. **proved**.
- [Batch size and learning rate](../../fundamentals-batches-small-steps-and-budgets/batch-size/README.md)
  - The difference between two gradient steps on two batches and one step on both, for a model linear in its weights; the proof checked by Lean (`two_small_steps_against_one_big_step`) was written for this book. **proved**.
  - The same for any number of batches, one term for every increasing list of batches (`steps_on_any_number_of_batches_are_the_start_plus_one_term_for_every_list_of_batches`). **proved**.
- [Many small steps](../../fundamentals-batches-small-steps-and-budgets/small-steps/README.md)
  - The bounds for many small steps under a square-law cost, and equal steps being cheapest; the proofs checked by Lean (`small_steps_keep`, `equal_steps_are_the_cheapest_way_to_cut_a_distance_under_a_square_law_cost`) were written for this book. **proved**.
- [Chinchilla: how to split a compute budget](../../fundamentals-batches-small-steps-and-budgets/compute-budget/README.md)
  - The best split of a fixed budget between model size and data for unequal powers; the proof checked by Lean (`with_unequal_powers_no_split_of_the_same_budget_beats_the_one_in_the_ratio_of_the_powers`) was written for this book. **proved**.
  - The formula's split is the only best one, the two sizes grow as the stated powers of the budget, and for a curve of one input on 0 to 1 with slope at most `slope_limit`, the interpolating ReLU network has a mean squared error at most `4 × slope_limit² / units²` (`no_other_split_of_the_same_budget_does_as_well_as_the_one_in_closed_form`). **proved**.
- [Adam, AdamW and clipping](../../fundamentals-adam-adamw-and-clipping/adam-and-clipping/README.md)
  - A memoryless Adam step is the sign of the gradient, and a step against the sign shrinks a gap by the learning rate (sign descent); the proofs checked by Lean (`adam_step_is_the_sign_of_the_gradient`, `sign_step_closes_a_gap_by_the_learning_rate`) were written for this book. **proved**.
  - A sign step moves a weak direction without a wait when it is one of the weights, and does not move it at all while the strong part of the gradient is the larger one when the weights are turned; the proofs checked by Lean (`sign_steps_move_a_weak_weight_further_than_gradient_descent`, `sign_steps_leave_a_turned_weak_direction_where_it_was`) were written for this book. **proved**.
  - Adam with its averages and `eps = 0` visits the same weights when the loss is rescaled, decoupled decay included, and rounding moves a deep stack by at most each layer's error times the later slopes; the proofs checked by Lean (`adam_with_memory_and_no_eps_does_not_see_a_rescaling_of_the_loss`, `rounding_every_layer_of_a_deep_stack_moves_the_output_by_at_most_each_error_times_the_later_slopes`) were written for this book. **proved**.
- [Rules for the step: Adam, clipping, low-rank training and rounding](../../fundamentals-adam-adamw-and-clipping/step-rules/README.md)
  - The travel caps of clipped gradient descent and of memoryless Adam (each step is bounded, so the triangle inequality bounds the trip); the proofs checked by Lean (`clipping_caps_the_travel`, `adam_travel_is_at_most_steps_times_rate_times_root_of_the_weight_count`) were written for this book. **proved**.
- [Skips and normalisation](../../fundamentals-skips-and-normalisation/skips-and-normalisation/README.md)
  - A stack of residual layers whose branches share a fixed slope budget has a Lipschitz constant at most the exponential of the budget at any depth; the proof checked by Lean (`depth_does_not_blow_up_the_slope`) was written for this book. **proved**.
  - In the plate model a full-strength bypass alone doubles the light at each aligned plate, an amplifier alone cannot revive blocked light and the two keep it at full strength, while a bypass turned down to one over the depth needs no amplifier (`a_skip_alone_and_an_amplifier_alone_each_fail_and_together_keep_the_size`, `a_skip_turned_down_to_one_over_the_depth_keeps_the_size_with_no_amplifier`). **proved**.
- [Skip connections and normalisation, as polarizers](../../fundamentals-skips-and-normalisation/skip-and-norm/README.md)
  - Bounds on how much of a gap survives a stack of residual layers, and the fact that equal turns keep the most length; the proofs checked by Lean (`a_stack_of_different_residual_layers_keeps_the_kept_share_to_the_depth`, `equal_turns_keep_the_most`) were written for this book. **proved**.
  - A branch of slope one that merges two inputs, the halving of the tangent after plates with a bypass, and the growth of the length (`the_angle_after_bypass_plates_halves_its_tangent_and_never_reaches_zero`). **proved**.
- [Convolution](../../fundamentals-convolution/convolution/README.md)
  - A signal read with strides keeps the four claims of the squeeze theorem for this book's model, with stated conditions; the proofs checked by Lean (`a_strided_signal_is_squeezed_between_two_bounds`, `strides_bring_a_random_signal_closer_and_leave_its_loss_alone`) were written for this book. **proved**.
  - No single layer of a given kernel width computes what a stack of two or more such layers computes. The proof checked by Lean (`no_single_layer_of_the_same_width_computes_what_a_deeper_stack_computes`) was written for this book. **proved**.
  - On samples, the distance after `k` strides is at most the squeezed reach plus a sampling error that grows with the strides; the proof checked by Lean (`the_distance_to_the_samples_of_a_strided_signal_is_at_most_reach_plus_the_sampling_error`) was written for this book. **proved**.
- [Convolution, stride and upsampling](../../fundamentals-convolution/convolution-stride-and-upsampling/README.md)
  - A small blur scales a wave by the squared cosine of its frequency, and a stack of convolutions reads only its exact window; the proofs checked by Lean (`small_blur_weakens_a_wave_by_the_squared_cosine_of_its_frequency`, `convolution_stack_reads_only_its_exact_window`) were written for this book. **proved**.
  - The window of a stack with a stride after every layer, a shift by one matched by no output shift after a stride, and the folded frequency of a strided wave; the proofs checked by Lean (`a_strided_stack_reads_only_its_window`, `a_shift_by_one_is_not_carried_by_a_strided_layer`, `a_stride_reads_a_wave_as_the_wave_of_the_folded_frequency`) were written for this book. **proved**.
- [Attention](../../fundamentals-attention/attention/README.md)
  - With bounded scores, attention alone shrinks the spread of number-valued tokens geometrically in depth; the proof checked by Lean (`depth_merges_the_tokens_at_a_geometric_rate`) was written for this book. **proved**.
- [Attention: a weighted average, and one step of training](../../fundamentals-attention/attention-one-step-of-training/README.md)
  - A stack of linear attention heads that read the remaining errors is gradient descent from zero weights, and the slope of a softmax head in a one-number query is the score size times a covariance; the proofs checked by Lean (`a_stack_of_linear_heads_is_gradient_descent_from_zero`, `slope_of_a_head_is_the_score_size_times_a_covariance`) were written for this book. **proved**.
  - A one-head layer with one query number crosses a level fewer times than it has tokens, and no rate of a linear head beats `1 / (examples + width + 1)` on linear regression prompts with standard inputs; the proofs checked by Lean (`a_one_head_layer_crosses_a_level_fewer_times_than_it_has_tokens`, `no_rate_of_a_linear_head_beats_one_over_examples_plus_width_plus_one`) were written for this book. **proved**.
- [Positions that carry over](../../connection-to-transformers/positions-that-carry-over/README.md)
  - With a penalty per step of distance, all tokens beyond a limit get a share that falls geometrically in the limit; and a clock that has not turned once in the trained length shows a new phase in a long enough context. The proofs checked by Lean (`far_tokens_get_a_share_that_falls_geometrically`, `slow_clock_misses_a_phase_inside_the_trained_range`) were written for this book. **proved**.
- [Attending to less: long context, part 2](../../connection-to-transformers/attending-to-less/README.md)
  - Doubling gaps reach exactly a power of two positions, and dropping tokens moves an average by at most the dropped share times the range of the values; the proofs checked by Lean (`doubling_gaps_reach_exactly_a_power_of_two`, `dropping_tokens_moves_the_average_by_at_most_the_dropped_share`) were written for this book. **proved**.
- [Long context: five more bounds](../../connection-to-transformers/long-context-bounds/README.md)
  - The `log k` identity for repeated tokens (the proportional attention of token merging) and the reach of layers with doubling gaps; the proofs checked by Lean (`repeated_token_gets_the_share_of_one_copy_with_log_added`, `doubling_gaps_reach_exactly_a_power_of_two`) were written for this book. **proved**.
- [Keeping what was computed](../../connection-to-transformers/keeping-what-was-computed/README.md)
  - Causality of a stack of causal attention layers and the merging of stored tokens with one value; the proofs checked by Lean (`stored_outputs_stay_right_when_tokens_are_added`, `merging_tokens_with_the_same_value_keeps_the_output`) were written for this book. **proved**.
- [Long context: the dropped share and the key-value cache](../../connection-to-transformers/long-context/README.md)
  - The error of a renormalised top-k average and the correctness of the key-value cache under a causal mask; the proofs checked by Lean (`dropping_tokens_moves_the_average_by_at_most_the_dropped_share`, `stored_outputs_stay_right_when_tokens_are_added`) were written for this book. **proved**.
- [Putting less in](../../connection-to-transformers/putting-less-in/README.md)
  - The dropped-share bound and the pigeonhole bound on recovering contexts from summaries; the proofs checked by Lean (`dropping_tokens_moves_the_average_by_at_most_the_dropped_share`, `at_most_one_context_per_summary_can_be_recovered`) were written for this book. **proved**.
- [Long context: putting less in, and carrying a state](../../connection-to-transformers/long-context-state/README.md)
  - The smallest forget gate that keeps a given fraction of a difference, and the reach of a cache carried between segments; the proofs checked by Lean (`a_constant_gate_must_be_at_least_the_root_of_the_threshold`, `carried_cache_reach_is_the_positions_at_most_layer_count_segments_back`) were written for this book. **proved**.
- [A state instead of a context](../../connection-to-transformers/a-state-instead-of-a-context/README.md)
  - The bound on the total shortfall of forget gates and the reach of a carried cache; the proofs checked by Lean (`remembering_a_difference_bounds_the_total_gate_shortfall`, `carried_cache_reach_is_the_positions_at_most_layer_count_segments_back`) were written for this book. **proved**.
  - The largest stable rate of one recurrent weight, and that the bias of a forget gate is stable at every rate below 2 (`a_recurrent_weight_is_stable_below_two_over_the_squared_slope_of_its_power_and_unstable_above`, `the_bias_of_a_forget_gate_is_stable_at_every_rate_below_two_whatever_the_number_of_steps`). **proved**. That gradients through time grow or vanish geometrically is known.
  - The shortfall of a chrono-initialised forget gate lies between one over the span and one half, and the share of units that start within one over `n` of one; the proofs checked by Lean (`chrono_gates_are_within_one_over_the_span_of_one`, `the_draws_that_remember_form_a_stretch_of_known_length`) were written for this book. **proved**. The facts are elementary.
- [The prompt: saying it again, and working in steps](../../connection-to-transformers/the-prompt/README.md)
  - The `log k` identity for repeated tokens and the merging of tokens with one value; the proofs checked by Lean (`repeated_token_gets_the_share_of_one_copy_with_log_added`, `merging_tokens_with_the_same_value_keeps_the_output`) were written for this book. **proved**.
- [A continuous Q, K and V: thinning the keys](../../connection-to-transformers/thinned-keys/README.md)
  - The merging of keys with one score and the stability of a softmax average under a change of scores; the proofs checked by Lean (`keys_at_one_position_merge_into_one`, `moving_the_keys_moves_the_output_by_at_most`) were written for this book. **proved**.
- [Looped transformers, as the wind tunnel in a loop](../../connection-to-transformers/looped-transformers/README.md)
  - Looped attention with token-dependent scores and the input mixed back in shrinks while `mix × (1 + 2βR²) < 1`, and can spread two states past that; the proofs checked by Lean (`mixed_attention_with_token_scores_moves_states_at_most_the_factor_times_apart`, `mixed_attention_with_token_scores_can_spread_two_states`) were written for this book. **proved**.
  - The parabola drawn by retained tent outputs (Yarotsky 2017) and the stopping rule of a contraction; the proofs checked by Lean (`retained_tent_loops_fit_the_parabola_within_one_over_four_to_the_loops_plus_one`, `last_step_bounds_the_distance_to_the_answer`) were written for this book. **proved**.
- [Test-time compute: three ways to spend more on one question](../../connection-to-transformers/test-time-compute/README.md)
  - A checker over flat samples follows any curve in `[0, 1]`, a majority of three can change more often than any voter, and an average of a rising and a falling curve can turn twice; the proofs checked by Lean (`a_checker_over_flat_samples_follows_any_curve`, `a_vote_can_change_its_answer_more_often_than_any_voter`, `an_average_of_curves_with_no_turn_can_turn_twice`) were written for this book. **proved**. The facts are elementary.
  - The error of an average of correlated samples and the failure chance of independent tries; the proofs checked by Lean (`averaging_correlated_samples_stalls_at_the_shared_part`, `chance_that_every_try_fails_is_the_failure_chance_to_the_power_of_tries`) were written for this book. **proved**.
  - The pick of a noisy checker among bell-curve candidates is worth the pick of an exact one over `√(1 + τ²)`; the proof checked by Lean (`best_of_a_noisy_checker_averages_to_the_exact_best_over_root_of_one_plus_noise_squared`) was written for this book. **proved**.
- [The largest step](../../connection-to-how-training-works/the-largest-step/README.md)
  - The stability limit `2 / strength` of gradient descent on a quadratic cost and the convergence rate set by the condition number; the proofs checked by Lean (`stable_exactly_below_two_over_strength`, `condition_number_sets_the_speed`) were written for this book. **proved**.
  - With a fixed sharpness a warm-up cannot make a final rate past the edge stable; the proof checked by Lean (`warmup_cannot_make_a_final_rate_past_the_edge_stable`) was written for this book. **proved**. The fact is elementary.
- [The edge of stability](../../connection-to-how-training-works/edge-of-stability/README.md)
  - For two multiplied weights, the change of the imbalance in one step, and for heavy ball momentum, the growth of a flipping error over the edge; the proofs checked by Lean (`the_imbalance_after_a_step_is_scaled_by_one_minus_the_squared_step`, `over_the_momentum_edge_a_flipping_error_grows_by_the_same_factor_at_every_step`) were written for this book. **proved**.
  - A converging run of the product model ends at a strength of at most `2 / lr` (`a_run_that_settles_lands_under_the_edge`), and in two linear layers of any width one step scales the excess over the flattest fit by `(1 − (lr × miss)²)²` (`in_two_linear_layers_a_step_scales_the_excess_by_a_square`). **proved**.
  - Under the momentum edge every state tends to zero (a textbook fact of heavy ball), and over the edge the balanced product model swaps two points. **proved**.
- [Benign overfitting](../../connection-to-generalisation-and-robustness/benign-overfitting/README.md)
  - Benign overfitting of the minimum-norm fit, for a fixed kernel with one signal direction and one noise direction; the proofs checked by Lean (`benign_overfitting`, `noise_damage_at_a_new_input_is_at_most_its_cap`) were written for this book. **proved**.
- [Benign overfitting: fitting the noise without paying for it](../../connection-to-generalisation-and-robustness/fitting-the-noise-without-paying/README.md)
  - The exact damage of fitted noise with Gaussian features, `noise_size² × n / (D − n − 1)`, a textbook value (`the_damage_of_fitting_noise_with_gaussian_features_is_n_over_d_minus_n_minus_one`). **proved**.
  - Repeated features give the same shortest fit, and an orthogonal projection of rank `D` keeps the share `D / n` of even noise. Both are textbook facts. **proved**.
  - Benign overfitting and the bound on the variance of the fit by the smallest eigenvalue of the kernel; the proofs checked by Lean (`benign_overfitting`, `the_damage_of_fitted_noise_is_at_most_overlap_times_noise_over_the_floor`) were written for this book. **proved**.
- [Pruning and forgetting](../../connection-to-generalisation-and-robustness/pruning-and-forgetting/README.md)
  - Facts about forgetting and its remedies in a model linear in its weights; the proofs checked by Lean (`forgetting_is_at_most_predict_size_times_travel`, `steps_projected_off_the_old_features_forget_nothing`) were written for this book. **proved**.
  - Gradient descent on a linear model is never farther from the start than the travel, and on one input it moves the weights by `(error / |features|²) × features`. Both are textbook facts. **proved**.
- [Stubbornness and steadfastness: two orders, one ellipse](../../connection-to-generalisation-and-robustness/stubborn-and-steadfast/README.md)
  - A steadier point with a twin is learned faster than a lone point; the influence of a point's own label on a ridge fit is at most `K[i, i] / (K[i, i] + penalty)`; the proofs checked by Lean (`a_steadier_point_with_a_twin_is_learned_faster_than_a_lone_point`, `influence_of_a_points_own_label_is_at_most_steadfastness_over_itself_plus_penalty`) were written for this book. **proved**.
  - Facts about the eigenvalues and the diagonal of the kernel of a model linear in its weights; the proofs checked by Lean (`more_stubborn_pattern_is_moved_less_by_every_weight_change_budget`, `set_of_most_steadfast_points_settles_when_the_limits_separate_it`) were written for this book. **proved**.
- [Lottery tickets: what pruning costs](../../connection-to-generalisation-and-robustness/lottery-ticket/README.md)
  - When a ticket is free and what deleting weights costs in a model linear in its weights; the proofs checked by Lean (`a_ticket_is_free_exactly_when_each_deleted_weight_is_zero_or_has_no_strength`, `deleting_weights_costs_half_the_strength_times_the_weight_squared`) were written for this book. **proved**.
  - `H_qq (H⁻¹)_qq ≥ 1`, and equal strengths keep the order of the weights through training from zero. Both are elementary. **proved**.
- [The dimpled manifold](../../connection-to-generalisation-and-robustness/the-dimpled-manifold/README.md)
  - The loss on the sheet does not depend on the slope across it, and a step of length error over slope gives any label; the proofs checked by Lean (`loss_on_the_manifold_does_not_see_the_dimple_slope`, `any_label_is_one_step_off_the_manifold`) were written for this book. **proved**.
- [The dimpled manifold: what training does to the slope off the data](../../connection-to-generalisation-and-robustness/dimpled-manifold-under-training/README.md)
  - Weight decay, noise across, the worst step across and two layers on a curved sheet, and that noise along the tangent of a sphere makes zero the wrong slope across (`on_a_sphere_noise_along_the_tangent_makes_zero_slope_across_not_the_best`), proofs written for this book. **proved**.
  - What weight decay and noise off the sheet do to the slope across, in a model with a flat sheet; the proofs checked by Lean (`weight_decay_lengthens_the_adversarial_step_by_the_inverse_factor`, `with_noise_off_the_manifold_the_best_dimple_slope_is_zero`) were written for this book. **proved**.
- [Ensembles and the ideal denoiser](../../connection-to-ensembles-and-diffusion/ensembles-and-the-denoiser/README.md)
  - The ambiguity decomposition of an ensemble's squared error and the optimality of the posterior mean over the training examples; the proofs checked by Lean (`error_of_the_average_equals_average_error_minus_spread`, `ideal_denoiser_is_the_best_guess`) were written for this book. **proved**.
- [Averages: ensembles, weight averaging and the ideal denoiser](../../connection-to-ensembles-and-diffusion/averaging/README.md)
  - The floor of an average of correlated samples and the error along the line between two fits of `a × b`; the proofs checked by Lean (`averaging_correlated_samples_stalls_at_the_shared_part`, `two_layer_hill_exactly`) were written for this book. **proved**.
  - Jensen's step for an averaged log loss, the two noise limits of the ideal denoiser, and that a convergent run of the sampler with the ideal denoiser can end only at a training example or a tie; the proofs checked by Lean (`sampler_limit_with_one_nearest_example_is_that_example`, `ideal_denoiser_at_high_noise_tends_to_the_plain_average`) were written for this book. **proved**.
- [Mixing: graphs, noise schedules and guidance](../../connection-to-ensembles-and-diffusion/mixing/README.md)
  - A row-stochastic layer with all weights above a floor contracts the spread of the node values, and classifier-free guidance with positive weight is not a convex combination; the proofs checked by Lean (`message_passing_layer_shrinks_the_spread`, `guidance_is_not_an_average`) were written for this book. **proved**.
- [Mixing: graph networks, diffusion schedules, augmentation, guidance](../../connection-to-ensembles-and-diffusion/mixing-graphs-diffusion-augmentation/README.md)
  - The geometric contraction of node values over many layers and the fact that fitting every mixup blend of a pair makes the model straight between them; the proofs checked by Lean (`depth_blurs_the_nodes`, `mixup_asks_for_the_least_slope`) were written for this book. **proved**.
  - Blocks of layers on a connected graph with self weights, the fixed point of a link to the input and its spread, the variance of a policy gradient as a parabola in the baseline, and a Chebyshev bound for random directions (`depth_blurs_a_sparse_graph_in_blocks_of_layers`, `the_fixed_point_with_a_link_to_the_input_keeps_a_spread`, `a_baseline_changes_the_variance_of_the_push_by_a_square_around_the_best_baseline`); the facts are known. **proved**.
- [The waves of the primes](../../connection-to-famous-problems/the-waves-of-the-primes/README.md)
  - Kronecker's theorem for two frequencies in the form that a suitable height exists, and that the two-wave sum takes every value of a narrower band within a bounded distance; the proofs checked by Lean (`two_prime_clocks_reach_every_pair_of_phases`, `two_prime_wave_covers_a_narrower_band`) were written for this book. **proved**.
  - For both amplitudes 1, some pairs of primes as large as asked have a stretch longer than any named reach without the label `3 / 2`; the proof checked by Lean (`some_large_prime_pair_has_no_three_halves_within_any_given_reach`) was written for this book. **proved**.
- [Parity is a zigzag](../../connection-to-famous-problems/parity-is-a-zigzag/README.md)
  - Depth separation on the sawtooth: stacked tent layers compute parity from the count of ones, and a one-hidden-layer ReLU network reading the count needs at least one unit fewer than the number of bits; the proofs checked by Lean (`deep_narrow_network_computes_parity`, `shallow_network_needs_one_unit_per_bit_less_one`) were written for this book. **proved**.
  - On the counts, every count has both bits at most one count away (`every_count_has_each_bit_at_most_one_step_away`), written for this book. **proved**.
- [The lift](../../connection-to-the-shape-of-a-network/the-lift/README.md)
  - The kernel trick for a model linear in its weights and the Gaussian kernel as the average of random Fourier features; the proofs checked by Lean (`kernel_trick`, `random_fourier_kernel_is_the_bump_kernel`) were written for this book. **proved**.
  - A row of bumps with a random shift meets the three conditions of the theorem for any function; the proof checked by Lean (`the_random_row_of_bumps_meets_the_conditions_of_the_theorem`) was written for this book. **proved**.
- [Squiggly below, flat above: the kernel trick](../../connection-to-the-shape-of-a-network/kernel-trick/README.md)
  - The equality of ridge regression solved over features and over examples, and the squared distance to the nearest fit as a function of the kernel alone; the proofs checked by Lean (`ridge_on_features_equals_ridge_on_the_kernel`, `travel_depends_on_the_kernel_only`) were written for this book. **proved**.
  - The leave-one-out error from one solve, invertibility of both ridge matrices and the gradient-descent model as a sum of kernels; the proofs checked by Lean (`leave_one_out_error_is_coefficient_over_diagonal_of_the_inverse`, `after_any_number_of_gradient_steps_the_model_is_start_plus_kernels`) were written for this book. **proved**.
- [The Fourier lift: Fourier features, position signals and convolution](../../connection-to-the-shape-of-a-network/fourier-lift/README.md)
  - For gradient descent on a Fourier series lift with evenly spaced inputs, each frequency's error shrinks at its own rate, and halving it takes between `1/(2·rate)` and `log 2 / rate` steps; the proofs checked by Lean (`fourier_spectral_bias`, `log_two_over_the_rate_steps_halve_the_error`) were written for this book. **proved**.
- [Radial basis functions: the width of a bump is its slope](../../connection-to-the-shape-of-a-network/radial-basis/README.md)
  - Narrow enough Gaussian bumps fit any labels, and with little overlap the heights are at most the largest label over one minus the overlap; the proofs checked by Lean (`bumps_fit_when_narrower_than_the_gap`, `heights_are_bounded_when_the_bumps_barely_overlap`) were written for this book. **proved**.
  - The table of Gaussian bumps at distinct points is positive definite at every width and in any number of coordinates, and the leave-one-out formula for ridge fits; the proofs checked by Lean (`the_bump_table_of_distinct_points_is_positive_definite`, `the_miss_at_a_left_out_point_is_its_height_over_its_entry_of_the_inverse`) were written for this book. **proved**.
- [Position embeddings](../../connection-to-the-shape-of-a-network/position-embeddings/README.md)
  - A rotary score with any number of frequencies depends only on the gap between positions, and plain gradient descent never moves a table row that the loss does not read; the proofs checked by Lean (`rotary_score_with_many_frequencies_depends_on_position_gap`, `rows_never_read_stay_where_they_started`) were written for this book. **proved**.
- [How steep a network can be, and what that slope costs](../../connection-to-the-shape-of-a-network/network-slope/README.md)
  - The Lipschitz bound of a stack of layers and the exact distance to the boundary of a linear classifier; the proofs checked by Lean (`network_slope_is_at_most_product_of_layer_slopes`, `a_zero_of_a_linear_score_is_exactly_score_over_length_away`) were written for this book. **proved**.
  - The entropy of a softmax does not rise as it is cooled, scaling an inner layer of a positive-homogeneous network leaves lead over product alone, and the coordinate-wise ReLU has slope limit one; the proofs checked by Lean (`entropy_of_a_softmax_does_not_rise_as_it_is_cooled`, `scaling_an_inner_layer_leaves_lead_over_product_alone`) were written for this book. **proved**.
- [Signed distance functions](../../connection-to-the-shape-of-a-network/signed-distance/README.md)
  - The distance to a set falls at rate one towards a nearest point, and a score with a Lipschitz constant gives a safe step; the proofs checked by Lean (`distance_falls_at_rate_one_toward_the_nearest_point`, `a_step_shorter_than_score_over_slope_misses_the_surface`) were written for this book. **proved**.
  - The signed distance has slope limit one, the gradient of a distance field has length one where it exists off the set and is zero on it, and a sphere-traced ray never passes the first hit; the proofs checked by Lean (`the_signed_field_slope_is_at_most_one`, `the_gradient_of_a_distance_field_has_length_one_off_the_set`, `a_sphere_traced_ray_never_passes_a_hit`) were written for this book. **proved**.
- [Storage capacity: what a network can memorise](../../connection-to-the-shape-of-a-network/capacity/README.md)
  - The counting bound for weights of finite precision and the rank bound of a narrow last layer (the softmax bottleneck); the proofs checked by Lean (`memorising_needs_one_bit_per_stored_bit`, `softmax_bottleneck`) were written for this book. **proved**.
  - Cover's count for boundaries through the origin, the sharp count of turns of a one-hidden-layer network and the distance of a narrow table from the identity; the proofs checked by Lean (`covers_count_of_the_labellings_a_boundary_through_the_origin_can_make`, `twice_the_turns_is_at_most_the_units_plus_one`) were written for this book. **proved**.
- [The information bottleneck, by counting](../../connection-to-the-shape-of-a-network/information-bottleneck/README.md)
  - A right network keeps at least one output for each label and, with exactly that many, merges inputs exactly when their labels agree; the proofs checked by Lean (`full_compression_merges_exactly_equal_labels`, `a_right_network_has_no_more_labels_than_its_layer_has_codes`) were written for this book. **proved**.
  - The floor on the errors of a layer that mixes labels, and that the entropy of its places is at most the log of their number and does not rise under further layers; the proofs checked by Lean (`errors_are_at_least_the_inputs_that_share_a_place_with_a_commoner_label`, `entropy_does_not_rise_under_a_further_layer`) were written for this book. **proved**.
- [Compression: folds, code length and travel](../../connection-to-the-shape-of-a-network/code-length/README.md)
  - Gradient descent on a model linear in its weights gives, when it fits exactly, the fit with the shortest description under a squared-distance cost, and no code beats the entropy; the proofs checked by Lean (`gradient_descent_finds_the_cheapest_fit_to_describe`, `no_code_beats_the_entropy`) were written for this book. **proved**.
  - The Occam bound for prefix-free descriptions, the length of Laplace's rule, and the exact number of inputs that fold to one level; the proofs checked by Lean (`occam_bound_with_training_errors_for_prefix_free_descriptions`, `exactly_half_as_many_plus_one_inputs_fold_to_zero`) were written for this book. **proved**.
- [Mode connectivity: when two fits are joined by a straight line](../../connection-to-the-shape-of-a-network/mode-connectivity/README.md)
  - The barrier between two fits of a two-layer linear model is an inner product of the differences of the layers, and with one hidden unit every path to the mirror fit loses the target; the proofs checked by Lean (`the_hill_between_two_wide_fits_is_an_inner_product`, `with_one_hidden_unit_every_path_to_the_mirror_image_loses_the_target`) were written for this book. **proved**.
  - Any two fits of a two-layer linear model with two hidden units or more are joined by a path of fits, and the hill of a network with an activation is a product term plus a bending term, bounded by the differences of the inner weights (`any_two_fits_with_two_or_more_hidden_units_are_joined_by_a_path_of_fits`, `the_hill_of_a_network_is_at_most_the_slope_limit_times_the_inner_differences`). **proved**.
- [Neural collapse: why the classes end up on a simplex](../../connection-to-the-shape-of-a-network/neural-collapse/README.md)
  - Unit class arrows cannot all overlap by less than `-1/(K-1)`, and with equal-length class means the nearest mean is the one with the larger overlap; the proofs checked by Lean (`simplex_is_as_far_apart_as_arrows_get`, `nearer_mean_is_the_one_with_the_larger_overlap`) were written for this book. **proved**.
  - A simplex of `K` unit arrows exists in `K - 1` dimensions and not in fewer, and only arrows that add to zero reach the limit; the proofs checked by Lean (`a_simplex_exists_in_one_fewer_directions_than_classes`, `arrows_at_the_limit_add_to_zero_and_every_pair_is_at_the_limit`) were written for this book. **proved**.
- [Real architectures: questions the proofs answer](../../connection-to-the-shape-of-a-network/real-architectures/README.md)
  - The step of Adam at any count is at most the learning rate times a number made of the two decays, and some gradients reach it (`no_adam_step_is_larger_than_the_rate_times_a_number_set_by_the_two_decays`, `some_gradients_make_the_adam_step_reach_the_number_set_by_the_two_decays`); the proofs checked by Lean were written for this book. **proved**.
  - One step of gradient descent moves a stack whose branches share a slope budget by one over the depth of what one branch would move it (`a_stack_with_a_slope_budget_moves_one_over_the_depth_as_far_at_each_step`), and raising the branch rate by the depth repaired training at depths 16 to 256, one seed; the proofs checked by Lean were written for this book. **proved**, **measured**.
  - A residual stack whose branches share a slope budget has slope at most `e ^ budget`, and a stack of window layers reads at most the sum of its radii; the proofs checked by Lean (`a_residual_stack_with_a_slope_budget_is_no_steeper_than_e_to_the_budget`, `a_stack_of_window_layers_reads_a_window_of_the_sum_of_the_radii`) were written for this book. **proved**.
- [A network with a slope budget](../../connection-to-the-shape-of-a-network/a-network-with-a-slope-budget/README.md)
  - The slope limit of the assembled window-attention block (`a_window_attention_block_stretches_by_at_most_root_window_on_values_plus_window_times_size_on_queries_and_keys`). **proved**.
  - A readout step with no step size that never raises the cross-entropy, from Böhning's bound and Hoeffding's lemma (`a_readout_step_that_solves_the_quadratic_bound_never_raises_the_cross_entropy`); the method is known. **proved**.
  - The largest singular value of a circular convolution is the largest of its symbols (`a_circular_convolution_is_no_steeper_than_its_largest_symbol`); known from Sedghi, Gupta and Long. **proved**.
  - A check in whole numbers that a stored matrix does not stretch; the proof checked by Lean (`whole_number_weights_that_pass_the_check_do_not_stretch`) was written for this book. **proved**.
  - The certified radius of a Lipschitz network and the descent of stagewise ridge regression; the proofs checked by Lean (`a_stack_with_a_slope_budget_keeps_its_answer_within_margin_over_slope`, `a_block_fitted_by_ridge_regression_never_raises_the_squared_error`) were written for this book. **proved**.
- [Scaling laws: which exponents are known before a run](../../connection-to-the-shape-of-a-network/scaling-laws/README.md)
  - No method beats the `1 / dimension` rate on the worst target, random inputs cover the cube at that rate up to a logarithm, and a solved readout over random features has squared training error at most `bound ^ 2 / width`; the proofs checked by Lean (`no_method_beats_the_slope_over_twice_the_grid_size_on_the_worst_target`, `a_solved_readout_over_width_random_features_has_mean_squared_error_at_most_bound_squared_over_width`) were written for this book. **proved**.
  - The `1 / dimension` upper limit for a Lipschitz target on a grid, and the best split of a budget between two power law terms; the proofs checked by Lean (`a_model_that_fits_a_grid_is_within_the_two_slopes_over_twice_the_grid_size`, `with_unequal_powers_no_split_of_the_same_budget_beats_the_one_in_the_ratio_of_the_powers`) were written for this book. **proved**.
- [Symmetry: flat minima and normalisation](../../connection-to-regularisation-losses-and-games/symmetry/README.md)
  - Rescaling a linear model keeps its outputs, makes the loss flatter and the fit farther, and gradient descent keeps the balance of two layers up to a known factor; the proofs checked by Lean (`flatter_is_farther`, `balance_after_step`) were written for this book. **proved**.
  - At the resting length one step of gradient descent with weight decay turns scale-free weights by `arccos (1 − rate × decay)` whatever the gradient; the proof checked by Lean (`at_the_resting_length_each_step_turns_the_weights_by_the_same_angle`) was written for this book. **proved**. That weight decay sets an effective step size behind a normalisation is known.
- [Flat minima: flatter is farther](../../connection-to-regularisation-losses-and-games/flat-minima/README.md)
  - The cost of shifting each of two layers by a share of itself does not change when the layers are rescaled, and a fit can be made as sharp as you like by rescaling; the proofs checked by Lean (`the_cost_of_shifting_each_layer_by_a_share_of_itself_does_not_change_under_scaling_the_layers`, `a_fit_can_be_made_as_sharp_as_you_like`) were written for this book. **proved**.
  - The same facts for a hidden layer of many units, each with its own scale (`the_cost_of_shifting_each_weight_of_a_layer_by_a_share_ignores_the_scales_of_the_units`). **proved**.
  - Rescaling keeps `w_i w_j H_ij`, and the least sharpness of a fit of a chain of `L` weights is reached by weights of equal size. Both are elementary. **proved**.
  - The floor of the strength over all scalings of the layers of a deep ReLU network, for one input and, over a data set, as the largest floor of a mixture of directions (`the_flattest_scaling_reaches_the_floor_of_some_mixture_of_directions`). **proved**.
- [Symmetries: changes to the weights that leave the line alone](../../connection-to-regularisation-losses-and-games/symmetries-of-the-weights/README.md)
  - The length at which weight decay and a step at right angles balance, and the factor by which decay multiplies the imbalance of two weights; the proofs checked by Lean (`length_where_decay_and_the_sideways_step_balance`, `decay_pulls_two_layers_into_balance`) were written for this book. **proved**.
- [Two players: the GAN game](../../connection-to-regularisation-losses-and-games/two-players/README.md)
  - Simultaneous gradient steps on the game `x × y` spiral outward, and where no made data lands there is no best critic score; the proofs checked by Lean (`players_spiral_outward`, `no_score_is_best_where_made_data_is_absent`) were written for this book. **proved**.
- [The GAN game: the best critic, and why the players spiral](../../connection-to-regularisation-losses-and-games/gan-game/README.md)
  - The penalised game converges exactly when the penalty is above the maker's rate and `c × (2 × penalty − m) < 4`, and optimism exactly when `3 × rate² < 1`; the proofs checked by Lean (`penalised_game_converges_from_every_start_exactly_when_the_penalty_beats_both_rates`, `optimistic_steps_converge_from_every_start_exactly_when_three_rate_squared_is_below_one`) were written for this book. **proved**.
  - Taking turns on the game `x × y` keeps a tilted ellipse, and two different learning rates still spiral outward; the proofs checked by Lean (`alternating_steps_keep_a_tilted_ellipse`, `two_rates_still_spiral_outward`) were written for this book. **proved**.
- [Hard choices and temperature](../../connection-to-similarity-and-counting/hard-choices-and-temperature/README.md)
  - A cold softmax puts nearly all its share on the top score, and the average score of a sample never falls as the temperature falls; the proofs checked by Lean (`cold_softmax_picks_the_top_score`, `colder_sampler_picks_better_on_average`) were written for this book. **proved**.
- [Neighbours](../../connection-to-similarity-and-counting/neighbours/README.md)
  - Copying the nearest label is wrong by at most slope times distance, and for unit vectors a softmax over cosine similarity is a softmax over squared distance; the proofs checked by Lean (`nearest_neighbour_error_is_at_most_slope_times_distance`, `softmax_of_cosine_equals_softmax_of_distance_for_unit_vectors`) were written for this book. **proved**.
- [Nearness in use: neighbours, k-means, contrastive learning](../../connection-to-similarity-and-counting/nearness-in-use/README.md)
  - The bound of Cover and Hart, that one nearest neighbour is at most twice as wrong as the best rule, in a limit form over finitely many regions and two labels; the proof checked by Lean (`nearest_neighbour_error_is_at_most_twice_the_best_error`) was written for this book. **proved**.
  - That k-means with ties kept moves points only finitely often, the gradient of the contrastive loss in the query, and a spot of the cube far from all of a few points; the proofs checked by Lean (`k_means_moves_points_only_finitely_often`, `gradient_of_the_contrastive_loss_in_the_query`) were written for this book. **proved**.
- [Counting](../../connection-to-similarity-and-counting/counting/README.md)
  - The intermediate value theorem and the Lipschitz bound read for counts; the proofs checked by Lean (`between_two_counts_there_is_a_half`, `sharp_count_costs_slope`) were written for this book. **proved**.
- [Counting: why a model can draw six fingers](../../connection-to-similarity-and-counting/counting-six-fingers/README.md)
  - That the ideal denoiser at low noise returns the nearest example, and that a stack of convolutions sees only its window; the proofs checked by Lean (`ideal_denoiser_at_low_noise_returns_the_nearest_example`, `convolution_stack_reads_only_its_window`) were written for this book. **proved**.
  - The noise level above which the ideal denoiser pulls a rare count below half way, and the number of fixed points of the smoothed step; the proofs checked by Lean (`a_rare_count_is_pulled_below_half_way_exactly_when_the_noise_is_high`, `the_smoothed_step_has_one_fixed_point_when_the_smoothing_is_wide`) were written for this book. **proved**.
- [Same kernel, same predictions](../../connection-to-similarity-and-counting/same-kernel/README.md)
  - For models linear in their weights, the predictions of gradient descent depend on the kernel, the test row and the start; the proof checked by Lean (`same_kernel_gives_same_predictions`) was written for this book. **proved**.
- [Same kernel, same predictions (early access)](../../connection-to-similarity-and-counting/same-kernel-early-access/README.md)
  - A perturbation bound for two kernel fits, a term for the test rows plus a term for the kernels divided by both smallest eigenvalues; the proof checked by Lean (`nearly_same_kernel_gives_nearly_same_fitted_curve`) was written for this book. **proved**.
  - The limit of gradient descent below the edge, the bound at every step for nearly equal kernels, equal answers of rotated features under momentum and weight decay, and one step of Adam that differs (`nearly_same_kernel_gives_nearly_same_answer_at_every_step`). **proved**.
- [Sums of waves and fractal curves](../../connection-to-surfaces-and-waves/the-wave-series/README.md)
  - The Lipschitz constant of a geometric sum of waves: finite when the growth is below 1, and at least the geometric sum for waves in zero phase; the proofs checked by Lean (`geometric_series_has_finite_slope`, `no_slope_limit_below_the_geometric_sum_holds_for_zero_phases`) were written for this book. **proved**.
  - A squeezed periodic curve takes each of its values within a period over the squeeze, and uniform random phases give the same average loss at every input; the proofs checked by Lean (`a_squeezed_periodic_curve_takes_each_of_its_values_within_a_period_over_the_squeeze`, `average_over_uniform_random_phases_is_the_same_at_every_input`) were written for this book. Both facts are elementary. **proved**.
- [A stack of sine layers](../../connection-to-surfaces-and-waves/a-stack-of-sine-layers/README.md)
  - With bounded weights, one layer of sines needs a number of units that grows exponentially with the depth of a stack of sine layers. The proof checked by Lean (`one_sine_layer_needs_a_number_of_units_that_grows_exponentially_with_the_depth_of_the_stack`) was written for this book. **proved**.
- [A trained wave series](../../connection-to-surfaces-and-waves/a-trained-wave-series/README.md)
  - Forgetting, pruning and weight decay at the best amplitudes and phases, through the linear model in sines and cosines. The proofs checked by Lean (`moving_the_best_waves_costs_the_move_cost_of_their_change`, `pruning_one_of_the_best_waves_costs_its_amplitude_squared_times_the_cost_of_the_unit_wave`) were written for this book. **proved**.
- [Smoothing: what blurring a curve buys and what it costs](../../connection-to-heat-and-smoothing/heat/README.md)
  - The slope and movement bounds of a heated curve, and the exact worst error of one heated wave within a tolerance; the proofs checked by Lean (`toasted_sandwich`, `heated_wave_reaches_its_worst_error`) were written for this book. **proved**.
  - The worst error of a sum of waves over all phases, the two claims of nearness and warp for a squeezed sum of waves with any frequencies, and the slope and cost bounds on inputs of many dimensions, checked by Lean (`the_worst_error_of_a_sum_of_waves_over_all_phases_is_the_largest_worst_sum`, `heated_curve_has_slope_at_most_slope_limit_times_erf`). **proved**.
- [A denoiser that runs heat backwards](../../connection-to-heat-and-smoothing/a-denoiser-that-runs-heat-backwards/README.md)
  - The slope of the ideal denoiser in any number of dimensions is the weighted covariance over the noise squared, it is one hidden softmax layer, and the density of the noisy points is the heated density of the training points (`ideal_denoiser_in_any_number_of_dimensions_has_the_slope_of_the_weighted_covariance_over_noise_squared`, `heating_the_density_of_the_noisy_points_gives_the_density_at_more_noise`). The facts are known; the proofs were written for this book. **proved**.
  - The slope of the ideal denoiser is the spread over the noise squared, and gradient descent on a linear denoiser converges exactly when the learning rate times the sharpness is under 2; the proofs checked by Lean (`ideal_denoiser_has_the_slope_of_the_spread_over_noise_squared`, `the_gain_converges_exactly_when_the_step_times_the_sharpness_is_under_two`) were written for this book. **proved**.
- [The false vacuum: a wave in two valleys](../../connection-to-heat-and-smoothing/a-wave-in-two-valleys/README.md)
  - Two classical theorems of Sturm for any continuous landscape, the count of zeros and the spacing of neighbouring zeros (`a_wave_between_two_walls_has_as_many_zeros_as_there_are_energies_below_it`, `neighbouring_zeros_are_half_a_wave_apart_in_a_smooth_landscape`). **proved**.
  - Two textbook facts: under a flat hump the wave crosses zero at most once, and adding trial waves never raises the lowest energy (the Rayleigh-Ritz method). The proofs checked by Lean (`under_a_flat_hump_the_wave_crosses_zero_at_most_once`, `more_trial_waves_never_raise_the_lowest_energy`) were written for this book. **proved**.
- [Gated layers: SwiGLU, products and squiggles](../../connection-to-gated-layers/gated-layers/README.md)
  - Two standard facts: a ReLU layer with one hidden layer needs more units to come closer to a product, and a bilinear layer is a quadratic along every line, so it crosses a level at most twice. The proofs checked by Lean (`relu_layer_needs_more_units_as_the_error_falls`, `bilinear_layer_makes_at_most_two_squiggles`) were written for this book. **proved**.
- [Layers as polarizers](../../connection-to-exotic-hardware-light-and-rubber/polarizers/README.md)
  - A quarter turn made in many equal steps keeps at least 1 − π²/(8N) of the light, and under a lamp one plate cannot steer the light of one point. The proofs checked by Lean (`quarter_turn_arrives`, `one_plate_cannot_steer_a_glowing_point`) were written for this book. **proved**.
- [Rubber discs packed in a frame: the pressure comes from the walls](../../connection-to-exotic-hardware-light-and-rubber/packed-discs/README.md)
  - In a square packing of smooth discs each disc is squeezed by its row push minus its column push, which follows from the statics of a straight row. The proof checked by Lean (`disc_in_a_square_packing_is_squeezed_by_row_push_minus_column_push`) was written for this book. **proved**.
- [Travel](../../why-networks-obey-it/travel/README.md)
  - Two facts of linear least squares: features added with zero weights never move the nearest fit farther away, and the change of slope in training is at most the distance moved times the slope of the features. The proofs checked by Lean (`more_weights_never_move_the_fit_away`, `training_changes_the_slope_by_at_most_the_travel_times_the_slope_of_the_features`) were written for this book. **proved**.
  - A stronger tight kernel gives a strictly shorter trip, the number of gradient steps lies between two numbers made from the smallest and largest strength, and some move attains the bound on the change of slope (`the_number_of_steps_to_a_tolerance_is_bounded_above_and_below_by_the_strengths`). **proved**.
- [The kernel](../../why-networks-obey-it/the-kernel/README.md)
  - One gradient step changes the residual by the learning rate times the kernel times the residual. The proof checked by Lean (`gradient_step_changes_residual_by_the_kernel`) was written for this book. **proved**.
  - For any model linear in its weights: a move away from a fit costs exactly its move cost, and gradient descent with weight decay converges from every start exactly when the learning rate times the sharpness is under 2 along every eigendirection. The proofs checked by Lean (`the_loss_after_a_move_from_a_fit_is_the_fit_loss_plus_the_move_cost`, `gradient_descent_reaches_the_fit_from_every_start_exactly_when_rate_times_sharpness_is_under_two`) were written for this book. **proved**.
- [A tent stack on a clock](../../why-networks-obey-it/a-tent-stack-on-a-clock/README.md)
  - With one weak spare feature for each training place, the shortest fit is ridge regression, and gradient descent from zero ends at the shortest weights when it converges to a fit. The proofs checked by Lean (`weights_that_fit_with_a_weak_spare_feature_for_each_training_point_are_as_long_as_the_ridge_loss_over_the_floor`, `gradient_descent_from_zero_ends_at_the_shortest_weights_that_fit`) were written for this book. **proved**.
  - The covering bound on the mean distance to the nearest of the points, the sum of the loss of the whole trained layer over its directions, and flatness and the rescaled step for any loss (`the_mean_distance_to_the_nearest_of_the_points_is_at_least_two_over_three_root_pi_count`, `the_loss_of_the_whole_trained_layer_is_the_sum_of_the_losses_of_its_directions`, `any_loss_summed_over_all_shifts_is_the_same_at_every_squeeze`). Each restates a known argument. **proved**.
- [A loss that measures travel](../../details-travel/travel-loss/README.md)
  - The squared distance from the weights of a linear model to the nearest fit is the residual measured with the inverse kernel; the proof checked by Lean (`travel_loss_equals_travel_squared`) was written for this book. **proved**.
- [Which theorems need no axiom](../../reading-the-proofs/lean-axioms/README.md)
  - Parity changes when any one bit is flipped, and the small counting facts restated with it; the proofs checked by Lean with no axiom (`flipping_any_one_bit_flips_the_parity`, `each_fold_doubles_the_pieces`) were written for this book. **proved**.

## Pages with nothing new

These pages restate known results or organise the book.

- [Preface](../../front-and-back-matter/preface/README.md)
- [Preliminaries: the words, with pictures](../../front-and-back-matter/preliminaries/README.md)
- [Two distances](../../the-squiggly-line-theorem/two-distances/README.md)
- [The bridge between the Fourier model and the ReLU wind tunnel](../../connection-to-the-wind-tunnel/fourier-and-relu-bridge/README.md)
- [Double descent](../../connection-to-double-descent/double-descent/README.md)
- [The trained path as a path of least action](../../fundamentals-the-shortest-trip/least-action/README.md)
- [Bias and variance](../../fundamentals-bias-and-variance/bias-and-variance/README.md)
- [Long context: the recollected names checked against their sources](../../connection-to-transformers/long-context-sources/README.md)
- [The slope of a network](../../connection-to-the-shape-of-a-network/the-slope-of-a-network/README.md)
- [The distance field](../../connection-to-the-shape-of-a-network/the-distance-field/README.md)
- [Capacity and compression](../../connection-to-the-shape-of-a-network/capacity-and-compression/README.md)
- [The landscape: connected fits and collapsed classes](../../connection-to-the-shape-of-a-network/the-landscape/README.md)
- [Is a Fourier series a fractal?](../../connection-to-surfaces-and-waves/fourier-fractal/README.md)
- [Squeezed rubber discs as plates you can set by hand](../../connection-to-exotic-hardware-light-and-rubber/rubber-discs/README.md)
- [A plate of squeezed rubber discs: how one disc works](../../connection-to-exotic-hardware-light-and-rubber/rubber-disc-plate/README.md)
- [One factor, again and again](../../a-map/one-factor/README.md)
- [Three ways to combine slope](../../a-map/combining-slope/README.md)
- [Averages](../../a-map/averages/README.md)
- [New inputs](../../a-map/new-inputs/README.md)
- [Insights: what the proofs have in common](../../a-map/insights/README.md)
- [Training can use the nearness, once the phase matches](../../details-the-theorem/phase-matching/README.md)
- [A chain of Markov chains](../../details-the-kernel/chain-of-markov-chains/README.md)
- [How to read a proof here](../../reading-the-proofs/reading-a-proof/README.md)
- [What is not here](../../what-is-not-here/what-is-not-here/README.md)
- [Supporting proofs](../../what-is-not-here/supporting-proofs/README.md)
- [Wishlist and open problems](../../what-is-not-here/wishlist/README.md)
- [Literature Survey: Squiggly Line Conjecture](../../what-is-not-here/literature-survey/README.md)
- [An audit of the connections](../../what-is-not-here/an-audit-of-the-connections/README.md)
Previous: [Glossary](../glossary/README.md) · Next: [References](../references/README.md)
