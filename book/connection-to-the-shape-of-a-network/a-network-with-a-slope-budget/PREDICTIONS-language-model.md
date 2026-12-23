# Predictions for the slope-budget blocks as a language model

Written before the first run of [`slope_budget_language_model.ipynb`](slope_budget_language_model.ipynb),
and not edited after it. Model and Lean: [`SlopeBudget.lean`](SlopeBudget.lean). One seed (seed 0) for
every number. No pilot run was made.

## The set-up, fixed before the run

- Width 384, 8 blocks, causal kernel 3, dilations 1, 2, 4, …, 128 (window 1 + 2 × 255 = 511), context 256,
  batch 64, 2000 steps of Adam (betas 0.9 and 0.99), learning rate 1e-3 after 100 steps of warm-up, cosine
  down to 1e-4, gradient norm clipped at 1. No dropout, no normalisation, no attention. These are the
  schedule numbers of the nanoGPT character run that gave 0.8577, without its weight decay and dropout.
- Each block: `stream + (budget / 8) * second(|first(stream) + bias|)`. In the limited models the tap sum
  of `first` and the largest singular value of `second` are divided down to at most 1, and every row of the
  embedding has norm at most 1. Budgets 1, 2, 4, 8.
- The **twin** is the budget-8 code (scale 1) with no limit on any weight or row. Same initial weights.
- The data is rebuilt from the `README.md` files of `book/` (without this page's folder), first 90 % for
  training. The book has grown since the nanoGPT run, so the data is not byte for byte the same.
- "Validation loss" of a model is the best of the evaluations every 250 steps, of the **frozen** model, on
  the same 200 batches for every model (as nanoGPT reports its best).

## Checks of proved statements

- **C1.** In every limited model, the measured slope (power iteration, a lower estimate) of every frozen
  branch, scale included, is at most `scale × (1 + 1e-6)`. Control: in the twin, at least one branch has a
  measured slope above its scale of 1.
- **C2.** In a frozen limited model, on a sequence of 700 tokens, changing the token 511 places back from
  the last position (distance back counted with the last token as 0, so the first one outside the window)
  leaves every score at the last position unchanged, difference exactly 0.0. Control: changing the token
  510 places back (the far edge inside) moves some score.
- **C3.** For 2000 random swaps per model the largest change of any log-probability at the last position is
  at most `2 × (largest norm of a readout row) × e^budget × ‖embedding[a] − embedding[b]‖`. No swap exceeds it.
  - Control as the brief defines it: the twin, against the formula of budget 8 with every weight taken to
    have norm one (readout rows 1, embedding rows 1). **I predict this control does not break**, so it
    shows nothing: the limit is about 2 × e^8 × (up to 2), over 5000 nats, and no model changes a
    log-probability that much.
  - Second control, added for that reason: the twin against the same formula with budget 1 and norms one
    (at most 4e = 10.9 nats). Prediction: some swap exceeds it.
  - Tightness: the largest measured change is below **1 %** of the limit for every budget, at the last
    position and at the position of the swap. Reason: `e^budget` assumes that all blocks stretch the same
    direction, the tap sum assumes that all taps do, and the largest readout row need not be the direction
    that moves.

## Hypotheses

- **H1, the cost.** The best budget's validation loss is within **0.15** nats of the twin's. Reason: the
  readout is free, so the scale of the scores is not limited; what is limited is how strongly one position
  mixes with others, and budget 8 allows a gain of up to 2 per block.
- **H2, against the transformer.** The best budget's validation loss is within **0.35** nats of 0.8577, and
  worse than it (above 0.8577). Reason: no attention, so no look-up by content; half the weights (about
  4.9 million against 10.8 million); no dropout, so some overfitting.
- **H3.** The validation loss falls strictly as the budget rises: 1 > 2 > 4 > 8.
- **H4.** In the best budget's model, the mean over 200 swaps of the largest change of a log-probability is
  at least **10 times** larger at distance 1 (the swapped token is the latest one read) than at distance 64.

A sample of generated text from the best budget and from the twin is printed, with no verdict.
