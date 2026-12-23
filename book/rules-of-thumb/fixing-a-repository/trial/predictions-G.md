# `vae`, trained with Adam: predictions, written before the changed runs (23 Dec 2026)

The script `vae/main.py` of `pytorch/examples` (commit acc295d): 10 epochs, batch 128, Adam at 1e-3,
no warm-up. The one change of the report that concerns Adam is rule O14: a linear warm-up over
`2 / (1 - 0.999)` = 2000 steps (of 4690). The other entries are reported and not applied.
Seeds 1, 2, 3; number compared: test loss (negative evidence bound per image) after epoch 10.

The rule is proved for the size of the first Adam step, not for any loss. So the prediction is that
nothing is gained at the end:

1. The test loss after epoch 1 is higher with the warm-up, on each seed.
2. After epoch 10 the mean test loss with the warm-up is within 1% of the mean without it.
3. Neither run has a loss that is not finite.
