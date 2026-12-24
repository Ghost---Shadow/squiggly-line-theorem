// The calculator against the numbers the page works out by hand. Run: node step-calculator.test.cjs
const assert = require("node:assert");
const f = require("./step-calculator.js");

assert.deepStrictEqual([0.15, 0.20, 0.25].map((r) => +f.getFactor(r, 10).toFixed(12)), [-0.5, -1, -1.5]);
assert.strictEqual(f.getEdge(10), 0.2);
assert.strictEqual(f.getEdge(50), 0.04);
assert.match(f.getVerdict(0.15, 10), /^stable/);
assert.match(f.getVerdict(0.2, 10), /^on the edge/);
assert.match(f.getVerdict(0.25, 10), /^past/);
assert.strictEqual(f.getBestStep(1, 9), 0.2);
assert.strictEqual(f.getBestSpeed(1, 9), 0.8);
assert.strictEqual(f.getBestStep(2, 8), 0.2);
assert.strictEqual(f.getStepsToShare(0.5, 0.25), 2);
assert.strictEqual(f.getStepsToShare(-1.5, 0.01), Infinity);
console.log("step-calculator: all checks pass");
