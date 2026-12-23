/-
How far a ray may step without passing through a surface. For the page
"Signed distance functions".

In plain English. A surface is the set `surface` where a score is zero. A ray
tracer walks along a ray and must not step through the surface.

* **Any score with a slope limit gives a safe step.** If the score changes by
  at most `slope` times the distance between two points (a Lipschitz
  constant) and is zero on the surface, then the surface is at least
  `|score| / slope` away. A point of the surface at distance `d` would force
  `|score| ≤ slope * d`.
* **A shorter step misses the surface.** So a step of length below
  `|score| / slope` cannot land on the surface. For a distance field the
  slope is one and the step is the score itself (sphere tracing). For a
  height `y - model x` the slope is larger and the step must be divided by
  it.
* **A learned field with a known error.** If the learned score is within
  `error` of the true distance at the point, a step shorter than
  `score - error` misses the surface. A learned field is safe to trace with
  its error subtracted as a margin, and not with full steps.

Theorems:
* `surface_is_at_least_score_over_slope_away`
* `a_step_shorter_than_score_over_slope_misses_the_surface`
* `a_step_shorter_than_the_learned_distance_less_its_error_misses_the_surface`
-/
import Mathlib.Topology.MetricSpace.HausdorffDistance
import «reading-the-proofs».«reading-a-proof».Style

namespace SquigglyLine

variable {Points : Type*} [PseudoMetricSpace Points]

/-- **The surface is at least `|score| / slope` away.** For a score with slope
limit `slope` that is zero on the surface, every point of the surface is at
least `|score point| / slope` from `point`. -/
theorem surface_is_at_least_score_over_slope_away
    {score : Points → ℝ}
    {slope : ℝ}
    (slope_pos : 0 < slope)
    (score_has_slope :
      ∀ point other_point,
        |score point - score other_point| ≤ slope * dist point other_point)
    {surface : Set Points}
    (score_is_zero_on_the_surface : ∀ surface_point ∈ surface, score surface_point = 0)
    (point : Points)
    {surface_point : Points}
    (surface_point_on_surface : surface_point ∈ surface) :
    let safe_step := |score point| / slope
    safe_step ≤ dist point surface_point := by
  intro safe_step
  show |score point| / slope ≤ dist point surface_point
  rw [div_le_iff₀ slope_pos, mul_comm]
  have change := score_has_slope point surface_point
  rw [score_is_zero_on_the_surface surface_point surface_point_on_surface,
    sub_zero] at change
  exact change

/-- **A step shorter than `|score| / slope` misses the surface.** -/
theorem a_step_shorter_than_score_over_slope_misses_the_surface
    {score : Points → ℝ}
    {slope : ℝ}
    (slope_pos : 0 < slope)
    (score_has_slope :
      ∀ point other_point,
        |score point - score other_point| ≤ slope * dist point other_point)
    {surface : Set Points}
    (score_is_zero_on_the_surface : ∀ surface_point ∈ surface, score surface_point = 0)
    {point landing_point : Points}
    (step_is_short : dist point landing_point < |score point| / slope) :
    landing_point ∉ surface := by
  intro landing_on_surface
  have far :=
    surface_is_at_least_score_over_slope_away slope_pos score_has_slope
      score_is_zero_on_the_surface point landing_on_surface
  simp only at far
  linarith

/-- **A learned field with a known error.** If the learned score at `point` is
within `error` of the true distance to the surface, a step shorter than the
learned score less the error misses the surface. -/
theorem a_step_shorter_than_the_learned_distance_less_its_error_misses_the_surface
    {surface : Set Points}
    {learned_distance error : ℝ}
    {point landing_point : Points}
    (learned_distance_is_close :
      |learned_distance - Metric.infDist point surface| ≤ error)
    (step_is_short : dist point landing_point < learned_distance - error) :
    landing_point ∉ surface := by
  intro landing_on_surface
  have true_distance_le : Metric.infDist point surface ≤ dist point landing_point :=
    Metric.infDist_le_dist_of_mem landing_on_surface
  have close := (abs_le.mp learned_distance_is_close).2
  linarith

end SquigglyLine
