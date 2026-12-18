"""
Check the disc layer of discs.py against the theorems of book/connection-to-exotic-hardware-light-and-rubber/polarizers/RubberDisc.lean, with numbers.

Runs on the processor in a few seconds; it trains nothing and needs no data.

    python book/connection-to-exotic-hardware-light-and-rubber/polarizers/test_discs.py

Prints one line per check and exits with 1 if any check fails.
"""

import math
import sys
from pathlib import Path

import torch

sys.path.insert(0, str(Path(__file__).resolve().parent))
import discs
import optics

TOLERANCE = 1e-5
failures = []


def check(name, error):
    passed = error <= TOLERANCE
    print(f"{'ok  ' if passed else 'FAIL'} {name}: largest error {error:.2e}")
    if not passed:
        failures.append(name)


def random_light(generator, count=4096):
    """`count` random points of light with a phase, as (count, 2, 1, 1) complex."""
    parts = torch.randn(count, 2, 2, generator=generator, dtype=torch.float64)
    return torch.complex(parts[..., 0], parts[..., 1]).to(optics.COMPLEX).view(count, 2, 1, 1)


def random_angles(generator, count=4096, scale=2.0 * math.pi):
    return (torch.rand(count, 1, 1, generator=generator, dtype=torch.float64) * scale).to(optics.REAL)


def main():
    generator = torch.Generator().manual_seed(0)
    light = random_light(generator)
    axis = random_angles(generator, scale=math.pi)
    delay = random_angles(generator)

    # relaxed_disc_changes_nothing
    out = discs.apply_wave_plate(light, axis, torch.zeros_like(delay))
    check("a relaxed disc changes nothing", (out - light).abs().max().item())

    # disc_keeps_all_the_light
    out = discs.apply_wave_plate(light, axis, delay)
    brightness_in = (light.abs() ** 2).sum(dim=1)
    brightness_out = (out.abs() ** 2).sum(dim=1)
    check("a disc keeps all the light (relative)", ((brightness_out - brightness_in).abs() / brightness_in).max().item())

    # disc_on_horizontal_light
    horizontal = torch.zeros_like(light)
    horizontal[:, 0] = 1.0
    out = discs.apply_wave_plate(horizontal, axis, delay)
    expected_up = (torch.sin(2 * axis) / 2) * (1 - torch.polar(torch.ones_like(delay), delay))
    check("the up part on horizontal light", (out[:, 1] - expected_up).abs().max().item())

    # disc_between_crossed_polarizers
    expected_brightness = torch.sin(2 * axis) ** 2 * torch.sin(delay / 2) ** 2
    check("the brightness between crossed polarizers", (out[:, 1].abs() ** 2 - expected_brightness).abs().max().item())

    # half_wave_disc_is_twice_a_polarizer_plate
    disc_out = discs.apply_wave_plate(horizontal, axis, torch.full_like(delay, math.pi))
    plate_out = optics.apply_polarizer_plate(horizontal, axis)
    check("a half-wave disc is twice a polarizer plate", (disc_out[:, 1] - 2 * plate_out[:, 1]).abs().max().item())

    # squeezing_one_more_wave_changes_nothing
    wrapped = discs.apply_wave_plate(light, axis, delay + 2 * math.pi)
    check("the fringes wrap", (wrapped - discs.apply_wave_plate(light, axis, delay)).abs().max().item())

    # squeeze_across_is_a_negative_squeeze
    turned = discs.apply_wave_plate(light, axis + math.pi / 2, delay)
    negated = discs.apply_wave_plate(light, axis, -delay)
    phase = torch.polar(torch.ones_like(delay), delay).unsqueeze(1)
    check("a squeeze across is a negative squeeze", (turned - phase * negated).abs().max().item())

    # The whole device: half-wave discs at the printed plate's angles put exactly four times its light on the screen.
    digits = torch.rand(3, 28, 28, generator=generator, dtype=torch.float64).to(optics.REAL)
    printed = optics.Device("linear3", seed=0)
    disc_plate = discs.DiscDevice("disc_half_wave", seed=0)
    with torch.no_grad():
        printed_screen, _ = printed.get_screen(digits)
        disc_screen, _ = disc_plate.get_screen(digits)
    scale = printed_screen.abs().max().item()
    check("the half-wave disc device puts four times the printed plate's light on the screen (relative)",
          (disc_screen - 4 * printed_screen).abs().max().item() / scale)

    # The diagonal device really has its directions fixed, and the delays stay inside one wave.
    diagonal = discs.DiscDevice("disc_diagonal", seed=0)
    trained = [name for name, parameter in diagonal.named_parameters() if parameter.requires_grad]
    print(f"{'ok  ' if trained == ['pressure_settings'] else 'FAIL'} the diagonal device trains only {trained}")
    if trained != ["pressure_settings"]:
        failures.append("diagonal parameters")
    delays = diagonal.get_delay()
    inside = bool((delays >= 0).all() and (delays <= discs.MAXIMUM_DELAY).all())
    print(f"{'ok  ' if inside else 'FAIL'} every delay is between 0 and one wave")
    if not inside:
        failures.append("delay range")

    print("all checks passed" if not failures else f"{len(failures)} checks failed: {failures}")
    return 1 if failures else 0


if __name__ == "__main__":
    sys.exit(main())
