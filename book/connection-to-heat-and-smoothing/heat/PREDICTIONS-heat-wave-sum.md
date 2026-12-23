# Heat of sums of waves and of many inputs: predictions

Written on 23 Dec 2026, before any run of `heat_wave_sum.ipynb`. The thresholds are not changed afterwards.
One seed. The notebook checks statements that Lean has or is about to have; the predictions are about the
sizes the statements leave open.

- **W1** (worst error of two waves, amplitudes 1 and 1, frequencies 0.5 and 5, tolerance 1). The time at which
  the worst sum over one shift is smallest lies in `[0.085, 0.105]` (the page measured 0.093 on five draws of
  the phases). One value of the formula, about 1.466 at time 0.093, was worked out by hand before the run.
- **W2** (the same waves). The smallest value of the worst sum lies within 0.005 of the measured 1.466.
- **W3** (waves of frequencies 1 and `√2`, not multiples of one frequency, heat time `0.3 / count²`, labels on
  the faded curve's range). The average nearest distance at `count = 64` is under 0.03.
- **W4** (the same waves, heat time fixed at 0.05). At `count = 64` the average nearest distance is within
  0.02 of the average size of the labels.
