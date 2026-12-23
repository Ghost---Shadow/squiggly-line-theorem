# Noise while training against smoothing after training: predictions

Written on 23 Dec 2026, before any run of `heat_noise_seeds.ipynb`. The thresholds are not changed afterwards.

Target `sin(2x) + 0.5 sin(5x)` on `[-π, π]`, 30 training points, label noise 0.1, input noise spread 0.2.
The score is the average squared error against the clean target on 2,000 test inputs that are shaken by the
input noise. Three models: (a) the plain fit, (b) the plain fit, then averaged over the input noise,
(c) the fit to noisy inputs. Two designs of the training inputs: drawn at random, and evenly spaced.

The stand-ins: a least-squares fit that is linear in the waves of frequencies 1 to 15 (20 seeds), and a
trained network of two tanh layers of 64 (10 seeds), which is the case the page had not run.

- **S1** (linear, random inputs): (c) below (b) below (a) in at least 18 of 20 seeds.
- **S2** (linear, evenly spaced): the median over the seeds of the error of (b) over the error of (c) lies
  in `[0.9, 1.1]`.
- **S3** (network, random inputs): (c) below (b) in at least 8 of 10 seeds.
- **S4** (network, evenly spaced): (c) below (b) in at least 8 of 10 seeds.
- **S5** (network, both designs): (b) below (a) in at least 16 of the 20 runs.
