# Predictions for Nearness in use

Written before the first run of `nearness_in_use.ipynb`. Not edited after it. One seed
everywhere (`numpy.random.default_rng`, seed 0, one generator per section).

## Checks of the theorems

| # | Theorem | Number computed | Passes if | Control that must fail |
|---|---|---|---|---|
| C1 | `mean_is_the_best_centre_of_a_cluster` | over 2000 random clusters, cost at a rival centre minus cost at the mean | never below 0; equals count × squared distance of rival from mean to relative 1e-9 | with unsquared distances, some rival beats the mean in at least 30% of clusters |
| C2 | `reassigning_points_does_not_raise_the_cost` | over 200 point sets, new cost minus old cost after giving each point its nearest centre | never above 0 | giving each point a random centre raises the cost in at least 90% of sets |
| C3 | `cold_softmax_picks_the_top_score` | over 3000 random score lists and temperatures, 1 minus the top share, against the bound | never above the bound (tolerance 1e-12) | bound with the gap doubled is broken at least once |
| C4 | `softmax_of_cosine_equals_softmax_of_distance_for_unit_vectors` | largest share difference over 500 draws | at most 1e-10 | keys of lengths 0.5 to 2: largest difference above 0.01 |
| C5 | `softmax_of_overlap_equals_softmax_of_distance` | the same, keys of length 3, query of any length | at most 1e-10 | unequal key lengths: above 0.01 |
| C6 | `softmax_ignores_a_constant_added_to_every_score` | largest share change after adding a constant | at most 1e-10 | doubling every score changes a share by more than 0.01 |
| C7 | `overlap_of_unit_vectors_equals_one_minus_half_squared_distance` | largest gap between dot product and 1 − squared distance / 2 | at most 1e-12 | vectors not of length one: gap above 0.01 |
| C8 | `cross_entropy_slope_is_prediction_minus_label` | finite difference of the loss against sum of (share − label) × direction, 500 draws | largest difference at most 1e-6 | the formula with the label left out differs by more than 0.1 |
| C9 | `nearest_neighbour_error_is_at_most_slope_times_distance` | copy error minus slope limit × nearest distance, 30 random truths, 12000 queries | never above 0 | with half the slope limit, at least 1% of queries break the bound |

## Hypotheses (claims with no theorem)

- **H1, neighbours against the best possible.** Two classes, two Gaussians in the plane with
  known best possible error R. With 20000 training points and 20000 test points: (a) the
  1-nearest-neighbour error lies between R + 0.02 and 2R(1 − R) + 0.01; (b) the error of
  k = 141 neighbours is at most R + 0.01.
- **H2, units matter.** Add a second feature of pure noise with standard deviation 100 to a
  problem whose first feature decides the class. The 15-neighbour error is above 0.4 raw and
  within 0.03 of the one-feature error after dividing each feature by its standard deviation.
- **H3, dimension.** 1000 uniform points in a cube, 200 queries. Nearest distance over mean
  distance is below 0.1 in 2 dimensions and above 0.6 in 100.
- **H4, more data helps only in low dimension.** Going from 100 to 10000 points multiplies
  the mean nearest distance by at most 0.15 in 2 dimensions and at least 0.65 in 20.
- **H5, the control for H3.** Points on a flat 2-dimensional sheet placed in 100 dimensions
  have the nearest-to-mean ratio below 0.1.
- **H6, k-means stops.** All 200 runs (60 points, 5 centres) stop, with no point changing
  centre, within 100 rounds.
- **H7, the start matters.** 100 data sets of 5 blobs in the plane, 10 random starts each. In
  at least 50% of data sets the worst final cost is at least 1.2 times the best.
- **H8, spread-out starts (k-means++).** On the same data sets, the median final cost with
  k-means++ starts is below the median with random starts.
- **H9, the cost cannot choose the number of groups.** On one data set of 5 blobs, the best
  cost over 20 starts falls at every step from 1 to 12 centres.
- **H10, temperature.** 64 random unit keys in 16 dimensions as negatives. The share of the
  total push that lands on the most similar negative is at least 0.3 at temperature 0.05 and
  at most 0.05 at temperature 1 (mean of 500 draws).
- **H11, a contrastive loss pulls pairs together and spreads the rest.** 64 pairs of unit
  vectors in 3 dimensions, random at the start, gradient descent on the loss at temperature
  0.2. The mean squared distance within a pair ends below a quarter of its start value, and
  the mean squared distance between different pairs ends between 1.6 and 2.4.
