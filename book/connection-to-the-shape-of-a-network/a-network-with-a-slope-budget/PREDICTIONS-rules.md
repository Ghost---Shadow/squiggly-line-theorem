# A network with a slope budget: rules for width, budget and depth, and the stored weights

Written before the run of [`rules_and_certificate.ipynb`](rules_and_certificate.ipynb) (23 Dec 2026). One seed
for every number. The run is at most 5 minutes on the graphics card.

The model is the model of the page (one solve per block). The first 50,000 training images fit it, the last
10,000 are held out, and the rules read only the held-out share of wrong digits.

## The rules

- **Width.** At 8 blocks and budget 1, try 256, 512, 1024, 2048, 4096. Stop at the first doubling that lowers
  the held-out error by less than 0.1 points and keep the width before it. 4096 is the largest tried.
- **Depth, and with it the budget.** Width 1024, a fixed scale of 1/8 a block. Stop at the first depth of at
  least 4 where the last 4 blocks lowered the held-out error by less than 0.1 points. The budget is then
  `depth / 8`. At most 64 blocks.
- **Budget at a fixed depth.** Width 1024, 8 blocks, budgets 0.5, 1, 2, 4, 8, 16. Keep the smallest budget
  whose held-out error is within 0.5 points of the lowest.

## Predictions

- **W1.** The held-out error falls at every doubling from 256 to 4096, and the width rule does **not** stop
  before 4096.
- **D1.** The depth rule stops at a depth from 9 to 64.
- **B1.** The lowest held-out error over the budgets is at 8 or 16, and the budget rule keeps 2, 4 or 8.
- **E1.** For each of the three models a rule keeps, the test error is within 0.5 points of the held-out error.

## The stored weights

The matrices of the model of the page (width 1024, 8 blocks, budget 1, all 60,000 training images) are stored
as whole numbers over `2 ^ 30`, after division by `1 + 1e-5` times the larger of 1 and the computed norm
(the fixed first matrices: by `1 + 1e-5` times the computed norm). The check of
`whole_number_weights_that_pass_the_check_do_not_stretch` is made in exact whole-number arithmetic, with a
helper matrix from a rounded Cholesky factor.

- **S1.** All 16 matrices pass.
- **S2.** The control passes for none: the same matrices multiplied by 1.001.
- **S3.** The test accuracy of the model with the stored weights differs from the accuracy before storing by
  at most 0.05 points.
