# Predictions for the finishing pass, written before the run (23 Dec 2026)

Notebook: `double_descent_travel_peak.ipynb`. Unless said otherwise: 20 training points uniform on
[-1, 1], target `0.8 sin(1.5 pi x)`, label noise 0.2, one seed, 300 data sets, medians, CPU.
The fit is the nearest fit (`lstsq`, minimum norm).

## Theorems that had no measured figure

- **T11, strong patterns first.** Real gradient descent on a 20 x 30 matrix with `lr * s_max = 1`:
  at every step 0..200 the measured share of error left is no larger for a stronger pattern
  (slack 1e-10). Control: with `lr * s_max = 1.9` the ordering is broken at some step.
- **T12 and its two companions, early stopping against the matching weight decay** (`r = lr * s`,
  `t` steps, `lambda = 1/(lr t)`). Shares measured by running gradient descent and solving the
  penalised least squares. For every pattern and t = 1..200: stopped share <= decay share;
  decay share - stopped share <= 1/2; learned by stopping <= 2 x learned by decay (slack 1e-9).
  Controls: at `r = 1.9`, t = 1, all three inequalities but the first fail (gap above 1/2, learned
  share above twice the decay's). At even t they may hold; only t = 1 is the control.

## Claims the page argues or recollects

1. **Travel is slope (1/k waves).** `sum w^2` without the constant equals `(1/pi^2) * integral f'^2`
   to relative 1e-6 for 100 random weight vectors. Control: the flat waves differ by more than 50%.
2. **The 1/k fit is nearly straight lines, around the circle.** With 513 parameters, median over
   100 data sets of `max |fit - periodic linear interpolation|` < 0.05, and the fit is closer to the
   periodic interpolation than to the ordinary one (held flat beyond the end points).
3. **Exercise.** eps = 0.01: strengths within 1% of eps^2/2 and 2, travels within 1% of sqrt(2)/eps
   and 1/sqrt(2).
4. **Squared travel is the sum of r_i^2 / s_i** (relative 1e-6), and the change of the output at a
   new input is the sum over patterns of `overlap_i * r_i / s_i` (relative 1e-6). Control: without
   dividing by s_i the change is off by more than 50% in the median.
5. **Noise spreads over patterns.** Inputs fixed, 4000 noise draws: the mean squared travel is within
   10% of `clean travel^2 + sigma^2 * sum 1/s_i`, for 9 and 33 parameters. Control: replacing
   `sum 1/s_i` by `n / mean(s_i)` misses by more than 10%.
6. **Noise on an unreachable pattern.** 9 parameters: adding label noise orthogonal to the columns
   changes the fitted weights by less than 1e-8. Control: the same size of noise inside the column
   space changes them by more than 1e-3.
7. **Weight decay caps the price.** For 10,000 random (r, s, lambda) the penalised travel
   `r sqrt(s)/(s + lambda)` is at most `r / (2 sqrt(lambda))`, with equality at `s = lambda`.
   Control: `r / (4 sqrt(lambda))` is violated.
8. **Sample-wise double descent.** 41 parameters (flat waves), n from 5 to 80: the median test error
   is largest at n in 37..45 and there at least 10 times its value at n = 20.
9. **Other features, same shapes.** Random ReLU features `max(0, a x + b)` and Legendre polynomials:
   the median test error and the median travel are both largest at 19, 20 or 21 features (stated for
   each family and each quantity separately). Control: the median weakest strength is lowest at 20
   (Theorem 1; a failure here means the code is wrong).
10. **Long travel and wild curve.** At 21 parameters (flat waves) the rank correlation over data sets
    between the travel and `max |fit|` on [-1, 1] is above 0.8.
11. **The floor 0.04 of the noiseless 1/k waves is not the family's.** The same 513 parameters fitted
    to 2000 noiseless points give a test error below 0.004.
