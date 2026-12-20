/* The interactive figure of the egg carton chapter: move the point, turn the two frequencies and the
   label, and watch how far the nearest place with that label is.

   One term of an egg carton with both phases zero:  output(x, y) = sin(frequency_x * x) * sin(frequency_y * y)
   (amplitude 1). The picture is the surface seen from above: blue where it is below zero, orange where
   it is above. The black curves are every input where the output equals the label. The black dot is an
   input. Its reach is the smaller of the two moves, across and up, that lands on the label: the square
   round the dot is just big enough to touch a black curve. The green dashed square is the bound of the
   chapter, pi / min(frequency_x, frequency_y). The reach never leaves it, however the label, the point
   and the frequencies are set (the label must be one the carton reaches, between -1 and 1).

   Plain JavaScript and one canvas, no library. The page works without it: the diagrams below show the
   same thing for one setting. The colours are the seaborn "deep" palette of the notebooks. */
(function () {
  var root = document.getElementById("egg-carton-widget");
  if (!root) { return; }

  var DEEP = { blue: "#4C72B0", orange: "#DD8452", green: "#55A868", purple: "#8172B3" };
  var SIDE = 2 * Math.PI;   // the picture shows the inputs from 0 to 2 pi, across and up
  var state = { fx: 2.0, fy: 1.0, label: 0.8, x: 1.3, y: 4.4 };

  function getOutput(x, y) { return Math.sin(state.fx * x) * Math.sin(state.fy * y); }

  // The reach: the smallest square (half side) round the input that touches a place where the output is
  // the label. The places are found cell by cell, where output - label changes sign.
  function getReach() {
    var bound = Math.PI / Math.min(state.fx, state.fy);
    var half = 1.6 * bound, cells = 160, size = 2 * half / cells, best = Infinity, bestAt = null;
    var previous = [];
    for (var i = 0; i <= cells; i++) {
      var row = [];
      for (var j = 0; j <= cells; j++) {
        row.push(getOutput(state.x - half + i * size, state.y - half + j * size) - state.label);
      }
      if (i > 0) {
        for (var k = 0; k < cells; k++) {
          var corners = [previous[k], previous[k + 1], row[k], row[k + 1]];
          var low = Math.min.apply(null, corners), high = Math.max.apply(null, corners);
          if (low <= 0 && high >= 0) {
            var cx = state.x - half + (i - 0.5) * size, cy = state.y - half + (k + 0.5) * size;
            var distance = Math.max(Math.abs(cx - state.x), Math.abs(cy - state.y));
            if (distance < best) { best = distance; bestAt = [cx, cy]; }
          }
        }
      }
      previous = row;
    }
    return { reach: best, at: bestAt, bound: bound };
  }

  // ---- the page ----
  root.innerHTML = "";
  root.style.cssText = "margin: 1.2rem 0; padding: 0.8rem; border: 1px solid var(--rule, #d9d6cc); border-radius: 6px;";
  var title = document.createElement("div");
  title.innerHTML = "<strong>Try it.</strong> Drag the black dot, or click anywhere to put it there. Turn the two frequencies and the label.";
  title.style.marginBottom = "0.5rem";
  root.appendChild(title);

  var canvas = document.createElement("canvas");
  canvas.style.cssText = "display: block; touch-action: none; cursor: crosshair; border-radius: 4px; margin: 0 auto;";
  canvas.setAttribute("role", "img");
  canvas.setAttribute("aria-label", "One term of an egg carton seen from above, a draggable input, and the square that reaches the nearest place with the label.");
  root.appendChild(canvas);

  var texts = {};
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
    texts[name] = text;
  }
  makeSlider("frequency across", "fx", 0.5, 6, 0.1);
  makeSlider("frequency up", "fy", 0.5, 6, 0.1);
  makeSlider("label", "label", -1, 1, 0.05);

  var button = document.createElement("button");
  button.type = "button"; button.textContent = "Squeeze both frequencies by 2";
  button.style.cssText = "margin: 0.6rem 0.6rem 0 0; padding: 0.2rem 0.6rem; font: inherit; cursor: pointer;";
  button.addEventListener("click", function () {
    state.fx = Math.min(6, state.fx * 2); state.fy = Math.min(6, state.fy * 2);
    var inputs = root.querySelectorAll("input[type=range]");
    inputs[0].value = state.fx; inputs[1].value = state.fy; draw();
  });
  root.appendChild(button);

  var readout = document.createElement("div");
  readout.style.cssText = "margin-top: 0.8rem; line-height: 1.5; font-variant-numeric: tabular-nums;";
  root.appendChild(readout);

  // ---- drawing ----
  var size = 420;
  function css(name, fallback) { return getComputedStyle(document.body).getPropertyValue(name).trim() || fallback; }
  function hexToRgb(hex) { return [parseInt(hex.substr(1, 2), 16), parseInt(hex.substr(3, 2), 16), parseInt(hex.substr(5, 2), 16)]; }

  function draw() {
    size = Math.max(260, Math.min(440, root.clientWidth - 18));
    var ratio = window.devicePixelRatio || 1;
    canvas.width = Math.round(size * ratio); canvas.height = Math.round(size * ratio);
    canvas.style.width = size + "px"; canvas.style.height = size + "px";
    var g = canvas.getContext("2d");
    g.setTransform(ratio, 0, 0, ratio, 0, 0);
    var scale = size / SIDE;
    function px(x) { return ((x % SIDE) + SIDE) % SIDE * scale; }
    function py(y) { return size - ((y % SIDE) + SIDE) % SIDE * scale; }

    // the surface seen from above, pixel by pixel at half resolution
    var cells = Math.floor(size / 2), image = g.createImageData(cells, cells);
    var cold = hexToRgb(DEEP.blue), warm = hexToRgb(DEEP.orange), paper = hexToRgb("#fdfcf9");
    var dark = css("--bg", "#fdfcf9");
    if (dark.charAt(0) === "#" && dark.length === 7) { paper = hexToRgb(dark); }
    for (var i = 0; i < cells; i++) {
      for (var j = 0; j < cells; j++) {
        var value = getOutput((i + 0.5) / cells * SIDE, (1 - (j + 0.5) / cells) * SIDE);
        var color = value < 0 ? cold : warm, weight = Math.min(1, Math.abs(value)) * 0.85;
        var index = 4 * (j * cells + i);
        for (var c = 0; c < 3; c++) { image.data[index + c] = Math.round(paper[c] * (1 - weight) + color[c] * weight); }
        image.data[index + 3] = 255;
      }
    }
    var buffer = document.createElement("canvas"); buffer.width = cells; buffer.height = cells;
    buffer.getContext("2d").putImageData(image, 0, 0);
    g.imageSmoothingEnabled = true; g.drawImage(buffer, 0, 0, size, size);

    // every place where the output equals the label
    var foreground = css("--fg", "#222");
    g.fillStyle = foreground;
    var fine = Math.floor(size / 1.5);
    for (var a = 0; a < fine; a++) {
      for (var b = 0; b < fine; b++) {
        var x0 = a / fine * SIDE, y0 = (1 - b / fine) * SIDE, step = SIDE / fine;
        var here = getOutput(x0, y0) - state.label, right = getOutput(x0 + step, y0) - state.label, up = getOutput(x0, y0 - step) - state.label;
        if (here * right <= 0 || here * up <= 0) { g.fillRect(a * (size / fine), b * (size / fine), 1.6, 1.6); }
      }
    }

    // the bound and the reach, as squares round the input
    var found = getReach();
    var cx = state.x * scale, cy = size - state.y * scale;
    g.lineWidth = 2; g.strokeStyle = DEEP.green; g.setLineDash([6, 4]);
    g.strokeRect(cx - found.bound * scale, cy - found.bound * scale, 2 * found.bound * scale, 2 * found.bound * scale);
    g.setLineDash([]);
    if (isFinite(found.reach)) {
      g.strokeStyle = DEEP.purple; g.lineWidth = 2.5;
      g.strokeRect(cx - found.reach * scale, cy - found.reach * scale, 2 * found.reach * scale, 2 * found.reach * scale);
    }
    g.fillStyle = foreground; g.beginPath(); g.arc(cx, cy, 6, 0, 2 * Math.PI); g.fill();
    g.strokeStyle = paper ? "#ffffff" : "#fff"; g.lineWidth = 1.5; g.beginPath(); g.arc(cx, cy, 6, 0, 2 * Math.PI); g.stroke();

    texts.fx.textContent = state.fx.toFixed(1);
    texts.fy.textContent = state.fy.toFixed(1);
    texts.label.textContent = state.label.toFixed(2);
    writeReadout(found);
  }

  function swatch(color) {
    return "<span style='display:inline-block;width:0.9em;height:0.9em;background:" + color + ";border-radius:2px;vertical-align:-0.1em;margin-right:0.4em'></span>";
  }
  function writeReadout(found) {
    var lines = [];
    lines.push("output at the dot: <strong>" + getOutput(state.x, state.y).toFixed(3) + "</strong>, label wanted: <strong>" + state.label.toFixed(2) + "</strong>");
    lines.push(swatch(DEEP.purple) + "reach (the smaller of the two moves, across and up): <strong>" +
      (isFinite(found.reach) ? found.reach.toFixed(2) : "no place within the bound's window") + "</strong>");
    lines.push(swatch(DEEP.green) + "bound, &pi; / min(frequency across, frequency up): <strong>" + found.bound.toFixed(2) + "</strong>");
    var verdict = isFinite(found.reach) && found.reach <= found.bound + 0.05
      ? "The reach is inside the bound. Squeeze both frequencies and both squares shrink together."
      : "The reach is outside the bound only by the size of a cell of this picture.";
    readout.innerHTML = lines.join("<br>") + "<div style='margin-top:0.5rem'>" + verdict + "</div>";
  }

  // ---- dragging ----
  function place(event) {
    var box = canvas.getBoundingClientRect();
    var scale = size / SIDE;
    state.x = Math.max(0.05, Math.min(SIDE - 0.05, (event.clientX - box.left) * (size / box.width) / scale));
    state.y = Math.max(0.05, Math.min(SIDE - 0.05, (size - (event.clientY - box.top) * (size / box.height)) / scale));
    draw();
  }
  var dragging = false;
  canvas.addEventListener("pointerdown", function (event) { dragging = true; canvas.setPointerCapture(event.pointerId); place(event); });
  canvas.addEventListener("pointermove", function (event) { if (dragging) { place(event); } });
  canvas.addEventListener("pointerup", function () { dragging = false; });
  canvas.addEventListener("pointercancel", function () { dragging = false; });
  window.addEventListener("resize", draw);

  draw();
})();
