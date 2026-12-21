# Shared helpers for the notebooks

One Jupyter notebook per chapter of [the book](../README.md), in PyTorch.
Each notebook says which claim of its chapter it checks, runs the experiment,
asserts the result, and draws the chapter's figures with seaborn into
[`book/figures/`](../figures/). They are measurements. The Lean files
are the proofs.

| Notebook | Chapter | What it checks |
|---|---|---|
| `../the-squiggly-line-theorem/two-distances/two_distances.ipynb` | 1 | the worked example, the answers, nearest distance at most vertical error |
| `../the-squiggly-line-theorem/slope/slope_sandwich.ipynb` | 3 | `vertical_error / √(1 + slope_limit²) ≤ nearest_distance ≤ vertical_error` |
| `../the-squiggly-line-theorem/nearness/nearness.ipynb` | 4 | the reach of a sine, the warp, the slope tax |
| `../the-squiggly-line-theorem/the-blind-loss/the_blind_loss.ipynb` | 5 | flat and jagged models, one-point marginals, untrained widths |
| `../the-squiggly-line-theorem/the-sine/sine_theorem.ipynb` | 6 | the four claims, the chapter's table, and the sine model trained by SGD |
| `../the-squiggly-line-theorem/any-function/squeeze.ipynb` | 7 | reach, slope and loss under squeezing |

The chapter [How to read a proof here](../reading-the-proofs/reading-a-proof/README.md) is about reading Lean and has nothing to measure. `common.py` holds the
shared helpers: the sine model, the nearest-distance measure, the figure style.

The sine model is `sum over term of amplitudes[term] * sin(term * input + phases[term])`.
The number of terms is the model size (its width). Each term has a fixed integer
frequency and two learnable parameters, so there are `2 × num_terms` of them.

```bash
pip install torch numpy matplotlib seaborn pandas jupyter nbconvert ipykernel
jupyter lab book/utils                       # open a notebook and run the cells
jupyter nbconvert --to notebook --execute --inplace book/utils/ch*.ipynb    # run them all
```

Every notebook is seeded, so two runs give the same numbers. A failed check
raises an error and stops the notebook, so a notebook that runs to the end has
passed. The nearest distance is measured on a fine polyline, so the bound
checks allow a slack of `3e-4`. `get_nearest_distance` always samples the point straight above or below the
data point unless it is called with `include_foot=False`; every check of "nearest <= vertical error" uses
`include_foot=False`, because otherwise that bound would hold by construction.
