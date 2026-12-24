# Follow-up predictions for `dimple_training.ipynb`

Written on 23 Dec 2026, before the follow-up cells were written or run. The first predictions
file, [`PREDICTIONS-dimple-training.md`](PREDICTIONS-dimple-training.md), is unchanged and its
verdicts stand. This file is not edited after the run. A prediction that fails is reported as
failed. One seed for everything random. CPU, float64.

## Controls: drop a hypothesis of a theorem and the formula must fail

| | Setting | Prediction |
|---|---|---|
| H1 | Flat sheet, but the training data has heights uniform on ±0.1 (not on the sheet), labels made with slope across 2, start `K = 10`, the settings of C3 | the gradient in `K` is above 1e-3 in size at the start; without decay `K` ends more than 1 from 10; with decay the gap from the formula of C3 is above 10% |
| H2 | Noise on one side only (`+noise`), miss 0.7, noise 0.1 | the best slope across on a grid is `miss / noise = 7` within 0.01, not 0 |
| H3 | Squared loss against the worst step, `(|miss| + K × budget)²`, miss 0.7, budget 0.05 | its slope in `K` at `K = 0+` is `2 × |miss| × budget = 0.07` within 1e-5; at miss 0 it is below 1e-5; the noise loss has slope 0 at `K = 0` within 1e-5 |
| H4 | The two layers of C6 with weight decay 0.1 | `inner_across` is `(1 − rate × decay)^n` times its start (1e-9), and the slope across differs from `outer after / outer before × start` by more than 1% |
| H5 | One-layer decay with `rate × decay = 2.5` | `|K|` grows and the adversarial step gets shorter |

## Claims the page argues

| | Setting | Prediction |
|---|---|---|
| H6 | Flat sheet, profile `sin(3p)`, 50 points and labels, nearest distance by grid search with the input distance `max(|Δposition|, |Δheight|)`, `K` in 0.5, 1, 2, 5, 10, 50, 200 | the nearest distance never rises as `K` rises (tolerance 1e-3 relative); at `K = 200` it is within 3% of `error / K` for every point with error at least 0.2 |
| H7 | Linear flat model `a × position + K × height`, real labels `2 × position`, noise ±0.3 in position and in height together | the best `K` is 0 within 1e-6 and the best `a` is `2 E[p²] / (E[p²] + σ²)` within 1e-6, below 2 |
| H8 | Steps to double the adversarial step against `ln 2 / (rate × decay)` | at `rate × decay = 0.01` within 1%; at 0.5 off by more than 20% |

## The open item: a curved sheet

Circle of radius `R = 2` (and a sphere of radius 2 in 10 dimensions where said). Model
`profile(foot) + K × (length − R)`.

| | Setting | Prediction |
|---|---|---|
| G1 | Gradient descent on data on the circle, 200 steps, `K = 10` | without decay `K` moves by at most 1e-12; with decay it is on the formula of C3 (1e-9) |
| G2 | Noise along the radius, `±noise`, circle and sphere | average loss is `miss² + K² × noise²` within 1e-10 |
| G3 | Noise in every direction of the plane, standard deviation 0.1, constant profile, miss 1; 4 million draws | the best `K` is not 0: it is `1 / (2R) = 0.25` within 10%. Control: on a straight sheet the best `K` is 0 within 0.02 |
| G4 | Worst step within distance `b = 0.3` in any direction of the plane, `K = 3`, 100 points | constant profile: the worst miss is `|miss| + |K| × b` within 1e-3. Profile `sin(3 × angle)`: it is above that by more than 0.1 for at least half of the points |
| G5 | Two layers `outer × (inner_along × cos(angle) + inner_across × (length − R))` trained on the circle | `inner_across` moves by at most 1e-12; slope across is `outer after / outer before × start` within 1e-10 |
| G6 | The ReLU network 10, 64, 64, 1 on raw coordinates, data on a circle of radius 1 in the first 2 of 10 coordinates, label `sin(3 × angle)`, Adam 0.001, 3 000 steps | the 8 columns off the plane move by exactly 0; the median size of the radial slope at the training points changes by more than 50% from the start |
| G7 | An ellipse with half axes 2 and 1 (smallest radius of bend 0.5), step `t` along the inward normal at the end of the long axis | the distance from the placed point to the ellipse is `t` within 1e-4 for `t ≤ 0.49`, and at `t = 1` it is shorter than `t` by more than 0.05 |
| G8 | Sphere of radius 2, offset `t = −3` | the placed point is 3 from its start, its length minus the radius is −1, not −3, and its foot is the opposite point |
