# Follow-up predictions (written 23 Dec 2026, after the first run and before the rerun)

The first run failed one control and two hypotheses. Their verdicts stand and are reported on the page.
The thresholds of [PREDICTIONS-mixing.md](PREDICTIONS-mixing.md) are not changed. The corrected designs below
are new tests.

- **F-C6, the control of `averaged_model_is_no_steeper`.** The first control was designed wrongly: with
  g = [[1,3],[0,-1]] and the model "second coordinate" the two values cancel and the average is zero. The
  model meant was the first coordinate. Same move, model x0 (limit 1): the averaged slope is above 1.5.
- **F-H5, guidance with a denoiser that does not memorise.** In the first run the ideal denoiser of the
  examples ended every sample on a training example, so nothing could leave their hull. New denoiser: each
  example is a small Gaussian of spread 0.3 (the ideal denoiser of the smoothed data). Same classes, noise
  levels and starts. Prediction: the share of end points further than 0.05 outside the hull of the class's
  examples is at least 10 points higher at w = 3 than at w = 0, and the mean distance to the other class's
  centre rises from w = 0 to 1 to 3.
- **F-H7, mixup away from the threshold.** In the first run the mixup set had 510 rows against 500
  features, which is the worst place of double descent. New run: both fits use ridge penalty 1e-6, all else
  the same. Prediction: the mixup gap to the straight line is below 0.5 of the plain one, and the largest
  gradient length is smaller. Median over 20 draws.
