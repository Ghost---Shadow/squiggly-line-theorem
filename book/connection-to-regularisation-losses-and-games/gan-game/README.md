# The GAN game: the best critic, and why the players spiral

**Proofs:** [`GanGame.lean`](../two-players/GanGame.lean), [`GanStepRules.lean`](GanStepRules.lean), [`GanLimits.lean`](GanLimits.lean), [`CrossEntropy.lean`](../../fundamentals-the-perceptron-xor-and-no-free-lunch/perceptron/CrossEntropy.lean), [`NetworkSlope.lean`](../../fundamentals-the-perceptron-xor-and-no-free-lunch/the-perceptron/NetworkSlope.lean), [`SignedDistance.lean`](../../connection-to-the-shape-of-a-network/network-slope/SignedDistance.lean).
**Experiments:** [`gan_game.ipynb`](gan_game.ipynb), with its [predictions](PREDICTIONS-gan-game.md), written before the first run, a [follow-up](PREDICTIONS-gan-game-followup.md) for one failed control, and the [predictions for the later theorems](PREDICTIONS-gan-game-proved-theorems.md).
**In the repository:** the longer chapter is [Two players](../two-players/README.md).

> **Why it matters.** The best critic and the circling of the two players can both be worked out for a
> simple game.
>
> **Where it fits.** The full page behind [Two players: the GAN game](../two-players/README.md). [Hard
> choices and
> temperature](../../connection-to-similarity-and-counting/hard-choices-and-temperature/README.md) opens
> the next part.

> A GAN is two players: a maker that makes samples and a critic that scores them.
> At one input the best critic predicts the share of what lands there that is real,
> and where no made data lands there is no best score. When the two players take
> their gradient steps at the same time, they move away from where they should
> rest, in the simplest game; extragradient moves them back in. This page says
> what is proved about that, and what you can do about it.

**How to read this page.** Section 1 states the game and Section 2 works it by hand.
Sections 3 to 5 are about the critic. Section 6 is the spiral. Section 7 is the
slope limit. Sections 8 to 10 prove what three other ways of stepping do:
extragradient, taking turns, and two rates. Section 11 sets the fixes side by side,
Section 12 penalises the critic and Section 13 turns to cross-entropy losses. If you train a GAN or any other two-player objective and want
advice first, read Section 14.

**Prerequisites.** The cross-entropy loss and the sigmoid, as in
[Classification](../../fundamentals-classification/classification/README.md). Slope,
as in [Slope](../../the-squiggly-line-theorem/slope/README.md).

**Markers.** **proved** (a Lean theorem, named), **measured** (the notebook, one
seed), **argued**, **recollected** (from the literature, not checked here),
**open**.

## 1. The game

The **maker** turns noise into samples. The **critic** gives each sample a
**score**: high for real, low for made. The critic is trained to tell them apart,
and the maker is trained to fool it (**recollected** [@goodfellow2014generative]).

The sigmoid turns a score into a prediction between 0 and 1. At one input, say
real data lands there with weight `real_weight` and made data with weight
`made_weight`. The critic's loss there is

```
real_weight × (loss for calling it real) + made_weight × (loss for calling it made)
```

This is `GET_CRITIC_LOSS` in the Lean file. Part of the game, the part where the
maker moves, is then studied on the smallest payoff with two players: the maker
holds a number `x`, the critic holds a number `y`, the payoff is `x × y`, the
maker wants it small and the critic wants it large. The only **resting point**
(where neither wants to move) is `x = y = 0`. The standard name of such a payoff
is a **bilinear game**.

## 2. By hand

**The critic.** Real weight 3 and made weight 1. The real share is
`3 / (3 + 1) = 0.75`, and the best critic predicts 0.75. With weights 2 and 2 it
predicts 0.5. With real weight 1 and made weight 0 the share is 1, and no score
gives a prediction of exactly 1.

**The spiral.** Start at `(1, 0)` with learning rate 0.1. Both players read the
old numbers and step at the same time:

```
new x = x − rate × y        new y = y + rate × x
(1, 0)  →  (1, 0.1)  →  (0.99, 0.2)
squared distance from rest:  1  →  1.01  →  0.9801 + 0.04 = 1.0201
```

Each step multiplies the squared distance by `1.01 = 1 + 0.1²`.

![Schematic drawn with the numbers of this section. Left: three bars for the critic at one input. Real 3 and made 1 gives a best prediction of 0.75; 2 and 2 gives 0.5; real 1 and made 0 has share 1, which no score reaches. Right: the plane of the maker's x and the critic's y. Two arrows go from (1, 0) to (1, 0.1) to (0.99, 0.2), with squared distances 1, 1.01 and 1.0201; the first arrow is at right angles to the line to the resting point.](the-gan-game-by-hand.png)

## 3. A best critic exists where both are present

### Theorem 1. A finite best critic

*In plain words:* where real and made data both land, there is a score that no
other score beats, and its prediction is the real share.

**Rests on 4 theorems of the repository:** `best_critic_predicts_the_real_share`, `critic_loss_is_a_log_loss_with_a_soft_label`, `score_whose_prediction_equals_the_label_is_best`, `log_loss_slope_is_prediction_minus_label`.

```lean
theorem best_critic_exists_where_both_are_present
    {real_weight made_weight : ℝ}
    (real_pos : 0 < real_weight)
    (made_pos : 0 < made_weight) :
    ∃ best_score : ℝ,
      let real_share := real_weight / (real_weight + made_weight)
      let predicts_share := sigmoid best_score = real_share
      let is_best := ∀ score : ℝ,
        let best_loss := GET_CRITIC_LOSS real_weight made_weight best_score
        let loss      := GET_CRITIC_LOSS real_weight made_weight score
        best_loss ≤ loss
      predicts_share ∧ is_best := by
```

*Read aloud:* if both weights are above zero, some score predicts the real share
and has the least loss of all scores.

*Why it is true.* The real share is strictly between 0 and 1, and the sigmoid
takes every value in that range. So some score predicts the share. Theorem 3 says
such a score is best.

![Critic's score against gradient steps, on a log step axis. With weights 3 and 1, 1 and 1, and 1 and 3 the score settles to a level line within about ten steps. The dashed control with made weight 0 keeps rising in a straight line.](a-best-score-exists-where-both-are-present.png)

**Measured**, gradient descent on the score for 200 random weight pairs: after
3000 steps the prediction was within `3e-16` of the real share. Control, made
weight 0: the score was 6.4 after 300 steps and 8.7 after 3000.

> **Key takeaway.** Where the two kinds of data overlap, the critic has somewhere to stop.

### Theorem 2. When the maker has won, the critic cannot tell

*In plain words:* if real and made data land with equal weight, the score zero
(a prediction of one half) is best.

**Rests on 4 theorems of the repository:** `best_critic_predicts_the_real_share`, `critic_loss_is_a_log_loss_with_a_soft_label`, `score_whose_prediction_equals_the_label_is_best`, `log_loss_slope_is_prediction_minus_label`.

```lean
theorem critic_cannot_tell_when_the_maker_has_won
    {weight : ℝ}
    (weight_pos : 0 < weight)
    (score : ℝ) :
    let best_loss := GET_CRITIC_LOSS weight weight 0  -- score zero predicts one half
    let loss      := GET_CRITIC_LOSS weight weight score
    best_loss ≤ loss := by
```

*Read aloud:* with equal weights, no score has a lower loss than zero.

*Why it is true.* Equal weights make the real share one half, and the score zero
predicts one half. Then Theorem 3 applies.

![Loss against score. For real 1 and made 1 the lowest point is at score zero, on the vertical line. For the control, real 1 and made 3, the lowest point is to the left of the line, near -1.1.](the-critic-cannot-tell-when-the-maker-has-won.png)

**Measured** on 100 random equal weights and 4001 scores: none beat score zero.
Control, weights 1 and 3: another score beat zero by 0.52 in loss.

> **Key takeaway.** A critic that has learnt everything it can, against a perfect maker, says one half.

## 4. The critic's loss, one input at a time

### Theorem 3. The best critic predicts the real share

**Rests on 3 theorems of the repository:** `critic_loss_is_a_log_loss_with_a_soft_label`, `score_whose_prediction_equals_the_label_is_best`, `log_loss_slope_is_prediction_minus_label`.

*In plain words:* a score whose prediction equals the real share is a best score.

```lean
theorem best_critic_predicts_the_real_share
    {real_weight made_weight best_score : ℝ}
    (real_pos : 0 < real_weight)
    (made_pos : 0 < made_weight)
    (prediction_matches :
      sigmoid best_score = real_weight / (real_weight + made_weight))
    (score : ℝ) :
    let best_loss := GET_CRITIC_LOSS real_weight made_weight best_score
    let loss      := GET_CRITIC_LOSS real_weight made_weight score
    best_loss ≤ loss := by
```

*Read aloud:* predict the real share, and you cannot do better.

*Why it is true.* By Lemma 8 the critic's loss is a cross-entropy whose label is
the share. The slope of a cross-entropy in the score is prediction minus label. It
is negative before the matching score and positive after it.

![Best prediction found against the real share for 200 weight pairs: the cross-entropy critic lies on the diagonal. The control, an absolute-error critic, jumps to 0 below a share of one half and to 1 above it.](best-critic-predicts-the-real-share.png)

**Measured** by minimising the loss numerically for 200 pairs: the largest gap
from the share was `1.0e-8`. The control, the loss
`real × (1 − prediction) + made × prediction`, missed the share by a median of
0.35: its best critic says only 0 or 1. So the soft answer comes from the
cross-entropy, not from the game.

> **Key takeaway.** The ideal critic reports a ratio of the data, not a yes or no.

### Lemma 8. A cross-entropy with a soft label

**Rests on no other theorem of the repository.**

*In plain words:* the critic's loss is the total weight times one cross-entropy,
with the real share as its label.

```lean
theorem critic_loss_is_a_log_loss_with_a_soft_label
    {real_weight made_weight : ℝ}
    (total_weight_ne_zero : real_weight + made_weight ≠ 0)
    (score : ℝ) :
    let critic_loss := GET_CRITIC_LOSS real_weight made_weight score
    let real_share  := real_weight / (real_weight + made_weight)  -- the share of what lands here that is real
    let total_weight := real_weight + made_weight
    let soft_loss    := total_weight * GET_LOG_LOSS real_share score
    critic_loss = soft_loss := by
```

*Read aloud:* take out the total weight, and what is left is a cross-entropy with
a label between zero and one.

*Why it is true.* A line of algebra.

![Total weight times log loss against the critic's loss, log scales: with the real share as label every dot is on the diagonal; the control with the made share as label is scattered.](critic-loss-is-a-soft-label.png)

The two sides agree to `2e-15`. This is a rearrangement, so the agreement is not
evidence. The control, the made share as the label, missed by a median of 49
per cent.

> **Key takeaway.** Training the critic is fitting a soft label.

## 5. Where made data is absent, no score is best

### Theorem 4. No best score where made data is absent

**Rests on 3 theorems of the repository:** `no_finite_score_is_best_for_label_yes`, `slope_of_log_loss`, `log_loss_slope_is_prediction_minus_label`.

*In plain words:* where only real data lands, a higher score always has a lower loss.

```lean
theorem no_score_is_best_where_made_data_is_absent
    {real_weight : ℝ}
    (real_pos : 0 < real_weight) :
    let loss_without_made := GET_CRITIC_LOSS real_weight 0
    StrictAnti loss_without_made := by
```

*Read aloud:* with no made data, the loss only goes down as the score goes up.

*Why it is true.* The label is one. The prediction is always below one, so the
slope (prediction minus label) is always negative.

![Loss on a log scale against score from -30 to 30. With made weight 0 the loss falls for ever. The dashed control with made weight 0.01 has a lowest point near 4.6 and rises after it.](no-score-is-best-without-made-data.png)

**Measured** on scores from -30 to 30: the loss fell at every step, to `9e-14`.
Control, made weight 0.01: a best score at 4.6, which is `log 100`.

**What this does to the critic's slope** (**argued** for a network, **measured**
for a line). Early in training the made samples are far from the real ones, so
most inputs have only one kind. A critic that keeps raising the score on one side
and lowering it on the other gets steeper. For the linear critic
`weight × input + bias`, real data at +1 and made data at -1:

![Critic's slope against gradient steps, log step axis. With no overlap it climbs in a straight line to 9.9 at 100,000 steps. The dashed control with a tenth overlap levels off at 2.2.](the-critic-slope-grows-where-data-separates.png)

The slope was 2.9 after 100 steps and 9.9 after 100,000, and never fell. The
prediction for the control **failed**: with a tenth of each weight on the other
side, the slope at step 100,000 was 1.096 times that at step 100, over the
threshold of 1.05, because it had not yet levelled off at step 100. In the
follow-up, written before the rerun, the start was step 1000: the control's ratio
was 1.000 and the separated critic's 1.88.

> **Key takeaway.** On separable data the critic never finishes, and its slope grows like the log of the number of steps.

That a critic which is too good leaves the maker nothing to learn from is
**recollected** [@arjovsky2017principled].

## 6. Two players who step together move away

### Theorem 5. The players spiral outward

*In plain words:* after `n` simultaneous steps on `x × y`, the squared distance
from rest has grown by `(1 + rate²)ⁿ`.

**Rests on 1 theorem of the repository:** `one_game_step_moves_outward`.

```lean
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

*Read aloud:* squared distance after, equals `(1 + rate²)` to the number of
steps, times squared distance before.

*Why it is true.* Lemma 7, repeated.

![Left: the path of the two players from (1, 0) at rate 0.1 spirals outward when both step together, and stays on a ring when they take turns. Right: squared distance against steps on a log scale for rates 0.05, 0.1 and 0.3; the lines for together climb straight, through dots marking the formula; the dotted lines for taking turns stay near 1.](the-players-spiral-outward.png)

**Measured** (the exact rule, iterated): at rate 0.1 the squared distance after
300 steps was 19.79, and at rate 0.3 it was `1.7e11`, the formula to `2e-14`.
Control, players taking turns (the critic reads the maker's new number): 0.99 and
0.87.

> **Key takeaway.** A smaller rate slows the spiral. It does not stop it.

### Theorem 6. Every step moves further out

*In plain words:* off the resting point, with any rate but zero, each step
increases the distance.

**Rests on 1 theorem of the repository:** `one_game_step_moves_outward`.

```lean
theorem every_game_step_moves_further_from_rest
    {learning_rate : ℝ}
    (learning_rate_ne_zero : learning_rate ≠ 0)
    {state : PlayerNumbers}
    (away_from_rest : 0 < state.1 ^ 2 + state.2 ^ 2) :
    let stepped         := TAKE_GAME_STEP learning_rate state
    let distance_before := state.1 ^ 2 + state.2 ^ 2
    let distance_after  := stepped.1 ^ 2 + stepped.2 ^ 2
    distance_before < distance_after := by
```

*Read aloud:* no step ever brings the players closer to rest.

*Why it is true.* The factor `1 + rate²` is above one, and the distance it
multiplies is above zero.

![Change of the squared distance at each step, rate 0.3. Together it is always above zero and grows. Taking turns, the control, it swings above and below zero.](every-step-moves-further-from-rest.png)

**Measured** on 1000 random states and rates, negative ones too: every step raised
the distance (smallest rise `4.5e-5`). With rate zero none did, which is true by
construction (the step changes nothing) and is not evidence.

> **Key takeaway.** There is no lucky step: the direction is wrong at every one.

### Lemma 7. One step

*In plain words:* one simultaneous step multiplies the squared distance by `1 + rate²`.

**Rests on no other theorem of the repository.**

```lean
theorem one_game_step_moves_outward
    (learning_rate : ℝ)
    (state : PlayerNumbers) :
    let stepped         := TAKE_GAME_STEP learning_rate state
    let distance_after  := stepped.1 ^ 2 + stepped.2 ^ 2
    let distance_before := state.1 ^ 2 + state.2 ^ 2
    let growth          := 1 + learning_rate ^ 2  -- Pythagoras: each step is at right angles to the direction home
    distance_after = growth * distance_before := by
```

*Read aloud:* one step, factor `1 + rate²`.

*Why it is true.* The step is `rate × (−y, x)`, which is at right angles to
`(x, y)` and `rate` times as long. Pythagoras does the rest.

![Squared distance after one step over before, against the learning rate, for 1000 random states. Simultaneous steps lie on the curve 1 + rate squared. Steps in turn, the control, scatter between about 0.4 and 2.6.](one-step-grows-by-one-plus-rate-squared.png)

**Measured:** the ratio matched `1 + rate²` to `4e-16`. The control missed by a
median of 0.12.

> **Key takeaway.** Each player moves sideways to the way home.

## 7. A slope limit on the critic

The Wasserstein version holds the critic to slope one (**recollected**). Two
theorems say what such a critic can report.

### Theorem 9. A critic of slope one reports at most the distance

**Rests on no other theorem of the repository**, only on Mathlib.

*In plain words:* pair each real sample with a made one. The total gap in the
scores is at most the total distance between the pairs.

```lean
theorem critic_of_slope_one_reports_at_most_the_distance
    {critic : Inputs → ℝ}
    (critic_has_slope_one : LipschitzWith 1 critic)
    (pairs : Finset Pairs)
    (real_samples made_samples : Pairs → Inputs) :
    let total_gap :=
      ∑ i ∈ pairs, (critic (real_samples i) - critic (made_samples i))
    let total_distance :=
      ∑ i ∈ pairs, dist (real_samples i) (made_samples i)
    total_gap ≤ total_distance := by
```

*Read aloud:* a slope-one critic cannot claim the samples are further apart than
they are.

*Why it is true.* For each pair the score gap is at most the distance. Add them up.

![Total gap a fitted linear critic reports against the total distance between pairs, for 200 sets. With slope limit 1 every dot is under the diagonal. With slope limit 3, the control, almost every dot is far above it.](a-slope-one-critic-reports-at-most-the-distance.png)

**Measured**, linear critics fitted by gradient ascent on 200 sets of 50 pairs:
the gap was at most 0.97 times the distance. Control, slope limit 3: above the
distance in 197 sets, up to 2.9 times it. The first number is true by
construction (a linear critic with weights of length one or less cannot exceed the
distance), so only the control is informative.

> **Key takeaway.** With a slope limit, the critic's number means a distance.

### Theorem 10. A distance field is such a critic

**Rests on no other theorem of the repository**, only on Mathlib.

*In plain words:* the distance from a point to the model's line changes by at most
the distance the point moves.

```lean
theorem distance_field_slope_is_at_most_one
    (model : Model Inputs) :
    let field := GET_DISTANCE_FIELD model
    LipschitzWith 1 field := by  -- one unit of field per unit moved
```

*Read aloud:* however squiggly the line, its distance field has slope at most one.

*Why it is true.* A nearest point for one place is a candidate for the next, no
further than the step taken.

![Change of the value against the distance between two points, for 2000 pairs near the line y = sin 3x. The distance to the line is never above the slope-one line. The vertical residual, the control, is often above it.](a-distance-field-has-slope-at-most-one.png)

**Measured:** the distance changed by at most 1.000 times the move. The vertical
residual `|y − sin 3x|` changed by up to 3.1 times the move and broke the bound in
57 per cent of the pairs. The first number is close to certain by construction (a
minimum over a set of points), so the control is the informative one.

> **Key takeaway.** The distance to a line is a safe critic. The vertical error is not.

## 8. Extragradient spirals inward

**Extragradient** takes a trial step, reads the slopes there, and takes the real
step from the old place with those slopes. It costs two gradients a step.

![Three paths in the plane of the two players, rate 0.3, 40 steps from (1, 0). Stepping together spirals out: proved factor per step 1.0900, measured 1.0900. Taking turns stays on a slightly tilted ring: factor on the kept quantity 1.0000, measured 1.0000. Extragradient spirals in: proved 0.9181, measured 0.9181.](three-ways-to-step.png)

### Theorem 11. One extragradient step, and its factor is below one

*In plain words:* one step multiplies the squared distance from rest by
`1 − rate² + rate⁴`, and for a rate between zero and one in size that number is
between zero and one.

**Rests on no other theorem of the repository.**

```lean
theorem extragradient_step_multiplies_the_distance_by_a_factor
    (learning_rate : ℝ)
    (state : PlayerNumbers) :
    let stepped         := TAKE_EXTRAGRADIENT_STEP learning_rate state
    let distance_after  := stepped.1 ^ 2 + stepped.2 ^ 2
    let distance_before := state.1 ^ 2 + state.2 ^ 2
    let factor          := 1 - learning_rate ^ 2 + learning_rate ^ 4
    distance_after = factor * distance_before := by
```

*Read aloud:* squared distance after, is the factor times squared distance before.

```lean
theorem extragradient_factor_is_below_one_for_a_small_rate
    {learning_rate : ℝ}
    (learning_rate_ne_zero : learning_rate ≠ 0)
    (learning_rate_below_one : |learning_rate| < 1) :
    let factor := 1 - learning_rate ^ 2 + learning_rate ^ 4
    0 < factor ∧ factor < 1 := by
```

*Read aloud:* for a rate that is not zero and is below one in size, the factor is
positive and below one.

*Why it is true.* The new numbers are `x(1 − rate²) − rate × y` and
`y(1 − rate²) + rate × x`. Square and add: the cross terms cancel and
`(1 − rate²)² + rate²` is left, which is the factor. It is below one because
`rate⁴ < rate²`.

**Measured** on 1000 random states and rates in `(-1, 1)`: the factor matched to
`6e-16`. Control, the factor without `rate⁴`, missed by a median of 0.069. Rates
in `(1.05, 2)`, outside the theorem, all moved outward (factor at least 1.11).

> **Key takeaway.** Looking one step ahead turns the spiral inward. Repeating the step, the distance goes to zero (**argued** by induction).

## 9. Taking turns stays on a tilted ellipse

When the players **take turns**, the maker steps and the critic then reads the
maker's new number.

### Theorem 12. A quantity that does not change, and what it bounds

*In plain words:* `x² + y² − rate × x × y` is the same after a pair of turns as
before, and it lies between `(1 − |rate| / 2)` and `(1 + |rate| / 2)` times the
squared distance from rest.

**Rests on no other theorem of the repository.**

```lean
theorem alternating_steps_keep_a_tilted_ellipse
    (learning_rate : ℝ)
    (state : PlayerNumbers) :
    let stepped := TAKE_ALTERNATING_STEP learning_rate state
    let kept_after  :=
      stepped.1 ^ 2 + stepped.2 ^ 2 - learning_rate * stepped.1 * stepped.2
    let kept_before :=
      state.1 ^ 2 + state.2 ^ 2 - learning_rate * state.1 * state.2
    kept_after = kept_before := by
```

*Read aloud:* a pair of turns does not change the tilted quantity.

```lean
theorem tilted_ellipse_bounds_the_distance
    (learning_rate : ℝ)
    (state : PlayerNumbers) :
    let kept     := state.1 ^ 2 + state.2 ^ 2 - learning_rate * state.1 * state.2
    let distance := state.1 ^ 2 + state.2 ^ 2
    (1 - |learning_rate| / 2) * distance ≤ kept := by
```

*Read aloud:* the tilted quantity is never much smaller than the squared distance.

```lean
theorem tilted_ellipse_is_bounded_by_the_distance
    (learning_rate : ℝ)
    (state : PlayerNumbers) :
    let kept     := state.1 ^ 2 + state.2 ^ 2 - learning_rate * state.1 * state.2
    let distance := state.1 ^ 2 + state.2 ^ 2
    kept ≤ (1 + |learning_rate| / 2) * distance := by
```

*Read aloud:* and it is never much larger.

*Why it is true.* Put the new numbers into the quantity and expand: everything
added cancels. For both bounds, the size of `x × y` is at most half of
`x² + y²`.

So for a rate below 2 in size the squared distance from rest stays between
`kept / (1 + |rate| / 2)` and `kept / (1 − |rate| / 2)`, where `kept` is the
value of the quantity at the start: the players stay within a fixed distance of
rest, and they stay away from rest, for as many turns as you like. Each of the
three statements is **proved**; putting them together over many turns is one
line of induction that is **argued**, not in Lean. The picture is in Section 8,
middle panel.

**Measured**: over 10,000 steps at rates 0.05, 0.5 and 1.5 the quantity changed
by at most `2e-14`, and the bound held on 1000 random states. Controls: the plain
`x² + y²` changed by at least 2.6 per cent at each rate; the stronger bound with
`rate / 4` was broken by 374 states; at rate 2.2 the squared distance after 200
steps was `2e154`.

> **Key takeaway.** Taking turns, below rate 2, neither blows up nor settles.

## 10. Two rates still spiral

Give the maker rate `m` and the critic rate `c`, still stepping together.

### Theorem 13. A weighted distance grows at every step

*In plain words:* `c × x² + m × y²` is multiplied by `1 + m × c` at every
simultaneous step.

**Rests on no other theorem of the repository.**

```lean
theorem two_rates_still_spiral_outward
    (maker_rate critic_rate : ℝ)
    (state : PlayerNumbers) :
    let stepped := TAKE_GAME_STEP_WITH_TWO_RATES maker_rate critic_rate state
    let weighted_distance_after  :=
      critic_rate * stepped.1 ^ 2 + maker_rate * stepped.2 ^ 2
    let weighted_distance_before :=
      critic_rate * state.1 ^ 2 + maker_rate * state.2 ^ 2
    let growth := 1 + maker_rate * critic_rate
    weighted_distance_after = growth * weighted_distance_before := by
```

*Read aloud:* weighted distance after, is `(1 + maker rate × critic rate)` times
the weighted distance before.

*Why it is true.* Expand the two squares with their weights. The cross terms
cancel, because each is `2 × m × c × x × y` with opposite signs. For two positive
rates the factor is above one and the weighted distance is a distance, so the
players move out on a stretched spiral.

![Left: the path with maker rate 0.05 and critic rate 0.4 spirals outward, much taller than wide. Right: growth since the start on a log scale. The plain x squared plus y squared wobbles; the weighted distance is a straight line through dots at 1.02 to the number of steps.](two-rates-still-spiral.png)

**Measured** on 1000 random states and pairs of rates in `(0, 1)`: the factor
matched to `4e-16`. Control, the unweighted `x² + y²`, missed by a median of 0.18.

> **Key takeaway.** Two time scales change the shape of the spiral. They do not stop it.

## 11. What else changes the spiral

Each row is marked. **proved** rows are Lean theorems, those for optimism, the penalty and the
running averages in Sections 12 and 13; the rest is **measured** on `x × y` or a small game.

| what the players do | squared distance | cost | marker |
|---|---|---|---|
| step together | grows, `1 + rate²` per step | 1 gradient | **proved** (Theorem 5) |
| take turns | stays on a tilted ellipse | 1 gradient | **proved** (Theorem 12) |
| extragradient | shrinks, `1 − rate² + rate⁴` per step | 2 gradients | **proved** (Theorem 11) |
| optimism | shrinks, when `3 × rate² < 1` | 1 gradient, stores the last one | **proved** (Section 12) |
| clip the critic to `[-1, 1]` | bounded, does not settle | 1 gradient | **measured** |

**Optimism** steps with `2 × new slope − old slope`.

![Left: paths at rate 0.1 from (1, 0). Together spirals out; taking turns and clipping stay on a ring; extragradient and optimism spiral in. Right: squared distance against 300 steps on a log scale: together climbs to about 20, taking turns and clipping stay near 1, extragradient and optimism fall together to about 0.05.](what-changes-the-spiral.png)

After 300 steps at rate 0.1 from `(1, 0)`: together 19.79, extragradient 0.0505,
optimism 0.0485. With the critic clipped, over steps 18,000 to 20,000 (start
`(0.5, 0)`) the squared distance stayed between 1.00 and 1.30: the limit stops the
growth and does not bring the players to rest.

**Averaging the iterates** helps only when the orbit is bounded. The average of
1000 steps ended 0.0048 from rest when the players took turns (it swings, up to
about 0.02 near the end). Stepping together it ended 1.45 from rest, further than
the start.

![Distance of the running average from rest against steps, log scale. Taking turns it falls, swinging, to below 0.02. Stepping together it falls at first and then climbs past 1.](averaging-helps-only-a-bounded-orbit.png)

## 12. A penalty on the critic

Two rates alone do not stop the spiral (Theorem 13). In the measurement of the
earlier run, at ratios 1, 10 and 100 (critic rate 0.1), the squared distance in
the circle's own units after 300 steps was 19.79, 1.35 and 1.03.

Now penalise the critic's size: the payoff is `x × y − penalty × y² / 2`. For a
linear critic `y × input`, `y` is the slope, so this is a penalty on the critic's
slope at the input, pulling it to zero. The step is a 2 by 2 matrix with
determinant `1 − c × penalty + m × c`, and the usual test for a 2 by 2 matrix
gives (**argued**):

```
the players converge exactly when   m < penalty   and   c × (2 × penalty − m) < 4
```

For small rates the second condition holds, and the rule is: **the penalty must
be stronger than the maker's rate.** Then a slow maker does help, because it
lets a smaller penalty do.

![Left: squared distance against steps. Rates 0.1 and 0.1 with penalty 0.2 fall; with penalty 0.05 they grow; maker 0.02 and critic 0.1 with penalty 0.05 fall while wobbling. Right: the step factor over maker rate and penalty, blue below 1 above the line penalty = maker's rate, red above 1 below it.](a-penalty-on-the-critic-beats-the-spiral.png)

**Measured:** after 2000 steps at rates 0.1 and 0.1 the squared distance was
`1.7e-9` with penalty 0.2 and `2.1e4` with penalty 0.05. With maker rate 0.02
and penalty 0.05 it was `7e-7` after 5000 steps. The rule agreed with the largest
eigenvalue at all 1599 grid points away from the boundary. On this grid the second
condition holds everywhere, so the grid tests only `m < penalty`.

**Now proved.** The rule is a theorem, both ways. The file is
[`GanLimits.lean`](GanLimits.lean).

```lean
theorem penalised_game_converges_from_every_start_exactly_when_the_penalty_beats_both_rates
    {maker_rate critic_rate : ℝ}
    (maker_rate_pos : 0 < maker_rate)
    (critic_rate_pos : 0 < critic_rate)
    (penalty : ℝ) :
    let step := TAKE_PENALISED_STEP maker_rate critic_rate penalty
    let converges := ∀ start : PlayerNumbers,
      Tendsto (fun step_count => step^[step_count] start) atTop (𝓝 0)
    converges ↔ maker_rate < penalty ∧ critic_rate * (2 * penalty - maker_rate) < 4 := by
```

*Why it is true.* Each player obeys `next = (2 - c p) × current - (1 - c p + m c) × previous`.
Such a sequence goes to zero when both roots of the matching quadratic are below one in size,
and the three conditions of Jury's test say when they are. If a root is not, one complex start
is multiplied by that root at every step.

**Optimism, proved too.** It converges exactly when `3 × rate² < 1`:

```lean
theorem optimistic_steps_converge_from_every_start_exactly_when_three_rate_squared_is_below_one
    {learning_rate : ℝ}
    (rate_ne_zero : learning_rate ≠ 0) :
    let step := TAKE_OPTIMISTIC_STEP learning_rate
    let converges := ∀ start : PlayerNumbers × PlayerNumbers,
      Tendsto (fun step_count => (step^[step_count] start).1) atTop (𝓝 0)
    converges ↔ 3 * learning_rate ^ 2 < 1 := by
```

**Running averages, proved.** Taking turns they tend to rest; stepping together they leave it.

```lean
theorem when_the_players_take_turns_the_running_averages_tend_to_rest
    {learning_rate : ℝ}
    (rate_ne_zero : learning_rate ≠ 0)
    (rate_below_two : |learning_rate| < 2)
    (start : PlayerNumbers) :
    let average := GET_RUNNING_AVERAGE (TAKE_ALTERNATING_STEP learning_rate) start
    Tendsto average atTop (𝓝 0) := by
```

```lean
theorem when_the_players_step_together_the_running_averages_leave_rest
    {learning_rate : ℝ}
    (rate_ne_zero : learning_rate ≠ 0)
    {start : PlayerNumbers}
    (start_is_not_rest : 0 < start.1 ^ 2 + start.2 ^ 2) :
    let average := GET_RUNNING_AVERAGE (TAKE_GAME_STEP learning_rate) start
    Tendsto (fun n => (average n).1 ^ 2 + (average n).2 ^ 2) atTop atTop := by
```

*Why it is true.* The sum of one player's numbers is the distance the other has moved, over the
rate. Taking turns that distance stays bounded. Stepping together it grows geometrically.

## 13. The same turning with cross-entropy losses

One made point sits at `x`, the real data sits at 0, the critic's score is
`y × input`, and each player has its cross-entropy loss. Near rest the two
slopes are `x / 2` and `−y / 2`, so the step is the one of Section 6 at half the
strength: a factor `1 + rate² / 4` (**proved** below for the linear part). A penalty on `y` converges when
it is above `rate / 4` (**proved** below for small rates, from starts near rest).

![Squared distance against steps from (0.01, 0), rate 0.1. With no penalty it grows along the formula and then levels near 0.2; with penalty 0.01 it grows more slowly; with penalty 0.2 it falls.](a-cross-entropy-game-spirals-too.png)

**Measured:** the excess growth per step was 0.0024987 against `rate² / 4 =
0.0025`. With penalty 0.2 the squared distance fell to `2e-31` of its start in 4000 steps;
with penalty 0.01 it grew 300 times. Far from rest the unpenalised growth slows,
since the sigmoid saturates.

**At rest, now proved.** The step has there the derivative of the penalised game at half the
rate, and with a penalty above `rate / 4` the real game, started near rest, goes to rest.

```lean
theorem the_cross_entropy_game_has_at_rest_the_derivative_of_the_penalised_game_at_half_the_rate
    (learning_rate penalty : ℝ) :
    ∃ derivative : PlayerNumbers →L[ℝ] PlayerNumbers,
      HasFDerivAt (TAKE_CROSS_ENTROPY_GAME_STEP learning_rate penalty) derivative 0
        ∧ ∀ change : PlayerNumbers,
          derivative change
            = (change.1 + learning_rate / 2 * change.2,
              change.2 - learning_rate * (change.1 / 2 + penalty * change.2)) := by
```

```lean
theorem a_cross_entropy_game_with_a_penalty_above_a_quarter_of_the_rate_comes_to_rest_from_nearby
    {learning_rate penalty : ℝ}
    (rate_pos : 0 < learning_rate)
    (penalty_above : learning_rate / 4 < penalty)
    (rate_small : learning_rate / 2 * (4 * penalty - learning_rate / 2) < 4) :
    ∀ᶠ start in 𝓝 (0 : PlayerNumbers),
      Tendsto (fun step_count =>
        (TAKE_CROSS_ENTROPY_GAME_STEP learning_rate penalty)^[step_count] start)
        atTop (𝓝 0) := by
```

*Why it is true.* The linear part converges by the theorem of Section 12, so some power of it
shrinks every vector, and near rest the game is its linear part up to a smaller term. Without a
penalty the linear part grows by `1 + rate² / 4`
(`without_a_penalty_the_linearised_cross_entropy_game_moves_outward`). How near the start must
be is not said.

## 14. What to do with it

For anyone training two players against each other. Every result about the spiral
is for a game of two numbers. Treat it as a first test of a method, not a promise
about a network.

- **Do not expect a smaller rate to stop oscillation.** It only slows it, when both step together (**proved** for `x × y`).
- **Read growing oscillation in the losses as rotation first.** Check whether both players are updated from the old parameters (**argued**).
- **Take turns instead of stepping together.** Cheap. Below rate 2 the players stay at a bounded distance, and they do not settle: the distance also stays above a fixed positive number (each bound **proved**, Section 9; the induction over turns **argued**).
- **If you need it to settle, use extragradient** at a rate below one (**proved**, Section 8; two gradients a step). Optimism costs one gradient and the memory of the last, and settles when `3 × rate² < 1` (**proved**, Section 12).
- **Penalise the critic's slope, and keep the penalty above the maker's rate** (**proved** for one point against one point, Section 12; for the cross-entropy toy the bound is `rate / 4`, **proved** near rest, Section 13).
- **Lower the maker's rate only together with a penalty.** Two rates alone still spiral in this game (**proved**, Section 10). That a penalty then helps is **argued** and **measured** (Section 12).
- **Do not count on clipping alone.** A limit on the critic bounds the game and does not settle it (**measured**).
- **Average the weights only when the raw path is bounded.** Averaging a growing spiral does not save it (**measured**).
- **Do not train the critic to convergence on separable data.** There is no best score (**proved**), and in a linear critic the slope keeps growing (**measured**).
- **If you want the critic's number to mean a distance, hold its slope to one** (**proved**).

## How this meets the squiggly line

Through **slope** and through **travel**. The theorem of this book says nearness
is bought with slope. A critic on separable data asks for slope without end,
since no score is best. The Wasserstein critic is the same player with its slope
capped, and a capped function can report only a distance.

In most other pages, training travels to a fit and the travel is finite. In this
game the resting point is where you want to be, and simultaneous steps travel
away from it. A game is not a descent.

## What is not shown

- **The whole game.** The best critic is found one input at a time. That the maker's loss against the best critic is a distance between the two distributions (the Jensen–Shannon divergence) is **recollected** and not in Lean.
- **That a network's slope grows.** The scores are shown to have no finite best value where the data separates. The growth of the slope is **measured** for a linear critic and **argued** for a network.
- **Real GANs.** The spiral theorems are for the payoff `x × y`. Section 13 measures one point against one point. That turning is present near a resting point of a large game, mixed with other terms, is **recollected**.
- **The fixes.** Extragradient, turns, two rates, the penalty, optimism, the running averages
  and the cross-entropy game near rest are proved, for one point against one point only. These
  are still not in Lean:
  - that the weight of a linear critic on separated data goes to infinity (**measured**);
  - that the cross-entropy game without a penalty moves outward, beyond its linear part
    (**argued**, **measured**);
  - clipping (**measured**).
- **Noise.** All steps here use the exact slope. Minibatch noise, Adam and momentum were not studied (**open**).
- **Which penalty.** The penalty here pulls a linear critic's slope to zero. The penalties that pull the slope to one, and spectral normalisation, were not measured (**open**).

## Run it yourself

[`gan_game.ipynb`](gan_game.ipynb) runs on a CPU in under two minutes, one seed.
42 of its 43 checks passed. The failed one is the first control for the growing
slope, reported in Section 5. Three of the passes are true by construction and are
not evidence: the rearrangement of Lemma 8, the rate-zero control of Theorem 6 and
the slope-limit-one pass of Theorem 9. From the repository root:

```bash
jupyter nbconvert --to notebook --execute --inplace book/connection-to-regularisation-losses-and-games/gan-game/gan_game.ipynb
```

## Check yourself

1. At an input, real data has weight 1 and made data weight 3. What does the best critic predict?
2. Both players step together at rate 0.2 on `x × y`. By what factor does the squared distance grow in one step, and roughly in 25?
3. Real data lands at an input and made data never does. Can training settle the critic's score there?
4. On the penalised game, the maker's rate is 0.05 and the penalty 0.02, the critic's rate 0.1. Do the players converge? What single change makes them?
5. Extragradient at rate 0.5: what factor per step?
6. Players take turns at rate 1 from `(1, 0)`. Can they end up 10 away from rest?
7. Maker rate 0.001, critic rate 0.1, stepping together, no penalty. Does the spiral stop?

**Answers.** (1) The real share, `1 / (1 + 3) = 0.25` (Theorem 3). (2) `1.04`,
and `1.04²⁵` is about 2.7 (Theorem 5). (3) No. A higher score always has a lower
loss (Theorem 4). (4) No, the maker's rate is above the penalty (Section 12). Lower the maker's
rate below 0.02, for example to 0.01: then `0.1 × (0.04 − 0.01)` is far below 4
(**proved**, Section 12).

(5) `1 − 0.25 + 0.0625 = 0.8125` (Theorem 11). (6) No. The kept quantity is 1, and
it is at least half the squared distance, so the squared distance is at most 2
(Theorem 12, repeated). (7) No. The weighted distance still grows by `1.0001` a
step (Theorem 13).

## Key takeaways

- **Theorem 1.** Where both kinds of data are present, a best critic exists and predicts the real share.
- **Theorem 2.** Against a maker that has won, the best critic says one half.
- **Theorem 3.** Predict the real share and you cannot do better.
- **Theorem 4.** Where made data is absent there is no best score.
- **Theorems 5 and 6, Lemma 7.** Two players stepping together on `x × y` move out by `1 + rate²` at every step.
- **Lemma 8.** The critic's loss is a cross-entropy with a soft label.
- **Theorems 9 and 10.** A slope-one critic reports at most a distance, and a distance field is such a critic.
- **Theorem 11.** Extragradient multiplies the squared distance by a factor below one.
- **Theorem 12.** Taking turns keeps a tilted ellipse.
- **Theorem 13.** Two rates still spiral outward.
- **Sections 12 and 13.** The penalised game converges exactly when `m < penalty` and `c (2 × penalty − m) < 4`; optimism when `3 × rate² < 1`; running averages reach rest only when the players take turns; the cross-entropy game settles near rest under a penalty above `rate / 4`.
- **Measured, not proved.** Clipping only bounds; a linear critic on separated data keeps growing.

## Our contributions

The behaviour of this game is well studied; the Lean proofs of the step rules were written for this book.

- **New proof in Lean.** The penalised game converges exactly when the penalty is above the maker's rate and `c × (2 × penalty − m) < 4`, and optimism exactly when `3 × rate² < 1`; the proofs checked by Lean (`penalised_game_converges_from_every_start_exactly_when_the_penalty_beats_both_rates`, `optimistic_steps_converge_from_every_start_exactly_when_three_rate_squared_is_below_one`) were written for this book. **proved**.
- **New proof in Lean.** Taking turns on the game `x × y` keeps a tilted ellipse, and two different learning rates still spiral outward; the proofs checked by Lean (`alternating_steps_keep_a_tilted_ellipse`, `two_rates_still_spiral_outward`) were written for this book. **proved**.
- **Known.** The best critic of a generative adversarial network (Goodfellow and others, 2014 [@goodfellow2014generative]), and no best score where the data separates (Arjovsky and Bottou, 2017 [@arjovsky2017principled]).
- **Known.** Simultaneous, alternating and extragradient steps on a bilinear game (extragradient is due to Korpelevich, 1976 [@korpelevich1976extragradient]), optimism, and a penalty on the critic's slope.
- **Known.** A critic of slope one reports at most the distance between two points: the idea behind the Wasserstein critic.

## Bibliography

- [@goodfellow2014generative]
- [@arjovsky2017principled]
- [@korpelevich1976extragradient]
