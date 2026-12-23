/-
# The largest singular value of a circular convolution, exactly

A convolution with wrap-around is a convolution on a finite group: the
positions of a signal of length `n` (the group `Z/n`), or the pixels of an
image of height `h` and width `w` (the group `Z/h × Z/w`). Its largest
singular value is the largest, over the frequencies, of the largest singular
value of one small matrix, the sum of the taps turned by that frequency.

The standard names: the discrete Fourier transform diagonalises a circular
convolution (block circulant matrices); Parseval; Sedghi, Gupta and Long use
this for the singular values of convolutional layers.

## In plain English

1. A frequency is a way of turning: a map `turn` from positions to numbers of
   size one with `turn(a + b) = turn(a) × turn(b)`.
2. Parseval: the sum over all frequencies of the squared size of the Fourier
   coefficient of a signal is the number of positions times the squared size of
   the signal. (Different positions have turns that cancel over the
   frequencies.)
3. The Fourier coefficient of a convolution at a frequency is one matrix, the
   *symbol* at that frequency, applied to the coefficient of the input.
4. So if every symbol stretches by at most `L`, the convolution stretches by at
   most `L`.
5. And it is reached: put in a single frequency, `turn(position) × u`. Out
   comes `turn(position) × symbol(u)`. So the convolution stretches it exactly
   as far as the symbol stretches `u`.

The limit is exact: no smaller number than the largest singular value of the
symbols is a limit for the convolution, and that number is one.
A convolution padded with zeros is a different map. This file says nothing
about it.
-/
import Mathlib.Analysis.Fourier.FiniteAbelian.PontryaginDuality
import Mathlib.Analysis.InnerProductSpace.PiL2
import «reading-the-proofs».«reading-a-proof».Style

namespace SquigglyLine

open AddChar

variable {Position : Type*} [AddCommGroup Position] [Fintype Position]

/-- A circular convolution: every output position is the sum over the shifts of
the tap for that shift applied to the input that far back.
Python: `torch.nn.Conv2d(..., padding_mode="circular")`. -/
noncomputable def CONVOLVE_CIRCULARLY {Input Output : Type*}
    [NormedAddCommGroup Input] [NormedSpace ℂ Input]
    [NormedAddCommGroup Output] [NormedSpace ℂ Output]
    (taps : Position → Input →L[ℂ] Output) (signal : Position → Input) :
    Position → Output :=
  fun position => ∑ shift, taps shift (signal (position - shift))

/-- The symbol of a convolution at a frequency: the taps, each turned by the
frequency at its shift, added.
Python: `torch.fft.fft2(taps)`. -/
noncomputable def GET_CONVOLUTION_SYMBOL {Input Output : Type*}
    [NormedAddCommGroup Input] [NormedSpace ℂ Input]
    [NormedAddCommGroup Output] [NormedSpace ℂ Output]
    (taps : Position → Input →L[ℂ] Output) (frequency : AddChar Position ℂ) :
    Input →L[ℂ] Output :=
  ∑ shift, frequency (-shift) • taps shift

/-- The Fourier coefficient of a signal at a frequency.
Python: `torch.fft.fft2(signal)`. -/
noncomputable def GET_FOURIER_COEFFICIENT {Value : Type*}
    [NormedAddCommGroup Value] [NormedSpace ℂ Value]
    (signal : Position → Value) (frequency : AddChar Position ℂ) : Value :=
  ∑ position, frequency (-position) • signal position

/-- **Parseval.** The squared sizes of the Fourier coefficients, added over all
frequencies, are the number of positions times the squared sizes of the signal,
added over all positions. -/
theorem the_fourier_coefficients_hold_the_number_of_positions_times_the_squared_size
    {Value : Type*} [NormedAddCommGroup Value] [InnerProductSpace ℂ Value]
    (signal : Position → Value) :
    ∑ frequency : AddChar Position ℂ, ‖GET_FOURIER_COEFFICIENT signal frequency‖ ^ 2
      = Fintype.card Position * ∑ position, ‖signal position‖ ^ 2 := by
  classical
  have turns_cancel : ∀ first second : Position,
      ∑ frequency : AddChar Position ℂ,
          (starRingEnd ℂ) (frequency (-first)) * frequency (-second)
        = if first = second then (Fintype.card Position : ℂ) else 0 := by
    intro first second
    have one_turn : ∀ frequency : AddChar Position ℂ,
        (starRingEnd ℂ) (frequency (-first)) * frequency (-second)
          = frequency (first - second) := by
      intro frequency
      rw [← AddChar.map_neg_eq_conj, neg_neg, ← AddChar.map_add_eq_mul, sub_eq_add_neg]
    rw [Finset.sum_congr rfl fun frequency _ => one_turn frequency, AddChar.sum_apply_eq_ite]
    simp only [sub_eq_zero]
  have as_inner : ∀ frequency : AddChar Position ℂ,
      ((‖GET_FOURIER_COEFFICIENT signal frequency‖ : ℂ)) ^ 2
        = ∑ first, ∑ second,
            ((starRingEnd ℂ) (frequency (-first)) * frequency (-second))
              * inner ℂ (signal first) (signal second) := by
    intro frequency
    have squared := inner_self_eq_norm_sq_to_K (𝕜 := ℂ)
      (GET_FOURIER_COEFFICIENT signal frequency)
    rw [← show (inner ℂ (GET_FOURIER_COEFFICIENT signal frequency)
          (GET_FOURIER_COEFFICIENT signal frequency) : ℂ)
        = ((‖GET_FOURIER_COEFFICIENT signal frequency‖ : ℂ)) ^ 2 from squared]
    unfold GET_FOURIER_COEFFICIENT
    rw [sum_inner]
    refine Finset.sum_congr rfl fun first _ => ?_
    rw [inner_sum]
    refine Finset.sum_congr rfl fun second _ => ?_
    rw [inner_smul_left, inner_smul_right]
    ring
  have both_sides :
      ∑ frequency : AddChar Position ℂ,
          ((‖GET_FOURIER_COEFFICIENT signal frequency‖ : ℂ)) ^ 2
        = (Fintype.card Position : ℂ) * ∑ position, ((‖signal position‖ : ℂ)) ^ 2 := by
    rw [Finset.sum_congr rfl fun frequency _ => as_inner frequency, Finset.sum_comm,
      Finset.mul_sum]
    refine Finset.sum_congr rfl fun first _ => ?_
    rw [Finset.sum_comm]
    have gather : ∀ second : Position,
        ∑ frequency : AddChar Position ℂ,
            ((starRingEnd ℂ) (frequency (-first)) * frequency (-second))
              * inner ℂ (signal first) (signal second)
          = (if first = second then (Fintype.card Position : ℂ) else 0)
              * inner ℂ (signal first) (signal second) := by
      intro second
      rw [← Finset.sum_mul, turns_cancel]
    rw [Finset.sum_congr rfl fun second _ => gather second]
    simp only [ite_mul, zero_mul, Finset.sum_ite_eq, Finset.mem_univ, ite_true]
    rw [inner_self_eq_norm_sq_to_K]
    rfl
  exact_mod_cast both_sides

/-- **The Fourier coefficient of a convolution is the symbol applied to the
coefficient of the input.** -/
theorem the_coefficient_of_a_convolution_is_the_symbol_of_the_coefficient
    {Input Output : Type*} [NormedAddCommGroup Input] [NormedSpace ℂ Input]
    [NormedAddCommGroup Output] [NormedSpace ℂ Output]
    (taps : Position → Input →L[ℂ] Output) (signal : Position → Input)
    (frequency : AddChar Position ℂ) :
    GET_FOURIER_COEFFICIENT (CONVOLVE_CIRCULARLY taps signal) frequency
      = GET_CONVOLUTION_SYMBOL taps frequency (GET_FOURIER_COEFFICIENT signal frequency) := by
  unfold GET_FOURIER_COEFFICIENT CONVOLVE_CIRCULARLY GET_CONVOLUTION_SYMBOL
  rw [FunLike.coe_sum, Finset.sum_apply]
  simp only [Finset.smul_sum, FunLike.coe_smul, Pi.smul_apply, map_sum, map_smul]
  rw [Finset.sum_comm]
  refine Finset.sum_congr rfl fun shift _ => ?_
  refine Fintype.sum_equiv (Equiv.subRight shift) _ _ fun position => ?_
  rw [Equiv.subRight_apply, smul_smul, ← AddChar.map_add_eq_mul]
  congr 2
  abel

/-- **A circular convolution stretches no more than its largest symbol.** If at
every frequency the symbol has a largest singular value of at most
`steepness`, then the summed squared size of the output is at most
`steepness ^ 2` times that of the input. -/
theorem a_circular_convolution_is_no_steeper_than_its_largest_symbol
    {Input Output : Type*} [NormedAddCommGroup Input] [InnerProductSpace ℂ Input]
    [NormedAddCommGroup Output] [InnerProductSpace ℂ Output]
    (taps : Position → Input →L[ℂ] Output)
    (steepness : ℝ)
    (every_symbol_is_below : ∀ frequency : AddChar Position ℂ,
      ‖GET_CONVOLUTION_SYMBOL taps frequency‖ ≤ steepness)
    (signal : Position → Input) :
    ∑ position, ‖CONVOLVE_CIRCULARLY taps signal position‖ ^ 2
      ≤ steepness ^ 2 * ∑ position, ‖signal position‖ ^ 2 := by
  have count_pos : (0 : ℝ) < Fintype.card Position := by exact_mod_cast Fintype.card_pos
  refine le_of_mul_le_mul_left ?_ count_pos
  rw [← the_fourier_coefficients_hold_the_number_of_positions_times_the_squared_size,
    mul_left_comm, ← the_fourier_coefficients_hold_the_number_of_positions_times_the_squared_size,
    Finset.mul_sum]
  refine Finset.sum_le_sum fun frequency _ => ?_
  rw [the_coefficient_of_a_convolution_is_the_symbol_of_the_coefficient, ← mul_pow]
  refine pow_le_pow_left₀ (norm_nonneg _) ?_ 2
  exact (GET_CONVOLUTION_SYMBOL taps frequency).le_of_opNorm_le
    (every_symbol_is_below frequency) _

/-- **A single frequency goes through a circular convolution unchanged in
shape.** The input `frequency(position) × channels` comes out as
`frequency(position) × symbol(channels)`. So the convolution reaches the
stretch of every symbol: the limit of the theorem above cannot be lowered. -/
theorem a_single_frequency_comes_out_multiplied_by_the_symbol
    {Input Output : Type*} [NormedAddCommGroup Input] [NormedSpace ℂ Input]
    [NormedAddCommGroup Output] [NormedSpace ℂ Output]
    (taps : Position → Input →L[ℂ] Output)
    (frequency : AddChar Position ℂ)
    (channels : Input) :
    CONVOLVE_CIRCULARLY taps (fun position => frequency position • channels)
      = fun position => frequency position • GET_CONVOLUTION_SYMBOL taps frequency channels := by
  funext position
  unfold CONVOLVE_CIRCULARLY GET_CONVOLUTION_SYMBOL
  rw [FunLike.coe_sum, Finset.sum_apply, Finset.smul_sum]
  refine Finset.sum_congr rfl fun shift _ => ?_
  rw [map_smul, FunLike.coe_smul, Pi.smul_apply, smul_smul, sub_eq_add_neg,
    AddChar.map_add_eq_mul]

end SquigglyLine
