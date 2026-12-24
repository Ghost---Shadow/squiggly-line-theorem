# What is in `results/`

Angles are in radians in every `.npy` file, one table of 96 x 96 numbers per plate, shape `(plates, 96, 96)`. A plate
axis at `t` and at `t + 180 degrees` is the same plate, so only `t` modulo 180 degrees matters.

The runs are in [`../training_runs.ipynb`](../training_runs.ipynb).

Round 1 (the recipe search and the sweep)
- `recipe.json`: the 18 candidates of the recipe search and the chosen learning rate, temperature and light weight.
- `sweep.json`: every device, seeds 0, 1, 2: test accuracy, `delivered`, `correct_share`, settings, wall time.
- `plate_<device>.npy`: the trained plates of seed 0 for each device kind (free angles). `plate_pol_stack3_untrained.npy`
  is the random start, never trained.

Round 2 (plates that can be made)
- `fabrication.json`: every number of round 2: determinism check, rounding after training, rounding in the training,
  angle error, shifts, the shift-trained stack, per seed.
- `fab_<name>_seed<k>.npy`: the trained parameters (before any rounding) of every trained plate. Names: `free_linear3`,
  `free_pol_stack3` (round-1 recipe again), `ste2_linear3` (rounded to 45 and 135 degrees in the forward pass),
  `ste4_linear3` and `ste4_pol_stack3` (rounded to 0, 45, 90, 135 degrees), `shift_pol_stack3` (trained with a random shift of
  each plate at every step). For the `ste` plates the made plate is the rounded table, not the stored one: round each angle
  modulo 180 degrees to the nearest level.
- `plate_<device>_4level_<plate>.png`: the 4-level plates of seed 0 (`linear3`: plate 0; `pol_stack3`: plates 0, 1, 2 in the
  order the light meets them), 8-bit grey, 96 x 96 pixels. **Pixel value = level index x 60**: 0, 60, 120, 180 mean the
  axis angle 0, 45, 90, 135 degrees, so `angle in degrees = pixel value / 60 x 45`. Row 0 is the top row of the plate as
  the light meets it; column 0 is the left.

Round 3 (two more runs)
- `made_plate.json`: every number of round 3, per seed: R1 (`linear3` at 45 and 135 degrees, slope at the unrounded angle) and R2
  (`pol_stack3`, four levels and random shifts in training; evaluated (a) rounded, (b) plates 2 and 3 moved 2 px, (c) 5 degrees of
  angle error, (d) both).
- `made_slope_ste2_linear3_seed<k>.npy`, `made_shift_ste4_pol_stack3_seed<k>.npy`: the trained parameters before rounding, as for the
  `fab_*` files. The made plate is the rounded table (nearest of 45 and 135 degrees, or of 0, 45, 90, 135 degrees, modulo 180).

Round 4 (an ordinary lamp)
- `lamp.json`: ordinary-lamp numbers per seed: the stack and the single plate trained with random input phases and evaluated exactly under
  the lamp (accuracy, `delivered`, `correct_share`, smallest entry of the table `W`); the round-2 free plates evaluated under the lamp; the
  Monte Carlo check (exact table against the mean of 256 random-phase draws, 200 digits).
- `lamp_pol_stack3_seed<k>.npy`, `lamp_linear3_seed<k>.npy`: the trained parameters (free angles, no rounding), shape (plates, 96, 96), radians.
