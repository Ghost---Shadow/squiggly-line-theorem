# Predictions for the lottery ticket notebook

Written on 22 Dec 2026, before `lottery_ticket.ipynb` was written or run. This file is not
edited after the run. A prediction that fails is reported as failed on the page.

One run, one seed (0), on the graphics card. No setting is changed after the numbers are seen.
If a setting has to change because the run cannot be done as written, the notebook says so
next to the number.

## Checks of the theorems of `LotteryTicket.lean` and `Pruning.lean`

A check must pass, and the notebook stops if one does not. Each compares two numbers that are
computed in different ways.

| | What is compared | Allowed gap |
|---|---|---|
| C1 | A least-squares model with 50 orthogonal features of unequal lengths and 200 labels. The rise of the loss `0.5 × ‖features @ weights − labels‖²` when a random set of weights is set to zero at the fitted weights, against `0.5 × Σ strength × weight²` over the set. 200 random sets. | relative 1e-9 |
| C2 | Labels built from 10 of the 50 features. Deleting the other 40 weights: the rise of the loss is zero. Deleting a set that holds one of the 10: the rise is above zero. | 1e-12; above 1e-6 |
| C3 | Equal strengths: the order of the weights by size is the order by cost of deleting (rank correlation 1). The example of the Lean file: weights 0.2 and 1 with strengths 100 and 1 cost 2 and 0.5. | exact; 1e-12 |
| C4 | 12 weights with unequal strengths, 6 deleted. Over all 924 sets of 6, the lowest cost is that of the 6 weights with the lowest `strength × weight²`. Deleting the 6 smallest weights costs at least as much. | 1e-12 |
| C5 | Orthogonal features. Gradient descent on the kept weights of a ticket, 2 000 steps: the loss never goes under the cost of the ticket, and ends at it. | 1e-9 |
| C6 | Gradient descent on `0.5 × Σ strength × (weight − best)²`. The gap of each weight after `t` steps against `(1 − learning_rate × strength)^t` times the starting gap. The kept weights of a ticket trained alone against the same weights trained inside the whole model. Two starts: their difference against the same factor. | 1e-10 |
| C7 | Two weights that share a job, difference cost from 0.001 to 10: the loss after deleting one is `(1 + difference_cost) / 8`; the lowest loss over the other weight (a grid of 200 001 values, and the closed form) is `difference_cost / (2 × (1 + difference_cost))`. | 1e-9 (the grid: 1e-6) |
| C8 | Not proved in Lean, **recollected** from Optimal Brain Surgeon: for a loss `0.5 × (w − best)ᵀ H (w − best)` with a random positive definite `H` of 20 weights, the lowest loss with weight `q` held at zero is `best_q² / (2 × [H⁻¹]_qq)`. Compared with a constrained least-squares solve, every `q`, 20 matrices. | relative 1e-8 |
| C9 | Two layers, `outer × inner × input`: the slope of the output in the outer weight by a difference against `inner × input`. With the inner weight deleted, 100 steps of gradient descent on the outer weight leave the loss where it was. | 1e-6; exact |
| C10 | A trained network with ReLU units (the dense network of P1). Multiply the incoming weights and bias of each unit of the first hidden layer by a random positive number and divide its outgoing weights by it. The outputs on the test set are unchanged. | relative 1e-4 |

## Hypotheses about trained networks

The setting follows the first experiment of the lottery ticket paper: MNIST, a network of
784, 300, 100 and 10 units with ReLU, Adam with learning rate 0.0012, batch 100, 10 epochs for
every training. Pruning is by size within each layer: 20% of the remaining weights of the two
hidden layers and 10% of the remaining weights of the last layer per round, 20 rounds. After a
round the kept weights go back to their starting values ("rewind") and the ticket is trained
again. "Dense" is the network before any pruning. Accuracy is on the 10 000 test images, in
points (percent).

| | Prediction | Why |
|---|---|---|
| P1 | The ticket matches the dense network a long way down: at every round up to the eleventh (8.6% of the hidden weights left) its accuracy is at least the dense accuracy minus 0.3. | **Recollected**: the paper reports matching tickets for this network down to a few percent. The model: a ticket is free when the deleted weights carry no cost. |
| P2 | The start matters in a real network. At round 15 (3.5% left) the same mask trained from new random weights is at least 0.3 points below the ticket trained from its own starting weights. | **Recollected** from the paper. In the model that is linear in its weights the start does not matter (`two_starts_of_a_ticket_end_a_shrinking_distance_apart`), so a difference here is the part the model does not have. |
| P3 | The mask matters. At round 15 a random mask with the same number of kept weights in each layer, trained from the same starting weights, is at least 0.5 points below the ticket. | **Recollected** from the paper. |
| P4 | In a model that is linear in its weights the start does not matter. A random-features model: the first layer (784 to 2 000 units, ReLU) is frozen at its starting weights and only the last layer (2 000 to 10) is trained and pruned (20% per round, 15 rounds, rewind). At rounds 5, 10 and 15 the mask trained from new random weights is within 0.3 points of the mask trained from its own starting weights. | The loss is convex in the trained weights, so both starts go to the same place. |
| P5 | Unequal strengths: the cost of a weight is `strength × weight²`, not its size. On the trained dense network, with the strength of each weight taken as the diagonal of the Fisher matrix (5 000 training images, one label drawn from the model for each), deleting 50% and deleting 80% of all weights at once by lowest `strength × weight²` leaves a lower training loss than deleting the same number by lowest size. No retraining. | `with_unequal_strengths_the_smaller_weight_can_be_the_dearer_one_to_delete`. **Recollected**: Optimal Brain Damage. |
| P6 | The size of a weight is not a property of the function. After the rescaling of C10 with factors `exp(z)`, `z` standard normal, the function is the same, and deleting the 80% smallest weights of all layers at once (no retraining) gives a test accuracy at least 1 point below the accuracy of the same deletion on the network before the rescaling. The two deleted sets share less than 90% of their weights. | `rescaling_a_unit_makes_its_inner_weight_as_small_as_you_like`. |

## What would change the page

- P1 failing: the page says that tickets were not found in this run and gives the level where
  they stop matching.
- P2 failing (no gap between the two starts): the page says that this run does not show the
  start to matter, and the open question "why the start matters" has no measurement behind it
  here.
- P4 failing: the claim that a model linear in its weights does not care about the start is
  proved for gradient descent on a squared loss with orthogonal features only, and the page
  says that the measured model (cross-entropy, Adam, a fixed number of steps) did not behave
  that way.
- P5 or P6 failing: reported as failed, with the numbers.
