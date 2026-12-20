# Averages: ensembles, weight averaging and the ideal denoiser

**Proofs:** [`ModeConnectivity.lean`](ModeConnectivity.lean), [`Averaging.lean`](../../connection-to-transformers/test-time-compute/Averaging.lean), [`CrossEntropy.lean`](../../fundamentals-the-perceptron-xor-and-no-free-lunch/perceptron/CrossEntropy.lean).

Notes from 12 Nov 2026. Written before the proofs, then updated once they were
done. Each statement is marked **proved** (in
[`book/connection-to-transformers/test-time-compute/Averaging.lean`](../../connection-to-transformers/test-time-compute/Averaging.lean) unless another file is named),
**argued**, **recollected**, or **open**.

## The idea

The theorem says a line gets near the data by being steep. An average of
lines is never steeper than the steepest of them. So averaging is the one
common operation in deep learning that cannot add squiggle. Three well-known
methods are averages, and this is what each one buys.

## Ensembles

Train several models and average their answers.

The squared error of the average is the average squared error of the
members, minus how far the members are spread round the average:

```
error of the average  =  average error  −  spread
```

(**proved**: `error_of_the_average_equals_average_error_minus_spread`; **recollected**: Krogh and Vedelsby 1995.) The
spread is never negative, so the ensemble is at least as good as its members
are on average (**proved**: `ensemble_error_is_at_most_average_member_error`). It is strictly better
whenever the members disagree.

The average is also no steeper than its steepest member (**proved**:
`average_slope_is_at_most_steepest_member`).

Put the two together. Each member fits the data by being squiggly in its own
way. Between the data points the squiggles disagree, and the average cancels
them. The ensemble keeps the nearness of its members at the data and gives
back some of the slope they paid for it (**argued**). The spread is the
variance term of `book/fundamentals-bias-and-variance/bias-variance/README.md`.

## Weight averaging

Averaging the answers of ten models costs ten times the compute at test
time. Averaging their weights gives one model. This is done along one
training run, or across several fine-tuned copies (**recollected**: Izmailov et
al. 2018; Wortsman et al. 2022 [@wortsman2022soups], "model soups").

For a model that is linear in its weights the two are the same thing.
Averaging the weights is averaging the lines (**proved**:
`averaging_weights_is_averaging_lines`). So the averaged weights are at least as good as the
members are on average (**proved**: `averaged_weights_error_is_at_most_average_member_error`).

For a real network they are not the same. With just two weights multiplied,
the midpoint between a fit and its mirror image outputs zero
(`halfway_to_the_mirror_image_everything_is_lost` in [`ModeConnectivity.lean`](ModeConnectivity.lean)). Weight averaging
works for networks only when the copies are close enough for the network to
behave like a linear model between them, which is the case when they share a
starting point (**argued**; **recollected**: Neyshabur et al. 2020 [@neyshabur2020transferred]).

## The ideal denoiser

A diffusion model is trained to remove noise. Given a noisy input, it should
return the clean example the noise was added to. It cannot know which one, so
the best it can do under squared error is the average of the candidates,
each weighted by how likely it is.

- Whatever the weights are, the weighted mean is the best single guess
  (**proved**: `weighted_squared_distance_splits_at_the_mean`, `weighted_mean_is_the_best_single_guess`).
- With Gaussian noise of size `σ`, the weight of a training example falls
  with its squared distance from the noisy input: it is the softmax of
  `−distance² / 2σ²` (**recollected**: Bayes' rule; not proved here).
- So the ideal denoiser is an attention head. The query is the noisy input,
  the tokens are the training examples, and the score is nearness
  (**proved**: `ideal_denoiser_equals_weighted_mean_of_examples`, `ideal_denoiser_is_the_best_guess`).
- Its output never leaves the region the training examples span (**proved**:
  `ideal_denoiser_stays_inside_the_examples`).

With a lot of noise every example gets about the same share and the output
is the plain average of the training set. With very little noise the nearest
example takes the whole share and the output is that example (**argued**).

## How this meets the squiggly line

The ideal denoiser's shares are set by the distance field of the training
set (`book/connection-to-the-shape-of-a-network/signed-distance/README.md`). It pulls a noisy
point toward the data by an amount that depends on how near the data is.

It also shows a puzzle clearly. A denoiser that reached its training target
exactly would only ever return blends of its training examples, and at low
noise it would return copies. Real diffusion models make new images. So they
do not reach the target. The network is too smooth to draw the ideal
denoiser, which at low noise is very steep near every training example. What
it draws in its place is the open question (`book/what-is-not-here/wishlist/README.md`).

## What is not shown

- **The shares.** That the Bayes weights are the softmax above is recollected.
- **The two limits** of high and low noise are argued.
- **Why real diffusion models make new images.** **open**
- **Weight averaging for networks.** Only the linear case is proved.
- **Ensembles under other losses.** The split is for squared error. For
  cross-entropy the ensemble is still no worse than the average member, by
  convexity (`log_loss_is_convex` in [`CrossEntropy.lean`](../../fundamentals-the-perceptron-xor-and-no-free-lunch/perceptron/CrossEntropy.lean)), but that is not
  written out.

## Bibliography

- [@wortsman2022soups]
- [@neyshabur2020transferred]
