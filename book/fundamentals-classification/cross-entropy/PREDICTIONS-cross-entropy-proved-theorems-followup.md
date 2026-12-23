# Follow-up prediction for P7

Written on 23 Dec 2026, after the first run of
[the predictions](PREDICTIONS-cross-entropy-proved-theorems.md) and before the rerun.

**First verdict, kept.** P7 itself held (gap `1.1e-16`). Its control did **not** fail: the median
gap of the scores (score, −score) was `3.5e-7`, far below the 0.1 asked for. The design was at
fault: over scores uniform in [−30, 30] both sigmoids are saturated at 0 or 1 for most draws.

**P7b.** The same 10 000-draw control with scores uniform in [−3, 3]. The control fails as it should
if the median gap between the share of "yes" of (score, −score) and the sigmoid is > 0.05, and the
share of (score, 0) still matches the sigmoid within 1e-12.
