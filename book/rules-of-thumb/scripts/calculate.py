"""Compute a training setting from other settings, with the formulas of the rules of thumb.

Needs Python and `torch` (only because formulas.py, next to this file, imports it).
Every command prints JSON. The model is the book's: linear in its weights, trained from zero by
gradient descent on half the sum of squared errors. Read the numbers as a guide to which setting
trades against which, not as a promise for a real network.

    python calculate.py report --strongest 2 --patterns 1 --signal 0.4 --noise-variance 0.04 \\
        --learning-rate 0.01 --steps 80
    python calculate.py report --strengths 1 9 --signals 1 1 --noise-variance 0.1 \\
        --learning-rate 0.05 --steps 100
    python calculate.py factor --factor 0.98 --left 0.3679        # give two of the three
    python calculate.py largest-lr --sharpness 10 --momentum 0.9    # rule O1
    python calculate.py best-lr --weakest 1 --strongest 9           # rule O2
    python calculate.py matching-decay --learning-rate 0.01 --steps 80   # rule R1
    python calculate.py stop --signal 0.4 --noise-variance 0.04 --learning-rate 0.01 --strength 2   # T2, T4
    python calculate.py batch --learning-rate 0.1 --batch-size 32 --new-batch-size 64 --sharpness 10  # O4
    python calculate.py dropout --keep-chance 0.8 --shares 0.5 1 2  # R3
    python calculate.py split --budget 1e9 --model-constant 400 --data-constant 4e8   # S3
    python calculate.py crossing --small-clean 0.2 --small-amplification 1 --large-clean 0.05 --large-amplification 4  # S4
    python calculate.py peak-size --points 100 --decay-power 2      # S5
    python calculate.py noise-from-peak --height 5 --clean-height 0.5 --amplification 90   # N1
    python calculate.py forget-gate --steps 50                      # X9
    python calculate.py tries --chance-right 0.3 --failure-allowed 0.01   # Q2
    python calculate.py loops --tolerance 0.001 --first-distance 1 --shrink-factor 0.5   # Q3
    python calculate.py repository settings.json --text     # check the settings of a repository

The command `repository` is described on the page fixing-a-repository; probe.py, next to this file,
measures the numbers that no file of a repository holds.

Describing the spectrum of a report. Either give the lists with `--strengths` and `--signals`
(one number per pattern), or give `--patterns K`, `--strongest S` and `--signal A`, and then
`strength_k = S / k^power` and `signal_k = A / k^power` for k = 1..K (`--power`, default 1).
The strength of a pattern is an eigenvalue of the kernel `features @ features.T`.
"""

import argparse
import json
import math
import sys
from pathlib import Path

sys.path.insert(0, str(Path(__file__).resolve().parent))


def to_plain(value):
    """Turn tensors and numbers into JSON, with six significant digits."""
    if hasattr(value, "tolist"):
        value = value.tolist()
    if isinstance(value, dict):
        return {key: to_plain(item) for key, item in value.items()}
    if isinstance(value, (list, tuple)):
        return [to_plain(item) for item in value]
    if isinstance(value, bool) or isinstance(value, int) or value is None:
        return value
    if isinstance(value, float):
        if math.isnan(value) or math.isinf(value):
            return str(value)
        return float(f"{value:.6g}")
    return value


def show(result):
    print(json.dumps(to_plain(result), indent=2))


def add_arguments(parser, *specs):
    """Each spec is (name, default); default None means required."""
    for name, default in specs:
        flag = "--" + name
        if default is None:
            parser.add_argument(flag, type=float, required=True)
        else:
            parser.add_argument(flag, type=float, default=default)


def run_report(args, formulas):
    import torch
    if args.strengths:
        if not args.signals or len(args.signals) != len(args.strengths):
            sys.exit("--strengths and --signals must be lists of the same length")
        strength, signal = args.strengths, args.signals
    else:
        if args.strongest is None or args.signal is None:
            sys.exit("give --strongest and --signal (with --patterns), or --strengths and --signals")
        ranks = [rank for rank in range(1, args.patterns + 1)]
        strength = [args.strongest / rank ** args.power for rank in ranks]
        signal = [args.signal / rank ** args.power for rank in ranks]
    strength = torch.tensor(strength, dtype=torch.float64)
    signal = torch.tensor(signal, dtype=torch.float64)
    report = formulas.get_training_report(
        strength, signal, args.noise_variance, args.learning_rate, args.steps,
        weight_decay=args.weight_decay, momentum=args.momentum, keep_chance=args.keep_chance,
        feature_size=args.feature_size, batch_size=args.batch_size,
        reference_batch_size=args.reference_batch_size, longest_run=args.longest_run)
    report = {"strengths": strength, "signals": signal, **report}
    if not report["stable"]:
        report["warning"] = "unstable: the learning rate is above the largest learning rate (rule O1)"
    show(report)


def run_factor(args, formulas):
    given = [name for name in ("factor", "left", "repeats") if getattr(args, name) is not None]
    if len(given) != 2:
        sys.exit("give exactly two of --factor, --left, --repeats")
    result = {name: getattr(args, name) for name in given}
    if "repeats" not in given:
        result["repeats"] = formulas.get_repeats_needed(args.factor, args.left)
    elif "left" not in given:
        result["left"] = formulas.get_what_is_left(args.factor, args.repeats)
    else:
        result["factor"] = formulas.get_factor_needed(args.repeats, args.left)
    factor = result["factor"]
    if 0 < factor < 1:
        result["reach"] = formulas.get_reach(factor)
    show(result)


# The command `repository`: the page fixing-a-repository/README.md is its specification.

NOT_DECIDED = "not decided by the rules"
LEFT = "left as it was"
LINEAR = "proved for a model linear in its weights"
ADAPTIVE = ("adam", "adamw", "adadelta", "rmsprop", "adagrad")

WORDS = {
    "schedule": ("constant", "cosine", "linear", "step", "other"),
    "optimizer": ("sgd",) + ADAPTIVE + ("other",),
    "loss": ("cross_entropy", "squared_error", "other"),
    "activation": ("relu", "leaky_relu", "gelu", "tanh", "other"),
    "normalisation": ("none", "batch", "layer", "other"),
}
FLAGS = ("stops_on_held_out_data", "skips", "augmentation", "recurrent")
# key -> (smallest, largest) allowed
NUMBERS = {
    "steps": (1, None), "warmup_steps": (0, None), "schedule_factor": (0, None), "schedule_every": (1, None),
    "batch_size": (1, None), "learning_rate": (0, None), "momentum": (0, 1), "clip_norm": (0, None),
    "weight_decay": (0, None), "dropout": (0, 1), "label_smoothing": (0, 1), "parameters": (1, None),
    "depth": (1, None), "train_examples": (1, None), "outputs": (1, None),
    "sharpness_at_start": (None, None), "sharpness_after_start": (None, None),
    "dead_unit_share": (0, 1), "feature_size": (0, None), "noise_variance": (0, None),
    "clipped_share": (0, 1),
}
COUNTS = ("steps", "warmup_steps", "schedule_every")
PROBES = {
    "sharpness_at_start": "probe.get_sharpness", "sharpness_after_start": "probe.get_sharpness",
    "layer_gains": "probe.get_layer_gains", "dead_unit_share": "probe.get_dead_unit_share",
    "feature_size": "probe.get_feature_size", "parameters": "probe.count_parameters",
    "clipped_share": "probe.get_clipped_share",
}


def get_checked_settings(settings):
    """Refuse an unknown key or a value of the wrong kind: either would silently change the report."""
    if not isinstance(settings, dict):
        sys.exit("the settings file must hold one JSON object")

    def is_number(value):
        return isinstance(value, (int, float)) and not isinstance(value, bool) and math.isfinite(value)

    for key, value in settings.items():
        if key == "read_from":
            if not (isinstance(value, dict) and all(isinstance(place, str) for place in value.values())):
                sys.exit('read_from must be an object such as {"learning_rate": "train.py:42"}')
        elif key == "layer_gains":
            if not (isinstance(value, list) and value and all(
                    is_number(item[-1] if isinstance(item, list) and item else item) for item in value)):
                sys.exit("layer_gains must be a list of numbers or of [name, gain] pairs")
        elif key in WORDS:
            if value not in WORDS[key]:
                sys.exit(f"{key} must be one of {', '.join(WORDS[key])}; got {value!r}")
        elif key in FLAGS:
            if not isinstance(value, bool):
                sys.exit(f"{key} must be true or false; got {value!r}")
        elif key in NUMBERS:
            smallest, largest = NUMBERS[key]
            if not (is_number(value)
                    and (smallest is None or value >= smallest) and (largest is None or value <= largest)):
                sys.exit(f"{key} has a value that is not a number in its range: {value!r}"
                         " (leave a key out if it is not known)")
            if key in COUNTS and value != int(value):
                sys.exit(f"{key} must be a whole number; got {value!r}")
        else:
            sys.exit(f"unknown key: {key!r} (the keys are those of the page fixing-a-repository)")
    for key in ("momentum", "dropout"):
        if settings.get(key) == 1:
            sys.exit(f"{key} must be below 1")
    return settings


def get_text_of(value):
    return f"{value:.6g}" if isinstance(value, float) else str(value)


def get_needs(keys):
    return ", ".join(f"{key} ({PROBES[key]})" if key in PROBES else key for key in keys)


def get_entry(hyperparameter, old, new, rule, label, formula, measured=(), missing=()):
    entry = {"hyperparameter": hyperparameter, "old": old, "new": new, "rule": rule, "label": label,
             "formula": formula, "measured": list(measured)}
    if missing:
        entry["needs"] = get_needs(missing)
    return entry


def get_sum_of_learning_rates(settings):
    """The sum over the run, as the page says. Returns (sum or None, formula, missing keys)."""
    keys = ["learning_rate", "steps", "schedule", "warmup_steps"]
    if settings.get("schedule") == "step":
        keys += ["schedule_factor", "schedule_every"]
    missing = [key for key in keys if key not in settings]
    if missing:
        return None, "the sum of the learning rates needs " + ", ".join(missing), missing
    if settings["schedule"] == "other":
        return None, "the page gives no sum of the learning rates for the schedule 'other'", []
    rate, steps, warmup = settings["learning_rate"], int(settings["steps"]), int(settings["warmup_steps"])
    if settings["schedule"] == "constant":
        total, formula = rate * steps, f"{get_text_of(rate)} * {steps}"
    elif settings["schedule"] in ("cosine", "linear"):
        total, formula = rate * steps / 2, f"{get_text_of(rate)} * {steps} / 2"
    else:
        factor, every = settings["schedule_factor"], int(settings["schedule_every"])
        full, rest = divmod(steps, every)
        total = rate * (every * math.fsum(factor ** cut for cut in range(full)) + rest * factor ** full)
        formula = (f"{get_text_of(rate)} * ({every} * sum of {get_text_of(factor)}^i for i below {full}"
                   f" + {rest} * {get_text_of(factor)}^{full})")
    if warmup and settings["schedule"] in ("constant", "step"):
        # the warm-up rises in a straight line, so it gives half of what its steps would have given;
        # a cosine or linear schedule that falls to zero after the warm-up still sums to half the run
        total -= rate * warmup / 2
        formula += f" - {get_text_of(rate)} * {warmup} / 2"
    if total <= 0:
        return None, f"the sum of the learning rates = {formula} is not above zero", []
    return total, f"sum of the learning rates = {formula} = {get_text_of(total)}", []


def get_ceilings(settings, formulas):
    """The ceiling of O1 at each moment the sharpness was measured: {key: ceiling}."""
    return {key: formulas.get_largest_learning_rate(settings[key], settings["momentum"])
            for key in ("sharpness_at_start", "sharpness_after_start")
            if settings.get(key, 0) > 0 and "momentum" in settings}


def get_learning_rate_entry(settings, formulas):
    old = settings["learning_rate"]
    optimizer = settings.get("optimizer")
    if optimizer is None:
        return get_entry("learning_rate", old, NOT_DECIDED, "O1", LINEAR,
                         "O1 and O2 are for gradient descent; the optimiser is not given", missing=["optimizer"])
    if optimizer in ADAPTIVE and optimizer not in ("adam", "adamw"):
        return get_entry("learning_rate", old, NOT_DECIDED, "O1", "no rule is about this optimiser",
                         "O1 and O2 are for gradient descent; an adaptive step is not the learning rate"
                         " times the gradient, and the checklist has a rule for Adam only (O6)")
    if optimizer in ADAPTIVE:
        return get_entry("learning_rate", old, NOT_DECIDED, "O6", "proved for Adam with no memory",
                         "O1 and O2 are for gradient descent; an Adam step with no memory has the size of"
                         " the learning rate whatever the sharpness")
    if optimizer != "sgd":
        return get_entry("learning_rate", old, NOT_DECIDED, "O1", LINEAR,
                         "O1 and O2 are for gradient descent; the optimiser is 'other'")
    sharpness_keys = ["sharpness_at_start", "sharpness_after_start"]
    measured = [key for key in sharpness_keys if key in settings]
    missing = [] if measured else list(sharpness_keys)
    if "momentum" not in settings:
        missing.append("momentum")
    if missing:
        return get_entry("learning_rate", old, NOT_DECIDED, "O1", LINEAR,
                         "ceiling = 2 * (1 + momentum) / sharpness; not all of these are given",
                         measured, missing)
    ceilings = get_ceilings(settings, formulas)
    if len(ceilings) < len(measured):
        return get_entry("learning_rate", old, NOT_DECIDED, "O1", LINEAR,
                         "a measured sharpness is not above zero, so there is no ceiling", measured)
    momentum = settings["momentum"]
    formula = "; ".join(
        f"ceiling ({key}) = 2 * (1 + {get_text_of(momentum)}) / {get_text_of(settings[key])}"
        f" = {get_text_of(ceiling)}" for key, ceiling in ceilings.items())
    # a rate written as the ceiling itself must not count as above it because of rounding
    slack = 1e-9
    at_start, after_start = ceilings.get("sharpness_at_start"), ceilings.get("sharpness_after_start")
    # O1 lowers the rate when it is above the ceiling of the run under way; a ceiling that is too low
    # only at the start is the business of the warm-up (O3), when both moments were measured.
    deciding = after_start if after_start is not None else at_start
    if old > deciding * (1 + slack) and settings.get("clip_norm"):
        clip = settings["clip_norm"]
        formula += (f"; the learning rate {get_text_of(old)} is above it, and the gradient is clipped at"
                    f" {get_text_of(clip)}. O1 is proved for steps that are not clipped")
        if "clipped_share" not in settings:
            return get_entry("learning_rate", old, NOT_DECIDED, "O1, O7", LINEAR,
                             formula + ": measure the share of the steps that are clipped", measured,
                             ["clipped_share"])
        share = settings["clipped_share"]
        measured = measured + ["clipped_share"]
        if share > 0.1:      # the margin of the page
            return get_entry("learning_rate", old, NOT_DECIDED, "O1, O7", LINEAR,
                             formula + f"; {get_text_of(share)} of the steps are clipped, more than one tenth:"
                             f" a clipped step has the length learning rate * clip_norm ="
                             f" {get_text_of(old * clip)} whatever the sharpness", measured)
        formula += f"; {get_text_of(share)} of the steps are clipped, at most one tenth, so O1 is applied"
    if old > deciding * (1 + slack):
        formula += (f"; the learning rate {get_text_of(old)} is above it; half the ceiling = {get_text_of(deciding / 2)}"
                    f"; at the same step count the sum of learning rates falls by the factor"
                    f" {get_text_of(deciding / 2 / old)}, so weak patterns are learned later (R1)")
        if after_start is None:
            formula += ("; the sharpness was measured at the start only: a warm-up may be enough,"
                        " measure sharpness_after_start to tell")
        return get_entry("learning_rate", old, deciding / 2, "O1", LINEAR, formula, measured)
    if after_start is not None and at_start is not None and old > at_start * (1 + slack):
        formula += (f"; the learning rate {get_text_of(old)} is above the ceiling of the start only:"
                    " the warm-up (O3) deals with it")
        return get_entry("learning_rate", old, LEFT, "O1", LINEAR, formula, measured)
    smallest = min(ceilings.values())
    half, quarter = smallest / 2, smallest / 4
    formula += f"; half the smallest ceiling = {get_text_of(half)}; a quarter = {get_text_of(quarter)}"
    if len(measured) == 1:
        formula += f"; the sharpness was measured at one moment only ({measured[0]}) and may move in training"
    new = half if old < quarter * (1 - slack) else LEFT
    return get_entry("learning_rate", old, new, "O2", LINEAR, formula, measured)


def get_warmup_entry(settings, formulas, new_rate=None):
    old = settings.get("warmup_steps")

    def get_warmup(new, formula, measured=(), missing=()):
        return get_entry("warmup_steps", old, new, "O3", "argued", formula, measured, missing)

    if old is not None and old > 0:
        return get_warmup(LEFT, "there is a warm-up; O3 adds one only where there is none")
    missing = [key for key in ("warmup_steps", "learning_rate", "momentum", "sharpness_at_start")
               if key not in settings]
    if missing:
        return get_warmup(NOT_DECIDED, "needs the warm-up, the learning rate and the ceiling at the start",
                          missing=missing)
    sharpness, momentum = settings["sharpness_at_start"], settings["momentum"]
    # the rate the run will have: the new one if O1 or O2 changed it
    rate = new_rate if isinstance(new_rate, (int, float)) else settings["learning_rate"]
    if sharpness <= 0:
        return get_warmup(NOT_DECIDED, "the sharpness at the start is not above zero, so there is no ceiling",
                          ["sharpness_at_start"])
    ceiling = formulas.get_largest_learning_rate(sharpness, momentum)
    formula = (f"ceiling at the start = 2 * (1 + {get_text_of(momentum)}) / {get_text_of(sharpness)}"
               f" = {get_text_of(ceiling)}; learning rate {get_text_of(rate)}")
    clip = settings.get("clip_norm")
    if rate > ceiling * (1 + 1e-9) and clip and settings.get("clipped_share", 1) > 0.1:
        # the same reason as for the learning rate: the ceiling is for steps that are not clipped
        missing = [] if "clipped_share" in settings else ["clipped_share"]
        return get_warmup(NOT_DECIDED, formula + f" is above it, and the gradient is clipped at {get_text_of(clip)}:"
                          " the ceiling is for steps that are not clipped, and more than one tenth of the steps"
                          " are clipped or their share is not measured", ["sharpness_at_start"], missing)
    if rate > ceiling * (1 + 1e-9):
        return get_warmup("add a warm-up", formula + f" is above it: start below {get_text_of(ceiling / 2)};"
                          " the length is not decided by the rules", ["sharpness_at_start"])
    return get_warmup(LEFT, formula + " is not above it", ["sharpness_at_start"])


def get_held_out_entry(settings):
    old = settings.get("steps")
    held_out = settings.get("stops_on_held_out_data")
    label = "proved (the step chosen is within twice the estimate's error of the best)"
    if held_out is None:
        return get_entry("steps", old, NOT_DECIDED, "T3", label,
                         "are the weights kept chosen on data set aside?", missing=["stops_on_held_out_data"])
    if held_out:
        return get_entry("steps", old, LEFT, "T3", label, "the kept weights are chosen on held-out data")
    return get_entry("steps", old, "set data aside and keep the weights of its lowest loss", "T3", label,
                     "the kept weights are not chosen on held-out data; the share to set aside is not decided"
                     " by the rules")


def get_noise_level_entry(settings):
    old = settings.get("steps")
    noise = settings["noise_variance"]
    if "loss" not in settings:
        return get_entry("steps", old, NOT_DECIDED, "T2", LINEAR, "T2 is for squared error", missing=["loss"])
    return get_entry("steps", old, f"stop when the mean squared training error reaches {get_text_of(noise)}",
                     "T2", LINEAR, f"mean squared training error <= noise variance = {get_text_of(noise)}",
                     ["noise_variance"])


def get_optimizer_entry(settings):
    old = settings["optimizer"]

    def get_optimizer(new, formula, missing=()):
        label = "proved for Adam with no memory" if old in ("adam", "adamw") else "no rule is about this optimiser"
        return get_entry("optimizer", old, new, "O5", label, formula, missing=missing)

    if old == "adamw":
        return get_optimizer(LEFT, "the decay is already applied outside Adam's rescaling")
    if old != "adam":
        return get_optimizer(NOT_DECIDED, "O5 speaks only of adam with a weight decay")
    if "weight_decay" not in settings:
        return get_optimizer(NOT_DECIDED, "O5 depends on whether there is a weight decay", ["weight_decay"])
    decay = settings["weight_decay"]
    if decay > 0:
        return get_optimizer("adamw", f"weight decay {get_text_of(decay)} > 0 inside adam is divided away"
                             " by its rescaling")
    return get_optimizer(LEFT, "no weight decay, so nothing is divided away")


def get_weight_decay_entry(settings, formulas):
    old = settings["weight_decay"]
    optimizer = settings.get("optimizer")

    def get_decay(label, formula, missing=()):
        return get_entry("weight_decay", old, NOT_DECIDED, "R1", label, formula, missing=missing)

    if optimizer is None:
        return get_decay(LINEAR, "the floor of R1 is for gradient descent", ["optimizer"])
    if optimizer != "sgd":
        return get_decay("", "the floor of R1 is in the units of gradient descent")
    total, formula, missing = get_sum_of_learning_rates(settings)
    if total is None:
        return get_decay(LINEAR, formula, missing)
    # one step of size `total` has the same sum of learning rates as the whole run
    floor = formulas.get_matching_weight_decay(total, 1)
    side = "below the floor, so it changes little" if old < floor else "not below the floor"
    return get_decay(LINEAR, f"{formula}; floor = 1 / {get_text_of(total)} = {get_text_of(floor)};"
                     f" the weight decay {get_text_of(old)} is {side}; the value is not decided:"
                     " choose it on held-out data")


def get_dropout_entry(settings):
    drop = settings["dropout"]
    label = "proved for squared error"

    def get_dropout(formula, measured=(), missing=()):
        return get_entry("dropout", drop, NOT_DECIDED, "R3", label, formula, measured, missing)

    if drop == 0:
        return get_dropout("no dropout, so it adds no weight decay")
    if "feature_size" not in settings:
        return get_dropout("weight decay added = feature_size * d / (1 - d)", missing=["feature_size"])
    size = settings["feature_size"]
    added = size * drop / (1 - drop)
    formula = (f"weight decay added = {get_text_of(size)} * {get_text_of(drop)} / (1 - {get_text_of(drop)})"
               f" = {get_text_of(added)}")
    if "weight_decay" in settings:
        formula += f", next to the weight decay {get_text_of(settings['weight_decay'])}"
    return get_dropout(formula, ["feature_size"])


def get_label_smoothing_entry(settings):
    old = settings.get("label_smoothing")
    label = "proved; that the four do the same job is argued"

    def get_smoothing(new, formula, missing=()):
        return get_entry("label_smoothing", old, new, "R4", label, formula, missing=missing)

    if "loss" not in settings:
        return get_smoothing(NOT_DECIDED, "R4 is for cross-entropy with hard labels", ["loss"])
    if settings["loss"] != "cross_entropy":
        return get_smoothing(NOT_DECIDED, "R4 is for cross-entropy with hard labels")
    floors = [f"{key} = {get_text_of(settings[key])}"
              for key in ("steps", "weight_decay", "dropout", "label_smoothing") if settings.get(key, 0) > 0]
    if floors:
        return get_smoothing(LEFT, "the loss has a floor: " + ", ".join(floors))
    missing = [key for key in ("weight_decay", "dropout", "label_smoothing") if key not in settings]
    if missing:
        return get_smoothing(NOT_DECIDED, "is there any floor?", missing)
    # `steps` left out means, by step 2 of the page, that the repository has no fixed step count
    return get_smoothing("add label smoothing", "no fixed step count, weight decay, dropout or label"
                         " smoothing; the value is not decided by the rules")


def get_size_entry(settings):
    old = settings["parameters"]

    def get_model_size(new, formula, missing=()):
        return get_entry("parameters", old, new, "S1", LINEAR, formula, ["parameters"], missing)

    missing = [key for key in ("train_examples", "outputs") if key not in settings]
    if missing:
        return get_model_size(NOT_DECIDED, "numbers to fit = train_examples * outputs", missing)
    examples, outputs = settings["train_examples"], settings["outputs"]
    numbers = examples * outputs
    ratio = old / numbers
    formula = (f"numbers to fit = {get_text_of(examples)} * {get_text_of(outputs)} = {get_text_of(numbers)};"
               f" parameters / numbers = {get_text_of(old)} / {get_text_of(numbers)} = {get_text_of(ratio)}")
    if 0.5 <= ratio <= 2:     # the margin of the page
        loose = ("; with a loss that is not the squared error the count of numbers to fit is loose"
                 if settings.get("loss") in ("cross_entropy", "other") else "")
        return get_model_size(NOT_DECIDED, formula + ": near the threshold (S1). The rules say to leave the"
                              f" band from {get_text_of(numbers / 2)} to {get_text_of(2 * numbers)} parameters"
                              " and do not say to which side without the noise level (S4)" + loose)
    return get_model_size(LEFT, formula + ": not between half and twice the threshold (S2; three parameters"
                          " for each number is only a rule of thumb)")


def get_initialisation_entry(settings):
    label = "the gain product is proved; that He initialisation is that choice is recollected"
    gains = [item[-1] if isinstance(item, list) else item for item in settings.get("layer_gains", [])]
    product = math.prod(gains) if gains else None
    measured = ["layer_gains"] if gains else []

    def get_initialisation(new, formula, missing=()):
        return get_entry("initialisation", product, new, "A1", label, formula, measured, missing)

    normalisation = settings.get("normalisation")
    if normalisation is None:
        return get_initialisation(NOT_DECIDED, "A1 depends on whether there is normalisation", ["normalisation"])
    if normalisation != "none":
        return get_initialisation(LEFT, "with normalisation the layers are rescaled")
    if not gains:
        return get_initialisation(NOT_DECIDED, "needs the product of the layer gains", ["layer_gains"])
    formula = f"product of the {len(gains)} layer gains = {get_text_of(float(product))}"
    if 0.5 <= product <= 2:   # the margin of the page
        return get_initialisation(LEFT, formula + ", inside one half to two")
    return get_initialisation("initialise for a gain of one per layer and measure again",
                              formula + ", outside one half to two (He initialisation for ReLU layers,"
                              " zero biases)")


def get_activation_entry(settings):
    old = settings.get("activation")
    share = settings.get("dead_unit_share")

    def get_activation(new, formula, missing=()):
        return get_entry("activation", old, new, "A5", "proved (a leaky ReLU merges no two inputs)", formula,
                         [] if share is None else ["dead_unit_share"], missing)

    if old is None:
        return get_activation(NOT_DECIDED, "A5 is for relu", ["activation"])
    if old == "leaky_relu":
        return get_activation(LEFT, "already a leaky ReLU")
    if old != "relu":
        return get_activation(NOT_DECIDED, "A5 speaks only of relu")
    if share is None:
        return get_activation(NOT_DECIDED, "needs the share of dead units", ["dead_unit_share"])
    formula = f"dead unit share = {get_text_of(share)}"
    if share > 0.1:           # the margin of the page
        return get_activation("leaky_relu", formula + ", above one tenth")
    return get_activation(LEFT, formula + ", not above one tenth")


def get_clip_entry(settings):
    limit = settings["clip_norm"]
    optimizer = settings.get("optimizer")

    def get_clip(formula):
        return get_entry("clip_norm", limit, LEFT, "O7", "proved", formula)

    if optimizer != "sgd":
        return get_clip("the travel bound is for gradient descent; no number for optimiser "
                        + (repr(optimizer) if optimizer else "not given"))
    total, formula, missing = get_sum_of_learning_rates(settings)
    if total is None:
        return get_clip(formula)
    if "momentum" not in settings:
        return get_clip(formula + "; the travel bound needs momentum")
    momentum = settings["momentum"]
    farthest = total * limit / (1 - momentum)
    bound = f"{get_text_of(total)} * {get_text_of(limit)}"
    if momentum:
        # the velocity of clipped gradients can reach limit / (1 - momentum)
        bound += f" / (1 - {get_text_of(momentum)})"
    return get_clip(f"{formula}; the weights travel at most {bound} = {get_text_of(farthest)}")


def get_batch_entry(settings):
    return get_entry("batch_size", settings["batch_size"], NOT_DECIDED, "O4", LINEAR,
                     "if you change it, change the learning rate by the same factor, up to the ceiling of O1")


def get_repository_report(settings, formulas):
    """One entry per hyperparameter: O1 and O3 first, then T3 and T2, then the rest in the page's order."""
    entries = []
    optimizer = settings.get("optimizer")
    new_rate = None
    recurrent = settings.get("recurrent", False)
    if recurrent:
        # the book has no result on the training of a recurrent model: the linear model of O1 to O3 reads
        # each input once, and here the same weights act at every position
        for key, rule in (("learning_rate", "O1"), ("warmup_steps", "O3")):
            if key in settings:
                entries.append(get_entry(key, settings[key], NOT_DECIDED, rule, "no rule is about a recurrent model",
                                         "O1 to O3 come from a model that is linear in its weights; the book has no"
                                         " result on the training of a recurrent model, where the same weights act"
                                         " at every position"))
    elif "learning_rate" in settings:
        entries.append(get_learning_rate_entry(settings, formulas))
        new_rate = entries[-1]["new"]
    if recurrent:
        pass
    elif optimizer == "sgd" and ("learning_rate" in settings or "warmup_steps" in settings):
        entries.append(get_warmup_entry(settings, formulas, new_rate))
    elif "warmup_steps" in settings:
        entries.append(get_entry("warmup_steps", settings["warmup_steps"], NOT_DECIDED, "O3", "argued",
                                 "O3 is applied only to sgd"))
    if "steps" in settings or "stops_on_held_out_data" in settings:
        entries.append(get_held_out_entry(settings))
    if "noise_variance" in settings and settings.get("loss", "squared_error") == "squared_error":
        entries.append(get_noise_level_entry(settings))
    if "optimizer" in settings:
        entries.append(get_optimizer_entry(settings))
    if "weight_decay" in settings:
        entries.append(get_weight_decay_entry(settings, formulas))
    if "dropout" in settings:
        entries.append(get_dropout_entry(settings))
    if "label_smoothing" in settings or settings.get("loss") == "cross_entropy":
        entries.append(get_label_smoothing_entry(settings))
    if "parameters" in settings:
        entries.append(get_size_entry(settings))
    if "normalisation" in settings or "layer_gains" in settings:
        entries.append(get_initialisation_entry(settings))
    if "activation" in settings or "dead_unit_share" in settings:
        entries.append(get_activation_entry(settings))
    if "clip_norm" in settings:
        entries.append(get_clip_entry(settings))
    if "batch_size" in settings:
        entries.append(get_batch_entry(settings))
    for key, rule in (("momentum", "none"), ("schedule", "O3"), ("augmentation", "R5, R6"), ("depth", "S9"),
                      ("skips", "A3"), ("normalisation", "A3, A4")):
        if key in settings:
            entries.append(get_entry(key, settings[key], NOT_DECIDED, rule, "",
                                     "no rule of the checklist gives a value"))
    # where each old value was read, if the settings file says so
    places = settings.get("read_from", {})
    for entry in entries:
        place = places.get(entry["hyperparameter"]) or (places.get("steps") if entry["hyperparameter"] == "steps" else None)
        if place:
            entry["read_from"] = place
    return entries


def get_table(entries):
    """The entries for a person: one row each, with the formula and what is needed below it."""
    header = ("hyperparameter", "old", "new", "rule")
    rows = [[get_text_of(to_plain(entry[name])) if entry[name] is not None else "-" for name in header]
            for entry in entries]
    widths = [max(len(row[column]) for row in [list(header)] + rows) for column in range(len(header))]

    def get_line(cells):
        return "  ".join(cell.ljust(width) for cell, width in zip(cells, widths)).rstrip()

    lines = [get_line(header), get_line(["-" * width for width in widths])]
    for row, entry in zip(rows, entries):
        lines.append(get_line(row))
        if entry["label"]:
            lines.append("    label: " + entry["label"])
        lines.append("    " + entry["formula"])
        if "read_from" in entry:
            lines.append("    read from: " + entry["read_from"])
        if entry["measured"]:
            lines.append("    measured: " + ", ".join(entry["measured"]))
        if "needs" in entry:
            lines.append("    needs: " + entry["needs"])
    return "\n".join(lines)


def run_repository(args, formulas):
    try:
        settings = json.loads(Path(args.settings).read_text(encoding="utf-8-sig"))
    except (OSError, ValueError) as error:
        sys.exit(f"cannot read {args.settings}: {error}")
    entries = get_repository_report(get_checked_settings(settings), formulas)
    if args.text:
        print(get_table(entries))
    else:
        show(entries)


def build_parser():
    parser = argparse.ArgumentParser(
        description="Compute a training setting from other settings. Needs torch, because formulas.py does.",
        epilog=__doc__, formatter_class=argparse.RawDescriptionHelpFormatter)
    commands = parser.add_subparsers(dest="command", required=True)

    report = commands.add_parser("report", help="every derived setting of a training run")
    report.add_argument("--strengths", type=float, nargs="+", help="one strength per pattern")
    report.add_argument("--signals", type=float, nargs="+", help="one signal per pattern")
    report.add_argument("--patterns", type=int, default=1, help="how many patterns (default 1)")
    report.add_argument("--strongest", type=float, help="strength of pattern 1; strength_k = strongest / k^power")
    report.add_argument("--signal", type=float, help="signal of pattern 1; signal_k = signal / k^power")
    report.add_argument("--power", type=float, default=1.0, help="how fast the spectrum falls (default 1)")
    report.add_argument("--noise-variance", type=float, required=True)
    report.add_argument("--learning-rate", type=float, required=True)
    report.add_argument("--steps", type=int, required=True)
    report.add_argument("--weight-decay", type=float, default=0.0)
    report.add_argument("--momentum", type=float, default=0.0)
    report.add_argument("--keep-chance", type=float, default=1.0)
    report.add_argument("--feature-size", type=float, default=1.0)
    report.add_argument("--batch-size", type=float, default=1)
    report.add_argument("--reference-batch-size", type=float, default=1)
    report.add_argument("--longest-run", type=int, default=100_000)
    report.set_defaults(run=run_report)

    factor = commands.add_parser("factor", help="the one-factor formula: left = factor ** repeats; give two, get the third")
    factor.add_argument("--factor", type=float)
    factor.add_argument("--left", type=float)
    factor.add_argument("--repeats", type=float)
    factor.set_defaults(run=run_factor)

    def simple(name, help_text, specs, function, labels):
        command = commands.add_parser(name, help=help_text)
        add_arguments(command, *specs)
        def run(args, formulas):
            values = function(args, formulas)
            show(dict(zip(labels, values if isinstance(values, tuple) else (values,))))
        command.set_defaults(run=run)

    simple("largest-lr", "largest stable learning rate (O1)", [("sharpness", None), ("momentum", 0.0)],
           lambda a, f: f.get_largest_learning_rate(a.sharpness, a.momentum), ["largest learning rate"])
    simple("best-lr", "best single learning rate and its factor (O2)", [("weakest", None), ("strongest", None)],
           lambda a, f: f.get_best_learning_rate(a.weakest, a.strongest),
           ["best learning rate", "factor per step"])
    simple("matching-decay", "weight decay that cuts no harder than the step count (R1)",
           [("learning-rate", None), ("steps", None)],
           lambda a, f: f.get_matching_weight_decay(a.learning_rate, a.steps), ["matching weight decay"])
    simple("stop", "best share and best step to stop at, along one pattern (T2, T4)",
           [("signal", None), ("noise-variance", None), ("learning-rate", None), ("strength", None)],
           lambda a, f: (lambda share, step: (share, step, step / 2))(
               *f.get_best_stopping_step(a.signal, a.noise_variance, a.learning_rate, a.strength)),
           ["best share", "best step", "step of the noise-level rule"])
    simple("batch", "learning rate at another batch size (O4)",
           [("learning-rate", None), ("batch-size", None), ("new-batch-size", None), ("sharpness", None)],
           lambda a, f: f.get_learning_rate_for_batch(a.learning_rate, a.batch_size, a.new_batch_size, a.sharpness),
           ["learning rate at the new batch size"])
    simple("split", "parameters and data for a compute budget (S3)",
           [("budget", None), ("model-constant", None), ("data-constant", None)],
           lambda a, f: f.get_balanced_split(a.budget, a.model_constant, a.data_constant),
           ["parameters", "data"])
    simple("crossing", "noise level above which the small model wins (S4)",
           [("small-clean", None), ("small-amplification", None), ("large-clean", None), ("large-amplification", None)],
           lambda a, f: f.get_crossing_noise_level(a.small_clean, a.small_amplification, a.large_clean, a.large_amplification),
           ["crossing noise variance"])
    simple("peak-size", "best size under the peak (S5)", [("points", None), ("decay-power", None)],
           lambda a, f: f.get_best_size_under_the_peak(a.points, a.decay_power), ["best size"])
    simple("noise-from-peak", "noise variance read off the height of the peak (N1)",
           [("height", None), ("clean-height", None), ("amplification", None)],
           lambda a, f: f.get_noise_variance_from_the_peak(a.height, a.clean_height, a.amplification),
           ["noise variance"])
    simple("forget-gate", "forget gate that remembers n steps (X9)", [("steps", None)],
           lambda a, f: f.get_forget_gate_for(a.steps), ["forget gate"])
    simple("tries", "tries with a checker (Q2)", [("chance-right", None), ("failure-allowed", None)],
           lambda a, f: f.get_tries_with_a_checker(a.chance_right, a.failure_allowed), ["tries"])
    simple("loops", "loops for a tolerance (Q3)",
           [("tolerance", None), ("first-distance", None), ("shrink-factor", None)],
           lambda a, f: f.get_loops_for(a.tolerance, a.first_distance, a.shrink_factor), ["loops"])

    dropout = commands.add_parser("dropout", help="the penalty dropout adds (R3)")
    dropout.add_argument("--keep-chance", type=float, required=True)
    dropout.add_argument("--shares", type=float, nargs="+", required=True, help="feature times weight, one per feature")
    def run_dropout(args, formulas):
        import torch
        shares = torch.tensor(args.shares, dtype=torch.float64)
        show({"dropout penalty": formulas.get_dropout_penalty(args.keep_chance, shares)})
    dropout.set_defaults(run=run_dropout)

    repository = commands.add_parser("repository", help="check the hyperparameters of a training repository")
    repository.add_argument("settings", metavar="SETTINGS.json", help="the keys of fixing-a-repository/README.md")
    repository.add_argument("--text", action="store_true", help="a plain table instead of JSON")
    repository.set_defaults(run=run_repository)
    return parser


def main():
    args = build_parser().parse_args()
    import formulas   # the Python blocks of formulas.md; imports torch
    args.run(args, formulas)


if __name__ == "__main__":
    main()
