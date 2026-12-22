# Prediction for the weight-decay cap, written before the run (23 Dec 2026)

Theorem: `weight_decay_caps_the_travel_one_pattern_can_cause`. Notebook: `double_descent_travel_peak.ipynb`.

A random 20 x 30 matrix whose weakest pattern is given strength `s` (41 values from 1e-8 to 1e2), a residual
of size 1 along that pattern, decays `lambda` = 1e-4, 1e-2, 1. The travel is the length of the weights
solving the penalised least squares; without decay, the nearest fit.

- With decay: travel <= 1 / (2 sqrt(lambda)) (slack 1e-6 relative) at every s, and at s = lambda equal to it
  within 1e-6 relative.
- Control, no decay: at s = 1e-8 the travel is above every one of the three caps, at least 10 times the largest.
- One seed, CPU.
