# Rubber discs pressed from the walls: predictions and stop rule, written before any run

Written on 8 Dec 2026, before `../../book/connection-to-exotic-hardware-light-and-rubber/packed-discs/packed_discs.ipynb` exists. The model is section 3 of
`book/connection-to-exotic-hardware-light-and-rubber/packed-discs/README.md`; the proofs are in
`book/connection-to-exotic-hardware-light-and-rubber/packed-discs/PackedDiscs.lean`.

## The model that is run

- Equal discs in a frame, 96 by 96 for the square packing and the nearest honeycomb that
  fits the same frame. Left and bottom walls fixed. One piston per disc that touches the
  right wall or the top wall. Smooth contacts, each a linear spring of stiffness 1 along
  the line between centres; wall contacts along the wall's normal.
- Equilibrium is one linear solve. The contact pushes are linear in the piston pushes.
- Squeeze, axis and delay as in section 2 of the page. Gain 1.

## Part 1: the packing (no training, CPU)

- **D1, the square packing agrees with the theorems.** With random piston pushes in
  [0, 1]: every contact of row `r` carries the push of piston `r` within 1e-8; every disc
  has `squeeze_rows = 2 × (row push − column push)` and `squeeze_diagonal = 0` within
  1e-8; the mixed difference of the delays over 1000 random rectangles is below 1e-8.
  (Reason: Theorems 1, 2, 4.)
- **D2, even pressure on the honeycomb shows little.** With every piston pushed with the
  same force per length of wall, the median delay of the discs more than 10 discs from
  every wall is below 5% of the median delay when the top pistons alone are pushed with
  the same force. (Reason: Theorem 3, if the middle of the packing is evenly pressed.
  The walls of a honeycomb are not even, so the edge is left out. This can fail.)
- **D3, one piston on a honeycomb spreads in proportion to depth.** Push only the middle
  top piston. Take the vertical part of the load carried through each row; its spread
  (standard deviation across the row) at 16 rows down is between 1.6 and 2.4 times its
  spread at 8 rows down. (Reason, recollected: a spring honeycomb is an even elastic sheet
  at long range, and a point load on an elastic half-plane spreads in proportion to
  depth.) In the square packing the same spread is 0 at every depth (Theorem 1).
- **D4, few contacts would have to pull.** With random piston pushes in [0, 1] and no
  push beforehand: the square packing has no contact with a negative push (below
  −1e-9); the honeycomb has fewer than 5% of its contacts negative. The notebook also
  reports the smallest even push beforehand that closes every contact.

## Part 2: trained through the walls (graphics card)

Devices, each with the recipe, data, epochs and seeds of `PREDICTIONS-discs.md`
(4 epochs, seeds 0, 1, 2, scored on the mean test accuracy). The settings are the piston
pushes only (through a softplus), starting at random pushes in [0, 1]. The ceiling is
`disc_free` of `results/discs.json`, and `linear3` is the printed plate.

- **W1, the square packing along the polarizers is dark.** `square_aligned`: the share
  of light on the screen is below 1e-10 and the test accuracy is between 0.08 and 0.12.
  (Reason: Theorem 6.)
- **W2, the square packing on the diagonal learns something, far below the ceiling.**
  `square_diagonal`: test accuracy at least 0.20, and at least 0.10 below `disc_free`.
  (Reason: Theorem 7, a rank-one mask with 192 numbers.)
- **W3, the honeycomb beats the square packing.** `honeycomb` (rows along the first
  polarizer): test accuracy above `square_diagonal`. (Reason: its pushes spread, so its
  axes are not all along two directions. A guess; this can fail.)
- **W4, no wall-pressed plate reaches the printed plate.** Every device of this part is
  at least 0.05 below `linear3`.

## Stop rule

Part 1 is run once. Part 2 is run once with the recipe above, not tuned again; a failed
prediction is reported as failed. The same criterion is applied to every device.

## Verdict

Part 1, run on 8 Dec 2026 (`../../book/connection-to-exotic-hardware-light-and-rubber/packed-discs/packed_discs.ipynb`, numbers in `results/packed_discs.json`).
Part 2 was run the same day and is below.

- **D1 holds.** Largest errors: contacts 5.0e-14, squeeze 9.1e-14, diagonal 2.5e-16, mixed
  difference 8.9e-14 (threshold 1e-8). On the honeycomb the same checks give 0.76 and 0.90,
  so the check can fail.
- **D2 holds.** Interior median delay 0.0146 under even pressure against 1.731 under the
  top pistons alone: ratio 0.0084 (threshold 0.05). "Even" is per length of wall; with the
  same force per piston the ratio is 0.42.
- **D3 holds.** Spread 5.57 at 8 rows and 10.52 at 16 rows: ratio 1.89 (between 1.6 and
  2.4). Square packing: spread at most 7e-15 at every depth.
- **D4 holds.** Square: smallest contact push +5.9e-4. Honeycomb: 0.28% of contacts
  negative on average, 1.0% in the worst of 20 draws (threshold 5%).

Decisions the helper made, not in the text above: a piston counts as a contact of its
disc; the honeycomb has 110 rows, 10505 discs and 150 pistons (55 right, 95 top), against
192 for the square; D4 is judged on the worst of 20 seeded draws.

Part 2, run on 8 Dec 2026 (`../../book/connection-to-exotic-hardware-light-and-rubber/packed-discs/packed_discs_trained.ipynb`, numbers in
`results/packed_discs_trained.json`; nine runs, 18.8 minutes on the graphics card). Mean
test accuracy of three seeds; baselines from `results/discs.json`: `linear3` 0.879,
`disc_free` 0.923.

- **W1 holds.** `square_aligned`: light on the screen at most 9.0e-34, accuracy 0.104.
  Nothing trains: the largest gradient on a wall push is 1.8e-19.
- **W2 holds.** `square_diagonal`: 0.539 (0.557, 0.533, 0.528), which is 0.384 below
  `disc_free`.
- **W3 fails.** `honeycomb`: 0.147 (0.147, 0.148, 0.147), 0.392 below `square_diagonal`,
  not above it. It delivers 0.001 of the light against 0.046.
- **W4 holds.** The gaps to `linear3` are 0.774, 0.339 and 0.731.

Decisions the helper made, not fixed above: a honeycomb pixel reads the nearest disc
centre (2999 of the 10505 discs are read by no pixel); the delay has no cap (largest
trained delay 12.1 radians for the square packing, 8.3 for the honeycomb); 11% to 12% of
the trained honeycomb's contacts would have to pull, so that plate is outside what the
model allows without an even push first. The honeycomb was not also tried turned an
eighth of a turn; that was not in the predictions and was not run.
