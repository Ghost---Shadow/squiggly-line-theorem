# Follow-up prediction, written before the rerun

H2 of [`PREDICTIONS-nearness-in-use.md`](PREDICTIONS-nearness-in-use.md) **failed**: with a noise
feature of standard deviation 100 and 5000 training points the raw 15-neighbour error was 0.187,
not above 0.4. The verdict stays.

The reason argued for it: 5000 points spread over a strip 250 wide are still so dense that the 15
neighbours lie within about 1 unit, the scale of the signal. The noise hurts only when the
neighbourhood is forced to be much wider than the signal. That needs louder noise (or fewer points).

- **H2b.** The same problem and the same 5000 training and 5000 query points, at noise standard
  deviations 1, 10, 100, 1000, 10000. The raw 15-neighbour error at 10000 is above 0.4, it never
  falls by more than 0.01 as the noise grows, and after dividing each feature by its standard
  deviation it is within 0.03 of the one-feature error at every noise level.
