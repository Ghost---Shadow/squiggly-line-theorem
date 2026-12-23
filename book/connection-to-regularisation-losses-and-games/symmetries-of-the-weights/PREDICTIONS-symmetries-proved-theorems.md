# Predictions for the newly proved theorems

Written before the run of the section "Newly proved theorems" of
`symmetries_of_the_weights.ipynb`. The theorems are in
[`NormalisedWeights.lean`](NormalisedWeights.lean). One seed (0), float64, CPU. The earlier runs
had already measured the balance factor with decay (H6), so P4 is not a blind prediction.

| # | theorem | number computed | passes if | control, which must fail |
|---|---|---|---|---|
| P1 | `slope_of_a_scale_invariant_loss_is_divided_by_the_scale` | relative gap between the gradient at `scale * weights` and the gradient at `weights` divided by `scale`; RMSNorm network, 100 settings, scales 0.1, 3, 10, 100 | largest at most 1e-10 | dividing by `scale` squared: median gap above 0.1. Network without normalisation: median gap above 0.1 |
| P2 | `decay_step_at_right_angles_has_this_length` | relative gap between the two sides; 1000 random weights, gradients made orthogonal to them, rates and decays | largest at most 1e-12 | gradient not made orthogonal: median gap above 1e-3 |
| P3 | `length_where_decay_and_the_sideways_step_balance` | relative gap in length to the fourth power, (a) against a root of the unchanged-length equation found by bisection, 1000 random cases with rate times decay in (0.01, 1.9); (b) after 20000 real vector steps with decay on the loss "angle of a two-weight vector" (gradient 1 at length one), three settings, several starting lengths | (a) and (b) largest at most 1e-10 | formula with `2 * rate * decay` as denominator (the small-product approximation): median gap above 1e-2 in (a) |
| P4 | `decay_pulls_two_layers_into_balance` | relative gap between the two sides; 1000 random weights, errors, rates, decays | largest at most 1e-12 | factor without decay: median gap above 1e-3 |
