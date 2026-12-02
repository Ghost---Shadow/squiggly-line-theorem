# A plate of rubber discs on MNIST: predictions and stop rule, written before any run

Written on 2 Dec 2026. The code (`discs.py`, `run_discs.py`) exists and passes
`test_discs.py`, which checks it against the theorems of
`lean/SquigglyLine/Networks/RubberDisc.lean`. No training run has been made. The
run on the graphics card waits for the author's clearance.

## What is run

- **Devices**, all with horizontal light from the digit, one plate, a vertical
  polarizer, the design gap and the screen of chapter 12:
  - `linear3`: the printed polarizer plate, trained in the same script as the
    baseline (one angle per pixel).
  - `disc_half_wave`: every disc squeezed to half a wave, the direction of
    each squeeze trained (one angle per pixel).
  - `disc_diagonal`: every disc squeezed on the diagonal, the force of each
    trained (one pressure per pixel).
  - `disc_free`: direction and force both trained (two settings per pixel).
- **Discs:** one disc per pixel, 96 by 96, not touching. Each delay is at most
  one full wave.
- **Training:** the recipe of the printed plates (`results/recipe.json`: Adam,
  learning rate 0.1, temperature 100, light weight 1, cosine decay), 4 epochs,
  batches of 100, the same 55,000 fit digits as `run_sweep.py`. The recipe was
  tuned for printed plates and is not tuned again for discs.
- **Seeds:** 0, 1, 2. **Measured:** test accuracy on the 10,000 test digits,
  and the share of the digit's light that lands in the ten windows.

## Predictions

Each is scored on the mean of the three seeds.

- **R1, half-wave discs are the printed plate with more light.** The test
  accuracy of `disc_half_wave` is within 0.03 of `linear3`, and its share of
  light in the windows is at least twice that of `linear3`. (Reason:
  `half_wave_disc_is_twice_a_polarizer_plate`; with the same angles the screen
  gets exactly four times the light, which `test_discs.py` checks. The training
  is not identical, because the loss rewards delivered light.)
- **R2, the proposal's prediction.** `disc_half_wave` and `disc_diagonal`, each
  with one setting per pixel like the printed plate, reach a test accuracy of at
  least that of `linear3` minus 0.10.
- **R3, a guess.** `disc_free` reaches at least the test accuracy of `linear3`.
  (My reading: its value at a pixel can be any complex number of size at most
  one, which includes every value the printed plate can take.)

No prediction is made for `disc_diagonal` beyond R2.

## Stop rule

The twelve runs above (four devices, three seeds) and nothing more. Nothing is
changed after the results are seen. If R2 fails, the model of one disc is wrong
or too weak, and `docs/networks/rubber-disc-plate.md` says so before any work on
touching discs.

A smoke test of a few steps on the processor (`run_discs.py --smoke`) may be run
first to see that the code does not crash. Its numbers are thrown away.
