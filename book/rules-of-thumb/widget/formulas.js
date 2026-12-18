// A JavaScript port of the Python in book/rules-of-thumb/formulas/README.md
// (the sections "One factor, solved for different unknowns", "One function with every
// setting in it" and "From one setting to another").
// No dependency. Arrays of numbers stand in for the tensors of the Python.
// Every function has the name of the Python one, in camel case, and the same arguments.
// Nothing here is a formula that is not on that page.

// ---- small helpers for arrays (the broadcasting torch does for free) ----

const sum = (values) => values.reduce((total, value) => total + value, 0);
const maxOf = (values) => values.reduce((a, b) => (b > a ? b : a), -Infinity);
const minOf = (values) => values.reduce((a, b) => (b < a ? b : a), Infinity);

// ---- one factor, solved for different unknowns ----

export function getWhatIsLeft(factor, repeatCount) {
  return factor ** repeatCount;
}

export function getRepeatsNeeded(factor, leftAllowed) {
  return Math.log(leftAllowed) / Math.log(factor);
}

export function getFactorNeeded(repeatCount, leftAllowed) {
  return leftAllowed ** (1 / repeatCount);
}

export function getReach(factor) {
  return 1 / (1 - factor);
}

export function getTrainingFactor(strength, learningRate, weightDecay = 0.0) {
  return 1 - learningRate * (strength + weightDecay);
}

// ---- one function with every setting in it ----

// The first two lines of get_training_report: the settings that only change the two
// numbers of the factor. Returns [learningRate, weightDecay] as the report uses them.
export function getAdjustedSettings(learningRate, weightDecay = 0.0, keepChance = 1.0,
                                    featureSize = 1.0, batchSize = 1, referenceBatchSize = 1) {
  const adjustedLearningRate = learningRate * batchSize / referenceBatchSize;           // rule O4
  const adjustedWeightDecay = weightDecay + featureSize * (1 - keepChance) / keepChance; // rule R3
  return [adjustedLearningRate, adjustedWeightDecay];
}

// The inner function get_error_after of get_training_report, for one number of steps
// (Infinity allowed). strength, signal: one number per pattern. learningRate and weightDecay
// are the adjusted ones. A sum that overflows to NaN (infinity times zero) is reported
// as Infinity: the error grew without limit.
export function getErrorAfter(steps, strength, signal, noiseVariance, learningRate, weightDecay) {
  let total = 0;
  for (let k = 0; k < strength.length; k++) {
    const raised = strength[k] + weightDecay;
    const factor = 1 - learningRate * raised;
    const share = strength[k] / raised * (1 - factor ** steps);
    total += (1 - share) ** 2 * signal[k] ** 2 + share ** 2 * noiseVariance;
  }
  return Number.isNaN(total) ? Infinity : total;
}

// The share learned of each pattern after `steps` steps.
export function getShareLearned(steps, strength, learningRate, weightDecay) {
  return strength.map((s) => {
    const raised = s + weightDecay;
    const factor = 1 - learningRate * raised;
    return s / raised * (1 - factor ** steps);
  });
}

// The line "best share of each pattern" of the report, on its own: signal ** 2 / (signal ** 2 + noise_variance).
export function getBestShareOfEach(signal, noiseVariance) {
  return signal.map((a) => a ** 2 / (a ** 2 + noiseVariance));                              // T4
}

// Same arguments and same keys as get_training_report. strength, signal: arrays of
// one number per pattern. The result holds numbers, arrays (one number per pattern) and
// one boolean ("stable"). Two keys are added that the Python only keeps inside:
// "learning rate used" and "weight decay used" (the two rescaled settings).
export function getTrainingReport(strength, signal, noiseVariance, learningRate, stepCount,
                                  weightDecay = 0.0, momentum = 0.0, keepChance = 1.0,
                                  featureSize = 1.0, batchSize = 1, referenceBatchSize = 1,
                                  longestRun = 100_000) {
  [learningRate, weightDecay] = getAdjustedSettings(
    learningRate, weightDecay, keepChance, featureSize, batchSize, referenceBatchSize);

  const raised = strength.map((s) => s + weightDecay);
  const factor = raised.map((r) => 1 - learningRate * r);
  const raisedMax = maxOf(raised);
  const raisedMin = minOf(raised);
  const getErrorAt = (steps) =>
    getErrorAfter(steps, strength, signal, noiseVariance, learningRate, weightDecay);

  // error_curve = get_error_after(torch.arange(longest_run)); its argmin and its min
  const rate = strength.map((s, k) => s / raised[k]);          // the share that decay leaves
  const signalSquared = signal.map((a) => a ** 2);
  let bestStep = 0;
  let bestError = Infinity;
  for (let steps = 0; steps < longestRun; steps++) {
    let error = 0;
    for (let k = 0; k < rate.length; k++) {
      const share = rate[k] * (1 - factor[k] ** steps);
      error += (1 - share) ** 2 * signalSquared[k] + share ** 2 * noiseVariance;
    }
    if (error < bestError) {                                   // NaN never wins, as with Infinity
      bestError = error;
      bestStep = steps;
    }
  }
  if (bestError === Infinity) bestError = getErrorAt(0);   // every entry infinite: argmin is 0

  const shareLearned = getShareLearned(stepCount, strength, learningRate, weightDecay);
  const allDecay = factor.every((f) => Math.abs(f) < 1);
  const matchingDecay = 1 / (learningRate * stepCount);
  return {
    "learning rate used": learningRate,
    "weight decay used": weightDecay,
    "factor of each pattern": factor,
    "stable": learningRate * raisedMax < 2 * (1 + momentum),                                  // O1
    "largest learning rate": 2 * (1 + momentum) / raisedMax,                                  // O1
    "best learning rate": 2 / (raisedMin + raisedMax),                                        // O2
    "factor at the best learning rate": (raisedMax - raisedMin) / (raisedMax + raisedMin),
    "steps each pattern needs": raised.map((r) => 1 / (learningRate * r)),                    // O10
    "share learned of each pattern": shareLearned,
    "best share of each pattern": getBestShareOfEach(signal, noiseVariance),                  // T4
    "expected error now": getErrorAt(stepCount),
    "expected error if never stopped": allDecay ? getErrorAt(Infinity) : Infinity,
    "best step to stop at": bestStep,                                                         // T3
    "expected error at the best step": bestError,
    "weight decay that matches this step count": matchingDecay,                               // R1
    "patterns below the floor": strength.filter((s) => s < weightDecay + matchingDecay).length,
  };
}

// ---- from one setting to another ----

export function getLargestLearningRate(sharpness, momentum = 0.0) {
  return 2 * (1 + momentum) / sharpness;
}

// returns [learningRate, factorPerStep]
export function getBestLearningRate(weakestStrength, strongestStrength) {
  const learningRate = 2 / (weakestStrength + strongestStrength);
  const factorPerStep = (strongestStrength - weakestStrength) / (strongestStrength + weakestStrength);
  return [learningRate, factorPerStep];
}

export function getMatchingWeightDecay(learningRate, stepCount) {
  return 1 / (learningRate * stepCount);
}

// shares: feature times weight, one per feature
export function getDropoutPenalty(keepChance, shares) {
  const maskVariance = (1 - keepChance) / keepChance;
  return maskVariance * sum(shares.map((share) => share ** 2));
}

export function getLearningRateForBatch(learningRate, batchSize, newBatchSize, sharpness) {
  const scaled = learningRate * newBatchSize / batchSize;
  return Math.min(scaled, getLargestLearningRate(sharpness));   // the rule stops at the edge
}

// returns [parameterCount, dataCount]
export function getBalancedSplit(budget, modelConstant, dataConstant) {
  const parameterCount = Math.sqrt(budget * modelConstant / dataConstant);
  const dataCount = Math.sqrt(budget * dataConstant / modelConstant);
  return [parameterCount, dataCount];
}

export function getCrossingNoiseLevel(smallClean, smallAmplification, largeClean, largeAmplification) {
  return (smallClean - largeClean) / (largeAmplification - smallAmplification);
}

export function getBestSizeUnderThePeak(pointCount, decayPower) {
  return decayPower / (decayPower + 1) * pointCount;
}

// returns [bestShare, bestStep]; the noise-level rule stops at bestStep / 2
export function getBestStoppingStep(signal, noiseVariance, learningRate, strength) {
  const bestShare = signal ** 2 / (signal ** 2 + noiseVariance);
  const bestStep = Math.log(1 + signal ** 2 / noiseVariance) / -Math.log(1 - learningRate * strength);
  return [bestShare, bestStep];
}

export function getNoiseVarianceFromThePeak(height, cleanHeight, amplification) {
  return (height - cleanHeight) / amplification;
}

export function getForgetGateFor(stepCount) {
  return 1 - 1 / stepCount;
}

export function getTriesWithAChecker(chanceRight, failureAllowed) {
  return Math.ceil(Math.log(failureAllowed) / Math.log(1 - chanceRight));
}

export function getLoopsFor(tolerance, firstDistance, shrinkFactor) {
  return Math.ceil(Math.log(tolerance / firstDistance) / Math.log(shrinkFactor));
}
