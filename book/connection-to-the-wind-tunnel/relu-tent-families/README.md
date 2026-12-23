# Tent waves and hinges: the two wave families with ReLUs

**In the repository:** the pictures and numbers come from
[`double_descent.ipynb`](double_descent.ipynb), in the section "the same
picture with ReLUs". The page with the sine waves is [`../../connection-to-double-descent/double-descent-as-the-travel-peak/README.md`](../../connection-to-double-descent/double-descent-as-the-travel-peak/README.md). There is no
Lean for this page.

> **Why it matters.** The comparison of waves by their height and frequency has a counterpart made of
> bent lines. Seeing it shows that the story does not depend on sines.
>
> **Where it fits.** The Geometry and Parameters claims for ReLU features with frozen first layers. It
> follows the bridge page and leads into [How many different features a ReLU layer has at the training
> points](../relu-rank/README.md).

The sine-wave picture compares waves of height 1 with waves of height `1/k`. This page asks what the same
picture looks like with ReLUs.

All three networks below are **somewhat exotic ReLU networks**. The first layers are set by hand and
frozen, and only the output layer is trained. A ReLU network as usually trained learns all its layers,
and nothing here says what that one does.

## Shared by all three

Each family is a different `hidden` function. The fit is the same: the smallest output weights that go
through the 20 noisy training points.

```python
import torch
from torch.nn.functional import relu

w = torch.linalg.pinv(hidden(x_train)) @ y_train   # train the output layer only
y = hidden(x) @ w                                   # x, x_train: (N, 1)
```

The code for the two tent families is shortened to frequencies 1 and 2. The pictures and numbers use
frequencies up to 256, with a shifted copy of each wave, as cosine has sine: 513 parameters.

## Tent waves of height 1

![Top: tent waves with 1, 2, 4 and 8 wiggles, all of height 1. Bottom: the fit with 513 parameters is close to zero almost everywhere, with a thin spike at each training point.](double-descent-relu-tent-flat.png)

```python
def hidden(x):
    # layer 1 (frozen): ReLUs
    # phase: the shift inside each ReLU says where it turns
    h1 = relu(x + 1)       # turns at -1
    h2 = relu(x)           # turns at  0
    h3 = relu(x + 0.5)     # turns at -0.5
    h4 = relu(x - 0.5)     # turns at  0.5

    # layer 2 (frozen): glue them into waves
    # frequency: more turns, closer together, make more wiggles
    # amplitude: both waves have height 1
    t1 = -1 + 2*h1 - 4*h2                   # frequency 1
    t2 =  1 - 4*h1 + 8*h3 - 8*h2 + 8*h4     # frequency 2

    return torch.cat([torch.ones_like(x), t1, t2], dim=1)
```

Every wave costs the same weight, so the fit piles up fast waves that cancel everywhere except at the
training points. It behaves like the blue sine waves.

## Tent waves of height `1/k`

![Top: tent waves with 1, 2, 4 and 8 wiggles and heights 1, 0.5, 0.25 and 0.125. Bottom: the fit with 513 parameters is a jagged line that follows the true curve through the training points.](double-descent-relu-tent-decaying.png)

```python
def hidden(x):
    # layer 1 (frozen): the same ReLUs
    h1 = relu(x + 1)
    h2 = relu(x)
    h3 = relu(x + 0.5)
    h4 = relu(x - 0.5)

    # layer 2 (frozen): the same waves
    # amplitude: wave k has height 1/k
    t1 = (-1 + 2*h1 - 4*h2) / 1                  # frequency 1
    t2 = ( 1 - 4*h1 + 8*h3 - 8*h2 + 8*h4) / 2    # frequency 2

    return torch.cat([torch.ones_like(x), t1, t2], dim=1)
```

The only change from the first family is the division by `k`. A fast wave now needs a large weight, and
the fit follows the true curve. **This is the closest ReLU equivalent of suppressing the high
frequencies.**

## Plain ReLU hinges

![Top: three ReLU hinges, switching on at -0.5, 0 and 0.5. Bottom: the fit with 513 parameters is a smooth curve through the training points that swings widely between some of them.](double-descent-relu-hinges.png)

```python
def hidden(x):
    # layer 1 (frozen): one ReLU per threshold
    # phase: b says where each ReLU turns on
    b = torch.linspace(-1, 1, 513)[1:-1]   # 511 thresholds
    # amplitude: every ReLU has slope 1
    # frequency: none, a single ReLU never wiggles
    h = relu(x - b)

    # no layer 2: the ReLUs are the features
    return torch.cat([torch.ones_like(x), x, h], dim=1)
```

There is no frequency to scale. A weight here is a change of slope, so small weights mean little bending.
The corners are too close together to see (the thresholds are 1/256 apart), and the curve swings
widely between noisy points.

## The numbers

Test error against the true curve (**measured**). The limits in the last column were written before the
run.

| family | the data set drawn | median of 300 data sets | predicted |
|---|---|---|---|
| tent waves, height 1 | 0.308 | 0.310 | at least 0.25: held |
| tent waves, height `1/k` | 0.030 | 0.079 | at most 0.05: held on the drawing, failed on the median |
| plain hinges | 0.105 | 0.579 | at most 0.1: failed |

The data set drawn is kinder than the median to the last two families, so its numbers are not typical.

## Our contributions

Two failed predictions on this page are original; the effect of feature scaling is known.

- **Negative result.** The prediction that tent waves of height 1/k reach a test error of at most 0.05 held on the data set drawn (0.030) and failed on the median of 300 data sets (0.079). **failed**.
- **Negative result.** The prediction that plain ReLU hinges reach a test error of at most 0.1 failed: 0.105 on the data set drawn and 0.579 in the median of 300. **failed**.
- **New measurement.** With 513 parameters and 20 noisy points, the median test error over 300 data sets is 0.310 for tent waves of height 1, 0.079 for height 1/k and 0.579 for hinges. **measured**.
- **Known.** The minimum-norm fit through the data depends on how the features are scaled: damping the high frequencies gives a gentler curve.
