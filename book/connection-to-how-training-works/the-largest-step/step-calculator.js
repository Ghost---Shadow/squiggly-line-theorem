/* The calculator of the page "The largest step": type the strongest and weakest strength of a fixed
   kernel and a learning rate, and read what the page's theorems give. It is for a model linear in its
   weights, with a fixed kernel and full-batch gradient descent on squared loss. A real network is not
   that model.

   Plain JavaScript and one canvas, no library. The page reads without it: the worked examples hold the
   same numbers. `node step-calculator.test.cjs` checks the formulas against those examples. */
(function () {
  "use strict";

  // 1 - learning_rate * strength: what one step multiplies the error by.
  function getFactor(learningRate, strength) { return 1 - learningRate * strength; }

  // `stable_exactly_below_two_over_strength`: the edge is 2 / strongest.
  function getEdge(strongest) { return 2 / strongest; }

  function getVerdict(learningRate, strongest) {
    var rate = learningRate * strongest;
    if (Math.abs(rate - 2) < 1e-12) { return "on the edge: the error keeps its size"; }
    return rate < 2 ? "stable: the error shrinks" : "past the edge: the error grows";
  }

  // `condition_number_sets_the_speed`.
  function getBestStep(weakest, strongest) { return 2 / (weakest + strongest); }
  function getBestSpeed(weakest, strongest) { return (strongest - weakest) / (strongest + weakest); }

  // Steps until the share |factor|^steps is at most `tolerance`; Infinity when it never is.
  function getStepsToShare(factor, tolerance) {
    var size = Math.abs(factor);
    if (size >= 1) { return Infinity; }
    if (size === 0) { return 1; }
    return Math.ceil(Math.log(tolerance) / Math.log(size) - 1e-9);
  }

  var formulas = { getFactor: getFactor, getEdge: getEdge, getVerdict: getVerdict,
    getBestStep: getBestStep, getBestSpeed: getBestSpeed, getStepsToShare: getStepsToShare };
  if (typeof module !== "undefined" && module.exports) { module.exports = formulas; }
  if (typeof document === "undefined") { return; }
  var root = document.getElementById("step-calculator");
  if (!root) { return; }

  var FIELDS = [["strongest", "strongest strength", 10], ["weakest", "weakest strength", 1],
    ["rate", "learning rate", 0.15], ["momentum", "momentum", 0], ["tolerance", "share of error to reach", 0.01]];
  var form = document.createElement("div");
  var inputs = {};
  FIELDS.forEach(function (field) {
    var label = document.createElement("label");
    label.style.display = "block";
    label.textContent = field[1] + " ";
    var input = document.createElement("input");
    input.type = "number"; input.step = "any"; input.value = field[2];
    input.addEventListener("input", draw);
    label.appendChild(input);
    form.appendChild(label);
    inputs[field[0]] = input;
  });
  var output = document.createElement("div");
  output.setAttribute("aria-live", "polite");
  var canvas = document.createElement("canvas");
  canvas.width = 560; canvas.height = 240; canvas.style.maxWidth = "100%";
  canvas.setAttribute("role", "img");
  canvas.setAttribute("aria-label", "Share of error left against steps for the strongest and the weakest direction");
  root.textContent = "";
  var note = document.createElement("p");
  note.textContent = "For a model linear in its weights with a fixed kernel and full-batch gradient descent. "
    + "A real network is not that model.";
  [note, form, output, canvas].forEach(function (part) { root.appendChild(part); });

  function draw() {
    var v = {};
    Object.keys(inputs).forEach(function (key) { v[key] = parseFloat(inputs[key].value); });
    if (!(v.strongest > 0 && v.weakest > 0 && v.weakest <= v.strongest && v.rate > 0
          && v.momentum >= 0 && v.momentum < 1 && v.tolerance > 0 && v.tolerance < 1)) {
      output.textContent = "Needs 0 < weakest ≤ strongest, a positive rate, momentum in [0, 1) and a share in (0, 1).";
      return;
    }
    var lines = ["edge 2 / strongest = " + getEdge(v.strongest).toPrecision(4) + "; " + getVerdict(v.rate, v.strongest),
      "best fixed step = " + getBestStep(v.weakest, v.strongest).toPrecision(4) + ", which shrinks every direction by at least a factor "
        + getBestSpeed(v.weakest, v.strongest).toPrecision(4) + " a step"];
    [["strongest", v.strongest], ["weakest", v.weakest]].forEach(function (pair) {
      var factor = getFactor(v.rate, pair[1]);
      var steps = getStepsToShare(factor, v.tolerance);
      lines.push(pair[0] + " direction: factor " + factor.toPrecision(4) + ", clock "
        + (1 / (v.rate * pair[1])).toPrecision(4) + " steps, reaches the share "
        + (steps === Infinity ? "never" : "after " + steps + " steps"));
    });
    if (v.momentum > 0) {
      var edge = 2 * (1 + v.momentum) / v.strongest;
      lines.push("with momentum the edge is " + edge.toPrecision(4) + " (below it every state tends to zero); "
        + "the factors and clocks above are for plain gradient descent");
    }
    output.innerHTML = "";
    lines.forEach(function (line) { var p = document.createElement("p"); p.textContent = line; output.appendChild(p); });
    plot(v);
  }

  function plot(v) {
    var context = canvas.getContext("2d");
    var width = canvas.width, height = canvas.height, steps = 60;
    context.clearRect(0, 0, width, height);
    context.strokeStyle = "#8C8C8C"; context.lineWidth = 1;
    context.strokeRect(0.5, 0.5, width - 1, height - 1);
    [["#DD8452", v.strongest], ["#4C72B0", v.weakest]].forEach(function (pair) {
      var factor = getFactor(v.rate, pair[1]);
      context.strokeStyle = pair[0]; context.lineWidth = 2; context.beginPath();
      for (var step = 0; step <= steps; step++) {
        var share = Math.min(Math.abs(Math.pow(factor, step)), 1.2);
        var x = step / steps * width, y = height - share / 1.2 * height;
        if (step === 0) { context.moveTo(x, y); } else { context.lineTo(x, y); }
      }
      context.stroke();
    });
    context.fillStyle = "#8C8C8C"; context.font = "12px sans-serif";
    context.fillText("share of error left (0 to 1.2) over 60 steps; orange strongest, blue weakest", 8, 14);
  }

  draw();
})();
