# Second follow-up prediction: a stack of layers that differ

Written on 23 Dec 2026, before section L of `skip_and_norm.ipynb` was run. The earlier two files
are not edited. Random number generator seed 2. CPU, numpy.

**L. Different layers**
(`a_stack_of_different_residual_layers_keeps_the_kept_share_to_the_depth`, with the upper bound
`residual_stack_slope_is_at_most_compound_growth`). A stack of 30 residual layers, each branch
`0.5 × tanh(matrix_of_that_layer × input + shift_of_that_layer)` with its own random orthogonal
matrix and shift, 4 dimensions, 4000 pairs, 10 stacks. Gap ratios measured after every layer.

- Smallest gap ratio at least `0.5 ^ depth`, largest at most `1.5 ^ depth` (relative tolerance
  1e-9), at every depth and for every stack.
- Control 1 (must break the upper bound): 30 layers that each add `-3 × input`, a slope above one.
  The gap ratio is above `1.5 ^ depth`.
- Control 2 (must break the lower bound): branches `-slope × input` with slope 0.5 in 29 layers
  and slope 1 in layer 15. From layer 15 on the gap is zero, below `0.5 ^ depth`.
