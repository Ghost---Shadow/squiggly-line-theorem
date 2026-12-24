/-
Squeezing a sum of sines is multiplying every frequency by the squeeze.

The squeezed model reads the old one at `squeeze_factor × input`. In each term
`amplitude × sin(frequency × input + phase)` that turns the frequency into
`squeeze_factor × frequency` and leaves the amplitude and the phase alone. So in
the list of frequencies of a function, a squeeze moves every entry up by the
same factor.

Theorems:

* `squeezing_a_sum_of_sines_multiplies_every_frequency_by_the_squeeze_factor`
-/
import «the-squiggly-line-theorem».«any-function».Compression

namespace SquigglyLine

/-- **A squeeze multiplies every frequency and changes nothing else.** -/
theorem squeezing_a_sum_of_sines_multiplies_every_frequency_by_the_squeeze_factor
    {term_count : ℕ}
    (amplitude frequency phase : Fin term_count → ℝ)
    (squeeze_factor : ℝ) :
    let sum_of_sines : RealFunction := fun input =>
      ∑ term, amplitude term * Real.sin (frequency term * input + phase term)
    let sum_at_multiplied_frequencies : RealFunction := fun input =>
      ∑ term, amplitude term
        * Real.sin (squeeze_factor * frequency term * input + phase term)
    COMPRESS squeeze_factor sum_of_sines = sum_at_multiplied_frequencies := by
  intro sum_of_sines sum_at_multiplied_frequencies
  funext input
  refine Finset.sum_congr rfl fun term _ => ?_
  rw [smul_eq_mul]
  ring_nf

end SquigglyLine
