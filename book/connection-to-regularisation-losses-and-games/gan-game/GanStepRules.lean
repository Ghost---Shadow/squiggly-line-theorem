/-
Three other ways to take the steps of the game `x * y`, for the page on the
GAN game.

In plain English. The game has payoff `x * y`: the maker moves `x` to lower
it, the critic moves `y` to raise it. Simultaneous steps of size
`learning_rate` multiply the squared distance from the resting point by
`1 + learning_rate²` (`one_game_step_moves_outward`): the players spiral out.

* **Extragradient.** Take a trial step, read the gradients there, and take
  the real step from the old point with those gradients. The squared distance
  is multiplied by `1 - learning_rate² + learning_rate⁴`, which is below one
  for a rate between zero and one in size. The players spiral in.
* **Alternating steps.** The maker steps, then the critic steps using the
  maker's new number. The quantity `x² + y² - learning_rate * x * y` does not
  change, and it lies between `(1 - |learning_rate| / 2) * (x² + y²)` and
  `(1 + |learning_rate| / 2) * (x² + y²)`. So for a rate below two in size
  the squared distance from the resting point stays between two fixed
  positive numbers: the players stay on a tilted ellipse, and neither spiral
  out nor come to rest.
* **Two rates.** With rate `maker_rate` for the maker and `critic_rate` for
  the critic, both positive, the weighted distance
  `critic_rate * x² + maker_rate * y²` is multiplied by
  `1 + maker_rate * critic_rate` at every step. The product of two positive
  rates is positive, so the factor is above one: two time scales change the
  shape of the spiral and do not stop it. (The identity itself holds for any
  two rates.)

Definitions: `TAKE_EXTRAGRADIENT_STEP`, `TAKE_ALTERNATING_STEP`,
`TAKE_GAME_STEP_WITH_TWO_RATES`.

Theorems:
* `extragradient_step_multiplies_the_distance_by_a_factor`
* `extragradient_factor_is_below_one_for_a_small_rate`
* `alternating_steps_keep_a_tilted_ellipse`
* `tilted_ellipse_bounds_the_distance`
* `tilted_ellipse_is_bounded_by_the_distance`
* `two_rates_still_spiral_outward`
-/
import «connection-to-regularisation-losses-and-games».«two-players».GanGame

namespace SquigglyLine

/-- One extragradient step of the game with payoff `x * y`: a trial step, then
the real step from the old point with the gradients read at the trial point.
Python: `trial = TAKE_GAME_STEP(rate, state);
(x - rate * trial.y, y + rate * trial.x)`. -/
def TAKE_EXTRAGRADIENT_STEP
    (learning_rate : ℝ)
    (state : PlayerNumbers) : PlayerNumbers :=
  let trial := TAKE_GAME_STEP learning_rate state
  (state.1 - learning_rate * trial.2, state.2 + learning_rate * trial.1)

/-- **Extragradient multiplies the distance by a fixed factor.** One step
multiplies the squared distance from the resting point by
`1 - learning_rate² + learning_rate⁴`. -/
theorem extragradient_step_multiplies_the_distance_by_a_factor
    (learning_rate : ℝ)
    (state : PlayerNumbers) :
    let stepped         := TAKE_EXTRAGRADIENT_STEP learning_rate state
    let distance_after  := stepped.1 ^ 2 + stepped.2 ^ 2
    let distance_before := state.1 ^ 2 + state.2 ^ 2
    let factor          := 1 - learning_rate ^ 2 + learning_rate ^ 4
    distance_after = factor * distance_before := by
  intro stepped distance_after distance_before factor
  show (TAKE_EXTRAGRADIENT_STEP learning_rate state).1 ^ 2
      + (TAKE_EXTRAGRADIENT_STEP learning_rate state).2 ^ 2
    = (1 - learning_rate ^ 2 + learning_rate ^ 4) * (state.1 ^ 2 + state.2 ^ 2)
  simp only [TAKE_EXTRAGRADIENT_STEP, TAKE_GAME_STEP]
  ring

/-- **For a rate between zero and one in size, extragradient moves inward.**
The factor of the step before is positive and below one. -/
theorem extragradient_factor_is_below_one_for_a_small_rate
    {learning_rate : ℝ}
    (learning_rate_ne_zero : learning_rate ≠ 0)
    (learning_rate_below_one : |learning_rate| < 1) :
    let factor := 1 - learning_rate ^ 2 + learning_rate ^ 4
    0 < factor ∧ factor < 1 := by
  intro factor
  show 0 < 1 - learning_rate ^ 2 + learning_rate ^ 4
    ∧ 1 - learning_rate ^ 2 + learning_rate ^ 4 < 1
  have square_pos : 0 < learning_rate ^ 2 := by positivity
  have square_below_one : learning_rate ^ 2 < 1 := by
    have := sq_lt_one_iff_abs_lt_one learning_rate
    exact this.mpr learning_rate_below_one
  constructor <;> nlinarith [sq_nonneg (learning_rate ^ 2 - 1 / 2)]

/-- One pair of alternating steps: the maker steps, then the critic steps
using the maker's new number.
Python: `new_x = x - rate * y; (new_x, y + rate * new_x)`. -/
def TAKE_ALTERNATING_STEP
    (learning_rate : ℝ)
    (state : PlayerNumbers) : PlayerNumbers :=
  let new_maker := state.1 - learning_rate * state.2
  (new_maker, state.2 + learning_rate * new_maker)

/-- **Alternating steps keep a tilted ellipse.** The quantity
`x² + y² - learning_rate * x * y` is the same after the pair of steps as
before. -/
theorem alternating_steps_keep_a_tilted_ellipse
    (learning_rate : ℝ)
    (state : PlayerNumbers) :
    let stepped := TAKE_ALTERNATING_STEP learning_rate state
    let kept_after  :=
      stepped.1 ^ 2 + stepped.2 ^ 2 - learning_rate * stepped.1 * stepped.2
    let kept_before :=
      state.1 ^ 2 + state.2 ^ 2 - learning_rate * state.1 * state.2
    kept_after = kept_before := by
  intro stepped kept_after kept_before
  show (TAKE_ALTERNATING_STEP learning_rate state).1 ^ 2
      + (TAKE_ALTERNATING_STEP learning_rate state).2 ^ 2
      - learning_rate * (TAKE_ALTERNATING_STEP learning_rate state).1
        * (TAKE_ALTERNATING_STEP learning_rate state).2
    = state.1 ^ 2 + state.2 ^ 2 - learning_rate * state.1 * state.2
  simp only [TAKE_ALTERNATING_STEP]
  ring

/-- **The tilted ellipse bounds the distance.** The kept quantity is at least
`(1 - |learning_rate| / 2)` times the squared distance from the resting
point. For a rate below two in size that factor is positive, so players on a
fixed ellipse stay at a bounded distance. -/
theorem tilted_ellipse_bounds_the_distance
    (learning_rate : ℝ)
    (state : PlayerNumbers) :
    let kept     := state.1 ^ 2 + state.2 ^ 2 - learning_rate * state.1 * state.2
    let distance := state.1 ^ 2 + state.2 ^ 2
    (1 - |learning_rate| / 2) * distance ≤ kept := by
  intro kept distance
  show (1 - |learning_rate| / 2) * (state.1 ^ 2 + state.2 ^ 2)
    ≤ state.1 ^ 2 + state.2 ^ 2 - learning_rate * state.1 * state.2
  have product_bound : |state.1 * state.2| ≤ (state.1 ^ 2 + state.2 ^ 2) / 2 := by
    rw [abs_le]
    constructor <;> nlinarith [sq_nonneg (state.1 - state.2),
      sq_nonneg (state.1 + state.2)]
  have cross_term :
      learning_rate * state.1 * state.2
        ≤ |learning_rate| * ((state.1 ^ 2 + state.2 ^ 2) / 2) := by
    calc learning_rate * state.1 * state.2
        ≤ |learning_rate * (state.1 * state.2)| := by
          rw [mul_assoc]
          exact le_abs_self _
      _ = |learning_rate| * |state.1 * state.2| := abs_mul _ _
      _ ≤ |learning_rate| * ((state.1 ^ 2 + state.2 ^ 2) / 2) :=
          mul_le_mul_of_nonneg_left product_bound (abs_nonneg _)
  linarith

/-- **The tilted ellipse is bounded by the distance.** The kept quantity is at
most `(1 + |learning_rate| / 2)` times the squared distance from the resting
point. With the bound before: players that start away from rest stay away
from it. -/
theorem tilted_ellipse_is_bounded_by_the_distance
    (learning_rate : ℝ)
    (state : PlayerNumbers) :
    let kept     := state.1 ^ 2 + state.2 ^ 2 - learning_rate * state.1 * state.2
    let distance := state.1 ^ 2 + state.2 ^ 2
    kept ≤ (1 + |learning_rate| / 2) * distance := by
  intro kept distance
  show state.1 ^ 2 + state.2 ^ 2 - learning_rate * state.1 * state.2
    ≤ (1 + |learning_rate| / 2) * (state.1 ^ 2 + state.2 ^ 2)
  have product_bound : |state.1 * state.2| ≤ (state.1 ^ 2 + state.2 ^ 2) / 2 := by
    rw [abs_le]
    constructor <;> nlinarith [sq_nonneg (state.1 - state.2),
      sq_nonneg (state.1 + state.2)]
  have cross_term :
      -(learning_rate * state.1 * state.2)
        ≤ |learning_rate| * ((state.1 ^ 2 + state.2 ^ 2) / 2) := by
    calc -(learning_rate * state.1 * state.2)
        ≤ |learning_rate * (state.1 * state.2)| := by
          rw [mul_assoc]
          exact neg_le_abs _
      _ = |learning_rate| * |state.1 * state.2| := abs_mul _ _
      _ ≤ |learning_rate| * ((state.1 ^ 2 + state.2 ^ 2) / 2) :=
          mul_le_mul_of_nonneg_left product_bound (abs_nonneg _)
  linarith

/-- One simultaneous step with a rate of its own for each player.
Python: `(x - maker_rate * y, y + critic_rate * x)`. -/
def TAKE_GAME_STEP_WITH_TWO_RATES
    (maker_rate critic_rate : ℝ)
    (state : PlayerNumbers) : PlayerNumbers :=
  (state.1 - maker_rate * state.2, state.2 + critic_rate * state.1)

/-- **Two rates still spiral outward.** With a rate for each player, the
weighted squared distance `critic_rate * x² + maker_rate * y²` is multiplied
by `1 + maker_rate * critic_rate` at every simultaneous step. For two positive
rates that is above one. -/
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
  intro stepped weighted_distance_after weighted_distance_before growth
  show critic_rate
        * (TAKE_GAME_STEP_WITH_TWO_RATES maker_rate critic_rate state).1 ^ 2
      + maker_rate
        * (TAKE_GAME_STEP_WITH_TWO_RATES maker_rate critic_rate state).2 ^ 2
    = (1 + maker_rate * critic_rate)
      * (critic_rate * state.1 ^ 2 + maker_rate * state.2 ^ 2)
  simp only [TAKE_GAME_STEP_WITH_TWO_RATES]
  ring

end SquigglyLine
