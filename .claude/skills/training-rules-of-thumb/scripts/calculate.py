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
    return parser


def main():
    args = build_parser().parse_args()
    import formulas   # the Python blocks of formulas.md; imports torch
    args.run(args, formulas)


if __name__ == "__main__":
    main()
