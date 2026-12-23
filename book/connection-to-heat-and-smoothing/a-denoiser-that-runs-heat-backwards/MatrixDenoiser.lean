/-
The loss of a matrix denoiser is the sum of the losses of its directions.

In plain English. A linear denoiser of points with several coordinates is a
matrix: it takes a noisy point, `clean + noise`, and returns its guess of the
clean point. Its loss is the average, over the data and the noise, of the
squared distance between the guess and the clean point.

Suppose the coordinates are the directions of the data: the clean coordinates
are uncorrelated with each other, coordinate `j` with mean square
`spreads j`; the noise coordinates are uncorrelated with each other, each
with mean square `noise ^ 2`; and no clean coordinate is correlated with a
noise coordinate. Then:

1. Write the error of output `i` as a sum over the inputs `j`: the entry
   `matrix i j` minus the identity, times the clean coordinate, plus the entry
   times the noise coordinate. Square it and average. Every product of two
   different coordinates averages to zero, so only the squares are left:
   the loss is the sum over all entries of
   `(matrix i j - identity i j) ^ 2 * spreads j + matrix i j ^ 2 * noise ^ 2`
   (`the_loss_of_a_matrix_denoiser_is_a_sum_over_its_entries`). The average is
   any linear rule that turns a quantity on the samples into a number: the mean
   over a sample is one.

2. For a matrix with entries only on its diagonal, the gains, this is the sum
   over the directions of the loss of a linear denoiser with one gain
   (`the_loss_of_a_diagonal_denoiser_is_the_sum_of_the_losses_of_its_directions`).

3. An entry off the diagonal adds `matrix i j ^ 2 * (spreads j + noise ^ 2)`
   and takes nothing away, so deleting the entries off the diagonal never
   raises the loss (`entries_off_the_diagonal_only_add_loss`). So the best
   matrix denoiser has one gain for each direction, and everything proved for
   one gain holds direction by direction.

The standard names: the directions are the principal components of the data,
and the best matrix is the Wiener filter, which is diagonal in that basis.
-/
import Mathlib.Data.Matrix.Basic
import «connection-to-heat-and-smoothing».«a-denoiser-that-runs-heat-backwards».LinearDenoiser

namespace SquigglyLine

namespace LinearDenoiser

open Finset

variable {Sample Direction : Type*} [Fintype Direction] [DecidableEq Direction]

/-- The loss of a matrix denoiser, entry by entry: what
`the_loss_of_a_matrix_denoiser_is_a_sum_over_its_entries` shows the average
squared error to be.
Python: `sum((W - I) ** 2 * spreads + W ** 2 * noise ** 2)`, with
`spreads` broadcast over the columns. -/
def GET_MATRIX_DENOISING_LOSS
    (spreads : Direction → ℝ)
    (noise : ℝ)
    (matrix : Matrix Direction Direction ℝ) : ℝ :=
  ∑ output, ∑ input,
    ((matrix output input - if output = input then 1 else 0) ^ 2 * spreads input
      + matrix output input ^ 2 * noise ^ 2)

/-- **The loss of a matrix denoiser is a sum over its entries.** When the clean
coordinates are uncorrelated with mean squares `spreads j`, the noise
coordinates are uncorrelated with mean square `noise ^ 2`, and clean and noise
coordinates are uncorrelated, the average squared error of the matrix is
`GET_MATRIX_DENOISING_LOSS`. -/
theorem the_loss_of_a_matrix_denoiser_is_a_sum_over_its_entries
    (average : (Sample → ℝ) →ₗ[ℝ] ℝ)
    (clean noise_part : Sample → Direction → ℝ)
    (spreads : Direction → ℝ)
    (noise : ℝ)
    (clean_coordinates_are_uncorrelated :
      ∀ j k, average (fun sample => clean sample j * clean sample k)
        = if j = k then spreads j else 0)
    (noise_coordinates_are_uncorrelated :
      ∀ j k, average (fun sample => noise_part sample j * noise_part sample k)
        = if j = k then noise ^ 2 else 0)
    (clean_and_noise_are_uncorrelated :
      ∀ j k, average (fun sample => clean sample j * noise_part sample k) = 0)
    (matrix : Matrix Direction Direction ℝ) :
    let squared_error : Sample → ℝ := fun sample =>
      ∑ output,
        (∑ input, matrix output input * (clean sample input + noise_part sample input)
          - clean sample output) ^ 2
    average squared_error = GET_MATRIX_DENOISING_LOSS spreads noise matrix := by
  intro squared_error
  -- The matrix minus the identity: what multiplies the clean coordinates in the error.
  set shifted : Direction → Direction → ℝ :=
    fun output input => matrix output input - if output = input then 1 else 0
    with shifted_def
  -- The squared error, written as products of two coordinates.
  have expanded : squared_error = ∑ output, ∑ j, ∑ k,
      ((shifted output j * shifted output k)
          • (fun sample => clean sample j * clean sample k)
        + (shifted output j * matrix output k)
          • (fun sample => clean sample j * noise_part sample k)
        + (matrix output j * shifted output k)
          • (fun sample => clean sample k * noise_part sample j)
        + (matrix output j * matrix output k)
          • (fun sample => noise_part sample j * noise_part sample k)) := by
    funext sample
    simp only [squared_error, Finset.sum_apply, Pi.add_apply, Pi.smul_apply, smul_eq_mul]
    refine Finset.sum_congr rfl fun output _ => ?_
    have error_as_a_sum :
        ∑ input, matrix output input * (clean sample input + noise_part sample input)
            - clean sample output
          = ∑ input, (shifted output input * clean sample input
              + matrix output input * noise_part sample input) := by
      have identity_picks_the_output :
          ∑ input, (if output = input then (1 : ℝ) else 0) * clean sample input
            = clean sample output := by
        simp [Finset.sum_ite_eq]
      rw [← identity_picks_the_output, ← Finset.sum_sub_distrib]
      refine Finset.sum_congr rfl fun input _ => ?_
      simp only [shifted_def]
      ring
    rw [error_as_a_sum, pow_two, Finset.sum_mul_sum]
    refine Finset.sum_congr rfl fun j _ => Finset.sum_congr rfl fun k _ => ?_
    ring
  rw [expanded]
  simp only [map_sum, map_add, map_smul, smul_eq_mul,
    clean_coordinates_are_uncorrelated, noise_coordinates_are_uncorrelated,
    clean_and_noise_are_uncorrelated, mul_zero, mul_ite,
    Finset.sum_add_distrib, Finset.sum_ite_eq, Finset.mem_univ, ite_true]
  simp only [Finset.sum_const_zero, add_zero, GET_MATRIX_DENOISING_LOSS,
    Finset.sum_add_distrib, shifted_def]
  congr 1
  · exact Finset.sum_congr rfl fun output _ =>
      Finset.sum_congr rfl fun input _ => by ring
  · exact Finset.sum_congr rfl fun output _ =>
      Finset.sum_congr rfl fun input _ => by ring

/-- **The loss of a diagonal denoiser is the sum of the losses of its
directions.** A matrix with the gains on its diagonal and nothing else costs
the sum, over the directions, of the loss of a linear denoiser with that
direction's spread and gain. -/
theorem the_loss_of_a_diagonal_denoiser_is_the_sum_of_the_losses_of_its_directions
    (spreads : Direction → ℝ)
    (noise : ℝ)
    (gains : Direction → ℝ) :
    let diagonal_denoiser := Matrix.diagonal gains
    let sum_of_direction_losses :=
      ∑ direction, GET_DENOISING_LOSS (spreads direction) noise (gains direction)
    GET_MATRIX_DENOISING_LOSS spreads noise diagonal_denoiser
      = sum_of_direction_losses := by
  intro diagonal_denoiser sum_of_direction_losses
  simp only [GET_MATRIX_DENOISING_LOSS, diagonal_denoiser, sum_of_direction_losses]
  refine Finset.sum_congr rfl fun output _ => ?_
  -- Only the entry on the diagonal is not zero.
  rw [Finset.sum_eq_single output]
  · simp [GET_DENOISING_LOSS]
  · intro input _ input_is_another
    simp [Ne.symm input_is_another]
  · intro output_is_missing
    exact absurd (Finset.mem_univ output) output_is_missing

/-- **Entries off the diagonal only add loss.** Deleting every entry off the
diagonal of a matrix denoiser never raises its loss. So the best matrix
denoiser has one gain for each direction. -/
theorem entries_off_the_diagonal_only_add_loss
    {spreads : Direction → ℝ}
    (spreads_are_nonneg : ∀ direction, 0 ≤ spreads direction)
    (noise : ℝ)
    (matrix : Matrix Direction Direction ℝ) :
    let diagonal_part := Matrix.diagonal fun direction => matrix direction direction
    GET_MATRIX_DENOISING_LOSS spreads noise diagonal_part
      ≤ GET_MATRIX_DENOISING_LOSS spreads noise matrix := by
  intro diagonal_part
  simp only [GET_MATRIX_DENOISING_LOSS, diagonal_part]
  refine Finset.sum_le_sum fun output _ => Finset.sum_le_sum fun input _ => ?_
  by_cases same_direction : output = input
  · -- On the diagonal the two matrices agree.
    subst same_direction
    simp
  · -- Off the diagonal the diagonal part pays nothing.
    rw [Matrix.diagonal_apply_ne _ same_direction]
    simp only [same_direction, ↓reduceIte, sub_zero]
    have spread_is_nonneg := spreads_are_nonneg input
    have := mul_nonneg (sq_nonneg (matrix output input)) spread_is_nonneg
    nlinarith [sq_nonneg (matrix output input), sq_nonneg noise,
      mul_nonneg (sq_nonneg (matrix output input)) (sq_nonneg noise)]

end LinearDenoiser

end SquigglyLine
