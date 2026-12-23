# Predictions for the theorems of `StepRulesTravel.lean`

Written on 23 Dec 2026, before their checks are run in `step_rules.ipynb`. Not edited after the first
run. CPU, float64, one seed. "Memoryless Adam" is `torch.optim.Adam(betas=(0, 0), eps=1e-300)`.

| theorem | number to compute | pass if | control (must break) |
|---|---|---|---|
| `adam_step_is_at_most_one_in_size` | largest step size over 10,000 gradients (and zeros) | at most `1 + 1e-12` | the claim "at most 0.5" |
| `adam_travel_is_at_most_steps_times_rate_times_root_of_the_weight_count` | travel over `steps × rate × √n`, n = 1, 10, 100, 1000, 200 steps, random gradients and gradients all of one sign | at most `1 + 1e-12`; all one sign reaches 0.999999 | the cap without `√n` is broken for n of 10 and more |
| `clipped_steps_needed_for_a_distance` | first step at which the travel reaches a distance, over `distance / (rate × limit)`, 200 runs | at least `1 - 1e-12`; gradients all one way need exactly the bound rounded up | unclipped runs get there in fewer steps |
| `adam_with_no_memory_ignores_clipping` | largest change of a step when the gradient is clipped first, 1,000 gradients, limits 0.001 to 10 | at most 1e-12 | (a) a negative limit, which the theorem excludes, changes the steps by 2; (b) Adam with default betas: after one long gradient the weights with and without clipping differ by at least 0.01 (relative) |
| `every_fit_is_at_least_the_travel_away` | distance of a fit over the travel: fits with extra null-space parts, fits with most weights held at zero, rank-4 fits of a 32 by 32 map (trained factors, 5 seeds) | at least `1 - 1e-6` | weights that do not fit (0.9 times the nearest fit) are nearer than the travel |
