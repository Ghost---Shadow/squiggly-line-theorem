"""
Train the printed plate "linear3" and three plates of rubber discs for seeds 0, 1, 2, evaluate on the 10,000 test
digits, and score the predictions of PREDICTIONS-discs.md. Writes experiments/optics/results/discs.json.

    python experiments/optics/run_discs.py --smoke                         # a few steps on the processor
    /c/ProgramData/miniconda3/python.exe experiments/optics/run_discs.py --device cuda    # the real run
    python experiments/optics/run_discs.py --summarise                     # the scores from results/discs.json

The real run uses the graphics card only when `--device cuda` is passed. Everything the summary prints is computed
from the results file.
"""

import argparse
import json
import statistics
import sys
import time
from pathlib import Path

import torch

sys.path.insert(0, str(Path(__file__).resolve().parent))
import discs
import optics

RESULTS = Path(__file__).resolve().parent / "results"
RESULTS_PATH = RESULTS / "discs.json"
SMOKE_PATH = RESULTS / "discs-smoke.json"
SEEDS = (0, 1, 2)
EPOCHS = 4
KINDS = ["linear3", "disc_half_wave", "disc_diagonal", "disc_free"]
BOUND_SAME = 0.03
BOUND_MORE_LIGHT = 2.0
BOUND_FAR_BELOW = 0.10


def train_one(kind, seed, fit_x, fit_y, epochs, recipe, device, design_gap, log, step_limit=None):
    settings = dict(learning_rate=recipe["learning_rate"], temperature=recipe["temperature"],
                    light_weight=recipe["light_weight"], device=device, design_gap=design_gap, log=log)
    if kind == "linear3":
        if step_limit is not None:
            fit_x, fit_y = fit_x[:step_limit * 100], fit_y[:step_limit * 100]
        return optics.train_device(kind, seed, fit_x, fit_y, epochs, **settings)
    return discs.train_disc_device(kind, seed, fit_x, fit_y, epochs, step_limit=step_limit, **settings)


def run(device, smoke):
    recipe = json.loads((RESULTS / "recipe.json").read_text())["chosen"]
    data = optics.load_mnist(device=device)
    fit_x, fit_y, _, _ = optics.split_validation(*data["train"])
    test_x, test_y = data["test"]
    seeds, epochs, step_limit, path = SEEDS, EPOCHS, None, RESULTS_PATH
    if smoke:
        seeds, epochs, step_limit, path = (0,), 1, 2, SMOKE_PATH
        fit_x, fit_y, test_x, test_y = fit_x[:300], fit_y[:300], test_x[:200], test_y[:200]
    design_gap, _ = optics.get_design_gap()
    started = time.time()
    out = dict(settings=dict(epochs=epochs, seeds=list(seeds), recipe=recipe, smoke=smoke,
                             fit_digits=int(fit_x.shape[0]), test_digits=int(test_x.shape[0]),
                             maximum_delay=discs.MAXIMUM_DELAY),
               torch_version=torch.__version__, device=str(device), runs={})
    if device == "cuda":
        out["gpu"] = torch.cuda.get_device_name(0)

    def log(message):
        print(message, flush=True)

    for seed in seeds:
        for kind in KINDS:
            model, history = train_one(kind, seed, fit_x, fit_y, epochs, recipe, device, design_gap, log, step_limit)
            result = optics.evaluate(model, test_x, test_y)
            result["history"] = history
            out["runs"][f"{kind}/{seed}"] = result
            log(f"{kind} seed {seed}: accuracy {result['accuracy']:.4f} delivered {result['delivered']:.4f}")
            out["wall_seconds"] = time.time() - started
            RESULTS.mkdir(exist_ok=True)
            path.write_text(json.dumps(out, indent=2))
    if smoke:
        print("\n=== SMOKE TEST: one seed, two steps, 300 digits; the numbers mean nothing ===")
    summarise(out)


def mean_of(out, kind, field):
    values = [run[field] for key, run in out["runs"].items() if key.split("/")[0] == kind]
    return statistics.fmean(values) if values else float("nan")


def summarise(out):
    print(f"\nseeds {out['settings']['seeds']}, epochs {out['settings']['epochs']}")
    print("device            accuracy (mean)   per seed              light in the windows (mean)")
    for kind in KINDS:
        per_seed = [out["runs"][f"{kind}/{seed}"]["accuracy"] for seed in out["settings"]["seeds"]
                    if f"{kind}/{seed}" in out["runs"]]
        print(f"{kind:17} {mean_of(out, kind, 'accuracy'):<17.4f} "
              f"{' '.join(f'{value:.4f}' for value in per_seed):21} {mean_of(out, kind, 'delivered'):.4f}")
    printed = mean_of(out, "linear3", "accuracy")
    printed_light = mean_of(out, "linear3", "delivered")
    half = mean_of(out, "disc_half_wave", "accuracy")
    half_light = mean_of(out, "disc_half_wave", "delivered")
    diagonal = mean_of(out, "disc_diagonal", "accuracy")
    free = mean_of(out, "disc_free", "accuracy")

    holds_r1 = abs(half - printed) <= BOUND_SAME and half_light >= BOUND_MORE_LIGHT * printed_light
    print(f"\nR1: half-wave within {BOUND_SAME} of the printed plate ({half - printed:+.4f}) and at least "
          f"{BOUND_MORE_LIGHT:g} times its light ({half_light / printed_light:.2f} times)")
    print(f"R1: {'holds' if holds_r1 else 'fails'}")
    holds_r2 = min(half, diagonal) >= printed - BOUND_FAR_BELOW
    print(f"\nR2: half-wave ({half - printed:+.4f}) and diagonal ({diagonal - printed:+.4f}) at most "
          f"{BOUND_FAR_BELOW} below the printed plate")
    print(f"R2: {'holds' if holds_r2 else 'fails'}")
    holds_r3 = free >= printed
    print(f"\nR3: free discs at least the printed plate ({free - printed:+.4f})")
    print(f"R3: {'holds' if holds_r3 else 'fails'}")


def main():
    parser = argparse.ArgumentParser(description=__doc__.split("\n")[1])
    parser.add_argument("--device", default="cpu", help="cpu (default) or cuda, only when the author has cleared it")
    parser.add_argument("--smoke", action="store_true")
    parser.add_argument("--summarise", action="store_true")
    arguments = parser.parse_args()
    if arguments.summarise:
        summarise(json.loads(RESULTS_PATH.read_text()))
    else:
        run("cpu" if arguments.smoke else arguments.device, arguments.smoke)


if __name__ == "__main__":
    main()
