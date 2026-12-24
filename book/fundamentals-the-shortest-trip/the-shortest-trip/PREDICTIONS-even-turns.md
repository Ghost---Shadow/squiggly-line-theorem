# Predictions for the even-turns runs

Written on 24 Dec 2026, before the runs, for the section "Do trained turns even out?" of
[`the_shortest_trip.ipynb`](the_shortest_trip.ipynb). The theorems are in
[`EvenTurns.lean`](EvenTurns.lean). CPU, one seed (0).

- **P1, plates.** Eight plates, the first at 0 and the last at a quarter turn, the seven between at
  random angles with every turn under a quarter turn. Gradient ascent on the logarithm of the light
  kept, step 0.05, 5000 steps. Held if the largest turn minus the smallest ends under 0.001 radians.
- **P2, turning layers.** Eight layers with random turns, loss `(total turn - quarter turn)² / 2`,
  gradient descent, step 0.05, 5000 steps. Held if the loss ends under 1e-10 and no difference between
  two layers' turns has moved by more than 1e-9.
