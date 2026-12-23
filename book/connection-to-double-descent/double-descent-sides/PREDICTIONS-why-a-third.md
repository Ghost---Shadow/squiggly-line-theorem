# Predictions: why the waves put the best left model at a third of the way

Written on 23 Dec 2026, before the run of `why_a_third.ipynb`. Not changed afterwards.

**Question.** The page measured that, for waves at uniform random inputs and clean labels, the best model
below the peak uses about a third of the points, while the Gaussian-features model says half.

**The candidate reason (established: least squares on waves at random points is stable only when the
points are many more than the waves, by about a logarithm; Cohen, Davenport and Leviatan, 2013,
recollected).** Random inputs leave gaps, and a wave shorter than a gap is not held down there. So the
left-out rest of the target is amplified by more than the Gaussian factor `(n - 1) / (n - p - 1)`.

**Setting.** As on the page: target `0.8 sin(1.5 pi x)`, clean labels, n = 20, 40, 80, 300 draws, median
over draws of the mean squared error on 400 test inputs, at each count p from 1 to n - 2. Seed `[23, 13]`.
Numpy on the CPU. "Best share" is the count with the smallest median, over n.

- **W1.** Waves at random inputs: the best share is between 0.25 and 0.40 at every n (a repeat).
- **W2.** Gaussian features whose per-feature energies are those of the waves (same unexplained energy
  after p features): the best share, medians, is between 0.42 and 0.60 at every n. If it were near a
  third, the reason would be the energies and not the inputs.
- **W3.** Waves at evenly spaced inputs: the best share is above 0.6 at every n.
- **W4.** At p = n/2 the amplification of the rest (median error over unexplained energy) of the waves at
  random inputs is more than 3 times that of the Gaussian features, at n = 40 and n = 80.

## A second run: the gaps (written on 23 Dec 2026 after the first run, before the second)

The first run: W1, W3 and W4 failed, W2 held. So the energies are not the reason. Two direct tests of the gaps:

- **W5.** At n = 40 and n = 80, p = n/2, over 300 draws of random inputs, the rank correlation between the
  largest gap between neighbouring inputs (the period closed into a circle) and the test error of the
  waves is above 0.6.
- **W6.** With one random input in each of n equal cells (random, with no gap longer than two cells), the
  best share is above 0.45 at n = 40 and n = 80.
