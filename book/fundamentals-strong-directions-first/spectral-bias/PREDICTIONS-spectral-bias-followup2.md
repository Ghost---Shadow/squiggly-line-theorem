# Second follow-up prediction for `spectral_bias.ipynb`

Written on 23 Dec 2026, after the first run of the follow-up cells stopped at one control, and
before the rerun. [`PREDICTIONS-spectral-bias-followup.md`](PREDICTIONS-spectral-bias-followup.md) is
not changed.

**What failed.** The control of M1, "at 0.9 times the edge no run from rest is larger than its start
after 200 steps". The largest size was 2.78 times the start: with momentum an error that dies in the
end can overshoot first. The control stays on record as **failed**. M1 itself passed (2e-14). No
other new check had run.

**The corrected control.** M1b: at 0.9 times the edge, for momentum 0, 0.5 and 0.9, the largest size
over steps 100 to 200 is under the start, while at 1.1 times the edge (from rest) the size at step 60
is over 100 times the start.
