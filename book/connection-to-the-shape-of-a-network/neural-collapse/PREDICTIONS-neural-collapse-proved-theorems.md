# Predictions for the two theorems of NearestMean.lean

Written before the run of the notebook section that checks them. Not edited afterwards. One seed.

**P1. `nearer_mean_is_the_one_with_the_larger_overlap`.** 100000 random draws of a feature and
two class means of equal length, in 2 to 20 dimensions. Expected: "the first mean is at least as
near" and "the first mean has at least as large an overlap" give the same answer in every draw
(0 disagreements).
Control (must fail): the same with the two lengths drawn separately from 0.5 to 1.5. Expected:
disagreements in at least 5 percent of the draws.

**P2. `class_means_measured_from_their_centre_add_to_zero`.** 2000 random sets of 2 to 20 class
means in 1 to 50 dimensions, centre = the mean of the class means. Expected: the length of the
sum of the differences is below 1e-10 in every draw.
Control (must fail): the centre is the mean over samples with class sizes drawn from 1 to 100
(unbalanced classes). Expected: the length of the sum is above 0.01 in at least 95 percent of the
draws.
