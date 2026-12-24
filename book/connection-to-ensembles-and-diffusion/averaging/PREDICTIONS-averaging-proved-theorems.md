# Predictions for the theorems of `MovingAverage.lean`, written before the run

Notebook: `averaging.ipynb`, section "Checks of the theorems proved later". This file is not edited
after the run. One seed, CPU.

1. `moving_average_is_a_weighted_sum_of_the_past_weights`. 200 runs with random decay between 0 and
   1, 1 to 500 steps, random normal weights: the step-by-step average and the weighted sum differ by
   at most 1e-9. Control: the shares with every age one step too old (`decay^(steps - step)`) differ
   by more than 0.01 somewhere.
2. `moving_average_shares_add_to_one_minus_decay_to_the_steps`. The average of constant weights 1
   equals `1 - decay^steps` to 1e-12 in the same 200 runs. Expected numbers: 0.395 at decay 0.99
   after 50 steps, 0.259 at decay 0.9999 after 3,000 steps. Control: the claim "the shares add to
   one" is off by more than 0.5 somewhere.
3. `blend_of_two_fits_of_a_product_misses_by_the_product_of_the_gaps`. 10,000 random pairs of fits
   of targets between -3 and 3, shares between -1 and 2: largest gap at most 1e-9. Control: the same
   formula with `share^2` in place of `share * (1 - share)` is off by more than 0.01 somewhere.
4. `blend_of_two_crossed_fits_is_above_the_target`. Among those pairs with a negative product of the
   gaps, at shares strictly between 0 and 1: no blend at or below the target. Control: among pairs
   with a positive product of the gaps, no blend is above the target.
5. Reading "above the target" as "steeper" needs a target of zero or more. For the crossed fits
   (2, -0.5) and (-0.5, 2) of -1, the midpoint is above -1 and smaller in size than 1.

## A picture of the sampler paths (written before the run)

Examples -1 and 1, 200 noise levels from 10 to 0.002, ideal denoiser, seven starts from -3 to 3.
Predictions: the start at 0 stays at 0 within 1e-12; every start above 0 ends within 1e-2 of 1 and every
start below within 1e-2 of -1. An illustration of theorems, not evidence for them.

Result: held. The start at 0 stayed at 0; the others ended between 0.0015 and 0.0041 from their example.
