# The word language model without the clip: predictions, written before the runs (23 Dec 2026)

The question: is clipping why the run at rate 20, above the ceiling of O1 (16.4), did not grow?
Test: the script as it was and with rate 8.18, each with `--clip 1000000000` (no step is clipped),
4 epochs in place of 6 (a run stays under five minutes), seed 1111, one seed. The runs with the clip
are the stored logs of trial B, read over their first 4 epochs.

1. At rate 20 without the clip the run is broken: a validation loss that is not finite, or above the
   clipped run at rate 20 by more than 0.5 after some epoch.
2. At rate 8.18, half the ceiling, the run without the clip does not grow: every validation loss is
   finite and no epoch's loss is above the one before it by more than 0.5.

If 1 fails (rate 20 learns about as well without the clip), then clipping is not why it did not grow.
