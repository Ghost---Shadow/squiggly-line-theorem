# Follow-up predictions: steps projected off the old features

Written on 23 Dec 2026, after the Lean theorem `steps_projected_off_the_old_features_forget_nothing` was added to
[`Forgetting.lean`](Forgetting.lean) and before the notebook section was written or run. This file is not edited after
the run. The first file, [`PREDICTIONS-pruning-and-forgetting.md`](PREDICTIONS-pruning-and-forgetting.md), and its
verdicts stand as they are.

The linear model, float64, CPU, one draw of the setting (seed 117). 60 weights, 15 old examples, 10 new examples that
overlap them (`G + 0.5 R @ OLD`, as in the remedies setting). A second new task has those 10 examples and 3 more whose
features are combinations of the old features. `P` is the orthogonal projection onto the directions that all 15 old
feature rows cannot see. A step is `weights − rate × P @ (slope of the new loss)`, from a random start, 2 000 steps,
rate `1 / (largest singular value of the new features)²`. `change` is the length of the difference of the old outputs
from those at the start, over the length of the old error at the start.

| check | number computed | tolerance | control that must fail |
|---|---|---|---|
| T19a | largest `change` over all steps of the projected runs, both new tasks | under 1e-9 | `P` built from 14 of the 15 old rows: largest `change` over 1e-3 on both new tasks |
| T19b | the same with random raw steps (standard normal) at rate 10, 1 000 steps | under 1e-9 | the same random steps unprojected: over 1e-3 |
| T19c | new loss after 2 000 projected steps against the least loss reachable by any move in the range of `P` (least squares) | gap under 1e-6 of the starting new loss | plain steps end below that floor on the second new task, by over 1e-6 of the starting new loss |

Also predicted: on the first new task the floor is zero to rounding (under 1e-9 of the starting loss), since 45 free
directions are enough for 10 examples; on the second it is above 1e-3 of the starting loss.

Reported with no prediction: how far the weights moved in the plain and projected runs.
