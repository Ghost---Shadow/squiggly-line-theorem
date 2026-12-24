# Two players: the GAN game

**In the repository:**
[`GanGame.lean`](GanGame.lean),
note [`gan-game.md`](../gan-game/README.md).
**You need:** the chapters [Slope](../../the-squiggly-line-theorem/slope/README.md), [Nearness](../../the-squiggly-line-theorem/nearness/README.md) and [One factor, again and again](../../a-map/one-factor/README.md).

> **Why it matters.** Everything so far was one model going downhill. A GAN has two players, and their
> game behaves differently.
>
> **Where it fits.** The Learning side with two players. [The GAN game: the best critic, and why the
> players spiral](../gan-game/README.md) has the statements in full.

## Preliminaries

You need these words first:

- [slope](../../front-and-back-matter/preliminaries/README.md#slope), of [Slope](../../the-squiggly-line-theorem/slope/README.md);
- [nearest distance](../../front-and-back-matter/preliminaries/README.md#nearest-distance-and-vertical-error) and the distance field, of
  [Nearness](../../the-squiggly-line-theorem/nearness/README.md);
- [travel](../../front-and-back-matter/preliminaries/README.md#travel), of [Travel](../../why-networks-obey-it/travel/README.md);
- the learning rate, the size of one step, and a factor that multiplies a quantity once per step, of
  [One factor, again and again](../../a-map/one-factor/README.md);
- the sigmoid and the cross-entropy, of [Classification](../../fundamentals-classification/classification/README.md).

## The idea

A **generative adversarial network** is two players (Goodfellow
et al. 2014 [@goodfellow2014generative]). The **maker** turns noise into samples. The
**critic** scores each sample: high for real, low for made. The critic is
trained to tell them apart. The maker is trained to fool it.

Everything so far about training was one player going downhill. Here there
are two, and each one's gain is the other's loss. Two facts about this
game are classical, and both come out of things already in this book.

> At each input the critic's loss is a cross-entropy with a soft label,
> so where real and made data overlap the best critic is finite. And
> in the simplest game, two players stepping together move away from
> rest by the factor `1 + learning_rate²` per step.

## An example you can do by hand

A weight of data is an amount of it, such as a count; a share and a
prediction are parts of one, and a score has no unit.

**The critic.** At one input, real data lands with weight 3 and made data
with weight 1. The share that is real is `3 / (3 + 1) = 0.75`. The best
critic predicts 0.75 there. If both weights are 2, the share is 0.5, and
the best critic predicts one half: it cannot tell.

If made data does not land there at all, the share is 1. A prediction
can come closer to 1 for ever, but never reach it.

**The spiral.** The maker holds a number `x`, the critic holds a number
`y`, and the payoff is `x × y`. The maker wants it small and the critic
wants it large. `x`, `y`, the payoff and the learning rate are numbers
without a unit, and the squared distance is in units of `x` squared. Start at
`(1, 0)` with `learning_rate = 0.1`. Each player
steps at the same time:

```
new x = x − learning_rate × y        new y = y + learning_rate × x
(1, 0)  →  (1, 0.1)  →  (0.99, 0.2)
```

The squared distance from rest, `x² + y²`, goes `1`, then `1.01`, then
`0.9801 + 0.04 = 1.0201`. Each is `1.01` times the one before. It grows
every step, though both players are walking downhill by their own
measure.

![Diagram of the example, a schematic drawn by a script from the chapter's numbers: the loop of maker, made sample, real sample, critic and score; the critic's best prediction at one input (3 real and 1 made gives 0.75, 2 and 2 give 0.5, no made data gives 1 that no score reaches); and the two steps of the spiral from (1, 0) to (1, 0.1) to (0.99, 0.2) with squared distance 1, 1.01 and 1.0201.](diagram-two-player-loop.png)

*Diagram of the example above, drawn from its numbers by
`book/fundamentals-the-perceptron-xor-and-no-free-lunch/the-perceptron/diagrams.ipynb`; it is a schematic, not a measurement. Look at the right panel: both players walk downhill by their own measure, yet the squared distance from rest goes 1, 1.01, 1.0201, a factor of 1.01 each step.*

## The statement

The first fact is `critic_loss_is_a_log_loss_with_a_soft_label`: the critic's loss at an input
is the total weight times the cross-entropy (`GET_LOG_LOSS`, the chapter [Classification](../../fundamentals-classification/classification/README.md))
against the label "share that is real". A **score** becomes a prediction
through the sigmoid, which squeezes it between 0 and 1.

```lean
/-- **Where made data is absent, no score is best.** A larger score always has a
smaller loss, so the critic is asked to be steeper forever. -/
theorem no_score_is_best_where_made_data_is_absent
    {real_weight : ℝ}
    (real_pos : 0 < real_weight) :
    let loss_without_made := GET_CRITIC_LOSS real_weight 0
    StrictAnti loss_without_made := by
```

*Read aloud:* where only real data lands, a higher score always has a
lower loss.

`StrictAnti` means "strictly going down as the input goes up".

**From the formula** (evaluated on a score grid, not a trained model). The loss at one input against the critic's score, with no made data and with a little. Without made data the loss only falls; with made weight 0.01 it turns up after the share's score.

![Critic's loss against its score on a grid from -12 to 12: the curve for no made data keeps falling; the curve for made weight 0.01 has a lowest point](critic-loss-against-score.png)

```lean
/-- **The players spiral outward.** After `step_count` simultaneous steps the
squared distance from the resting point has grown by `(1 + learning_rate²) ^
step_count`. -/
theorem players_spiral_outward
    (learning_rate : ℝ)
    (state : PlayerNumbers)
    (step_count : ℕ) :
    let stepped         := (TAKE_GAME_STEP learning_rate)^[step_count] state
    let distance_after  := stepped.1 ^ 2 + stepped.2 ^ 2
    let distance_before := state.1 ^ 2 + state.2 ^ 2
    let growth          := (1 + learning_rate ^ 2) ^ step_count  -- `1 + learning_rate²` per step
    distance_after = growth * distance_before := by
```

*Read aloud:* after any number of steps, the squared distance from rest
is the starting one times `(1 + learning_rate²)` to the power of that
number.

`TAKE_GAME_STEP` is one simultaneous step, as in the example, and
`^[step_count]` means "do it `step_count` times". The one-step case is
`one_game_step_moves_outward`.

**Measured**, set beside the **proved** factor. The path of the two numbers from `(1, 0)` at learning rate 0.1, and the squared distance from rest against steps. The control, alternating steps, is not in the chapter's theorem.

![Left: the path of the two numbers spiralling outward when both step together, and staying bounded, between squared distances of 0.95 and 1.05 from rest, when they alternate. Right: squared distance against steps on a log scale, the exactly iterated curve lying on the proved one for simultaneous steps and bounded, oscillating between 0.9524 and 1.0526, for alternating steps](spiral-outward.png)

Two more results. Where real and made weights are both positive, the best
critic predicts the real share (`best_critic_predicts_the_real_share`,
`best_critic_exists_where_both_are_present`). When the weights are equal, the score zero is best
(`critic_cannot_tell_when_the_maker_has_won`). And `every_game_step_moves_further_from_rest` says that off
the resting point, with a nonzero step, every step moves the players
further from it.

## Why it is true

**The soft label.** At one input the loss is `real_weight` times the cost
of calling it real, plus `made_weight` times the cost of calling it made.
Take out the total weight as a factor. What is left is a cross-entropy
whose label is the real share. The proof is a line of algebra.

**A finite best, or none.** A cross-entropy with a soft label has a best
score: the one whose prediction equals the label. With a sure label, a
larger score always has a smaller loss (`no_finite_score_is_best_for_label_yes`), and
with no made data the critic's loss is the real weight times that. So no
score is best.

**The spiral.** Write the step as `(x − learning_rate × y, y +
learning_rate × x)`. Square both parts and add. The cross terms cancel,
and what is left is `(1 + learning_rate²) × (x² + y²)`. Each player's
move is at right angles to the direction home, as in Pythagoras. The
many-step version repeats this, and the proof is an induction on the
number of steps.

## What it explains

**A critic that is too good.** Early in training the maker's samples are
far from the data, so most inputs are like the one with no made data. The
critic's scores are pushed up without limit on the real side and down
without limit on the made side. A critic that goes from very low to very
high across the gap between them is steep. That its slope really grows as
it trains is **argued**, not proved. A critic that is too good gives the
maker nothing to learn from (Arjovsky and Bottou 2017 [@arjovsky2017principled],
for the maker's original loss).

**The Wasserstein critic.** The remedy holds the critic to slope one.
Then the gap it reports between a real sample and a made one is at most
their distance (`critic_of_slope_one_reports_at_most_the_distance`), and a distance field is such a
critic (`distance_field_slope_is_at_most_one`). This is the slope sandwich of
the chapter [Slope](../../the-squiggly-line-theorem/slope/README.md) at work: a critic of slope one can report a distance and no
more.

## How this meets the squiggly line

Through **slope** and through **travel**. The theorem says nearness is
bought with slope (the chapter [Slope](../../the-squiggly-line-theorem/slope/README.md)). The original critic, on data it can
separate, has a loss that never stops asking for slope, because there is
no finite best score. The Wasserstein critic is the same critic with its
slope capped at one.

In every other chapter about training, training travels to a fit and the
travel is finite (the chapter [Travel](../../why-networks-obey-it/travel/README.md)). Here the steps carry the players away from
the resting point, by the factor in the last row of the second table of
the chapter [One factor, again and again](../../a-map/one-factor/README.md). A game is not a descent.

## Run it yourself

The notebook [`two_players.ipynb`](two_players.ipynb) uses the one-input critic loss and the payoff `x × y`, in float64. The first three items below evaluate the chapter's formulas on a grid and are **from the formula**, not measured: they check the algebra and the hand numbers, not a trained critic. The spiral is the **exact iteration of the rule**, not a sampled model, and the alternating steps are a run of a different rule. An experiment is evidence, not a proof; the proofs are in `GanGame.lean`. 9 checks could fail and passed (printed as `[PASS]`). 7 more are printed as "by construction, cannot fail" and are not counted: the soft-label rearrangement, "no grid score beats the share's score", the prediction at the grid edge, the closed form `(1 + learning_rate²)ⁿ` over 300 steps, the same over 200 random starts, "every step grows", and the chapter's check-yourself numbers.

- **Soft label (from the formula, by construction).** Over 200 random weight pairs and scores, the loss equals the total weight times the cross-entropy with the real share, to a relative gap of 1.9e-15. The right side is a rearrangement of the left, so this is not evidence.
- **Best critic (from the formula).** On a score grid of step 0.001, the best prediction for weights (3, 1) is 0.7501, for (1, 3) is 0.2499, and for (2, 2) it is 0.5000 at score zero. These and the 200 random pairs are checks that could fail. Over the 200 random pairs the largest gap from the real share is 1.2e-4. The grid step in score is 1e-3, and the gap in prediction is about `p(1 − p)` times half a step, at most 1.25e-4. "No grid score beats the share's score" is by construction (the share's score is the true minimum) and is not counted.
- **No made data (from the formula).** The loss falls at every score step on `[-12, 12]`, and its lowest value, 6.1e-6, is at the right edge. The prediction there is below 1 by 6.1e-6, which is `e⁻¹²`: an effect of the grid edge being 12, not a claim about the loss, and not counted. The control, made weight 0.01, has its best score at 4.605, which is `log(100)`.
- **The spiral (exact iteration of the rule, by construction).** At rate 0.1 from `(1, 0)` the squared distance goes `1`, `1.01`, `1.0201`, and after 300 steps is 19.7885, the closed form `1.01^300`, to a relative gap of 3.4e-15. Over 200 random starts, rates and step counts the largest relative gap from `(1 + learning_rate²)^n` is 9.7e-15, and no step failed to grow. At rate 0.2 the factor is 1.04 and 25 steps give 2.6658. The closed form is an identity of the update and "every step grows" follows from it, so none of these is counted as evidence. The hand path `(1, 0)`, `(1, 0.1)`, `(0.99, 0.2)` is a check that could fail, and it passed.
- **Control: alternating steps (a run of a different rule, reported, not tested)** (not covered by the theorem). From `(1, 0)` at rate 0.1 the squared distance stays between 0.9524 and 1.0526 over 300 steps, against 19.79 for simultaneous steps, so it is bounded and oscillating, not growing. The test bound on this control (10 percent of 19.79) was set after a first result missed 1 percent, so the notebook now reports the numbers and does not test them. Two more learning rates (0.05 and 0.3) and two more seeded starts were tried, nine cases in all. The squared distance divided by its starting value stayed between 0.7474 and 1.2483 over 300 steps in every case, against simultaneous factors of 2.12, 19.79 and 1.7e11. For all nine cases tried, the factor `1 + learning_rate²` does not hold under alternating steps; this supports the chapter's "Fixes" bullet for this game only, and is not a proof.

```bash
jupyter nbconvert --to notebook --execute --inplace book/connection-to-regularisation-losses-and-games/two-players/two_players.ipynb
```

## What is not shown

- **The whole game.** The best critic is found one input at a time. That
  the maker's loss against the best critic is, up to a constant, twice the
  Jensen–Shannon divergence between the two distributions (Goodfellow et al.
  2014 [@goodfellow2014generative]) is not in Lean. What it needs is the
  pointwise best critic integrated over the two distributions, and the
  Jensen–Shannon divergence itself: Mathlib has the Kullback–Leibler
  divergence (`klDiv`) and, as far as a search of it found, not this one.
- **That the slope really grows.** The scores are shown to have no finite
  best value where the data separates. That the critic's slope then
  grows is **argued**. A loss with no lowest point says nothing by itself
  about the path gradient descent takes; a proof needs a critic with inputs
  and a statement about its weights along the whole run.
- **Real networks.** The spiral is for the payoff `x × y`. Near a resting
  point of a real game the same turning is present, mixed with other terms:
  Mescheder, Nowozin and Geiger [@mescheder2017numerics] find that the
  linearised game there has eigenvalues with no real part or a large
  imaginary part. The proofs here use that a step is exactly linear in the two
  numbers; near the resting point of a network it is linear only to first
  order, and that step from the linear part to the game is not in Lean.
- **Fixes.** Extragradient, taking turns, two rates and the running averages
  change the factor `1 + learning_rate²`; they are proved for this payoff on
  [The GAN game](../gan-game/README.md), and not on this page. Nothing there
  is shown for a network.

## Check yourself

1. At an input, real data has weight 1 and made data has weight 3. What
   does the best critic predict?
2. With `learning_rate = 0.2`, by what factor is the squared distance
   from rest multiplied in one step? In 25 steps, roughly?
3. At an input real data lands but made data never does. Can training
   settle the critic's score there?

**Answers.** (1) The real share, `1 / (1 + 3) = 0.25`, a part of one, from
`best_critic_predicts_the_real_share`. (2) `1 + 0.04 = 1.04`, a factor without a unit. After 25 steps it
is `1.04 ^ 25`, about 2.7 times, from `players_spiral_outward`. (3) No. By
`no_score_is_best_where_made_data_is_absent` a higher score always has a lower
loss, so the loss keeps asking for a steeper critic.

## Our contributions

The results are classical; the Lean proofs of them were written for this book.

- **New proof in Lean.** Simultaneous gradient steps on the game `x × y` spiral outward, and where no made data lands there is no best critic score; the proofs checked by Lean (`players_spiral_outward`, `no_score_is_best_where_made_data_is_absent`) were written for this book. **proved**.
- **Known.** The generative adversarial network and its best critic (Goodfellow and others, 2014), and the trouble with a critic that separates the data (Arjovsky and Bottou, 2017).
- **Known.** Divergence of simultaneous gradient descent and ascent on a bilinear game.

## Bibliography

- [@goodfellow2014generative]
- [@arjovsky2017principled]
- [@mescheder2017numerics]

Previous: [Symmetry: flat minima and normalisation](../symmetry/README.md) · Next: [Hard choices and temperature](../../connection-to-similarity-and-counting/hard-choices-and-temperature/README.md)
