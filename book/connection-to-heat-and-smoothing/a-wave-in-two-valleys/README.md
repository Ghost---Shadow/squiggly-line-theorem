# The false vacuum: a wave in two valleys

**Proofs:** [`SturmCount.lean`](SturmCount.lean) and [`FalseVacuum.lean`](FalseVacuum.lean), the second of which reuses [`SineCloser.lean`](../../the-squiggly-line-theorem/the-sine/SineCloser.lean).
**Experiments:** [`false_vacuum.ipynb`](false_vacuum.ipynb), with the predictions written before the run in [`PREDICTIONS-false-vacuum.md`](PREDICTIONS-false-vacuum.md) and, for one follow-up, in [`PREDICTIONS-false-vacuum-followup.md`](PREDICTIONS-false-vacuum-followup.md).
**In the repository:** the chapter [Double descent](../../connection-to-double-descent/double-descent/README.md) has the curve this page is compared with, and the page [Mode connectivity](../../connection-to-the-shape-of-a-network/mode-connectivity/README.md) has a loss with two valleys.

> **Why it matters.** A ball resting in a shallow valley beside a deeper one is a squiggly energy curve.
> This page asks what a wave does there.
>
> **Where it fits.** An aside from physics that reuses the sine results. It is not a step of the
> argument.

> The picture shows a curve of energy. A ball rests in a shallow valley, called the false
> vacuum. To its right is a hump, and beyond the hump a deeper valley, the true vacuum.
> The author's reading (19 Dec 2026): "the picture is of double descent and if we unpack
> the underlying quantum mechanics we should observe squiggly lines."
>
> The second half is right, and in the textbook model it is exact. The quantum mechanics
> under the picture is a wave. On the floor of each valley the wave is a sine, its
> frequency is `√(2 × (energy − floor))`, and the squiggly line theorem for sines holds
> for it as it stands. The deeper valley has the squigglier wave. Under the hump the wave
> does not squiggle at all: it is two exponentials and crosses zero at most once.
>
> The first half does not hold up. The picture has a position along its horizontal axis,
> and double descent has the size of the model. Three tests of the reading were run. If the squiggles of the wave were what is under a double descent curve, the wave would be at its squiggliest at the hump; it is at its least squiggly there, in all 44 waves that reach over it (that prediction **failed**). The fit of a double descent run, by contrast, was at its steepest exactly at its peak. Against the number of parameters the best energy only comes down. Against time the mean loss of a noisy descent comes down twice with no hump between. What the two curves share is a shape.
>
> What the picture does share with training is exact: the resting place of gradient
> descent with noise on a loss with two valleys is the lowest wave of a problem of the
> same kind, and the time a noisy ball spends in the shallow valley is set by the next
> energy of that problem.
>
> **Is it dangerous?** No. The judgement is in Section 12.

**How to read this page.** Section 1 is the idea in one picture. Section 2 fixes the
notation, with the standard names beside the book's words. Section 3 is an example you
can do by hand. Sections 4 to 8 are five theorems, the one with the most under it first:
the squiggly line theorem for the wave, the sine in a valley, no squiggle under the hump,
no hump against the number of parameters, and the wave of noisy descent. Section 9 is the
smooth picture, measured. Section 10 asks whether the picture is double descent. Section
11 is what to do with it, and Section 12 is the judgement call.

**Prerequisites.** **You need:** the chapter [The theorem for sines](../../the-squiggly-line-theorem/the-sine/README.md).
Section 10 uses the chapter [Double descent](../../connection-to-double-descent/double-descent/README.md), and
Section 8 the page [Smoothing: what blurring a curve buys and what it costs](../heat/README.md).

**Markers.** Each statement is marked. **Proved**: checked by Lean in the file above.
**Measured**: a number from the notebook. **Recollected**: from the literature, not checked
here. **Argued**: a reason in words. **Open**: not known. A prediction that was written
before a run and did not hold is reported as **failed**.

## 1. The idea in one picture

The picture is the standard drawing of a false vacuum (**recollected**: Coleman 1977
[@coleman1977fate]). The height of the curve is an energy, and the horizontal axis is the
value of a field. With one particle in place of the field, the horizontal axis is a
position, and the quantum mechanics is one equation for a wave `ψ` (**recollected**: any
textbook, for example Griffiths and Schroeter 2018 [@griffiths2018introduction]). In
units where the mass and Planck's constant are 1:

$$-\tfrac12\,\psi''(x) + V(x)\,\psi(x) = E\,\psi(x)$$

Here `V` is the curve of the picture, the **landscape**, and `E` is the energy of the
wave. Where the energy is above the landscape the wave bends back towards zero, and so
it squiggles. Where the energy is below the landscape the wave bends away from zero, and
so it cannot squiggle.

![The smooth landscape as a black curve: a shallow valley near x = -3 labelled false valley, a hump near x = 0, and a deeper valley near x = 3 labelled true valley. Three waves are drawn at the heights of their energies. The wave of energy 2.7 is one bump in the true valley and flat elsewhere. The wave of energy 16.8 squiggles in the false valley and is flat elsewhere. The wave of energy 40.4, above the hump, squiggles everywhere, most slowly over the hump and fastest over the true valley.](two-valleys-diagram.png)

***Measured**: three waves of the smooth landscape, solved on a grid by [`false_vacuum.ipynb`](false_vacuum.ipynb) and drawn at the heights of their energies (their sizes are scaled to be seen). Blue: a wave that lives in the true valley. Orange: a wave that lives in the false valley; it dies away under the hump. Purple: a wave with its energy above the hump, whose squiggles are widest over the hump and narrowest over the true valley.*

## 2. Setting and notation

| The book's word | Standard name | Symbol here | Meaning |
|---|---|---|---|
| the landscape | the potential | `V` | the curve of the picture: an energy at every position |
| the wave | a stationary state, an eigenfunction, the wavefunction | `ψ`, `wave` | a solution of the equation above |
| the energy of the wave | an eigenvalue, an energy level | `E`, `energy` | one number per wave |
| the false valley | the false vacuum, a metastable state, a local minimum | `false_floor` | the shallow valley |
| the true valley | the true vacuum, the global minimum | `true_floor` | the deeper valley |
| the hump | the potential barrier | `top` | the part of the landscape between the valleys |
| frequency | the local wavenumber | `k`, `frequency` | `√(2 × (energy − floor))` on a flat floor |
| decay rate | the decay constant of an evanescent wave | `κ`, `decay_rate` | `√(2 × (top − energy))` under a flat hump |
| getting through the hump | tunnelling, barrier penetration | `share_that_gets_through` | the wave is not zero on the far side |
| a zero of the wave | a node | | a place where the wave crosses zero |
| trial waves | a variational basis, the Rayleigh-Ritz method | | the lowest energy that a family of waves can reach |
| noisy descent | Langevin dynamics, gradient descent with noise | `temperature` | a step down the slope plus a random kick |
| the wave problem of noisy descent | the Fokker-Planck equation in its Schrödinger form | `wave_potential` | Section 8 |

The two landscapes of this page, as pseudocode:

```python
def flat_pieces(x):                 # the model of the proofs; walls at -4 and 4
    if x < -1: return 5.0           # the floor of the false valley
    if x <= 1: return 30.0          # the top of the hump
    return -5.0                     # the floor of the true valley

def smooth(x):                      # the picture
    return 30 * ((x / 3) ** 2 - 1) ** 2 - 5 * (x / 3)

def noisy_descent_step(x, step, temperature):
    return x - step * slope(x) + (2 * step * temperature) ** 0.5 * torch.randn(())
```

## 3. An example you can do by hand

Take the flat pieces above and a wave of energy 13.

- **In the false valley** the energy is 8 above the floor, so the frequency is
  `√(2 × 8) = 4`. Half a wave is `π / 4 = 0.79` long.
- **In the true valley** the energy is 18 above the floor, so the frequency is
  `√(2 × 18) = 6`. Half a wave is `π / 6 = 0.52` long. The deeper valley has the
  squigglier wave.
- **Under the hump** the energy is 17 below the top, so the decay rate is
  `√(2 × 17) = 5.83`. The hump is 2 wide, and a decaying wave that enters it comes out
  `e^(−5.83 × 2) = 0.0000086` times as large.
- **The squiggly line theorem.** With amplitude 1, the steepest slope in the false valley
  is `1 × 4 = 4`. A data point whose label is 0.5 away from the wave, straight up, is at
  least `0.5 / √(1 + 4²) = 0.12` away from the curve, and at most `π / 4 = 0.79` away.

## 4. Theorem 1: the wave in a valley obeys the squiggly line theorem

```lean
theorem the_wave_in_a_flat_valley_obeys_the_squiggly_line_theorem
    (amplitude energy floor : ℝ)
    (energy_is_above_the_floor : floor < energy)
    (phase : SinePhase amplitude (√(2 * (energy - floor))))
    (data_point : DataPoint ℝ)
    (label_in_band : IS_IN_SINE_BAND amplitude (GET_LABEL data_point)) :
    let frequency := √(2 * (energy - floor))                 -- how fast the wave squiggles on this floor
    let wave := (MAKE_RANDOM_PHASE_SINE amplitude frequency).eval phase
    let vertical_error   := GET_VERTICAL_ERROR wave data_point
    let nearest_distance := GET_NEAREST_DISTANCE wave data_point
    let slope_bound      := √(1 + (amplitude * frequency) ^ 2)  -- Pythagoras: 1 across, the steepest slope up
    let lower_bound      := vertical_error / slope_bound
    let upper_bound      := PI / frequency                       -- half a wave
    lower_bound ≤ nearest_distance ∧ nearest_distance ≤ upper_bound := by
```

*Read aloud:* on the floor of a valley, take the wave with its amplitude and the
frequency `√(2 × (energy − floor))`, and a data point whose label is inside the band of
the wave. The nearest distance from the point to the wave is at least the vertical error
divided by `√(1 + (amplitude × frequency)²)`, and at most `π / frequency`.

**What it says.** This is the theorem of the chapter
[The theorem for sines](../../the-squiggly-line-theorem/the-sine/README.md) with nothing changed. The only new thing is
where the frequency comes from: it is read off the energy and the floor. So the author's
"we should observe squiggly lines" is true in the strict sense of the book: the wave in
each valley is a sine, and both bounds on its nearest distance fall like
`1 / frequency`, which is `1 / √(2 × (energy − floor))`. A higher energy or a deeper
valley brings the wave closer to every point of its band.

**Why it is true.** Theorem 2 says the wave is a sine with that frequency. The theorem
for sines does the rest (**proved**, by applying it).

![Two panels. Left: for 300 draws, the nearest distance divided by its lower bound, all at or above 1, and divided by its upper bound, all at or below 1, against the vertical error, on a log axis with a dashed line at 1. Right: along one wave, the squared slope plus the squared frequency times the squared wave is a flat line at 1, and the control without the squared frequency swings between 0.1 and 1.](sandwich-for-the-wave.png)

***Measured** by the sections C2 and C3 of [`false_vacuum.ipynb`](false_vacuum.ipynb). Left: 300 waves on a floor with random amplitude, energy and phase, and one data point each. Blue: the nearest distance over its lower bound, never under 1 (smallest 1.0006). Green: the nearest distance over `π / frequency`, never over 1 (largest 0.78). The mean vertical error was 0.90 and the mean nearest distance 0.23. The control, a claim that the nearest distance is at least the vertical error, was wrong in every draw. Right: the quantity of Theorem 2 that stays constant along the wave (green, to 8e-16), and the control without the squared frequency (grey).*

## 5. Theorem 2: on the floor of a valley the wave is a sine, and a deeper valley makes it squigglier

```lean
theorem in_a_flat_valley_the_wave_is_a_sine
    (amplitude phase energy floor : ℝ)
    (energy_is_above_the_floor : floor < energy)
    (position : ℝ) :
    let frequency := √(2 * (energy - floor))                 -- higher energy or a lower floor: more squiggles
    let angle := fun place : ℝ => frequency * place + phase
    let wave := fun place : ℝ => amplitude * Real.sin (angle place)
    let slope := fun place : ℝ => amplitude * frequency * Real.cos (angle place)
    let bend := -(frequency ^ 2) * wave position             -- the second derivative of the wave
    let wave_has_the_slope := HasDerivAt wave (slope position) position
    let slope_has_the_bend := HasDerivAt slope bend position
    let left_side := -bend / 2 + floor * wave position       -- kinetic plus potential part
    let the_equation_holds := left_side = energy * wave position
    wave_has_the_slope ∧ slope_has_the_bend ∧ the_equation_holds := by
```

*Read aloud:* take `amplitude × sin(frequency × x + phase)` with the frequency
`√(2 × (energy − floor))`. Its slope is `amplitude × frequency × cos`, its bend is
`−frequency²` times the wave, and it solves the equation of Section 1 on that floor.

Two more statements stand beside it. `a_deeper_valley_makes_a_squigglier_wave`: at the
same energy the frequency over the lower floor is the larger one.
`the_steepest_slope_of_the_wave_is_amplitude_times_frequency`: the squared slope plus
`frequency²` times the squared wave is `(amplitude × frequency)²` at every place, so the
slope never exceeds `amplitude × frequency` (both **proved**).

**What it says.** The squiggliness of the wave is a readout of the landscape: where the
landscape is low the wave is fast, and where it is high the wave is slow. The frequency
is the dial of the chapter on sines, and the landscape sets it.

**Why it is true.** Differentiate a sine twice and it comes back with the factor
`−frequency²`. The equation then asks for `frequency² / 2 + floor = energy`.

![Three panels. Top: the flat-pieces landscape, a floor at 5, a hump at 30 and a floor at -5, with four waves at their energies: one bump in the true valley at energy -4.5, squiggles in the true valley at 7.6, squiggles in the false valley at 17.4, and squiggles everywhere at 40.5, widest over the hump. Bottom left: the wave of energy 17.4 with the fitted sine as markers on it in the false valley and zero in the true valley. Bottom right: the size of the same wave under the hump on a log axis, a straight falling line from 0.03 to 0.000002 with the two exponentials as markers on it.](flat-pieces.png)

***Measured** by the section C6 of [`false_vacuum.ipynb`](false_vacuum.ipynb): the flat-pieces landscape solved on a grid of 4 000 points. Top: four of its waves at their energies. Bottom left: one wave with the sine of Theorem 2 fitted on each floor (markers). Bottom right: the same wave under the hump with the two exponentials of Theorem 3 (markers); the straight line on the log axis is the decay. The `n`-th wave had `n` zeros for all 60 waves, and no wave had more than one zero under the hump. One part of this check **failed** as written: the sine with the proved frequency left a residual of up to 0.0014 of the wave where 0.001 was allowed, in 14 of 114 fits. Computed after the run, with no prediction: the grid has a slightly different frequency of its own, and with that one the largest residual is 7.5e-12.*

## 6. Theorem 3: under the hump the wave does not squiggle

```lean
theorem under_a_flat_hump_the_wave_crosses_zero_at_most_once
    (growing_part decaying_part decay_rate : ℝ)
    (decay_rate_pos : 0 < decay_rate)
    (first_zero second_zero : ℝ)
    (the_zeros_differ : first_zero ≠ second_zero)
    (wave_is_zero_at_the_first :
      growing_part * Real.exp (decay_rate * first_zero)
        + decaying_part * Real.exp (-(decay_rate * first_zero)) = 0)
    (wave_is_zero_at_the_second :
      growing_part * Real.exp (decay_rate * second_zero)
        + decaying_part * Real.exp (-(decay_rate * second_zero)) = 0) :
    let there_is_no_growing_part := growing_part = 0
    let there_is_no_decaying_part := decaying_part = 0
    there_is_no_growing_part ∧ there_is_no_decaying_part := by
```

*Read aloud:* under a flat hump the wave is a growing exponential plus a decaying one. If
such a wave is zero at two different places, both parts are zero: the wave is zero
everywhere.

`under_a_flat_hump_the_wave_is_two_exponentials` says that the two exponentials with the
rate `√(2 × (top − energy))` solve the equation there.
`through_a_flat_hump_the_wave_shrinks_by_the_exponential_of_rate_times_width` says that
the decaying wave a width further on is `e^(−rate × width)` times what it was, and
`a_taller_hump_has_a_faster_decay` that the rate grows with the height of the hump (all
**proved**).

**What it says.** The hump is the one part of the picture where there is no squiggly
line. The wave is not zero on the far side, and that is the tunnelling that lets a false
vacuum decay; what gets through falls as the exponential of the width times the rate
(the standard result for a smooth hump sums the rate across it; **recollected**
[@coleman1977fate], and Section 9 measures it).

**Why it is true.** Where the energy is below the landscape, the bend of the wave has the
sign of the wave, so the wave curves away from zero. For the count of zeros: multiply
each of the two equations by its growing exponential. Both say that the growing part
times `e^(2 × rate × place)` is minus the decaying part, at two different places, and the
exponential takes different values there.

![The logarithm of the amplitude ratio across the hump against minus the summed decay rate, for five waves. The points lie on a straight line of slope 0.55. A dashed line of slope 1 is drawn for comparison and crosses it.](through-the-hump.png)

***Measured** by the section P5 of [`false_vacuum.ipynb`](false_vacuum.ipynb): five waves of the smooth landscape that live in the false valley. The prediction, a slope between 0.7 and 1.3, **failed**: the slope is 0.55. Computed after the run, with no prediction: the amplitude on the true side was read at its largest point, which for these waves is at the top of the hump, so only about half of the hump lay between the two readings. Read past the far edge of the hump, the slope is 1.007. For a flat hump the share is exact (Theorem 3; checked to 6e-15 in the section C5).*

## 7. Theorem 4: more trial waves never raise the lowest energy

```lean
theorem more_trial_waves_never_raise_the_lowest_energy
    {TrialWave : Type*}
    (energy_of : Model TrialWave)
    (smaller_family larger_family : Set TrialWave)
    (the_smaller_is_inside_the_larger : smaller_family ⊆ larger_family)
    (the_smaller_is_not_empty : smaller_family.Nonempty)
    (the_energy_has_a_floor : BddBelow (energy_of '' larger_family)) :
    let lowest_energy_of_the_smaller := sInf (energy_of '' smaller_family)
    let lowest_energy_of_the_larger := sInf (energy_of '' larger_family)
    lowest_energy_of_the_larger ≤ lowest_energy_of_the_smaller := by
```

*Read aloud:* take a family of trial waves and a larger family that contains it. The
lowest energy over the larger family is at most the lowest energy over the smaller one.

**What it says.** If the horizontal axis were the size of a model, the natural model
here is a family of trial waves, and its size is how many there are. Against that size
the best energy only comes down (**recollected**: MacDonald 1933
[@macdonald1933successive]). A curve that only comes down has no hump, so the energy
against the number of parameters is not a double descent curve. It is the same fact as
for a training loss: a larger model that contains the smaller one never trains to a
higher loss. Double descent is about the test error.

**Why it is true.** The lowest value over more candidates cannot be higher.

![The lowest energy minus the ground energy against the number of trial sines from 1 to 80, on a log axis. For the nested families it falls steadily from 26 to 0.00001 and stays there. For the control with sines picked at random it moves up and down between 0.1 and 200. A dashed line marks the ground energy at zero.](energy-against-trial-waves.png)

***Measured** by the section C7 of [`false_vacuum.ipynb`](false_vacuum.ipynb), on the smooth landscape. Blue: the lowest energy that the first `N` sines can reach, minus the ground energy from the grid. It never rose (largest rise 1e-13) and ends 0.00001 above the ground energy. Grey: the control, `N` sines picked at random at every `N`, so that the families are not nested; it rose 40 times. Green: the ground energy.*

## 8. Theorem 5: the resting place of noisy descent is a wave at energy zero

```lean
theorem the_resting_place_of_noisy_descent_is_a_wave_at_zero_energy
    (loss slope_of_loss : RealFunction)
    (curvature temperature position : ℝ)
    (temperature_pos : 0 < temperature)
    (the_loss_has_its_slope :
      ∀ place, HasDerivAt loss (slope_of_loss place) place)
    (the_slope_has_its_curvature :
      HasDerivAt slope_of_loss curvature position) :
    let wave := fun place : ℝ => Real.exp (-loss place / (2 * temperature))
    let factor := fun place : ℝ => -slope_of_loss place / (2 * temperature)  -- the slope of the exponent
    let slope_of_wave := fun place : ℝ => factor place * wave place
    let steep_term := slope_of_loss position ^ 2 / (4 * temperature ^ 2)     -- the factor squared
    let curved_term := curvature / (2 * temperature)                         -- minus the slope of the factor
    let wave_potential := steep_term - curved_term           -- steep places and hilltops are high, valley floors are low
    let bend := wave_potential * wave position
    let wave_has_the_slope := HasDerivAt wave (slope_of_wave position) position
    let slope_has_the_bend := HasDerivAt slope_of_wave bend position
    wave_has_the_slope ∧ slope_has_the_bend := by
```

*Read aloud:* take any loss with a slope and a curvature, and a temperature. The function
`e^(−loss / (2 × temperature))` has the bend `wave_potential × wave`, where
`wave_potential` is the squared slope over `4 × temperature²` minus the curvature over
`2 × temperature`.

**What it says.** This is where the picture meets training. Read the landscape as a loss
and the ball as the weights. Gradient descent with noise at a fixed temperature settles
into the distribution `e^(−loss / temperature)`, and its square root is the wave of the
theorem: a solution of the equation of Section 1 at energy zero, in a landscape made from
the slope and the curvature of the loss. The other waves of that problem have higher
energies, and each energy is the rate at which one pattern of the distribution dies out
(**recollected**: Risken 1989 [@risken1989fokker]). The lowest of them above zero is the
rate of the slowest thing that happens, and with two valleys that is the ball leaving the
shallow one. Its size is Kramers' formula, the exponential of the height of the hump over
the temperature (**recollected**: Kramers 1940 [@kramers1940brownian]). So the
quantum mechanics that describes training on a loss with two valleys is real, and it is
not the quantum mechanics of the picture: the ball crosses the hump because the noise
kicks it over, and nothing tunnels.

**Why it is true.** The chain rule, twice.

![Three panels. Left: the loss with two valleys and its resting wave, which has a small bump in the false valley and a large one in the true valley; below it the wave potential, which dips below zero at both valley floors and is positive between them. Middle: a histogram of the times 4 000 walkers took to reach the true valley, falling off like an exponential, with the mean 56.5 and one over the first energy, 50.2, marked. Right: the loss against time on a log time axis; the mean over 4 000 walkers falls from 50 to a plateau near 8 and then falls again to 1.6, and three single walkers are drawn faint behind it with spikes.](noisy-descent.png)

***Measured** by the sections C8, P6 and P7 of [`false_vacuum.ipynb`](false_vacuum.ipynb): the smooth landscape as a loss, temperature 5. Left: the resting wave `e^(−loss / (2 × temperature))` and the wave potential of Theorem 5; on the grid the lowest energy of that problem is zero to 0.00003. Middle: the times at which walkers started on the floor of the false valley first reached the floor of the true one. Right: walkers started high on the left wall. Black: the mean loss, which comes down twice. Faint: three single walkers, whose loss spikes whenever one climbs the hump.*

## 9. The smooth picture, measured

The smooth landscape is `30 × ((x / 3)² − 1)² − 5 × (x / 3)`. Its false valley is at
`x = −2.94` with the height 4.95, its hump at `x = −0.13` with the height 30.10, and its
true valley at `x = 3.06` with the height −5.05. It was solved on a grid of 4 000 points
for its lowest 60 waves. Everything in this section is **measured**, on that one
landscape.

- **The frequency follows the landscape.** For a smooth landscape the standard
  approximation is that the wave has the local frequency `√(2 × (energy − V))`
  (**recollected** [@griffiths2018introduction]). It was measured from the distance between
  neighbouring zeros, for all 697 pairs of neighbouring zeros that lie well inside a
  valley, in the lowest 40 waves. Every pair was within 10% of the formula; the median
  gap was 0.02% and the worst 1.1%.
- **The `n`-th wave has `n` zeros.** This half of the same prediction **failed** as
  written: the count came out as 0 and 2 for the waves number 2 and 3. Computed after the
  run, with no prediction: the rule for counting, written before the run, drops a sign
  change where the wave is under 1e-10 of its largest size, and these two waves have a
  real zero in a place where they are 6e-12 to 9e-12 of it. With every sign change
  counted they have 2 and 3 zeros, but then the lowest wave gets one zero too many, from
  a sign change of rounding where it is 9e-42 of its largest size. Neither rule counts
  all 40 waves right on this grid, where a wave that lives in one valley is next to
  nothing in the other. The prediction is recorded as failed, and the statement itself
  (a classical theorem) is not tested by it. On the flat pieces the same count came out
  right for all 60 waves (Section 5).
- **Under the hump there is no squiggle: held.** Each of the 12 waves with an energy at
  least 2 under the top of the hump has at most one zero between the two edges of the
  hump.
- **What gets through the hump: failed as written.** The figure of Section 6 has the
  numbers and the reason.

![Two panels. Left: the measured local frequency, pi over the distance between two neighbouring zeros, against the square root of twice the energy minus the landscape at their midpoint, for 697 pairs; the points lie on the line of equality inside a shaded band of 10 per cent, from 4 to 14. Right: the number of zeros under the hump for the waves number 0 to 11, which is 0 or 1 for every one, with a dashed line at 1.](local-frequency.png)

***Measured** by the sections P1 and P2 of [`false_vacuum.ipynb`](false_vacuum.ipynb), on the smooth landscape. Left: each point is one pair of neighbouring zeros of one wave. Green: the formula, with a band of 10%. Right: the zeros that each of the 12 lowest waves has under the hump; none has more than one.*

### Proved for any continuous landscape: the count of zeros and their spacing

The two measurements above have classical theorems behind them (Sturm), and these are **proved** in
[`SturmCount.lean`](SturmCount.lean) for every continuous landscape, for the equation on the line (not for the grid).

```lean
theorem a_wave_between_two_walls_has_as_many_zeros_as_there_are_energies_below_it
    (potential : ℝ → ℝ) (potential_is_continuous : Continuous potential)
    (left_wall right_wall energy : ℝ) (the_walls_are_apart : left_wall < right_wall)
    (wave slope : ℝ → ℝ)
    (wave_solves : SOLVES_BETWEEN (fun x => 2 * (energy - potential x))
      left_wall right_wall wave slope)
    (zero_at_the_left_wall : wave left_wall = 0)
    (zero_at_the_right_wall : wave right_wall = 0)
    (the_wave_is_not_nothing : slope left_wall ≠ 0) :
    let zeros := {x ∈ Ioo left_wall right_wall | wave x = 0}
    let energies_below := {lower | lower < energy
      ∧ IS_AN_ENERGY_OF potential left_wall right_wall lower}
    zeros.Finite ∧ energies_below.Finite ∧ zeros.ncard = energies_below.ncard := by
```

*Read aloud:* take a wave that is zero at two walls and is not zero everywhere. The number of places between the walls
where it is zero is the number of lower energies at which some wave fits between the same walls.

So the lowest wave has no zero, the next has one, and the `n`-th, counted from 0, has `n`
(`the_wave_number_n_between_two_walls_has_n_zeros`, **proved** for a list of all the energies in rising order). **Why it
is true.** Follow the angle of the point (slope, wave) from the left wall. The wave is zero where the angle is a multiple
of `π`, and the angle passes such a multiple only upwards. A higher energy turns the angle further at the right wall,
continuously, so between the lowest energies and this one the angle arrives there at `π, 2π, ...` once each.

```lean
theorem neighbouring_zeros_are_half_a_wave_apart_in_a_smooth_landscape
    (potential : ℝ → ℝ) (potential_is_continuous : Continuous potential)
    (energy first_zero next_zero slowest fastest : ℝ) (they_are_apart : first_zero < next_zero)
    (slowest_is_positive : 0 < slowest) (fastest_is_positive : 0 < fastest)
    (wave slope : ℝ → ℝ)
    (wave_solves : SOLVES_BETWEEN (fun x => 2 * (energy - potential x))
      first_zero next_zero wave slope)
    (zero_first : wave first_zero = 0) (zero_next : wave next_zero = 0)
    (the_wave_is_not_nothing : slope first_zero ≠ 0)
    (no_zero_between : ∀ x ∈ Ioo first_zero next_zero, wave x ≠ 0)
    (frequency_is_between : ∀ x ∈ Icc first_zero next_zero,
      slowest ^ 2 ≤ 2 * (energy - potential x) ∧ 2 * (energy - potential x) ≤ fastest ^ 2) :
    let gap := next_zero - first_zero
    let shortest_half_wave := π / fastest
    let longest_half_wave := π / slowest
    shortest_half_wave ≤ gap ∧ gap ≤ longest_half_wave := by
```

*Read aloud:* take two neighbouring zeros of a wave. If `√(2 × (energy − potential))` stays between a slowest and a
fastest frequency on the stretch, the gap between the zeros is at least half the fastest wave and at most half the
slowest (**proved**). On a short stretch the two are close, which is why the local frequency matches
`√(2 × (energy − V))`. The theorem bounds the gap; it does not say the frequency is exactly that value at a point.

### Three predictions written again

Three predictions of the first run failed through their wording, and stand as failed. Each was written again, with the
fault named, before a second run on landscapes and a grid not used before
([`PREDICTIONS-false-vacuum-rewritten.md`](PREDICTIONS-false-vacuum-rewritten.md),
[`false_vacuum_rewritten.ipynb`](false_vacuum_rewritten.ipynb), **measured**). All three held. The count of zeros
was also run on the first run's own landscape, beside the two new ones. The first and third are exact properties
of the grid equation, so they test the code and not the physics.

- **The count of zeros.** With the state computed as ratios of neighbouring grid values from both walls, so that no value
  is dropped for being small, the `n`-th state had `n` zeros for the lowest 40 states of three landscapes. The plain sign
  changes of the computed vector were wrong for some states.
- **What gets through the hump.** Read past the far edge of the hump, on two new landscapes, the slope was 1.002 (6
  states) and 1.006 (7 states). The old reading gave 0.542 and 0.546.
- **The flat pieces.** On a new set of flat pieces and 3 000 points, the sine with the grid's own frequency left a
  residual of at most 7.3e-12 over 114 fits, against 2.5e-03 with the frequency of the equation.

![Two panels, one for each new landscape: the logarithm of what gets through the hump against minus the summed decay rate. Read past the far edge, the points lie on a line of slope 1.00 and 1.01; read anywhere past the top, on a line of slope about 0.55.](through-the-hump-again.png)

***Measured** by [`false_vacuum_rewritten.ipynb`](false_vacuum_rewritten.ipynb): the reading past the far edge (blue)
and the old reading (grey) on the two new landscapes.*

## 10. Is the picture double descent?

The reading can be tested, because it says where the squiggles should be.

**The reading as a number.** At the peak of double descent the fit is at its most
extreme; the chapter [Double descent](../../connection-to-double-descent/double-descent/README.md) calls it the
peak of the travel. A small run here agrees (**measured**, the follow-up): with twenty inputs at random places, the test error and the steepest slope of the fit both peak at 20 weights, the size at which the model can only just fit (medians over 20 draws: a slope of 62 800 at the peak against 6.2 with 2 weights and 213 with 80). If the picture were a double
descent curve with the wave under it, the wave should be at its squiggliest at the hump.
The prediction was written that way before the run, with the note that Theorem 2 says
the opposite. It **failed**: of the 44 waves with an energy at least 3 above the hump,
the local frequency was largest at the hump in none and smallest there in all 44. It was
largest over the floor of the true valley in all 44. The wave is squiggliest where the
curve is lowest.

**Against the number of parameters.** Theorem 4 was checked on the smooth landscape with
1 to 80 trial sines. The lowest energy never rose (the figure of Section 7). With the
number of parameters on the horizontal axis there is one descent.

**Against time.** A noisy descent was run on the landscape as a loss, at temperature 5,
with 4 000 walkers started high on the left wall. The mean loss fell from 54 to a
plateau near 8 while the walkers sat in the false valley, and then to 1.6 as they
crossed; 61% were on the true side at the end. From one block of time to any later block
it never rose by more than 0.7% of its total fall (predicted: under 5%; **held**). So
against time there are two descents and no hump. The hump is in the loss of a single
walker as it crosses, which is the loss against position again.

**The time in the false valley.** Walkers started on the floor of the false valley
reached the floor of the true one after a mean time of 56.5 (median 39.8; all 4 000
arrived). One over the first energy above zero of the wave problem of Theorem 5 is 50.2,
so the mean was 12.5% above it (predicted: within 30%; **held**). Kramers' formula gives
52.9, for a hump 25.2 above the floor (no prediction). The energies of that problem
begin 0.00, 0.020, 11.1, 17.6 and 22.5: one slow thing, the crossing, and everything else
hundreds of times faster.

So the answer to "is the picture double descent" is: in shape, yes; in what the axes
are, in where the squiggles are, and in what happens against the number of parameters,
no. In ML words the picture is a loss with two valleys drawn along one direction of the
weights, the subject of the page
[Mode connectivity](../../connection-to-the-shape-of-a-network/mode-connectivity/README.md).

![The local frequency against the energy for the 44 waves above the hump, measured at three places with the formula as a curve through each set of points: at the hump (lowest, from 3 to 17), at the floor of the false valley (from 7.5 to 18.5), and at the floor of the true valley (highest, from 9 to 19).](squiggliest-where-lowest.png)

***Measured** by the section P3 of [`false_vacuum.ipynb`](false_vacuum.ipynb). Each wave with an energy above the hump gives three points: its local frequency at the hump (red), at the floor of the false valley (orange) and at the floor of the true valley (blue). The curves are `√(2 × (energy − V))` at the three heights. The hump is the lowest of the three for every wave.*

![Two panels against the number of weights p from 2 to 80, with a dashed line at 20 inputs. Left: the test error rises to a small bump of 0.086 at p = 20, falls to 0.047 at p = 36, jumps to 0.3 at p = 38 and stays near 0.4. Right: the steepest slope of the fit rises to 27 at p = 20, stays level, climbs to 41 at p = 36, jumps to 94 at p = 38 and rises slowly to 163.](double-descent-and-slope.png)

***Measured** by the section P4 of [`false_vacuum.ipynb`](false_vacuum.ipynb): a least-squares fit of twenty evenly spaced inputs with sines and cosines, mean over 20 draws of the noise. The prediction, a peak of the test error at `p` between 16 and 24 with the steepest slope peaking within 4 of it, **failed**: the test error is largest at `p = 78`. The design was at fault: on evenly spaced inputs a sine of a high frequency takes the same values as one of a low frequency, so there is no size at which the model can only just fit.*

![Two panels against the number of weights p from 2 to 80 on log axes, with a dashed line at 20 inputs. Left: the median test error rises from 0.0055 at p = 2 to a sharp peak of 400 000 at p = 20 and falls to 0.43 at p = 80. Right: the median steepest slope of the fit rises from 6 to a sharp peak of 63 000 at p = 20 and falls to 213 at p = 80.](double-descent-random-inputs.png)

***Measured** by the section P4b of [`false_vacuum.ipynb`](false_vacuum.ipynb): the same fit with the twenty inputs at random places, medians over 20 draws of the inputs and the noise. The prediction, written after the first run failed and before this one, **held**: the test error and the steepest slope both have their largest value at `p = 20`. The median size of the weights peaks there too (878 against 0.99 at `p = 2`). At `p = 80` the error is 0.43, still far above the 0.0055 of the smallest model.*

| | The picture | Double descent |
|---|---|---|
| horizontal axis | a position (the value of a field) | the size of the model |
| vertical axis | an energy | the test error |
| what the hump is | a place the ball must cross | the size at which the model can just fit its data |
| what is squiggly at the hump | nothing: the wave has no squiggle under it, and the slowest squiggle over it | the fit, at its steepest (**measured**: the follow-up run) |
| the best value against the number of parameters | only comes down (Theorem 4) | comes down, goes up, comes down |
| what is the same | a fall, a hump and a lower fall | a fall, a hump and a lower fall |

## 11. What to do with it

- **Before you match two curves by their shape, match their axes.** A fall, a hump and a
  lower fall against a position is a landscape with two valleys. The same shape against
  the size of a model is double descent. The first is crossed by one ball and the second
  is a different model at every point.
- **Read a training loss that sits on a plateau and then falls again as a ball leaving a
  shallow valley.** In the run of Section 10 the mean loss sat near 8 and then fell to
  1.6, with no hump between (**measured**). The wait is about one over the first energy
  above zero of the wave problem, and it grows as the exponential of the height of the
  hump over the temperature (**recollected** [@kramers1940brownian]; **measured** here:
  56.5 against 50.2 and 52.9).
- **More noise shortens the wait, and steeply.** Each unit by which the height of the
  hump over the temperature goes down divides the wait by `e` (**recollected**, the same
  formula). In a training run the temperature stands for the size of the noise of the
  steps (**argued**).
- **Do not look for a hump in a training loss against the size of nested models.** The
  best value over a larger family is never higher (**proved**). If you see one, the
  optimiser did not reach the best value.
- **To read the energy off a wave, count its zeros or measure their spacing.** The
  spacing gave the local frequency to 1.1% or better (**measured**).

## 12. The judgement call

The author asked for a judgement on whether this is dangerous, as for the page on
running heat backwards. It is not, for these reasons.

- **What is on this page is textbook material.** The equation is the first one of any
  course in quantum mechanics, in one dimension, solved for flat pieces and on a grid of
  4 000 points. The proofs are about sines and exponentials.
- **Nothing here can start a decay, or hasten one.** A notebook computes numbers. A decay
  of the vacuum, if the vacuum we live in is a false one at all, would need a
  concentration of energy that no machine has reached and that nature has already
  exceeded many times: cosmic rays have been colliding at energies far above any
  accelerator for the whole age of the universe, and the vacuum is still here
  (**recollected**: Hut and Rees 1983 [@hut1983stable]).
- **Nothing here is a method.** The page says how a wave behaves in a landscape that is
  given. It says nothing about how to change the landscape.
- **Nothing here bears on the safety of a learning system.** The part that touches
  training (Section 8) is the standard account of gradient descent with noise.

So the subject is safe to publish. The work was done on a separate branch until this
judgement was made, and was released on 22 Dec 2026.

## How this meets the squiggly line

The wave in a valley is the sine of the first chapter, and the landscape is what sets its
dial. A deeper valley or a higher energy means a higher frequency, a steeper wave, and a
wave that comes closer to every point of its band. The hump is the limit of the idea: no
frequency, no squiggle, and no bound of the squiggly line theorem.

## What is not shown

- **The frequency of a smooth landscape at a point.** The gap between neighbouring
  zeros is **proved** to lie between half waves of the slowest and the fastest
  `√(2 × (energy − V))` on the stretch (Section 9). How close the wave is to a sine of
  that frequency (the semiclassical, or WKB, approximation) is not proved: it needs an
  error bound that involves how fast `V` changes. **open**
- **A field.** The picture is about a field, with a bubble of true vacuum that grows.
  This page has one particle on a line. **open**
- **That there is a wave number `n` for every `n`.** The count of zeros is proved
  (Section 9); that the energies between two walls form an unending rising list is
  assumed in the second form of the theorem and not proved. **open**
- **A model whose test error against its size is the picture.** None was found, and the
  page gives reasons why the two curves differ. That no such model exists is not shown.
  **open**
- **The size of the noise in a real training run.** Section 8 is for noise of a fixed
  temperature. **open**

## Run it yourself

```
jupyter nbconvert --to notebook --execute --inplace book/connection-to-heat-and-smoothing/a-wave-in-two-valleys/false_vacuum.ipynb
```

The second run, of the three rewritten predictions, is
[`false_vacuum_rewritten.ipynb`](false_vacuum_rewritten.ipynb). The first runs in under a minute on a processor. The predictions were written first: eight checks of formulas and seven hypotheses, on one seed. Seven checks hold; the check of the flat pieces failed in one of its three parts (Section 5). Seven of the eight controls fail as they should. The control of the check of Theorem 5 did not: with the sign of the curvature term flipped, the lowest energy was 0.0199 where more than 0.1 was written. Computed after the run: the flipped problem is the partner of the first one and has all of its energies above zero, so its lowest is the 0.0199 of Section 10, and the control could not do what was asked of it. Of the hypotheses, three held (no squiggle under the hump, the time in the false valley, two descents against time) and four failed (the count of zeros, the reading as a number, the first double descent run, what gets through the hump); three of the four failed through a fault in how they were written, and each is reported where it is used. A follow-up prediction, written after the first run and before its own, held (the second double descent run, Section 10).

## Check yourself

1. The floor of a valley is at 2 and the wave has the energy 20. What is its frequency
   there, and how long is half a wave?
2. Two valleys have their floors at 0 and at −16, and the wave has the energy 2 in both.
   How many times squigglier is it in the deeper one?
3. A flat hump has its top 8 above the energy of the wave and is 1 wide. What share of a
   decaying wave gets through?
4. Someone fits the lowest energy with 10 trial waves and then with the same 10 and 5
   more, and reports a higher energy. What do you conclude?

**Answers.** (1) `√(2 × 18) = 6`, and half a wave is `π / 6 = 0.52`, from
`in_a_flat_valley_the_wave_is_a_sine`. (2) The frequencies are `√(2 × 2) = 2` and
`√(2 × 18) = 6`, so 3 times, from `a_deeper_valley_makes_a_squigglier_wave`. (3) The rate
is `√(2 × 8) = 4`, so `e^(−4) = 0.018`, from
`through_a_flat_hump_the_wave_shrinks_by_the_exponential_of_rate_times_width`. (4) There
is a mistake in the computation: by `more_trial_waves_never_raise_the_lowest_energy` the
lowest energy cannot rise.

## Key takeaways

- On the floor of a valley the wave is a sine with the frequency
  `√(2 × (energy − floor))`, and the squiggly line theorem holds for it (**proved**).
- A deeper valley makes a squigglier wave, and under the hump the wave does not squiggle
  at all (**proved**).
- The lowest energy never rises with the number of trial waves, so there is no double
  descent against the number of parameters (**proved**).
- The resting place of noisy descent on a loss is the lowest wave of a problem of the
  same kind (**proved**); the time in the shallow valley is one over its next energy
  (**recollected**, and **measured** here).
- On the smooth picture the local frequency was within 1.1% of `√(2 × (energy − V))` for all 697 pairs of zeros, the wave was least squiggly at the hump in all 44 waves above it, and the noisy ball's mean time in the shallow valley was 56.5 against 50.2 from the wave problem (**measured**, one seed). Four predictions **failed**.
- It is not dangerous (Section 12).

## Our contributions

No new physics or new theorem is claimed here; what belongs to this page is the reading of the false vacuum picture and the predictions that failed when it was tested.

- **New link.** The wave on the flat floor of a valley is a sine, so the squiggly line theorem for sines applies to it as it stands, and a deeper valley gives a squigglier wave. **proved**.
- **Negative result.** The prediction, written before the run, that the wave is squiggliest at the hump, as a reading of the picture as double descent would have it. Of the 44 waves above the hump it was squiggliest there in none and least squiggly there in all 44. **failed**.
- **Negative result.** The prediction that the logarithm of what gets through the smooth hump, against minus the summed decay rate, has a slope between 0.7 and 1.3. The slope was 0.55; the page traces this to where the amplitude was read. **failed**.
- **New measurement.** The mean time for noisy descent to leave the shallow valley was 56.5, against 50.2 from the wave problem and 52.9 from Kramers' formula (4 000 walkers, one seed). **measured**.
- **New proof in Lean.** Two classical theorems of Sturm for any continuous landscape, the count of zeros and the spacing of neighbouring zeros (`a_wave_between_two_walls_has_as_many_zeros_as_there_are_energies_below_it`, `neighbouring_zeros_are_half_a_wave_apart_in_a_smooth_landscape`). **proved**.
- **New proof in Lean.** Two textbook facts: under a flat hump the wave crosses zero at most once, and adding trial waves never raises the lowest energy (the Rayleigh-Ritz method). The proofs checked by Lean (`under_a_flat_hump_the_wave_crosses_zero_at_most_once`, `more_trial_waves_never_raise_the_lowest_energy`) were written for this book. **proved**.
- **Known.** The one-dimensional Schrödinger equation, tunnelling and the false vacuum (Coleman 1977; Griffiths and Schroeter 2018).
- **Known.** Noisy gradient descent as a Fokker-Planck equation in Schrödinger form, and the escape time of Kramers (Risken 1989; Kramers 1940).

## Bibliography

- [@coleman1977fate]
- [@griffiths2018introduction]
- [@macdonald1933successive]
- [@risken1989fokker]
- [@kramers1940brownian]
- [@hut1983stable]
