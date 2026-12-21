# Same kernel, same predictions (early access)

**Proofs:** [`Kernel.lean`](../../connection-to-the-wind-tunnel/fourier-and-relu-bridge/Kernel.lean), [`SameKernel.lean`](../same-kernel/SameKernel.lean).

Notes from 12 Nov 2026. Written before the proofs, then updated once they were
done. Each statement is marked **proved** (in
[`book/connection-to-similarity-and-counting/same-kernel/SameKernel.lean`](../same-kernel/SameKernel.lean) unless another file is named),
**recollected**, or **open**.

## The idea

The platonic representation hypothesis says that different networks, trained
in different ways and even on different kinds of data, are drifting towards the
same way of representing the world (**recollected**: Huh, Cheung, Wang and Isola
2024 [@huh2024platonic]). "The same way" is measured with kernels: for each pair of inputs, how
alike does the network think they are? Two networks agree when their tables of
likeness agree.

That is a claim about what happens to real networks, and it is not proved
here. What can be proved is what it would buy. If two models have the same
kernel, are they the same model in every way that matters?

For models that are linear in their weights the answer is yes, exactly.

## What "same kernel" means here

A model's kernel on the training set is its table of likeness between training
points. For a test point we also need its row: how alike the test point is to
each training point. Call that the test row.

Two models can have the same table and the same test row and still look
nothing alike inside. One can be a Fourier series and the other a ReLU network.
They can have different numbers of weights.

## The result

Take two such models. Suppose

- their kernels on the training set are equal,
- their test rows are equal,
- they start with the same errors on the training set, and
- they start with the same answer at the test point.

Then:

- **Same errors, every step.** Gradient descent takes both through the same
  training errors (**proved** earlier: `same_kernel_gives_same_training_path` in
  [`Kernel.lean`](../../connection-to-the-wind-tunnel/fourier-and-relu-bridge/Kernel.lean)).
- **Same answer at the test point, every step.** Their predictions at the test
  point are equal after any number of steps
  (**proved**: `same_kernel_gives_same_predictions`).
- **Same answer in the end.** The fit that training heads for gives the same
  prediction in both models (**proved**: `same_kernel_gives_same_final_answer`).
- **Same distance to go.** Their nearest fits are equally far away (**proved**
  earlier: `same_kernel_gives_same_travel` in [`Kernel.lean`](../../connection-to-the-wind-tunnel/fourier-and-relu-bridge/Kernel.lean)).

The reason is one line. A gradient step changes the answer at a test point by
the step size times the test row matched against the current errors
(**proved**: `gradient_step_moves_a_prediction_through_the_kernel`). The weights do not appear in that
sentence. Only the kernel does.

## What this says about the hypothesis

The hypothesis is the hard half: that kernels do converge. This note is the
easy half: once they have, nothing else about the network is left to matter.
Architecture, width and the values of the weights are all invisible. So "these
networks have the same representation" and "these networks are the same
learner" are one statement, not two.

It is the same point as the bridge between the Fourier model and the ReLU wind
tunnel. There the two models were shown to be equivalent for training. Here
they are shown to be equivalent for prediction as well.

## What is not shown

- **That kernels converge.** This is the hypothesis itself. **open**
- **Nearly the same kernel.** Real kernels agree only roughly. This was open
  until 8 Dec 2026; the bound is now **proved** in the last section of this
  page, and it is weaker than expected near the interpolation threshold.
- **Kernels that move.** A deep network's kernel changes during training. The
  result is for kernels that stay fixed. **open**

## Same kernel, same squiggly line (added 8 Dec 2026)

Apply the statement above at every input instead of one test point. If two models start with
the same residual, have the same test row at every input and draw the same curve at the start,
then their fitted curves are the same function (**proved**:
`same_kernel_gives_same_fitted_curve`, in
[`SameKernelSameCurve.lean`](SameKernelSameCurve.lean)).
So they have the same slope limits and the same nearest distance to every data point
(`same_kernel_gives_same_slope_limit_and_nearest_distance`). The squiggliness of the fit belongs
to the kernel, not to the architecture: two networks that agree in the platonic sense draw the
same squiggly line. This is item K1 of
[the proposal of 8 Dec 2026](../../proposals/proposal-20261208.md); what happens when the
kernels only nearly agree is K2, the next section.

## Nearly the same kernel, nearly the same squiggly line (added 8 Dec 2026)

Item K2 of the proposal. Plain English first; the Lean is
[`NearlySameKernel.lean`](NearlySameKernel.lean).

**Where the bound has to be stated.** At the training points both models fit the labels, so
there the two fits agree whatever the kernels are. A bound there says nothing. The question is
about a **new input** `x`, between the training points.

**The setting.** Each model has a kernel on the training points (a matrix `K`) and, for the new
input, a **test row** `k(x)`: the kernel between `x` and each training point. Both start from
the same curve and so have the same residual `r` (labels minus starting outputs). The fitted
answer at `x` is

    start(x) + k(x) · K⁻¹ r.

The **floor** `s` of a kernel is the least it stretches any vector (for a symmetric kernel, its
smallest eigenvalue), so that `‖K⁻¹ v‖ ≤ ‖v‖ / s`. The two kernels differ by at most `δ`:
`‖K₁ v − K₂ v‖ ≤ δ ‖v‖` for every `v` (the operator norm of the difference).

**The statement (proved:** `nearly_same_kernel_gives_nearly_same_fitted_curve`**).** At every
input `x`, the two fitted curves differ by at most

    ‖k₁(x) − k₂(x)‖ × ‖r‖ / s₁   +   ‖k₂(x)‖ × δ × ‖r‖ / (s₁ × s₂).

*Why.* The starting curves cancel. What is left is `k₁ · K₁⁻¹ r − k₂ · K₂⁻¹ r`. Add and subtract
`k₂ · K₁⁻¹ r`:

    (k₁ − k₂) · K₁⁻¹ r   +   k₂ · (K₁⁻¹ r − K₂⁻¹ r).

The first piece is at most `‖k₁ − k₂‖ × ‖r‖ / s₁`. For the second, write `w = K₂⁻¹ r`. Then
`K₁⁻¹ r − w = K₁⁻¹ (K₂ w − K₁ w)`, because `K₂ w = r` and `K₁⁻¹ K₁ w = w`. Its length is at most
`δ ‖w‖ / s₁`, and `‖w‖ ≤ ‖r‖ / s₂`
(`inverses_of_nearly_equal_kernels_differ_by_gap_over_floors`). This is the standard
perturbation bound for the inverse of a matrix (**recollected**: for example Horn and Johnson,
"Matrix Analysis").

**An example by hand, far from the threshold.** One training point. `K₁ = 1`, `K₂ = 1.1`, so
`δ = 0.1` and the floors are 1 and 1.1. Test rows `0.5` and `0.6`, residual `2`. The corrections
are `0.5 × 2 / 1 = 1` and `0.6 × 2 / 1.1 = 1.091`; they differ by `0.091`. The bound is
`0.1 × 2 / 1 + 0.6 × 0.1 × 2 / 1.1 = 0.2 + 0.109 = 0.309`.

**The same example near the threshold.** `K₁ = 0.01`, `K₂ = 0.011`: the kernels differ by
`0.001`. The same test row `0.5` for both, residual `2`. The corrections are
`0.5 × 2 / 0.01 = 100` and `0.5 × 2 / 0.011 = 90.9`. **Two kernels that differ by one part in a
thousand of the label scale draw curves that are 9 apart at this input.** The bound's second
term is `0.5 × 0.001 × 2 / (0.01 × 0.011) = 9.09`, and it is met.

**What it says about the platonic hypothesis.** Agreement of kernels is what the hypothesis
measures. The bound divides that agreement by the product of the floors. Near the
interpolation threshold of double descent the floor is tiny: the last direction to appear is
very weak (the chapter [The kernel](../../why-networks-obey-it/the-kernel/README.md), "Double descent"; the floor is that
direction's strength). So two models can agree almost perfectly in the
platonic sense and still draw very different curves between the training points. The hypothesis
does not make this prediction. Whether real pairs of models show it is K3, a notebook, not run
yet. **open**

**What is not shown.** The bound is an upper limit: it does not say the curves must differ. The
by-hand example meets it, with one training point; for many points, how often it is nearly met
is the experiment's question. And the kernels are fixed, as everywhere on this page.

## Bibliography

- [@huh2024platonic]

