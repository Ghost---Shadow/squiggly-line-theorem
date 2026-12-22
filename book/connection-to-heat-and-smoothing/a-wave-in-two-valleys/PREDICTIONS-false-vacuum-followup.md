# Follow-up prediction for `false_vacuum.ipynb`

Written on 22 Dec 2026, after the first run and before the follow-up section was written or run. This file is not
edited after that run. The first predictions are in [`PREDICTIONS-false-vacuum.md`](PREDICTIONS-false-vacuum.md).

**Why a follow-up.** P4 of the first file failed: the test error had its largest value at `p = 78`, not between 16 and
24. Its twenty inputs were evenly spaced, and on evenly spaced inputs a sine of a high frequency takes the same values
as one of a low frequency, so the features past `p = 20` add nothing new and there is no size at which the model can
only just fit. That was a fault of the design. The first result stands as failed.

**P4b. With inputs at random places, the steepest fit is at the peak.** As P4, with one change: the twenty inputs are
drawn uniformly at random from `[0, 1)`, a new draw for each of the 20 repeats (seed 0), together with the noise. The
labels are `sin(2 π x) + 0.3 × noise`, the features `sin(2 π j x)` and `cos(2 π j x)` for `j = 1..p / 2` with
`p = 2, 4, ..., 80`, the fit with the smallest weights (`numpy.linalg.lstsq`), the test error the mean squared error on
2 000 uniform random inputs against the clean `sin(2 π x)`. Because single draws can be very large near the peak, the
curve is the **median** over the 20 repeats, for the test error and for the steepest slope of the fit (on 2 000 evenly
spaced inputs). P4b holds if the median test error has its largest value at `p` between 16 and 24, and the median
steepest slope has its largest value within 4 of the same `p`.

Reported with no prediction: the mean curves, and the median size of the weights at every `p`.
