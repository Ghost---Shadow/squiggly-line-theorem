// The page: sliders, a three.js picture, the read-out and the "One factor" panel.
// The formulas are in formulas.js (a port of ../formulas/README.md); nothing here adds a formula.
import * as THREE from "three";
import { OrbitControls } from "./vendor/OrbitControls.js";
import {
  getTrainingReport, getAdjustedSettings, getErrorAfter, getShareLearned, getBestShareOfEach,
  getWhatIsLeft, getRepeatsNeeded, getFactorNeeded, getReach,
} from "./formulas.js";

const $ = (selector) => document.querySelector(selector);
const clamp = (x, lo, hi) => Math.min(hi, Math.max(lo, x));
const COLORS = { stable: "#0173b2", warn: "#d55e00", now: "#de8f05", lowest: "#029e73", other: "#cc78bc" };

// ---------------------------------------------------------------- the settings

// kind: "lin" | "log" | "logzero" (log scale with 0 at the left end of the slider).
// lo, hi: the ends of the slider. limits: what a typed number is clamped to.
const CONTROLS = [
  { group: "The problem" },
  { id: "patternCount", label: "Number of patterns", kind: "lin", lo: 1, hi: 40, integer: true, limits: [1, 40],
    hint: "The model has this many patterns, each with a strength." },
  { id: "strongest", label: "Strongest strength", kind: "log", lo: 0.1, hi: 100, limits: [0.001, 10000],
    hint: "Pattern k has strength strongest / k^power." },
  { id: "strengthPower", label: "How fast the strengths fall (power)", kind: "lin", lo: 0, hi: 3, step: 0.05, limits: [0, 6],
    hint: "0: all strengths equal." },
  { id: "strongestSignal", label: "Signal along the first pattern", kind: "lin", lo: 0.05, hi: 2, step: 0.01, limits: [0.001, 10],
    hint: "How much of the true labels lies along pattern 1. Pattern k has this / k^power." },
  { id: "signalPower", label: "How fast the signal falls (power)", kind: "lin", lo: 0, hi: 3, step: 0.05, limits: [0, 6],
    hint: "0: the same signal along every pattern." },
  { id: "noiseVariance", label: "Noise variance", kind: "logzero", lo: 0.0001, hi: 10, limits: [0, 100],
    hint: "The variance of the noise on each label. The left end is 0." },
  { group: "The settings" },
  { id: "learningRate", label: "Learning rate", kind: "log", lo: 0.0001, hi: 10, limits: [1e-6, 100],
    hint: "Log scale." },
  { id: "stepCount", label: "Step count", kind: "log", lo: 1, hi: 100000, integer: true, limits: [1, 10000000],
    hint: "Log scale." },
  { id: "weightDecay", label: "Weight decay", kind: "logzero", lo: 0.0001, hi: 10, limits: [0, 1000],
    hint: "Log scale. The left end is 0." },
  { id: "momentum", label: "Momentum", kind: "lin", lo: 0, hi: 0.99, step: 0.01, limits: [0, 0.999],
    hint: "Moves only the stability edge." },
  { id: "keepChance", label: "Dropout keep chance", kind: "lin", lo: 0.1, hi: 1, step: 0.01, limits: [0.01, 1],
    hint: "1: no dropout. Features of squared size 1." },
  { id: "batchSize", label: "Batch size", kind: "log", lo: 1, hi: 4096, integer: true, limits: [1, 100000],
    hint: "Log scale. Compared with the reference batch size." },
  { id: "referenceBatchSize", label: "Reference batch size", kind: "log", lo: 1, hi: 4096, integer: true, limits: [1, 100000],
    hint: "The batch size at which the learning rate was set." },
];
const SPECS = Object.fromEntries(CONTROLS.filter((c) => c.id).map((c) => [c.id, c]));

const DEFAULTS = {
  patternCount: 8, strongest: 10, strengthPower: 1, strongestSignal: 1, signalPower: 1, noiseVariance: 0.05,
  learningRate: 0.02, stepCount: 200, weightDecay: 0, momentum: 0, keepChance: 1, batchSize: 1, referenceBatchSize: 1,
};
const PRESETS = [
  { name: "the by-hand example",
    note: "One pattern of strength 2, signal 0.4, noise variance 0.04, learning rate 0.01, 80 steps.",
    values: { patternCount: 1, strongest: 2, strengthPower: 0, strongestSignal: 0.4, signalPower: 0, noiseVariance: 0.04,
      learningRate: 0.01, stepCount: 80, weightDecay: 0, momentum: 0, keepChance: 1, batchSize: 1, referenceBatchSize: 1 } },
  { name: "at the edge",
    note: "Strongest strength 10, learning rate 0.198: learning rate times strongest strength is 1.98.",
    values: { ...DEFAULTS, patternCount: 10, strongest: 10, strengthPower: 1, strongestSignal: 1, signalPower: 1,
      noiseVariance: 0.05, learningRate: 0.198, stepCount: 300 } },
  { name: "noisy labels, trained too long",
    note: "Noise variance 0.3, learning rate 0.01, 20 000 steps.",
    values: { ...DEFAULTS, patternCount: 10, strongest: 10, strengthPower: 1, strongestSignal: 1, signalPower: 1,
      noiseVariance: 0.3, learningRate: 0.01, stepCount: 20000 } },
  { name: "weight decay too strong",
    note: "Weight decay 5 against a strongest strength of 10, learning rate 0.01, 2000 steps.",
    values: { ...DEFAULTS, patternCount: 10, strongest: 10, strengthPower: 1, strongestSignal: 1, signalPower: 1,
      noiseVariance: 0.05, learningRate: 0.01, stepCount: 2000, weightDecay: 5 } },
];

const state = { ...DEFAULTS };

// ---------------------------------------------------------------- number formats

function fmt(x) {
  if (Number.isNaN(x)) return "not defined";
  if (x === Infinity) return "grows without limit";
  if (x === -Infinity) return "falls without limit";
  if (x === 0) return "0";
  let text = x.toPrecision(3);
  if (text.includes("e")) {
    const value = Number(text);
    if (Math.abs(value) >= 1e-3 && Math.abs(value) < 1e6) return String(value);
    return text.replace("e+", " × 10^").replace("e-", " × 10^-");
  }
  return text;
}
const fmtShort = (x) => (Number.isFinite(x) ? String(Number(x.toPrecision(4))) : fmt(x));

// ---------------------------------------------------------------- the controls

const refs = {};   // id -> { slider, box }

function toSlider(spec, value) {
  if (spec.kind === "lin") return (value - spec.lo) / (spec.hi - spec.lo) * 1000;
  const span = Math.log(spec.hi / spec.lo);
  if (spec.kind === "log") return clamp(Math.log(value / spec.lo) / span, 0, 1) * 1000;
  if (!(value > 0)) return 0;
  return 1 + clamp(Math.log(value / spec.lo) / span, 0, 1) * 999;
}
function fromSlider(spec, position) {
  let value;
  if (spec.kind === "lin") value = spec.lo + position / 1000 * (spec.hi - spec.lo);
  else if (spec.kind === "log") value = spec.lo * Math.exp(position / 1000 * Math.log(spec.hi / spec.lo));
  else value = position < 1 ? 0 : spec.lo * Math.exp((position - 1) / 999 * Math.log(spec.hi / spec.lo));
  if (spec.integer) return Math.max(1, Math.round(value));
  if (spec.step) return Number((Math.round(value / spec.step) * spec.step).toFixed(6));
  return Number(value.toPrecision(3));
}

function buildControls() {
  const host = $("#control-list");
  for (const spec of CONTROLS) {
    if (spec.group) {
      const heading = document.createElement("h3");
      heading.textContent = spec.group;
      host.appendChild(heading);
      continue;
    }
    const row = document.createElement("div");
    row.className = "control";
    row.innerHTML = `
      <label for="n-${spec.id}">${spec.label}</label>
      <input type="number" id="n-${spec.id}" step="any" aria-label="${spec.label}, typed value">
      <input type="range" id="s-${spec.id}" min="0" max="1000" step="1" aria-label="${spec.label}, slider">
      <span class="hint">${spec.hint}</span>`;
    host.appendChild(row);
    const slider = row.querySelector("input[type=range]");
    const box = row.querySelector("input[type=number]");
    refs[spec.id] = { slider, box };
    slider.addEventListener("input", () => {
      state[spec.id] = fromSlider(spec, Number(slider.value));
      box.value = fmtShort(state[spec.id]);
      changed();
    });
    box.addEventListener("input", () => {
      const typed = Number(box.value);
      if (box.value === "" || !Number.isFinite(typed)) return;
      let value = clamp(typed, spec.limits[0], spec.limits[1]);
      if (spec.integer) value = Math.round(value);
      state[spec.id] = value;
      slider.value = toSlider(spec, value);
      changed();
    });
    box.addEventListener("change", () => { box.value = fmtShort(state[spec.id]); });
  }
}

function showState() {
  for (const spec of CONTROLS) {
    if (!spec.id) continue;
    refs[spec.id].box.value = fmtShort(state[spec.id]);
    refs[spec.id].slider.value = toSlider(spec, state[spec.id]);
  }
}

function buildPresets() {
  for (const preset of PRESETS) {
    const button = document.createElement("button");
    button.type = "button";
    button.textContent = preset.name;
    button.title = preset.note;
    button.addEventListener("click", () => {
      Object.assign(state, preset.values);
      showState();
      $("#preset-note").textContent = `${preset.name}: ${preset.note}`;
      changed(true);
    });
    $("#presets").appendChild(button);
  }
}

// ---------------------------------------------------------------- the problem

function getProblem() {
  const strength = [];
  const signal = [];
  for (let k = 1; k <= state.patternCount; k++) {
    strength.push(state.strongest / k ** state.strengthPower);
    signal.push(state.strongestSignal / k ** state.signalPower);
  }
  return { strength, signal };
}

// ---------------------------------------------------------------- the scene

const sceneHost = $("#scene");
const renderer = new THREE.WebGLRenderer({ antialias: true });
renderer.setPixelRatio(Math.min(window.devicePixelRatio || 1, 2));
sceneHost.insertBefore(renderer.domElement, sceneHost.firstChild);
const scene = new THREE.Scene();
const camera = new THREE.PerspectiveCamera(38, 1, 0.1, 200);
const controls = new OrbitControls(camera, renderer.domElement);
controls.maxPolarAngle = Math.PI * 0.49;
controls.minDistance = 8;
controls.maxDistance = 60;
const VIEW_TARGET = new THREE.Vector3(-2.0, 0.2, -0.8);
const VIEW_OFFSET = new THREE.Vector3(3.9, 16.4, 15.4);

scene.add(new THREE.AmbientLight(0xffffff, 1.5));
const sun = new THREE.DirectionalLight(0xffffff, 1.6);
sun.position.set(6, 12, 9);
scene.add(sun);

// layout of the picture (world units)
const X0 = -5, X1 = 5;                  // the step-count axis of the surface, and the bar row
const Z_FRONT = -1, Z_BACK = -7;        // the weight-decay axis of the surface (0 at the front)
const SURFACE_HEIGHT = 3.2;
const BAR_Z = 3.2, BAR_HEIGHT = 1.8;    // a share of 1 is this tall
const SHARE_RANGE = [-0.5, 1.5];        // a bar is cut off outside this
const STEP_DECADES = 5;                 // the surface runs from 1 step to 10^5
const DECAY_LO = -4, DECAY_HI = 1, DECAY_GAP = 0.07;   // log10 of weight decay; the gap before it for 0
const NX = 64, NZ = 49;
const MAX_DECADES = 4;                  // the surface shows at most this many decades of error

const stepGrid = Array.from({ length: NX }, (_, i) => 10 ** (STEP_DECADES * i / (NX - 1)));
const decayGrid = [0, ...Array.from({ length: NZ - 1 }, (_, j) => 10 ** (DECAY_LO + (DECAY_HI - DECAY_LO) * j / (NZ - 2)))];
const xOfSteps = (steps) => X0 + (X1 - X0) * clamp(Math.log10(Math.max(steps, 1)) / STEP_DECADES, 0, 1);
function zOfDecay(decay) {
  const u = decay <= 0 ? 0
    : DECAY_GAP + (1 - DECAY_GAP) * clamp((Math.log10(decay) - DECAY_LO) / (DECAY_HI - DECAY_LO), 0, 1);
  return Z_FRONT + (Z_BACK - Z_FRONT) * u;
}

// theme
const theme = {};
function readTheme() {
  const style = getComputedStyle(document.documentElement);
  for (const name of ["scene-bg", "scene-text", "scene-grid"]) theme[name] = style.getPropertyValue(`--${name}`).trim();
  scene.background = new THREE.Color(theme["scene-bg"]);
}

// text labels (sprites made from a canvas)
const labelCache = new Map();
function labelTexture(text, color, bold) {
  const key = `${text}|${color}|${bold}`;
  if (labelCache.has(key)) return labelCache.get(key);
  const px = 56, pad = 10;
  const canvas = document.createElement("canvas");
  const context = canvas.getContext("2d");
  const font = `${bold ? "600 " : ""}${px}px system-ui, "Segoe UI", Roboto, sans-serif`;
  context.font = font;
  const width = Math.ceil(context.measureText(text).width) + 2 * pad;
  canvas.width = width;
  canvas.height = px + 2 * pad;
  context.font = font;
  context.fillStyle = color;
  context.textBaseline = "middle";
  context.fillText(text, pad, canvas.height / 2 + 2);
  const texture = new THREE.CanvasTexture(canvas);
  texture.colorSpace = THREE.SRGBColorSpace;
  texture.anisotropy = 4;
  const entry = { texture, aspect: canvas.width / canvas.height };
  labelCache.set(key, entry);
  return entry;
}
function makeLabel(text, { height = 0.5, anchor = [0.5, 0.5], bold = false, color = null } = {}) {
  const { texture, aspect } = labelTexture(text, color || theme["scene-text"], bold);
  const material = new THREE.SpriteMaterial({ map: texture, depthTest: false, transparent: true });
  const sprite = new THREE.Sprite(material);
  sprite.scale.set(height * aspect, height, 1);
  sprite.center.set(anchor[0], anchor[1]);
  sprite.renderOrder = 10;
  return sprite;
}
function clearGroup(group) {
  for (const child of [...group.children]) {
    group.remove(child);
    if (child.material) child.material.dispose();
    if (child.geometry) child.geometry.dispose();
  }
}
function line(points, color, opacity = 0.7) {
  const geometry = new THREE.BufferGeometry().setFromPoints(points.map((p) => new THREE.Vector3(...p)));
  return new THREE.Line(geometry, new THREE.LineBasicMaterial({ color, transparent: true, opacity }));
}
const decimal = (x) => (Math.abs(x) >= 1e-3 && Math.abs(x) < 1e6 ? String(Number(x.toPrecision(3))) : x.toExponential(0).replace("e+", "e"));

// groups
const staticGroup = new THREE.Group();     // axes that never change (rebuilt with the theme)
const errorAxisGroup = new THREE.Group();  // ticks of the error axis (change with the surface)
const patternLabelGroup = new THREE.Group(); // pattern numbers (change with the number of patterns)
scene.add(staticGroup, errorAxisGroup, patternLabelGroup);

function buildStatic() {
  clearGroup(staticGroup);
  const grid = theme["scene-grid"];
  // base of the surface and its axes
  staticGroup.add(line([[X0, 0, Z_FRONT], [X1, 0, Z_FRONT], [X1, 0, Z_BACK], [X0, 0, Z_BACK], [X0, 0, Z_FRONT]], grid));
  staticGroup.add(line([[X1, 0, Z_BACK], [X1, SURFACE_HEIGHT, Z_BACK]], grid));
  // step-count axis: ticks at the front of the surface
  const stepTicks = ["1", "10", "100", "1000", "10 000", "100 000"];
  stepTicks.forEach((text, i) => {
    const x = X0 + (X1 - X0) * i / STEP_DECADES;
    staticGroup.add(line([[x, 0, Z_FRONT], [x, 0, Z_FRONT + 0.2]], grid));
    const label = makeLabel(text, { height: 0.42, anchor: [0.5, 1] });
    label.position.set(x, 0, Z_FRONT + 0.4);
    staticGroup.add(label);
  });
  const stepTitle = makeLabel("step count (log scale)", { height: 0.55, bold: true, anchor: [0.5, 1] });
  stepTitle.position.set(0, 0, Z_FRONT + 1.2);
  staticGroup.add(stepTitle);
  // weight-decay axis: ticks at the left of the surface
  [0, 0.0001, 0.001, 0.01, 0.1, 1, 10].forEach((decay) => {
    const z = zOfDecay(decay);
    staticGroup.add(line([[X0 - 0.35, 0, z], [X0, 0, z]], grid));
    const label = makeLabel(decay === 0 ? "0" : decimal(decay), { height: 0.5, anchor: [1, 0.5] });
    label.position.set(X0 - 0.5, 0, z);
    staticGroup.add(label);
  });
  const zMiddle = (Z_FRONT + Z_BACK) / 2;
  [["weight decay", -0.35], ["(log scale)", 0.35]].forEach(([text, shift]) => {
    const title = makeLabel(text, { height: 0.55, bold: true, anchor: [1, 0.5] });
    title.position.set(X0 - 1.9, 0, zMiddle + shift);
    staticGroup.add(title);
  });
  // error axis title
  const errorTitle = makeLabel("expected error (log scale)", { height: 0.55, bold: true, anchor: [0.5, 0] });
  errorTitle.position.set(X1 - 1.6, SURFACE_HEIGHT + 0.35, Z_BACK);
  staticGroup.add(errorTitle);
  // the bar row: a share axis at its left and a floor
  staticGroup.add(line([[X0 - 0.5, 0, BAR_Z], [X1 + 0.5, 0, BAR_Z]], grid, 0.5));
  staticGroup.add(line([[X0 - 0.5, 0, BAR_Z], [X0 - 0.5, BAR_HEIGHT, BAR_Z]], grid));
  [[0, "0"], [0.5, "0.5"], [1, "1"]].forEach(([share, text]) => {
    staticGroup.add(line([[X0 - 0.7, share * BAR_HEIGHT, BAR_Z], [X0 - 0.5, share * BAR_HEIGHT, BAR_Z]], grid));
    const label = makeLabel(text, { height: 0.5, anchor: [1, 0.5] });
    label.position.set(X0 - 0.8, share * BAR_HEIGHT, BAR_Z);
    staticGroup.add(label);
  });
  [["share learned", 0.35], ["(bar height)", -0.35]].forEach(([text, shift]) => {
    const title = makeLabel(text, { height: 0.55, bold: true, anchor: [1, 0.5] });
    title.position.set(X0 - 1.9, BAR_HEIGHT * 0.5 + shift, BAR_Z);
    staticGroup.add(title);
  });
  const patternTitle = makeLabel("pattern number (strongest first)", { height: 0.55, bold: true, anchor: [0.5, 1] });
  patternTitle.position.set(0, 0, BAR_Z + 2.35);
  staticGroup.add(patternTitle);
}

// bars
const BAR_POOL = 40;
const barMaterials = {
  stable: new THREE.MeshLambertMaterial({ color: COLORS.stable }),
  warn: new THREE.MeshLambertMaterial({ color: COLORS.warn }),
};
const unitBox = new THREE.BoxGeometry(1, 1, 1);
const plateMaterial = new THREE.MeshBasicMaterial({ color: 0x000000 });
// the mark for the best share: a thin square frame around the bar, made of four slabs
function makeFrame() {
  const frame = new THREE.Group();
  for (let side = 0; side < 4; side++) frame.add(new THREE.Mesh(unitBox, plateMaterial));
  return frame;
}
function placeFrame(frame, x, y, z, outer, thickness) {
  const [north, south, west, east] = frame.children;
  const half = outer / 2;
  north.scale.set(outer, 0.05, thickness); north.position.set(x, y, z - half + thickness / 2);
  south.scale.set(outer, 0.05, thickness); south.position.set(x, y, z + half - thickness / 2);
  west.scale.set(thickness, 0.05, outer); west.position.set(x - half + thickness / 2, y, z);
  east.scale.set(thickness, 0.05, outer); east.position.set(x + half - thickness / 2, y, z);
}
const bars = [];
const plates = [];
for (let i = 0; i < BAR_POOL; i++) {
  const bar = new THREE.Mesh(unitBox, barMaterials.stable);
  const plate = makeFrame();
  bar.visible = plate.visible = false;
  scene.add(bar, plate);
  bars.push(bar);
  plates.push(plate);
}

// the surface
const surfaceGeometry = new THREE.BufferGeometry();
const surfacePositions = new Float32Array(NX * NZ * 3);
const surfaceColors = new Float32Array(NX * NZ * 3);
{
  const indices = [];
  for (let j = 0; j < NZ - 1; j++) {
    for (let i = 0; i < NX - 1; i++) {
      const a = j * NX + i, b = a + 1, c = a + NX, d = c + 1;
      indices.push(a, c, b, b, c, d);
    }
  }
  surfaceGeometry.setIndex(indices);
  surfaceGeometry.setAttribute("position", new THREE.BufferAttribute(surfacePositions, 3));
  surfaceGeometry.setAttribute("color", new THREE.BufferAttribute(surfaceColors, 3));
}
const surfaceMesh = new THREE.Mesh(surfaceGeometry, new THREE.MeshLambertMaterial({
  vertexColors: true, side: THREE.DoubleSide, polygonOffset: true, polygonOffsetFactor: 1, polygonOffsetUnits: 1,
}));
const surfaceLines = new THREE.Mesh(surfaceGeometry, new THREE.MeshBasicMaterial({ wireframe: true, transparent: true, opacity: 0.1 }));
scene.add(surfaceMesh, surfaceLines);

// sequential colour map, light to dark
const RAMP = ["#fff7c2", "#c7e9b4", "#41b6c4", "#225ea8", "#1b1464"].map((hex) => new THREE.Color(hex));
const rampColor = new THREE.Color();
function ramp(t) {
  const scaled = clamp(t, 0, 1) * (RAMP.length - 1);
  const i = Math.min(RAMP.length - 2, Math.floor(scaled));
  return rampColor.lerpColors(RAMP[i], RAMP[i + 1], scaled - i);
}

// the two markers on the surface
const nowBall = new THREE.Mesh(new THREE.SphereGeometry(0.24, 24, 16), new THREE.MeshBasicMaterial({ color: COLORS.now }));
const lowestBall = new THREE.Mesh(new THREE.SphereGeometry(0.24, 24, 16), new THREE.MeshBasicMaterial({ color: COLORS.lowest }));
nowBall.renderOrder = lowestBall.renderOrder = 9;
nowBall.material.depthTest = lowestBall.material.depthTest = false;
const stemGeometry = new THREE.BufferGeometry().setFromPoints([new THREE.Vector3(), new THREE.Vector3(0, 1, 0)]);
const nowStem = new THREE.Line(stemGeometry, new THREE.LineBasicMaterial({ color: COLORS.now }));
scene.add(nowBall, lowestBall, nowStem);

// log10 of an error, kept in a range the picture can show
const logError = (error) => Math.log10(clamp(Number.isNaN(error) ? Infinity : error, 1e-12, 1e12));

let lastLayout = { lo: 0, hi: 1 };
function updateScene(problem) {
  const { strength, signal } = problem;
  const [learningRate] = getAdjustedSettings(state.learningRate, state.weightDecay, state.keepChance, 1, state.batchSize, state.referenceBatchSize);
  const learning = state.learningRate;
  const decayUsed = (decay) => getAdjustedSettings(state.learningRate, decay, state.keepChance)[1];

  // the surface
  const logs = new Float64Array(NX * NZ);
  let lo = Infinity, hi = -Infinity, lowest = 0;
  for (let j = 0; j < NZ; j++) {
    const decay = decayUsed(decayGrid[j]);
    for (let i = 0; i < NX; i++) {
      const value = logError(getErrorAfter(stepGrid[i], strength, signal, state.noiseVariance, learningRate, decay));
      logs[j * NX + i] = value;
      if (value < lo) { lo = value; lowest = j * NX + i; }
      if (value > hi) hi = value;
    }
  }
  const highest = hi;
  hi = Math.min(hi, lo + MAX_DECADES);   // a taller cliff is drawn flat at the top
  if (hi - lo < 0.3) hi = lo + 0.3;
  const heightOf = (value) => (clamp(value, lo, hi) - lo) / (hi - lo) * SURFACE_HEIGHT;
  for (let j = 0; j < NZ; j++) {
    const z = zOfDecay(decayGrid[j]);
    for (let i = 0; i < NX; i++) {
      const at = j * NX + i;
      surfacePositions.set([xOfSteps(stepGrid[i]), heightOf(logs[at]), z], at * 3);
      const color = ramp((logs[at] - lo) / (hi - lo));
      surfaceColors.set([color.r, color.g, color.b], at * 3);
    }
  }
  surfaceGeometry.attributes.position.needsUpdate = true;
  surfaceGeometry.attributes.color.needsUpdate = true;
  surfaceGeometry.computeVertexNormals();
  surfaceGeometry.computeBoundingSphere();
  lastLayout = { lo, hi };

  // the markers
  const nowLog = logError(getErrorAfter(state.stepCount, strength, signal, state.noiseVariance, learningRate, decayUsed(state.weightDecay)));
  nowBall.position.set(xOfSteps(state.stepCount), heightOf(nowLog), zOfDecay(state.weightDecay));
  nowStem.position.set(nowBall.position.x, 0, nowBall.position.z);
  nowStem.scale.set(1, nowBall.position.y, 1);
  const lowestAt = lowest;
  lowestBall.position.set(surfacePositions[lowestAt * 3], surfacePositions[lowestAt * 3 + 1], surfacePositions[lowestAt * 3 + 2]);

  // the error axis
  clearGroup(errorAxisGroup);
  const grid = theme["scene-grid"];
  errorAxisGroup.add(line([[X1 + 0.2, 0, Z_BACK], [X1 + 0.2, SURFACE_HEIGHT, Z_BACK]], grid));
  let ticks = [];
  const first = Math.ceil(lo - 1e-9), last = Math.floor(hi + 1e-9);
  const stride = Math.max(1, Math.ceil((last - first + 1) / 5));
  if (last - first >= 1) for (let d = first; d <= last; d += stride) ticks.push([d, decimal(10 ** d)]);
  else ticks = [[lo, decimal(10 ** lo)], [hi, decimal(10 ** hi)]];
  for (const [d, text] of ticks) {
    const y = (d - lo) / (hi - lo) * SURFACE_HEIGHT;
    errorAxisGroup.add(line([[X1 + 0.2, y, Z_BACK], [X1 + 0.4, y, Z_BACK]], grid));
    const label = makeLabel(text, { height: 0.5, anchor: [0, 0.5] });
    label.position.set(X1 + 0.5, y, Z_BACK);
    errorAxisGroup.add(label);
  }

  // the bars
  const [rateUsed, decayNow] = getAdjustedSettings(state.learningRate, state.weightDecay, state.keepChance, 1, state.batchSize, state.referenceBatchSize);
  const shares = getShareLearned(state.stepCount, strength, rateUsed, decayNow);
  const bestShares = getBestShareOfEach(signal, state.noiseVariance);
  const n = strength.length;
  const spacing = Math.min((X1 - X0) / n, 1.5);
  const width = spacing * 0.72;
  let cut = false;
  for (let k = 0; k < BAR_POOL; k++) {
    const bar = bars[k], plate = plates[k];
    bar.visible = plate.visible = k < n;
    if (k >= n) continue;
    const x = (k - (n - 1) / 2) * spacing;
    let share = shares[k];
    if (Number.isNaN(share)) share = 0;
    if (share < SHARE_RANGE[0] || share > SHARE_RANGE[1]) cut = true;
    const shown = clamp(share, SHARE_RANGE[0], SHARE_RANGE[1]) * BAR_HEIGHT;
    const factor = 1 - rateUsed * (strength[k] + decayNow);
    bar.material = Math.abs(factor) < 1 ? barMaterials.stable : barMaterials.warn;
    bar.scale.set(width, Math.max(Math.abs(shown), 0.001), width);
    bar.position.set(x, shown / 2, BAR_Z);
    placeFrame(plate, x, bestShares[k] * BAR_HEIGHT, BAR_Z, width * 1.3, Math.max(0.05, width * 0.1));
  }
  // pattern numbers
  clearGroup(patternLabelGroup);
  const every = n <= 12 ? 1 : n <= 24 ? 2 : 5;
  for (let k = 1; k <= n; k++) {
    if (k !== 1 && k % every !== 0) continue;
    const label = makeLabel(String(k), { height: 0.5, anchor: [0.5, 1] });
    label.position.set((k - 1 - (n - 1) / 2) * spacing, 0, BAR_Z + 0.75);
    patternLabelGroup.add(label);
  }

  $("#scene-note").textContent =
    (cut ? `A bar is cut off at ${SHARE_RANGE[0]} and ${SHARE_RANGE[1]}; the read-out has the exact share. ` : "") +
    `The surface is drawn for learning rate ${fmt(learning)}, from ${fmt(10 ** lo)} to ${fmt(10 ** hi)} in expected error` +
    (highest > hi + 1e-9 ? `; larger values (up to ${highest >= 12 ? "10^12 and beyond" : fmt(10 ** highest)}) are drawn at the top.` : ".");
  render();
}

function render() { renderer.render(scene, camera); }
controls.addEventListener("change", render);

function resetView() {
  camera.position.copy(VIEW_TARGET).add(VIEW_OFFSET);
  controls.target.copy(VIEW_TARGET);
  controls.update();
  fitView();
}
function fitView() {
  // a narrow picture needs a wider angle to keep the whole row in view
  const aspect = camera.aspect;
  camera.fov = clamp(38 * Math.max(1, 1.15 / aspect), 38, 80);
  camera.updateProjectionMatrix();
  render();
}
function resize() {
  const width = sceneHost.clientWidth, height = sceneHost.clientHeight;
  renderer.setSize(width, height, false);
  camera.aspect = width / height;
  fitView();
}
new ResizeObserver(resize).observe(sceneHost);
$("#reset-view").addEventListener("click", resetView);

function buildLegend() {
  $("#legend").innerHTML = `
    <li><i style="background:${COLORS.stable}"></i>bar: share learned, a factor of size below 1</li>
    <li><i style="background:${COLORS.warn}"></i>bar: share learned, a factor of size 1 or more</li>
    <li><i class="plate"></i>mark on a bar: best share</li>
    <li><i class="ball" style="background:${COLORS.now}"></i>the current step count and weight decay</li>
    <li><i class="ball" style="background:${COLORS.lowest}"></i>lowest point of the surface</li>`;
}

// ---------------------------------------------------------------- the read-out

const ROWS = [
  { key: "learning rate used", name: "Learning rate used (after the batch size)", rules: ["O4"] },
  { key: "weight decay used", name: "Weight decay used (after dropout)", rules: ["R3"] },
  { key: "stable", name: "Stable", rules: ["O1"], kind: "yesno" },
  { key: "largest learning rate", name: "Largest learning rate", rules: ["O1"] },
  { key: "best learning rate", name: "Best single learning rate", rules: ["O2"] },
  { key: "factor at the best learning rate", name: "Factor per step at the best learning rate", rules: ["O2"] },
  { key: "factor of each pattern", name: "Factor of each pattern", rules: ["O1"], each: true },
  { key: "steps each pattern needs", name: "Steps each pattern needs", rules: ["O10"], each: true },
  { key: "share learned of each pattern", name: "Share learned of each pattern", rules: ["R1", "R2"], each: true },
  { key: "best share of each pattern", name: "Best share of each pattern", rules: ["T4"], each: true },
  { key: "expected error now", name: "Expected error now", rules: ["T4"] },
  { key: "expected error if never stopped", name: "Expected error if never stopped", rules: ["T4"] },
  { key: "best step to stop at", name: "Best step to stop at", rules: ["T3"], kind: "integer" },
  { key: "expected error at the best step", name: "Expected error at the best step", rules: ["T3"] },
  { key: "weight decay that matches this step count", name: "Weight decay that matches this step count", rules: ["R1"] },
  { key: "patterns below the floor", name: "Patterns below the floor", rules: ["R1", "R2"], kind: "integer" },
];
// The rules are on the page of their kind of model, not all on one page.
const OTHER_RULE_PAGES = {
  A13: "../looped-models-and-test-time-compute/README.md",
  X9: "../recurrent-and-state-models/README.md",
};
const ruleLinks = (rules) => rules.map((rule) => `<a href="${OTHER_RULE_PAGES[rule] || "../general-rules/README.md"}" title="Rule ${rule}">${rule}</a>`).join("");

let reportTimer = null;
function scheduleReport(immediate) {
  clearTimeout(reportTimer);
  $("#readout").classList.add("updating");
  reportTimer = setTimeout(showReport, immediate ? 0 : 90);
}

function showReport() {
  const { strength, signal } = getProblem();
  const report = getTrainingReport(
    strength, signal, state.noiseVariance, state.learningRate, state.stepCount,
    state.weightDecay, state.momentum, state.keepChance, 1.0, state.batchSize, state.referenceBatchSize);
  const n = strength.length;
  const cell = (row) => {
    const value = report[row.key];
    if (row.kind === "yesno") return value ? "yes" : "<span class=\"bad\">no</span>";
    if (row.kind === "integer") return String(value);
    if (!row.each) return fmt(value);
    const first = fmt(value[0]), last = fmt(value[n - 1]);
    if (n === 1) return first;
    const list = value.map((v, k) => `<span>${k + 1}: ${fmt(v)}</span>`).join("");
    const summary = n === 2 ? "" : `<details><summary>all ${n}</summary><div class="list">${list}</div></details>`;
    return `pattern 1: ${first}<br>pattern ${n}: ${last}${summary}`;
  };
  $("#readout").innerHTML = `<table><thead><tr><th>Quantity</th><th>Value</th><th>Rule</th></tr></thead><tbody>${
    ROWS.map((row) => `<tr><td>${row.name}</td><td class="num">${cell(row)}</td><td class="rule">${ruleLinks(row.rules)}</td></tr>`).join("")
  }</tbody></table>`;
  $("#readout").classList.remove("updating");

  const notes = [];
  if (!report["stable"]) {
    const product = report["learning rate used"] * (strength[0] + report["weight decay used"]);
    notes.push(`Not stable: learning rate used × (strongest strength + weight decay used) = ${fmt(product)}, which is not below ${fmt(2 * (1 + state.momentum))}. The error along the strongest pattern grows at every step.`);
  } else if (report["factor of each pattern"].some((f) => Math.abs(f) >= 1)) {
    notes.push("The stability edge with momentum is met, but the factors below are for plain gradient descent, and one has size 1 or more.");
  }
  if (report["best step to stop at"] >= 99999) notes.push("The best step is the last one searched (99 999): the search stops there.");
  $("#notice").innerHTML = notes.map((text) => `<p class="notice">${text}</p>`).join("");
}

// ---------------------------------------------------------------- the "One factor" panel

const NAMES = [
  { name: "a training step", rules: ["O1"], repeats: "Repeats (steps)", left: "What is left (the error along a pattern)",
    meaning: "factor = 1 − learning rate × strength. A repeat is a step; what is left is the share of the error along that pattern." },
  { name: "a layer's gain", rules: ["A1"], repeats: "Repeats (layers)", left: "What is left (the size of the signal)",
    meaning: "A repeat is a layer. Below one the signal dies with depth, above one it blows up." },
  { name: "a forget gate", rules: ["X9"], repeats: "Repeats (time steps)", left: "What is left (the share of a memory kept)",
    meaning: "A repeat is a time step; the gate to the power of the steps is what is kept." },
  { name: "a shrinking loop", rules: ["A13", "Q3"], repeats: "Repeats (passes)", left: "What is left (the distance, as a share of the first)",
    meaning: "Each pass of the loop takes the distance down by this factor." },
  { name: "the chance one try fails", rules: ["Q2"], repeats: "Repeats (tries)", left: "What is left (the chance that all tries fail)",
    meaning: "factor = 1 − r, where r is the chance that one try is right; a repeat is a try." },
];
const one = { factor: 0.98, repeats: 50, left: null, order: ["repeats", "factor"] };

function updateOneFactor(edited) {
  if (edited) one.order = [edited, ...one.order.filter((name) => name !== edited)].slice(0, 2);
  const computed = ["factor", "repeats", "left"].find((name) => !one.order.includes(name));
  if (computed === "left") one.left = getWhatIsLeft(one.factor, one.repeats);
  else if (computed === "repeats") one.repeats = getRepeatsNeeded(one.factor, one.left);
  else one.factor = getFactorNeeded(one.repeats, one.left);
  for (const name of ["factor", "repeats", "left"]) {
    const box = $(`#f-${name}`);
    box.classList.toggle("filled", name === computed);
    if (name === computed || !edited || name !== edited) box.value = Number.isFinite(one[name]) ? fmtShort(one[name]) : "";
  }
  const reach = $("#f-reach");
  if (!Number.isFinite(one.factor)) reach.textContent = "";
  else if (one.factor >= 1) reach.innerHTML = "<strong>Reach:</strong> the factor is 1 or more, so nothing falls and the reach is not defined.";
  else reach.innerHTML = `<strong>Reach</strong> 1 / (1 − factor) = ${fmt(getReach(one.factor))}. For a factor a little below one this is about the number of repeats before what is left falls to a third.`;
}

function buildOneFactor() {
  const select = $("#f-name");
  NAMES.forEach((entry, i) => select.add(new Option(entry.name, String(i))));
  const showName = () => {
    const entry = NAMES[Number(select.value)];
    $("#f-meaning").textContent = entry.meaning;
    $("#f-repeats-label").textContent = entry.repeats;
    $("#f-left-label").textContent = entry.left;
    $("#f-rules").innerHTML = "rule " + ruleLinks(entry.rules);
  };
  select.addEventListener("change", showName);
  showName();
  for (const name of ["factor", "repeats", "left"]) {
    $(`#f-${name}`).addEventListener("input", (event) => {
      const typed = Number(event.target.value);
      if (event.target.value === "" || !Number.isFinite(typed)) return;
      one[name] = typed;
      updateOneFactor(name);
    });
    $(`#f-${name}`).addEventListener("change", () => updateOneFactor(null));
  }
  updateOneFactor(null);
}

// ---------------------------------------------------------------- start

function changed(immediate = false) {
  updateScene(getProblem());
  scheduleReport(immediate);
}

function applyTheme() {
  readTheme();
  for (const entry of labelCache.values()) entry.texture.dispose();
  labelCache.clear();
  surfaceLines.material.color.set(theme["scene-grid"]);
  plateMaterial.color.set(theme["scene-text"]);
  buildStatic();
  updateScene(getProblem());
}

buildControls();
buildPresets();
buildLegend();
buildOneFactor();
showState();
readTheme();
resetView();
resize();
applyTheme();
showReport();
window.matchMedia("(prefers-color-scheme: dark)").addEventListener("change", applyTheme);
window.__widget = { state, getProblem, changed, showState };   // for checking from the console
