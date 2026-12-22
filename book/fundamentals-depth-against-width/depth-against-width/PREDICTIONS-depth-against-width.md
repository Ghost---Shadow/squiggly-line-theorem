# Predictions for Depth against width

Written before the new run of `depth_against_width.ipynb`. Not edited after the first run.
The notebook already held checks of the tent stack, of one kink per unit, of the fit with too few
kinks and of the ramp network; their earlier results were known when this was written, so for
those the run is a repeat and not a blind prediction.

A "turn" is one up-and-down. A "squiggle" is one step of a run of inputs at which the curve is
below a level at every even one and above it at every odd one. Float tolerance is `1e-9` unless
a number is given. One seed throughout; draws are stated.

## Checks, one for each theorem

| Id | Theorem | Number computed and tolerance | Control that must fail |
|---|---|---|---|
| C1 | `tent_layers_zigzag_on_the_grid` | largest gap between the stack and 0,1,0,1 on the grid, 1 to 12 layers: exactly 0 | tent weights 1.9 and 3.8 in place of 2 and 4: gap above 0.5 at 10 layers |
| C2 | `one_unit_per_turn` | turns minus units over 960 random networks of 1 to 24 units: never above 0 | the tent stack has more turns than neurons from 5 layers on |
| C3 | `relu_layer_makes_at_most_unit_count_plus_one_squiggles` | squiggles minus (units + 1), over the same networks and 41 levels: never above 0 | the tent stack at level 1/2 has more squiggles than neurons + 1 from 3 layers on |
| C4 | `every_up_and_down_holds_a_kink` | share of found up-and-downs with a kink of the network strictly between: exactly 1 | the same stretches judged with the kinks of another random network: share below 0.9 |
| C5 | `depth_separation_one_unit_per_inner_grid_point` | best largest grid error (linear program) with fewer than `2^(L) - 1` kinks, stacks of `L` = 2 and 3 layers (all candidate positions) and 4 (a search): at least 0.5 | tolerance 0.51 in place of 0.5: one constant unit is within it at every grid point, so far fewer units follow |
| C6 | `depth_separation` | from the same fits: fewer than `2^(L-1)` kinks never below 0.5 | the control of C5 |
| C7 | (sufficiency, no theorem) | a network with exactly `2^L - 1` units and no added constant is within less than 0.5 of the stack at the grid points, `L` = 4 and 5. `L` = 2 and 3 are reported without a prediction | the same search with `2^L - 2` units finds nothing below 0.5 |
| C8 | `relu_network_close` | largest error at most `2 s / N`, `N` from 1 to 640, for `sin 3x`, `2 abs(x - 0.33)`, three tent layers | `sin 30x` judged with slope limit 3 goes above the bound |
| C9 | `ramps_follow_the_function_piece_by_piece` | `sin 5x`, `N` = 20, every ramp count 0 to 20: covered error at most `2 s / N`; beyond, the gap to `model(k/N)` at most `1e-12` | the error beyond the covered stretch is above `2 s / N` for every ramp count up to 10 |
| C10 | `universal_approximation` | smallest `N` with error at most `e`, for `e` = 0.3, 0.1, 0.03, 0.01, 0.003 and three targets: exists and is at most `ceil(2 s / e)` | a step at 0.33 (no slope limit): no `N` up to 2000 gets within 0.3 |
| C11 | `edge_curve_is_a_few_folds` | node `sin x + sin 2x + sin 3x`, `N` from 1 to 640: error at most `12 / N` | node `sin 10x + sin 20x + sin 30x` judged with limits 1, 2, 3 goes above the bound |
| C12 | `folds_needed_go_as_slope_over_error` | the smallest `N` for the node at the same five `e`: exists and is at most `ceil(12 / e) + 1` | a step curve on one edge: no `N` up to 2000 gets within 0.3 |

## Claims the page argues

- **A1, lower side of "slope over error".** For a zigzag of slope 8 whose height is `2.1 e`, with
  `n = floor(8 / (2.1 e))` straight pieces, one hidden layer within `e` needs at least `n - 1`
  units (argued from `one_unit_per_crossing_less_one`). Check for `e` = 0.2, 0.1, 0.05, 0.02:
  the recipe network's smallest unit count within `e` lies between `n - 1` and `32 / e + 2`, and
  for the smallest case with `n` of at least 3 a linear program over kink positions with
  `n - 2` kinks finds no fit with largest error at or below `e`. Control: a zigzag of height
  `1.5 e` is followed within `e` by one constant.

## Training: does gradient descent find the deep network?

Target: the stack of `L` tent layers, `K = 2^L` straight pieces, `L` = 1 to 7, at 2048 evenly
spaced inputs. Deep: 6 hidden layers of 4 ReLU units (113 parameters). Shallow: 1 hidden layer of
37 units (112 parameters). Input rescaled to [-1, 1]. Default PyTorch initialisation. Adam, full
batch, 30000 steps, learning rates 0.003, 0.01, 0.03. The number reported for a network and `K` is
the lowest training root mean square error over all steps and the three rates, with the largest
vertical error of that same network. One seed. A constant scores 0.289.

- **H1.** At `K` = 2 and 4 both networks reach a root mean square error below 0.05.
- **H2 (the hopeful claim).** At `K` = 32 and at `K` = 64 the deep network's error is below half
  of the shallow one's. **Expected: this fails.** Gradient descent is not expected to find the
  stack.
- **Control for H2.** The deep network with the tent weights set by hand reaches an error below
  `1e-5` for `L` = 1 to 6, so a failure of H2 is not for lack of a network that fits.
