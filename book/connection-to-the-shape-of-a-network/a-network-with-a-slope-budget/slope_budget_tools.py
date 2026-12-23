"""
Functions shared by the two notebooks of the page "A network with a slope budget": the frozen model that is
evaluated and certified, the attack, the rounded runs, running backwards, the branch slopes and the gradient.
Functions and one class only: no experiment.
"""

import math

import torch
import torch.nn.functional as F

from probe import get_slope_estimate

DEVICE = "cuda" if torch.cuda.is_available() else "cpu"


def short(value):
    "Four significant figures."
    return float(f"{float(value):.4g}")


class Frozen:
    "The model that is evaluated: fixed weights in float64, every norm computed exactly."
    def __init__(self, model):
        model.eval()
        with torch.no_grad():
            first = model.limit(model.first, model.first_side).double()
            second = model.limit(model.second, model.second_side).double()
            self.corrections, self.norms = [], []
            matrices = []
            for stack in (first, second):
                kept = []
                for matrix in stack:
                    norm = torch.linalg.matrix_norm(matrix.cpu(), ord=2).item()
                    if model.limited:
                        self.corrections.append(max(1.0, norm))
                        matrix = matrix / max(1.0, norm)
                        norm = torch.linalg.matrix_norm(matrix.cpu(), ord=2).item()
                        assert norm <= 1 + 1e-6, norm
                    self.norms.append(norm)
                    kept.append(matrix)
                matrices.append(kept)
            self.first, self.second = matrices
            self.bias = [b.double() for b in model.bias.detach()]
            self.weight = model.readout.weight.detach().double()
            self.offset = model.readout.bias.detach().double()
        self.budget, self.depth, self.scale, self.limited = model.budget, model.depth, model.scale, model.limited
        self.apart = torch.cdist(self.weight, self.weight, compute_mode="donot_use_mm_for_euclid_dist")
        self.cache = {}

    def parts(self, dtype):
        if dtype not in self.cache:
            self.cache[dtype] = ([m.to(dtype) for m in self.first], [m.to(dtype) for m in self.second],
                                 [b.to(dtype) for b in self.bias], self.weight.to(dtype), self.offset.to(dtype))
        return self.cache[dtype]

    def lift(self, point):
        "The point as it enters the stream."
        return point

    def branch(self, layer, point):
        first, second, bias, _, _ = self.parts(point.dtype)
        return self.scale * F.linear(F.linear(point, first[layer], bias[layer]).abs(), second[layer])

    def streams(self, point):
        "The stream before each block and after the last."
        streams = [self.lift(point)]
        for layer in range(self.depth):
            streams.append(streams[-1] + self.branch(layer, streams[-1]))
        return streams

    def features(self, point):
        return self.streams(point)[-1]

    def read(self, features):
        _, _, _, weight, offset = self.parts(features.dtype)
        return F.linear(features, weight, offset)

    def __call__(self, point):
        return self.read(self.features(point))

    def radius(self, scores):
        "min over other classes of gap / (|w_winner - w_other| e^budget); the winner of every input."
        winner = scores.argmax(1)
        gap = scores.gather(1, winner[:, None]) - scores
        radius = gap / (self.apart[winner].clamp_min(1e-30) * math.exp(self.budget))
        radius.scatter_(1, winner[:, None], float("inf"))
        return radius.min(1).values, winner

    @torch.no_grad()
    def certify(self, points, labels):
        scores = torch.cat([self(part.double()) for part in points.split(2000)])
        radius, winner = self.radius(scores)
        return radius, winner == labels, winner


def attack(frozen, points, radius, steps=200, restarts=4, seed=0):
    "Which answers can be changed by a nudge of size at most radius (one per input)."
    generator = torch.Generator(DEVICE).manual_seed(seed)
    points = points.float()
    radius = radius.float().clamp_min(0)[:, None]
    weight = frozen.parts(torch.float32)[3]
    apart = frozen.apart.float()
    with torch.no_grad():
        winner = frozen(points).argmax(1)
    changed = torch.zeros(len(points), dtype=torch.bool, device=DEVICE)
    found = points.clone()
    for restart in range(restarts):
        offset = torch.randint(1, 10, (len(points),), device=DEVICE, generator=generator)
        chosen = (winner + offset) % 10
        nudge = torch.zeros_like(points)
        if restart % 2:
            nudge = F.normalize(torch.randn(points.shape, device=DEVICE, generator=generator), dim=1) * radius
        for step in range(steps + 1):
            nudge.requires_grad_(step < steps)
            scores = frozen(points + nudge)
            with torch.no_grad():
                flip = scores.argmax(1) != winner
                found[flip & ~changed] = (points + nudge)[flip & ~changed]
                changed |= flip
            if step == steps:
                break
            gap = scores.gather(1, winner[:, None]) - scores
            if restart < 2:
                weighed = (gap / apart[winner].clamp_min(1e-12)).detach()
                weighed.scatter_(1, winner[:, None], float("inf"))
                target = weighed.argmin(1)
            else:
                target = chosen
            (gradient,) = torch.autograd.grad(gap.gather(1, target[:, None]).sum(), nudge)
            with torch.no_grad():
                nudge = nudge - (2.5 / steps) * radius * F.normalize(gradient, dim=1)
                length = nudge.norm(dim=1, keepdim=True)
                nudge = nudge * (radius / length.clamp_min(1e-12)).clamp(max=1.0)
    return changed, found


def branch_slopes(frozen, points):
    streams = frozen.streams(points)
    torch.manual_seed(1)
    other = torch.randperm(len(points))
    slopes = []
    for layer in range(frozen.depth):
        here = streams[layer]
        largest = 0.0
        for there in (here[other], here + 0.01 * torch.randn_like(here)):
            apart = (here - there).norm(dim=1)
            moved = (frozen.branch(layer, here) - frozen.branch(layer, there)).norm(dim=1)
            largest = max(largest, (moved[apart > 0] / apart[apart > 0]).max().item())
        power = get_slope_estimate(lambda x, layer=layer: frozen.branch(layer, x), here[:64], 30)
        slopes.append(max(largest, power))
    return slopes


def eight_bit(matrix):
    step = matrix.abs().max() / 127
    return torch.round(matrix / step) * step


@torch.no_grad()
def rounded_run(frozen, form, inputs):
    if form == "8-bit weights":
        first = [eight_bit(m) for m in frozen.first]
        second = [eight_bit(m) for m in frozen.second]
        start = frozen.lift(inputs.double())
        bias = frozen.bias
    else:
        dtype = {"float32": torch.float32, "float16": torch.float16}[form]
        first, second, bias, _, _ = frozen.parts(dtype)
        start = frozen.lift(inputs.to(dtype))
    outputs, apart, error = [], [], 0.0
    for part in start.split(2000):
        computed, ideal = part, part.double()
        for layer in range(frozen.depth):
            folded = F.linear(computed, first[layer], bias[layer]).abs()
            after = computed + frozen.scale * F.linear(folded, second[layer])
            exact = computed.double() + frozen.branch(layer, computed.double())
            error = max(error, (exact - after.double()).norm(dim=1).max().item())
            ideal = ideal + frozen.branch(layer, ideal)
            computed = after
        outputs.append(computed.double())
        apart.append((ideal - computed.double()).norm(dim=1))
    return torch.cat(outputs), torch.cat(apart), error


def check_rounding(frozen, inputs, labels, radii=(0, 0.5, 1.58)):
    "Distances, the bound of the theorem and the certificates that survive, per number format."
    ideal_radius, ideal_right, _ = frozen.certify(inputs, labels)
    rows = {}
    for form in ("float32", "float16", "8-bit weights"):
        features, apart, error = rounded_run(frozen, form, inputs)
        bound = frozen.depth * math.exp(frozen.budget) * error
        scores = frozen.read(features)
        winner = scores.argmax(1)
        gap = scores.gather(1, winner[:, None]) - scores
        worst = frozen.apart[winner].max(1, keepdim=True).values
        radius = (gap - 2 * worst * bound) / (frozen.apart[winner].clamp_min(1e-30) * math.exp(frozen.budget))
        radius.scatter_(1, winner[:, None], float("inf"))
        radius = radius.min(1).values
        right = winner == labels
        rows[form] = dict(rounding_error=short(error), bound=short(bound),
                          largest_distance=short(apart.max()), mean_distance=short(apart.mean()),
                          tightness=short(apart.max() / bound),
                          inputs_above_bound=int((apart > bound).sum()),
                          inputs_above_bound_without_depth=int((apart > bound / frozen.depth).sum()),
                          surviving={str(r): [short((right & (radius > r)).float().mean()),
                                              short((ideal_right & (ideal_radius > r)).float().mean())]
                                     for r in radii})
        print(form, rows[form])
    return rows


@torch.no_grad()
def run_backwards(frozen, rounds, points):
    cur = frozen.features(points)
    for layer in reversed(range(frozen.depth)):
        guess = cur
        for _ in range(rounds):
            guess = cur - frozen.branch(layer, guess)
        cur = guess
    return cur


@torch.no_grad()
def check_block_bound(frozen, points, rounds=30):
    "Per block, from its exact output: the error against rounds, and the bound of the theorem."
    streams = frozen.streams(points)
    worst_excess, errors, bounds = -1.0, [0.0] * (rounds + 1), [0.0] * (rounds + 1)
    for layer in range(frozen.depth):
        source, output = streams[layer], streams[layer + 1]
        guess = output
        first_move = (guess - (output - frozen.branch(layer, guess))).norm(dim=1)
        for n in range(rounds + 1):
            error = (guess - source).norm(dim=1)
            bound = first_move * frozen.scale ** n / (1 - frozen.scale)
            worst_excess = max(worst_excess, (error - bound).max().item())
            errors[n] = max(errors[n], error.max().item()); bounds[n] = max(bounds[n], bound.max().item())
            guess = output - frozen.branch(layer, guess)
    return worst_excess, errors, bounds


def gradient_ratios(frozen, inputs, targets):
    ratios = []
    for part, labels in zip(inputs.double().split(500), targets.split(500)):
        start = frozen.lift(part).clone().requires_grad_(True)
        end = frozen.features(start)
        loss = F.cross_entropy(frozen.read(end), labels, reduction="sum")
        at_end, at_start = torch.autograd.grad(loss, (end, start))
        usable = at_end.norm(dim=1) > 1e-200
        ratios.append(at_start.norm(dim=1)[usable] / at_end.norm(dim=1)[usable])
    return torch.cat(ratios).cpu()
