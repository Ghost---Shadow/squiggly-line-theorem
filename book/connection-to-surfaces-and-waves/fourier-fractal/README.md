# Is a Fourier series a fractal?

> **Why it matters.** A curve with endless detail is easy to mistake for a fractal. The amplitudes
> decide whether it is one.
>
> **Where it fits.** A short aside to [Sums of waves and fractal curves](../the-wave-series/README.md).

## Short answer

Not automatically. A series of the form

```
Σ amplitude[i] · sin(frequency[i] · x + phase[i])
```

is **eligible** to be a fractal, but whether it is one depends entirely on how the amplitudes and frequencies are chosen.

## The test

A fractal passes three steps:

1. You see something spiky or wiggly.
2. You zoom in.
3. You see the same kind of spiky or wiggly thing again, at every zoom level.

Step 3 is where most Fourier series fail. Having infinitely many higher-frequency terms is not enough. They must also be **visible** at each zoom level.

## Why "infinitely many terms" isn't enough

When you zoom in by a factor k, the window is k times narrower, and the vertical scale zooms too. A wiggle only shows up if its height is a decent fraction of the window width. A wiggle that is 1/1000 of the window looks like a flat line.

- **Smooth case, e.g. Σ sin(nx)/n³.** After zooming 1000×, the terms near n = 1000 have height around 10⁻⁹, far smaller than the 10⁻³-wide window. You see a straight line. Zoom further and it gets flatter. Not a fractal.
- **Square wave, sin(x) + sin(3x)/3 + sin(5x)/5 + ...** Infinitely many terms, but the sum is flat between the jumps. The terms cancel, so there are no wiggles to see. Not a fractal.
- **Weierstrass-type series.** The wiggle at each scale stays a sizable fraction of the window, so you see wiggles at every zoom level. Fractal.

What you see under the microscope is the **sum**, not the individual terms.

## Recipe for a fractal

Use geometric sequences:

- amplitude[i] = r^i, with 0 < r < 1
- frequency[i] = s^i, with s > 1
- phase[i] = anything (zero or random)

Condition: **r · s > 1**.

- r < 1 makes the sum converge to a real, continuous curve.
- r · s > 1 means the wiggle at each scale shrinks more slowly than the scale itself, so it stays visible after zooming and rescaling.

This is the Weierstrass function. The graph's fractal dimension is

```
D = 2 + log(r) / log(s)
```

Example: r = 0.5, s = 3 gives D ≈ 1.37.

## The three regimes

| Amplitude decay | Result |
| --- | --- |
| Fast (r · s < 1) | Smooth. Zooming flattens it to a line. |
| In between (r < 1 < r · s) | Fractal. Dimension between 1 and 2. |
| None or growing (r ≥ 1) | Diverges. No function. A truncated sum is dominated by its top frequency and looks smooth below that scale. |

The fractal regime is a whole range of (r, s) values, not a knife-edge.

## Takeaway

- "Fourier series" does not imply fractal.
- Σ amplitude[i] · sin(frequency[i] · x + phase[i]) can be a fractal, for example the Weierstrass function.
- The same form also produces smooth curves, square waves, and divergent sums, depending on the amplitudes and frequencies.

## Audit of the connection (8 Dec 2026)

**Analogy.** This page is prose only: no Lean statement and no notebook. It is not counted as
evidence. See [the audit](../../what-is-not-here/an-audit-of-the-connections/README.md).

## Our contributions

Nothing new: this page explains the Weierstrass function in plain words.

- **Known.** The Weierstrass function (Weierstrass, 1872): a series with geometric amplitudes and frequencies whose product of ratios exceeds 1 has a fractal graph.
- **Known.** The fractal dimension formula for such graphs, a classical subject of which the page proves and measures nothing.
