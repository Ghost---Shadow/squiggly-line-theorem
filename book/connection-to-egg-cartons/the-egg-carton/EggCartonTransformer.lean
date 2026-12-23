/-
The egg carton transformer: the attention score of a head that reads
sinusoidal position features, as a surface over the query's position and the
key's position, is an egg carton. With rotary positions the score is one
random-phase sine of the gap between the two positions, which is two egg
carton terms with tied phases.

The plain English of every proof here is in
`book/connection-to-egg-cartons/the-egg-carton-transformer/README.md`.

Definitions:

| Name                    | Meaning                                              |
|-------------------------|------------------------------------------------------|
| `GET_CHANNEL_READING`   | two weights times the sine and cosine of a position  |
| `GET_SINUSOIDAL_SCORE`  | the sum over channels of query reading × key reading |
| `GET_SCORE_AMPLITUDE`   | the amplitude of a channel: query size × key size    |
| `GET_SCORE_PHASES`      | the phases of a channel: the two weight angles       |
| `GET_ROTARY_SCORE`      | the rotary score of one frequency pair               |

Theorems:

* The identity: `channel_reading_is_a_shifted_sine`,
  `sinusoidal_score_is_an_egg_carton`.
* The egg carton theorem for scores: `sinusoidal_score_has_bounded_slope`,
  `squeezed_sinusoidal_score_with_a_dominant_channel_covers_its_band`.
* Rotary: `rotary_score_is_a_cosine_of_the_gap`,
  `rotary_score_is_a_random_phase_sine_of_the_gap`,
  `rotary_score_is_two_egg_carton_terms_with_tied_phases`,
  `rotary_score_covers_its_band_within_a_quarter_wave`.
-/
import «connection-to-egg-cartons».«the-egg-carton».EggCartonTheorem
import «the-squiggly-line-theorem».«the-sine».SineCloser
import «connection-to-the-shape-of-a-network».«the-lift».Positions

namespace SquigglyLine

open Real

variable {Channel : Type} [Fintype Channel]

/-! ## Sinusoidal positions: the score is an egg carton -/

/-- What one channel reads from the position features of one frequency. Its
two weights are written by their length `size` and their angle `angle`.
Python: `size * cos(angle) * sin(frequency * position)
+ size * sin(angle) * cos(frequency * position)`. -/
noncomputable def GET_CHANNEL_READING
    (size angle frequency position : ℝ) : ℝ :=
  let sine_weight   := size * cos angle
  let cosine_weight := size * sin angle
  sine_weight * sin (frequency * position)
    + cosine_weight * cos (frequency * position)

/-- A channel's reading is a sine of the position, shifted by the angle of its
weight pair. It is the addition formula for the sine. -/
theorem channel_reading_is_a_shifted_sine
    (size angle frequency position : ℝ) :
    GET_CHANNEL_READING size angle frequency position
      = size * sin (frequency * position + angle) := by
  unfold GET_CHANNEL_READING
  rw [sin_add]
  ring

/-- The attention score at a pair of positions `(query position, key
position)`: the sum over the channels of the query's reading times the key's.
Python: `sum(reading(query...) * reading(key...) for channel in channels)`. -/
noncomputable def GET_SINUSOIDAL_SCORE
    (query_size key_size query_frequency key_frequency
      query_angle key_angle : Model Channel)
    (positions : SurfaceInput) : ℝ :=
  ∑ channel,
    GET_CHANNEL_READING (query_size channel) (query_angle channel)
        (query_frequency channel) positions.1
      * GET_CHANNEL_READING (key_size channel) (key_angle channel)
        (key_frequency channel) positions.2

/-- The amplitude of a channel's egg carton term.
Python: `query_size[channel] * key_size[channel]`. -/
abbrev GET_SCORE_AMPLITUDE (query_size key_size : Model Channel) :
    Model Channel :=
  fun channel => query_size channel * key_size channel

/-- The phases of a channel's egg carton term: the angles of its two weight
pairs, wrapped onto the circle. -/
noncomputable abbrev GET_SCORE_PHASES (query_angle key_angle : Model Channel) :
    EggCartonPhases Channel :=
  fun channel => (↑(query_angle channel), ↑(key_angle channel))

/-- **The score is an egg carton.** Term for term: the amplitude is the query
size times the key size, the two frequencies are the query's and the key's,
and the two phases are the angles of the two weight pairs. -/
theorem sinusoidal_score_is_an_egg_carton
    (query_size key_size query_frequency key_frequency
      query_angle key_angle : Model Channel) :
    GET_SINUSOIDAL_SCORE query_size key_size query_frequency key_frequency
        query_angle key_angle
      = (MAKE_RANDOM_EGG_CARTON (GET_SCORE_AMPLITUDE query_size key_size)
          query_frequency key_frequency).eval
          (GET_SCORE_PHASES query_angle key_angle) := by
  funext positions
  show GET_SINUSOIDAL_SCORE query_size key_size query_frequency key_frequency
        query_angle key_angle positions
      = GET_EGG_CARTON_VALUE (GET_SCORE_AMPLITUDE query_size key_size)
          query_frequency key_frequency
          (GET_SCORE_PHASES query_angle key_angle) positions
  unfold GET_SINUSOIDAL_SCORE GET_EGG_CARTON_VALUE
  refine Finset.sum_congr rfl fun channel _ => ?_
  rw [channel_reading_is_a_shifted_sine, channel_reading_is_a_shifted_sine]
  show _ = query_size channel * key_size channel
      * Angle.sin ((↑(query_frequency channel * positions.1) : Angle)
          + (↑(query_angle channel) : Angle))
      * Angle.sin ((↑(key_frequency channel * positions.2) : Angle)
          + (↑(key_angle channel) : Angle))
  rw [← Angle.coe_add, ← Angle.coe_add, Angle.sin_coe, Angle.sin_coe]
  ring

/-- **Steeper.** The score has slope at most the sum over the channels of
`|query size × key size| × (|query frequency| + |key frequency|)`. -/
theorem sinusoidal_score_has_bounded_slope
    (query_size key_size query_frequency key_frequency
      query_angle key_angle : Model Channel) :
    let slope_limit : SlopeLimit :=
      ∑ channel, ‖query_size channel * key_size channel‖₊
        * (‖query_frequency channel‖₊ + ‖key_frequency channel‖₊)
    LipschitzWith slope_limit
      (GET_SINUSOIDAL_SCORE query_size key_size query_frequency key_frequency
        query_angle key_angle) := by
  rw [sinusoidal_score_is_an_egg_carton]
  exact every_egg_carton_has_bounded_slope _ _ _ _

/-- **Closer.** With one channel larger than all the others together, the
score with every frequency multiplied by the squeeze factor takes every value
of the dominant band within the main channel's half wave divided by the
squeeze. -/
theorem squeezed_sinusoidal_score_with_a_dominant_channel_covers_its_band
    [DecidableEq Channel]
    (query_size key_size query_frequency key_frequency
      query_angle key_angle : Model Channel)
    (query_frequency_pos : ∀ channel, 0 < query_frequency channel)
    (key_frequency_pos : ∀ channel, 0 < key_frequency channel)
    (main : Channel)
    {squeeze_factor : ℝ} (squeeze_pos : 0 < squeeze_factor) :
    COVERS_WITHIN
      (GET_SINUSOIDAL_SCORE query_size key_size
        (fun channel => squeeze_factor * query_frequency channel)
        (fun channel => squeeze_factor * key_frequency channel)
        query_angle key_angle)
      (GET_HALF_WAVE query_frequency key_frequency main / squeeze_factor)
      (GET_DOMINANT_BAND (GET_SCORE_AMPLITUDE query_size key_size) main) := by
  rw [sinusoidal_score_is_an_egg_carton]
  exact squeezed_dominant_egg_carton_covers_its_band _ _ _
    query_frequency_pos key_frequency_pos main squeeze_pos _

/-! ## Rotary positions: one squiggly line, in the gap -/

/-- The rotary score of one frequency pair: turn the query pair by
`position * frequency`, the key pair by `other_position * frequency`, and take
the dot product. The two pairs are written by their lengths and angles. -/
noncomputable def GET_ROTARY_SCORE
    (query_size key_size query_angle key_angle frequency : ℝ)
    (positions : SurfaceInput) : ℝ :=
  let query : PlanePoint :=
    (query_size * cos query_angle, query_size * sin query_angle)
  let key : PlanePoint :=
    (key_size * cos key_angle, key_size * sin key_angle)
  GET_PLANE_DOT (ROTATE (positions.1 * frequency) query)
    (ROTATE (positions.2 * frequency) key)

/-- The rotary score is the product of the two lengths times the cosine of
the angle between the turned pairs, and that angle is the frequency times the
gap plus the difference of the two weight angles. -/
theorem rotary_score_is_a_cosine_of_the_gap
    (query_size key_size query_angle key_angle frequency : ℝ)
    (positions : SurfaceInput) :
    let gap   := positions.1 - positions.2
    let phase := query_angle - key_angle
    GET_ROTARY_SCORE query_size key_size query_angle key_angle frequency
        positions
      = query_size * key_size * cos (frequency * gap + phase) := by
  intro gap phase
  have angle_between :
      frequency * gap + phase
        = (positions.1 * frequency + query_angle)
          - (positions.2 * frequency + key_angle) := by
    simp only [gap, phase]
    ring
  rw [angle_between, cos_sub, cos_add, cos_add, sin_add, sin_add]
  simp only [GET_ROTARY_SCORE, GET_PLANE_DOT, ROTATE]
  ring

/-- A cosine of the gap is a random-phase sine of the gap, a quarter turn on.
So the one-input squiggly line theorem applies to the rotary score. -/
theorem rotary_score_is_a_random_phase_sine_of_the_gap
    (amplitude frequency phase : ℝ) :
    (fun gap : ℝ => amplitude * cos (frequency * gap + phase))
      = (MAKE_RANDOM_PHASE_SINE amplitude frequency).eval
          ((phase + π / 2 : ℝ) : AddCircle (2 * π)) := by
  refine Eq.trans ?_
    (random_phase_sine_is_the_usual_sine amplitude frequency
      (phase + π / 2)).symm
  funext gap
  rw [← add_assoc, sin_add_pi_div_two]

/-- One rotary frequency is two egg carton terms of the same amplitude and
frequencies whose four phases are tied: `(phase + π / 2, π / 2)` and
`(phase, 0)`. -/
theorem rotary_score_is_two_egg_carton_terms_with_tied_phases
    (amplitude frequency phase position other_position : ℝ) :
    amplitude * cos (frequency * (position - other_position) + phase)
      = amplitude * sin (frequency * position + (phase + π / 2))
            * sin (frequency * other_position + π / 2)
        + amplitude * sin (frequency * position + phase)
            * sin (frequency * other_position + 0) := by
  have angle_between :
      frequency * (position - other_position) + phase
        = (frequency * position + phase) - frequency * other_position := by
    ring
  rw [angle_between, cos_sub, ← add_assoc, sin_add_pi_div_two,
    sin_add_pi_div_two, add_zero]
  ring

/-- **Closer, in half the distance.** The rotary score takes every value of
its band within a quarter wave, `π / (2 * frequency)`, of every pair of
positions: half a wave of the gap, shared between the two positions. -/
theorem rotary_score_covers_its_band_within_a_quarter_wave
    (amplitude phase : ℝ)
    {frequency : ℝ}
    (frequency_pos : 0 < frequency) :
    let rotary_score : Model SurfaceInput := fun positions =>
      amplitude * cos (frequency * (positions.1 - positions.2) + phase)
    let quarter_wave := π / (2 * frequency)
    COVERS_WITHIN rotary_score quarter_wave (GET_SINE_BAND amplitude) := by
  intro rotary_score quarter_wave positions label label_in_band
  -- In the gap the score is a sine, which covers its band within half a wave.
  have sine_covers :
      COVERS_WITHIN
        (fun gap : ℝ => amplitude * sin (frequency * gap + (phase + π / 2)))
        (π / frequency) (GET_SINE_BAND amplitude) :=
    sine_covers_its_band_within_half_a_wave amplitude (phase + π / 2)
      frequency_pos
  obtain ⟨other_gap, gap_is_near, hits_the_label⟩ :=
    sine_covers (positions.1 - positions.2) label label_in_band
  have gap_is_near' :
      |other_gap - (positions.1 - positions.2)| ≤ π / frequency := by
    have := gap_is_near
    rwa [Real.dist_eq, abs_sub_comm] at this
  have hits_the_label' :
      amplitude * sin (frequency * other_gap + (phase + π / 2)) = label :=
    hits_the_label
  -- Share the change of the gap between the two positions.
  let half_change := (other_gap - (positions.1 - positions.2)) / 2
  have half_change_is_small : |half_change| ≤ π / (2 * frequency) := by
    have : |half_change| = |other_gap - (positions.1 - positions.2)| / 2 := by
      simp only [half_change, abs_div, abs_two]
    rw [this]
    calc |other_gap - (positions.1 - positions.2)| / 2
        ≤ (π / frequency) / 2 := by linarith
      _ = π / (2 * frequency) := by field_simp
  refine ⟨(positions.1 + half_change, positions.2 - half_change), ?_, ?_⟩
  · show dist positions (positions.1 + half_change, positions.2 - half_change)
        ≤ quarter_wave
    rw [Prod.dist_eq, Real.dist_eq, Real.dist_eq]
    have first_move : |positions.1 - (positions.1 + half_change)|
        = |half_change| := by
      rw [show positions.1 - (positions.1 + half_change) = -half_change by ring,
        abs_neg]
    have second_move : |positions.2 - (positions.2 - half_change)|
        = |half_change| := by
      rw [show positions.2 - (positions.2 - half_change) = half_change by ring]
    rw [first_move, second_move, max_self]
    exact half_change_is_small
  · show amplitude * cos (frequency
        * ((positions.1 + half_change) - (positions.2 - half_change)) + phase)
        = label
    have new_gap :
        (positions.1 + half_change) - (positions.2 - half_change)
          = other_gap := by
      simp only [half_change]
      ring
    rw [new_gap, ← hits_the_label', ← add_assoc, sin_add_pi_div_two]

/-! ## The score is an instance of the theorem for any function -/

/-- **The attention score meets the three conditions of the theorem for any
function.** The random model is the egg carton whose amplitudes are the
products of the query and key sizes and whose frequencies are the query's and
the key's. Every score is a draw of it: the draw whose phases are the angles
of the weight pairs (`sinusoidal_score_is_an_egg_carton`). So the four claims
hold for the score squeezed by any factor, with the angles drawn uniformly. -/
theorem the_sinusoidal_score_meets_the_conditions_of_the_theorem
    [DecidableEq Channel]
    -- Given: the sizes of the query and key weight pairs, and the frequencies, all positive.
    (query_size key_size query_frequency key_frequency : Model Channel)
    (query_frequency_pos : ∀ channel, 0 < query_frequency channel)
    (key_frequency_pos : ∀ channel, 0 < key_frequency channel)
    -- Given: the channel that is larger than all the others together.
    (main : Channel) :
    let score_amplitude := GET_SCORE_AMPLITUDE query_size key_size
    let random_score :=  -- the score with the angles of its weight pairs drawn uniformly
      MAKE_RANDOM_EGG_CARTON score_amplitude query_frequency key_frequency
    let half_wave := GET_HALF_WAVE query_frequency key_frequency main  -- of the main channel: PI / its smaller frequency
    let slope_limit : SlopeLimit :=  -- a channel climbs at most amplitude * (both frequencies)
      ∑ channel, ‖score_amplitude channel‖₊
        * (‖query_frequency channel‖₊ + ‖key_frequency channel‖₊)
    let dominant_band := GET_DOMINANT_BAND score_amplitude main
    MEETS_THE_CONDITIONS_OF_THE_THEOREM random_score half_wave slope_limit
      dominant_band :=
  the_egg_carton_meets_the_conditions_of_the_theorem
    (GET_SCORE_AMPLITUDE query_size key_size) query_frequency key_frequency
    query_frequency_pos key_frequency_pos main

end SquigglyLine
