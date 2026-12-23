# Predictions for `counting_six_fingers.ipynb`, written before the first run

Written 23 Dec 2026, before any code of the notebook was run. This file is not edited after the
first run. One seed for every run. "Denoiser" is the ideal denoiser of `DENOISE_IDEALLY`,
written again in numpy. A check passes only if both the claim holds and the control fails as
stated.

## Checks, one for each theorem of the page

| check | theorem | number computed | passes if | control, which must fail |
|---|---|---|---|---|
| C1 | `ideal_denoiser_blends_two_equally_far_examples` | largest distance from the output to the midpoint, 1000 random equidistant cases, dimension 2 to 16, noise 0.1 to 10 | below 1e-8 | input moved a tenth of the way to one example: largest distance above 0.01 |
| C2 | `equal_scores_give_the_point_half_way` | largest distance from attention with two equal scores to the midpoint, 1000 cases | below 1e-9 | scores that differ by 1: every distance above 0.1 times the distance between the two values |
| C3 | `ideal_denoiser_at_low_noise_returns_the_nearest_example` | miss divided by the bound, 1000 random cases, 10 examples, noise 0.05 to 1 | never above 1 + 1e-9 | margin claimed four times the true lead: bound broken in at least one case |
| C4 | `ideal_denoiser_is_the_best_guess` | weighted spread about the output minus weighted spread about a random other point, 1000 cases | never above 1e-9 | scored with equal weights instead of the shares: the plain mean beats the output in at least 99% of cases |
| C5 | `ideal_denoiser_stays_inside_the_examples` | how far the output sticks out past the examples along 200 random directions, 1000 cases | never above 1e-9 | the output pushed to 3 times its distance from the plain mean: outside in at least 10% of cases |
| C6 | `between_two_counts_there_is_a_half` | smallest gap between a read-out and 5.5 on a grid of 100,001 points, 1000 random continuous read-outs from 5 to 6 | every gap below 0.005 | a read-out that jumps from 5 to 6: gap at least 0.49 |
| C7 | `sharp_count_costs_slope` | largest slope times distance, 1000 random smooth read-outs saying 5 and 6 at distances 0.01 to 1 | never below 1 - 1e-6 | read-outs saying 5 and 5.5: at least one below 1 |
| C8 | `convolution_stack_reads_only_its_window` | change of the output when entries outside the window are changed, 4 layers of width 3, 1000 cases | exactly 0 | change inside the window: output changes in at least 99% of cases |

## Hypotheses (claims the page argues or recollects)

- **H1, the exact ideal denoiser used as a sampler keeps whole counts.** Pictures of 12 slots, 5 or 6
  of them lit; 200 training pictures, 90% with five. Sample 2000 times with the deterministic
  sampler. Holds if at least 95% of samples read a whole count with no half-lit slot, and the share
  of sixes is within 0.03 of the share in the training set.
- **H2, a smoothed denoiser gives half counts.** Counts on a line: five (nine copies out of ten) and
  six, and also five and six with equal copies. The denoiser is averaged over its input with a
  Gaussian of width `smoothing`. With equal copies: at smoothing 1.0 at least 50% of samples end
  within 0.25 of 5.5; at smoothing 0.2 at most 5%; at smoothing 0 at most 1%.
- **H3, a small trained network.** Pictures of 16 slots, 2000 training pictures, 90% with five lit
  slots and 10% with six; an MLP denoiser; 4000 samples each. The count of a sample is the number of
  slots above 0.5; a sample is blurry if any slot is between 0.25 and 0.75.
  - **H3a** at least 1% of samples read a count that is in no training picture (not 5 and not 6).
  - **H3b** the share of samples reading 6 is below 0.08 (the share in the data is 0.10).
  - **H3c** a network given the count as input, asked for 6, reads 6 in at least 80% of samples, and
    at least 5 times as often as the network without the count.
  - **H3d** trained with half the pictures six, the network without the count reads 6 in at least
    35% of samples.

If H1 to H3 fail, the page reports them as failed with the numbers.
