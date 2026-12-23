# Predictions for the halving theorems

Written before the run of the new section of `fourier_lift.ipynb`. Not edited after it.
The theorems are in [`HalvingTime.lean`](HalvingTime.lean). The halving step is the first step
`t` at which the share of error left is at most a half.

Measured two ways: (a) by gradient descent on the Fourier series lift of check 1 (64 even
inputs, sizes `1/k`, `k = 1 .. 15`, learning rate 0.9 over the largest strength), for the cosine
and the sine of each `k`; (b) by multiplying by `1 - rate` until the share is at most a half, for
200 rates spread evenly on a log scale from `1e-4` to 1. One seed; (b) has no randomness.

13. `halving_the_error_takes_at_least_one_over_twice_the_rate`. In (a) and (b) every halving
    step is at least `1 / (2 rate)`. Control, the wrong claim "at least `1 / rate`": broken at
    some rate.
14. `log_two_over_the_rate_steps_halve_the_error`. In (a) and (b) every halving step is at most
    `ceil(log 2 / rate)`. Control, the wrong claim "`log 2 / (2 rate)` steps (rounded up) are
    enough": broken at some rate.

Also printed, a consequence of the two bounds: for rates at most 0.1 in (b), the halving step of
`rate / 10` over that of `rate` lies between `10 / (2 log 2) = 7.2` and `20 log 2 = 13.9`.
