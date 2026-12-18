// Checks the JavaScript port against the numbers of book/rules-of-thumb/formulas/README.md.
// Run: node formulas.test.mjs      Exit code 1 when one check fails.
import * as f from "./formulas.js";

let failures = 0;
function check(name, got, want, tolerance = 1e-9) {
  const ok = typeof want === "boolean" || typeof want === "string"
    ? got === want
    : got === want || Math.abs(got - want) <= tolerance * Math.max(1, Math.abs(want));
  console.log(`${ok ? "ok  " : "FAIL"} ${name}: got ${got}, want ${want}`);
  if (!ok) failures++;
}

// the by-hand example: one pattern, strength 2, signal 0.4, noise variance 0.04
{
  const r = f.getTrainingReport([2], [0.4], 0.04, 0.01, 80);
  check("by hand: share learned", r["share learned of each pattern"][0], 0.80135, 1e-5);
  check("by hand: best share", r["best share of each pattern"][0], 0.8);
  check("by hand: expected error now", r["expected error now"], 0.032, 1e-5);
  check("by hand: error if never stopped", r["expected error if never stopped"], 0.04);
  check("by hand: best step", r["best step to stop at"], 80);
  check("by hand: matching weight decay", r["weight decay that matches this step count"], 1.25);
  check("by hand: steps the pattern needs", r["steps each pattern needs"][0], 50);
  check("by hand: stable", r["stable"], true);
  check("by hand: patterns below the floor", r["patterns below the floor"], 0);
}

// strengths 1 and 9
{
  const [bestRate, bestFactor] = f.getBestLearningRate(1, 9);
  check("best learning rate for 1 and 9", bestRate, 0.2);
  check("factor at the best learning rate", bestFactor, 0.8);
  const r = f.getTrainingReport([1, 9], [1, 1], 0.1, 0.2, 10);
  check("report: best learning rate", r["best learning rate"], 0.2);
  check("report: factor at the best learning rate", r["factor at the best learning rate"], 0.8);
  check("report: factor of pattern 1 at rate 0.2", r["factor of each pattern"][0], 0.8);
  check("report: factor of pattern 2 at rate 0.2", r["factor of each pattern"][1], -0.8);
}

check("dropout penalty", f.getDropoutPenalty(0.5, [3, 1]), 10);
check("largest learning rate", f.getLargestLearningRate(10, 0.9), 0.38);
{
  const [parameterCount, dataCount] = f.getBalancedSplit(1e6, 4, 1);
  check("balanced split: parameters", parameterCount, 2000);
  check("balanced split: data", dataCount, 500);
}
check("tries with a checker", f.getTriesWithAChecker(0.3, 0.01), 13);
check("loops for a tolerance", f.getLoopsFor(1e-3, 1, 0.5), 10);
check("reach of 0.98", f.getReach(0.98), 50);

// one factor: the three unknowns agree with each other
check("what is left", f.getWhatIsLeft(0.5, 10), 2 ** -10);
check("repeats needed", f.getRepeatsNeeded(0.5, 2 ** -10), 10);
check("factor needed", f.getFactorNeeded(10, 2 ** -10), 0.5);
check("training factor", f.getTrainingFactor(2, 0.01), 0.98);
check("training factor with decay", f.getTrainingFactor(2, 0.01, 1), 0.97);

// the other converters of the page
check("matching weight decay", f.getMatchingWeightDecay(0.01, 80), 1.25);
check("learning rate for a batch, below the edge", f.getLearningRateForBatch(0.01, 32, 64, 10), 0.02);
check("learning rate for a batch, stopped at the edge", f.getLearningRateForBatch(0.1, 32, 640, 10), 0.2);
check("best size under the peak", f.getBestSizeUnderThePeak(100, 1), 50);
{
  const [share, step] = f.getBestStoppingStep(0.4, 0.04, 0.01, 2);
  check("best stopping step: share", share, 0.8);
  check("best stopping step: step", step, 79.7, 1e-3);
}
check("forget gate", f.getForgetGateFor(50), 0.98);
check("crossing noise level", f.getCrossingNoiseLevel(0.5, 1, 0.1, 3), 0.2);
check("noise variance from the peak", f.getNoiseVarianceFromThePeak(5, 1, 100), 0.04);

// the report does not break above the edge
{
  const r = f.getTrainingReport([1, 9], [1, 1], 0.0, 0.25, 100000);
  check("above the edge: stable", r["stable"], false);
  check("above the edge: error if never stopped", r["expected error if never stopped"], Infinity);
  check("above the edge: error now has no NaN", Number.isNaN(r["expected error now"]), false);
}

// weight decay and dropout enter the factor
{
  const r = f.getTrainingReport([2], [1], 0.0, 0.01, 100, 0.5, 0, 0.5);
  check("dropout adds to the weight decay", r["weight decay used"], 1.5);
  check("factor with decay and dropout", r["factor of each pattern"][0], 1 - 0.01 * 3.5);
}

if (failures) {
  console.log(`${failures} check(s) failed`);
  process.exit(1);
}
console.log("all checks passed");
