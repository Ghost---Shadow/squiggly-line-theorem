/* The interactive figure of claim 1 of chapter 1: drag the data point, turn the amplitude and the
   frequency, and watch the nearest distance stay between its two bounds.

   It draws the sine  curve(x) = amplitude * sin(frequency * x)  and one data point. The point is
   joined to the curve in two ways: straight up or down (the vertical error, orange) and to the nearest
   point of the curve in any direction (the nearest distance, blue). The curve cannot leave the green
   wedge, because its slope is at most amplitude * frequency. That is why the nearest distance is at
   least  vertical_error / sqrt(1 + (amplitude * frequency)^2).  The curve passes every height of its
   band within half a wave, so, for a label in the band, the nearest distance is at most
   pi / frequency. The two bounds are the two green circles round the point.

   Plain JavaScript and one canvas, no library. The page works without it: the figure below it is the
   same picture drawn once. The colours are the ones of the notebooks (the seaborn "deep" palette). */
(function () {
  var root = document.getElementById("squeeze-widget");
  if (!root) { return; }

  var DEEP = { blue: "#4C72B0", orange: "#DD8452", green: "#55A868", purple: "#8172B3", grey: "#8C8C8C" };
  var X_MAX = 6.5;      // the picture shows the inputs from 0 to X_MAX
  var Y_MAX = 2.0;      // and the outputs from -Y_MAX to Y_MAX; one unit is the same length across and up
  var TOLERANCE = 0.05; // "the bound is met" means the nearest distance is within 5% of it

  var state = { amplitude: 1.0, frequency: 3.0, x: 2.2, y: 0.55 };

  function getCurve(x) { return state.amplitude * Math.sin(state.frequency * x); }

  // The nearest point of the curve to (x, y). The nearest distance is at most the vertical error, so the
  // nearest point is within the vertical error of x across: search that window, then refine.
  function getNearest(x, y) {
    var vertical = Math.abs(y - getCurve(x));
    if (vertical < 1e-9) { return { distance: 0, x: x }; }
    var low = x - vertical, high = x + vertical, steps = 4000, best = x, bestDistance = vertical, step = (high - low) / steps;
    function distanceAt(at) { var up = getCurve(at) - y; return Math.sqrt((at - x) * (at - x) + up * up); }
    for (var i = 0; i <= steps; i++) {
      var at = low + i * step, d = distanceAt(at);
      if (d < bestDistance) { bestDistance = d; best = at; }
    }
    var a = best - step, b = best + step, ratio = (Math.sqrt(5) - 1) / 2;   // golden-section refinement
    for (var k = 0; k < 40; k++) {
      var c = b - ratio * (b - a), e = a + ratio * (b - a);
      if (distanceAt(c) < distanceAt(e)) { b = e; } else { a = c; }
    }
    best = (a + b) / 2;
    return { distance: Math.min(distanceAt(best), bestDistance), x: best };
  }

  function getNumbers() {
    var slopeLimit = state.amplitude * state.frequency;
    var vertical = Math.abs(state.y - getCurve(state.x));
    var nearest = getNearest(state.x, state.y);
    return {
      slopeLimit: slopeLimit,
      vertical: vertical,
      nearest: nearest,
      lower: vertical / Math.sqrt(1 + slopeLimit * slopeLimit),
      upper: Math.PI / state.frequency,
      inBand: Math.abs(state.y) <= state.amplitude + 1e-9
    };
  }

  // ---- the page ----
  root.innerHTML = "";
  root.style.cssText = "margin: 1.2rem 0; padding: 0.8rem; border: 1px solid var(--rule, #d9d6cc); border-radius: 6px;";
  var title = document.createElement("div");
  title.innerHTML = "<strong>Try it.</strong> Drag the black point, or click anywhere to put it there. Turn the amplitude and the frequency.";
  title.style.marginBottom = "0.5rem";
  root.appendChild(title);

  var canvas = document.createElement("canvas");
  canvas.style.cssText = "width: 100%; display: block; touch-action: none; cursor: crosshair; border-radius: 4px;";
  canvas.setAttribute("role", "img");
  canvas.setAttribute("aria-label", "A sine curve with a draggable data point, the vertical error, the nearest distance and the two bounds on it.");
  root.appendChild(canvas);

  function makeSlider(label, name, min, max, step) {
    var wrap = document.createElement("label");
    wrap.style.cssText = "display: inline-block; margin: 0.6rem 1.2rem 0 0;";
    var text = document.createElement("span");
    var input = document.createElement("input");
    input.type = "range"; input.min = min; input.max = max; input.step = step; input.value = state[name];
    input.style.cssText = "vertical-align: middle; width: 9rem; margin-left: 0.4rem;";
    input.addEventListener("input", function () { state[name] = parseFloat(input.value); draw(); });
    wrap.appendChild(document.createTextNode(label + " "));
    wrap.appendChild(text); wrap.appendChild(input);
    root.appendChild(wrap);
    return { input: input, text: text };
  }
  var amplitudeSlider = makeSlider("amplitude", "amplitude", 0.2, 1.8, 0.05);
  var frequencySlider = makeSlider("frequency", "frequency", 0.5, 12, 0.1);

  function makeButton(label, onClick) {
    var button = document.createElement("button");
    button.type = "button"; button.textContent = label;
    button.style.cssText = "margin: 0.6rem 0.6rem 0 0; padding: 0.2rem 0.6rem; font: inherit; cursor: pointer;";
    button.addEventListener("click", onClick);
    root.appendChild(button);
  }
  makeButton("Meet the lower bound", function () {
    // A point very close to the curve, on a steep part: the curve is nearly a straight line there.
    state.amplitude = 1.0; state.frequency = 3.0;
    var zero = Math.round(2.2 * state.frequency / Math.PI) * Math.PI / state.frequency;
    state.x = zero; state.y = 0.04; syncSliders(); draw();
  });
  makeButton("Meet the upper bound", function () {
    // A point at the bottom of the band, straight below a peak of a steep curve.
    state.amplitude = 1.0; state.frequency = 8.0;
    var peak = (Math.PI / 2 + 2 * Math.PI * 4) / state.frequency;
    state.x = peak; state.y = -state.amplitude; syncSliders(); draw();
  });
  makeButton("Put the point outside the band", function () { state.y = state.amplitude + 0.45; draw(); });

  var readout = document.createElement("div");
  readout.style.cssText = "margin-top: 0.8rem; line-height: 1.5; font-variant-numeric: tabular-nums;";
  root.appendChild(readout);

  function syncSliders() {
    amplitudeSlider.input.value = state.amplitude;
    frequencySlider.input.value = state.frequency;
  }

  // ---- drawing ----
  var scale = 100, width = 700, height = 400, ratio = 1;
  function resize() {
    width = Math.max(280, Math.min(720, root.clientWidth - 18));
    scale = width / X_MAX;
    height = 2 * Y_MAX * scale;
    ratio = window.devicePixelRatio || 1;
    canvas.width = Math.round(width * ratio); canvas.height = Math.round(height * ratio);
    canvas.style.height = height + "px"; canvas.style.maxWidth = width + "px";
  }
  function toPixelX(x) { return x * scale; }
  function toPixelY(y) { return (Y_MAX - y) * scale; }
  function toWorldX(pixel) { return pixel / scale; }
  function toWorldY(pixel) { return Y_MAX - pixel / scale; }
  function css(name, fallback) { return getComputedStyle(document.body).getPropertyValue(name).trim() || fallback; }

  function draw() {
    resize();
    var g = canvas.getContext("2d");
    g.setTransform(ratio, 0, 0, ratio, 0, 0);
    var numbers = getNumbers();
    var foreground = css("--fg", "#222"), muted = css("--muted", "#666"), rule = css("--rule", "#d9d6cc");
    g.clearRect(0, 0, width, height);

    // the axis and the band
    g.lineWidth = 1; g.strokeStyle = rule; g.beginPath();
    g.moveTo(0, toPixelY(0)); g.lineTo(width, toPixelY(0)); g.stroke();
    g.setLineDash([4, 4]); g.strokeStyle = muted; g.beginPath();
    g.moveTo(0, toPixelY(state.amplitude)); g.lineTo(width, toPixelY(state.amplitude));
    g.moveTo(0, toPixelY(-state.amplitude)); g.lineTo(width, toPixelY(-state.amplitude)); g.stroke();
    g.setLineDash([]); g.fillStyle = muted; g.font = "12px sans-serif";
    g.fillText("the band: the labels a sine can reach", 8, toPixelY(state.amplitude) - 5);

    // the wedge the curve cannot leave: slope at most amplitude * frequency
    var curveHere = getCurve(state.x), slope = numbers.slopeLimit;
    g.fillStyle = DEEP.green + "22"; g.beginPath();
    g.moveTo(toPixelX(state.x), toPixelY(curveHere));
    g.lineTo(toPixelX(X_MAX + 1), toPixelY(curveHere + slope * (X_MAX + 1 - state.x)));
    g.lineTo(toPixelX(X_MAX + 1), toPixelY(curveHere - slope * (X_MAX + 1 - state.x)));
    g.closePath(); g.fill();
    g.beginPath();
    g.moveTo(toPixelX(state.x), toPixelY(curveHere));
    g.lineTo(toPixelX(-1), toPixelY(curveHere + slope * (state.x + 1)));
    g.lineTo(toPixelX(-1), toPixelY(curveHere - slope * (state.x + 1)));
    g.closePath(); g.fill();
    g.strokeStyle = DEEP.green; g.lineWidth = 1; g.setLineDash([2, 3]); g.beginPath();
    [-1, 1].forEach(function (sign) {
      g.moveTo(toPixelX(-1), toPixelY(curveHere - sign * slope * (state.x + 1)));
      g.lineTo(toPixelX(X_MAX + 1), toPixelY(curveHere + sign * slope * (X_MAX + 1 - state.x)));
    });
    g.stroke(); g.setLineDash([]);

    // the two bounds, as circles round the point
    var px = toPixelX(state.x), py = toPixelY(state.y);
    g.strokeStyle = DEEP.green; g.lineWidth = 1.5;
    g.setLineDash([6, 3]); g.beginPath(); g.arc(px, py, numbers.lower * scale, 0, 2 * Math.PI); g.stroke();
    g.setLineDash([2, 3]); g.beginPath(); g.arc(px, py, numbers.upper * scale, 0, 2 * Math.PI); g.stroke();
    g.setLineDash([]);

    // the curve
    g.strokeStyle = DEEP.purple; g.lineWidth = 2.2; g.beginPath();
    for (var i = 0; i <= width; i += 1) {
      var y = getCurve(toWorldX(i));
      if (i === 0) { g.moveTo(i, toPixelY(y)); } else { g.lineTo(i, toPixelY(y)); }
    }
    g.stroke();

    // the vertical error and the nearest distance
    g.lineWidth = 2.5; g.strokeStyle = DEEP.orange; g.beginPath();
    g.moveTo(px, py); g.lineTo(px, toPixelY(curveHere)); g.stroke();
    var nearX = numbers.nearest.x, nearY = getCurve(nearX);
    g.strokeStyle = DEEP.blue; g.beginPath();
    g.moveTo(px, py); g.lineTo(toPixelX(nearX), toPixelY(nearY)); g.stroke();
    g.fillStyle = DEEP.blue; g.beginPath(); g.arc(toPixelX(nearX), toPixelY(nearY), 4, 0, 2 * Math.PI); g.fill();

    // the data point
    g.fillStyle = foreground; g.beginPath(); g.arc(px, py, 6.5, 0, 2 * Math.PI); g.fill();

    writeReadout(numbers);
  }

  function describe(value) { return value.toFixed(3); }
  function swatch(color) {
    return "<span style='display:inline-block;width:0.9em;height:0.9em;background:" + color + ";border-radius:2px;vertical-align:-0.1em;margin-right:0.4em'></span>";
  }
  function writeReadout(numbers) {
    amplitudeSlider.text.textContent = state.amplitude.toFixed(2);
    frequencySlider.text.textContent = state.frequency.toFixed(1);
    var nearest = numbers.nearest.distance;
    var atLower = nearest <= numbers.lower * (1 + TOLERANCE) + 1e-6;
    var atUpper = numbers.inBand && nearest >= numbers.upper * (1 - TOLERANCE);
    var lines = [];
    lines.push(swatch(DEEP.orange) + "vertical error: <strong>" + describe(numbers.vertical) + "</strong> (what the loss sees)");
    lines.push(swatch(DEEP.blue) + "nearest distance: <strong>" + describe(nearest) + "</strong> (what the eye sees)");
    lines.push(swatch(DEEP.green) + "lower bound, vertical error / &radic;(1 + (amplitude &times; frequency)&sup2;): <strong>" + describe(numbers.lower) +
      "</strong>, slope limit " + numbers.slopeLimit.toFixed(2));
    lines.push(swatch(DEEP.green) + "upper bound, &pi; / frequency: <strong>" + describe(numbers.upper) + "</strong>" +
      (numbers.inBand ? "" : " (it needs the label in the band)"));
    var verdict;
    if (!numbers.inBand) {
      verdict = "The label is outside the band. The lower bound still holds, because the slope limit holds everywhere. The upper bound does not: a sine cannot reach a label above its top, however fast it wiggles.";
    } else if (atLower) {
      verdict = "<strong>The lower bound is met.</strong> The curve is as steep here as the slope limit allows, so the nearest point is only a little way from the point.";
    } else if (atUpper) {
      verdict = "<strong>The upper bound is met.</strong> The curve has to climb the whole way from a peak to a trough, half a wave, before it reaches the label's height.";
    } else {
      verdict = "The nearest distance is between the two bounds, as claim 1 says.";
    }
    readout.innerHTML = lines.join("<br>") + "<div style='margin-top:0.5rem'>" + verdict + "</div>";
  }

  // ---- dragging ----
  function place(event) {
    var box = canvas.getBoundingClientRect();
    var x = toWorldX((event.clientX - box.left) * (width / box.width));
    var y = toWorldY((event.clientY - box.top) * (height / box.height));
    state.x = Math.max(0.05, Math.min(X_MAX - 0.05, x));
    state.y = Math.max(-Y_MAX + 0.05, Math.min(Y_MAX - 0.05, y));
    draw();
  }
  var dragging = false;
  canvas.addEventListener("pointerdown", function (event) { dragging = true; canvas.setPointerCapture(event.pointerId); place(event); });
  canvas.addEventListener("pointermove", function (event) { if (dragging) { place(event); } });
  canvas.addEventListener("pointerup", function () { dragging = false; });
  canvas.addEventListener("pointercancel", function () { dragging = false; });
  window.addEventListener("resize", draw);

  syncSliders();
  draw();
})();
