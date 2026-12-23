# Predictions for the three newly proved theorems

Written before the run of the new sections of `nearness_in_use.ipynb`. One seed (0).

## `nearest_neighbour_error_is_at_most_twice_the_best_error` (P1)

- Over 100000 random problems (2 to 20 regions, shares adding to one, minority chances between 0
  and 0.5), neighbour error minus 2R(1 − R) is never above 1e-12.
- When every region has the same minority chance the two sides agree to 1e-12.
- **Control.** The wrong claim "neighbour error is at most R" is broken in at least 99% of the problems.
- **The limit the theorem assumes** (not part of it): 5 regions on a line, 200000 training points,
  100000 test points, one neighbour. The measured error is within 0.01 of the average of 2m(1 − m).

## `k_means_can_stop_short_of_the_best` (P2)

- From the centres (2,0), (2,1) k-means stays there with cost 16; from (0,0.5), (4,0.5) with cost 1.
- For a rectangle w wide and 1 high the two costs are w² and 1, to 1e-12, for w from 0.25 to 4.
- Of 2000 random starts (two centres uniform in the rectangle of width 4), more than 2% end at cost 16.
- **Control.** For w below 1 the claim "the first place is worse than the second" fails at every width tried.

## `a_change_of_units_changes_the_nearest_neighbour` (P3)

- With the first coordinate multiplied by c, the nearest of (0,1) and (2,0) to the origin is (2,0)
  exactly when c is below 0.5 (200 values of c from 0.05 to 1, none wrong).
- **Control.** Multiplying both coordinates by the same c changes the nearest point in none of 10000
  random queries with two points; multiplying only the first by 1/4 changes it in at least 1% of them.
