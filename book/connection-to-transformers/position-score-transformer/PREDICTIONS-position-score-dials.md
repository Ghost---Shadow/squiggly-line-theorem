# The position-score transformer: squeeze, depth and skips

Written on 23 Dec 2026, before the run of [`position_score_dials.ipynb`](position_score_dials.ipynb). The model and the
recipe are those of [`egg_carton_vs_regular.ipynb`](egg_carton_vs_regular.ipynb) (position scheme "egg carton"), on
task B (look back 5, length 48), Adam at 0.001, batch 128, one seed (0). The measure is the first step, checked every
100 steps, at which held-out accuracy reaches 0.95, with a cap of 4 000 steps. A run stops there. The **squeeze**
multiplies the fixed frequencies of the position score.

**D1, squeeze** (two layers). Squeeze 4 reaches 0.95 in fewer steps than squeeze 0.25. Fails if it needs as many or
more, or if neither reaches it (then "not testable").

**D2, depth** (squeeze 1). One layer reaches 0.95 within 4 000 steps, and four layers need at most twice the steps of
two layers. Fails if either part fails.

**D3, skips** (four layers, squeeze 1). Without the residual connections the model needs at least 1.5 times the steps
of the model with them, or does not reach 0.95.

**D4, normalisation** (four layers, squeeze 1). Without the layer norms inside the blocks (the last norm before the
read-out stays) the model needs at least 1.5 times the steps of the model with them, or does not reach 0.95.

**Stop rule.** One run of each of the settings. One seed, so a difference of one evaluation interval says nothing.
