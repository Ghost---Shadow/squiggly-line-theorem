/-
# The slope of the assembled window-attention block

The page "A network with a slope budget" builds an attention block from pieces
that each spend no slope: a gate made of two folds (the smaller of a query and
a key), sparsemax over the offsets of a window (the nearest point of the
simplex) and values clipped to a fixed size. The assembled block measured 9.7
times the slope it was allowed. This file gives the slope limit of the whole
block, and so the number the block has to be divided by.

## The block

    match(p, o)  = (sum over channels of min(|q_p|, |k_at(p,o)|)) / sqrt(channels) + offset(p, o)
    weights(p)   = sparsemax of match(p, .)
    output(p)    = sum over offsets o of weights(p, o) * value(at(p, o))

`at(p, o)` is the stored place that position `p` reads at offset `o`. For a
fixed offset no two positions read the same place, so every stored value is
read at most `window` times. The distance between two sequences is the root of
the sum over places of the squared distances.

## The proof in plain English

1. The smaller of two sizes moves by at most the larger of the two moves.
   Summed over `channels` channels and divided by `sqrt(channels)`, one match
   moves by at most `sqrt(move of the query ^ 2 + move of the key ^ 2)`.
2. Summed over the window and over the positions, every key is read at most
   `window` times, so the matches of all positions move by at most
   `sqrt(window * (queries' move ^ 2 + keys' move ^ 2))`.
3. The nearest point of a convex set moves no more than the point, so the
   weights move by no more than the matches.
4. The output of a position moves by at most (the weighted average of the
   moves of the values) plus (the size limit of the values times the sum of the
   moves of its weights). A sum of `window` moves is at most `sqrt(window)`
   times their root sum of squares.
5. A weighted average is at most the root of the weighted average of the
   squares, and each weight is at most one, so the first part, over all
   positions, is at most `sqrt(window)` times the move of the values. The
   second part is at most `size limit * window` times the move of queries and
   keys. The two add (Minkowski).

So the block stretches by at most `sqrt(window) * values' move
+ size limit * window * (queries' and keys' move)`. With a window of 16, size
limit 1 and each of `q, k, v` moving at most as far as the stream, that is
`4 + 16 * sqrt(2) = 26.6`: divide the block by it.
-/
import Mathlib.Analysis.InnerProductSpace.PiL2
import Mathlib.Analysis.MeanInequalities
import Mathlib.Algebra.Order.Chebyshev
import «reading-the-proofs».«reading-a-proof».Style
import «connection-to-the-shape-of-a-network».«a-network-with-a-slope-budget».SlopeBudget

namespace SquigglyLine

/-- The weights a window may have: none negative, and they add to one (the
simplex). Sparsemax is the nearest point of this set.
Python: `sparsemax(scores)`. -/
def WEIGHTS_THAT_ARE_NOT_NEGATIVE_AND_SUM_TO_ONE (window : ℕ) :
    Set (EuclideanSpace ℝ (Fin window)) :=
  {weights | (∀ offset, 0 ≤ weights offset) ∧ ∑ offset, weights offset = 1}

/-- The match of every offset of one position: the gate (the smaller of the
size of the query and of the key) summed over the channels, divided by the root
of the channel count, plus a number that is fixed per offset.
Python: `torch.minimum(q.abs()[..., None], k_window.abs()).sum(2) / sqrt(c) + offsets`. -/
noncomputable def GET_WINDOW_MATCH {window channels : ℕ}
    (query : EuclideanSpace ℝ (Fin channels))
    (keys : Fin window → EuclideanSpace ℝ (Fin channels))
    (offsets : Fin window → ℝ) : EuclideanSpace ℝ (Fin window) :=
  WithLp.toLp 2 fun offset =>
    (∑ channel, min |query channel| |keys offset channel|) / Real.sqrt channels + offsets offset

/-- **One match moves no further than its query and key do.** The smaller of
two sizes moves by at most the larger of the two moves; summed over the
channels and divided by the root of their count this is at most the distance of
the query and key pair. -/
theorem one_gate_match_moves_no_further_than_its_query_and_key
    {channels : ℕ}
    (query other_query key other_key : EuclideanSpace ℝ (Fin channels)) :
    |(∑ channel, min |query channel| |key channel|) / Real.sqrt channels
        - (∑ channel, min |other_query channel| |other_key channel|) / Real.sqrt channels|
      ≤ Real.sqrt (‖query - other_query‖ ^ 2 + ‖key - other_key‖ ^ 2) := by
  set query_move := fun channel => query channel - other_query channel with query_move_def
  set key_move := fun channel => key channel - other_key channel with key_move_def
  have one_channel : ∀ channel : Fin channels,
      abs (min (abs (query channel)) (abs (key channel))
          - min (abs (other_query channel)) (abs (other_key channel)))
        ≤ Real.sqrt (query_move channel ^ 2 + key_move channel ^ 2) := by
    intro channel
    refine (abs_min_sub_min_le_max _ _ _ _).trans (max_le ?_ ?_)
    · refine (abs_abs_sub_abs_le_abs_sub _ _).trans ?_
      rw [← Real.sqrt_sq_eq_abs]
      exact Real.sqrt_le_sqrt (le_add_of_nonneg_right (sq_nonneg _))
    · refine (abs_abs_sub_abs_le_abs_sub _ _).trans ?_
      rw [← Real.sqrt_sq_eq_abs]
      exact Real.sqrt_le_sqrt (le_add_of_nonneg_left (sq_nonneg _))
  set total := ‖query - other_query‖ ^ 2 + ‖key - other_key‖ ^ 2 with total_def
  have total_nonneg : 0 ≤ total := add_nonneg (sq_nonneg _) (sq_nonneg _)
  have total_is_the_sum :
      total = ∑ channel, (query_move channel ^ 2 + key_move channel ^ 2) := by
    rw [total_def, Finset.sum_add_distrib, EuclideanSpace.norm_sq_eq,
      EuclideanSpace.norm_sq_eq]
    simp [query_move_def, key_move_def, Real.norm_eq_abs, sq_abs]
  have sum_of_moves :
      abs ((∑ channel, min (abs (query channel)) (abs (key channel)))
          - ∑ channel, min (abs (other_query channel)) (abs (other_key channel)))
        ≤ Real.sqrt channels * Real.sqrt total := by
    rw [← Finset.sum_sub_distrib]
    refine (Finset.abs_sum_le_sum_abs _ _).trans ?_
    refine (Finset.sum_le_sum fun channel _ => one_channel channel).trans ?_
    have cauchy_schwarz :=
      Real.sum_mul_le_sqrt_mul_sqrt Finset.univ (fun _ : Fin channels => (1 : ℝ))
        (fun channel => Real.sqrt (query_move channel ^ 2 + key_move channel ^ 2))
    have squares : ∀ channel : Fin channels,
        Real.sqrt (query_move channel ^ 2 + key_move channel ^ 2) ^ 2
          = query_move channel ^ 2 + key_move channel ^ 2 := fun channel =>
      Real.sq_sqrt (add_nonneg (sq_nonneg _) (sq_nonneg _))
    simp only [one_mul, one_pow, Finset.sum_const, Finset.card_univ, Fintype.card_fin,
      nsmul_eq_mul, mul_one, squares] at cauchy_schwarz
    rwa [total_is_the_sum]
  rw [← sub_div, abs_div, abs_of_nonneg (Real.sqrt_nonneg _)]
  exact div_le_of_le_mul₀ (Real.sqrt_nonneg _) (Real.sqrt_nonneg _)
    (by rw [mul_comm]; exact sum_of_moves)

/-- **The slope of the assembled window-attention block.** Two sequences of
queries, keys and values give two sequences of outputs. The outputs are apart by
at most `sqrt window` times the move of the values, plus `size limit × window`
times the move of the queries and keys, whatever the fixed numbers per offset
are. In plain English: the value path spends `sqrt window` because one value is
read by up to `window` positions; the weight path spends `window` times the
size the values are clipped to. -/
theorem a_window_attention_block_stretches_by_at_most_root_window_on_values_plus_window_times_size_on_queries_and_keys
    {Position Stored Value : Type*} [Fintype Position] [Fintype Stored]
    [NormedAddCommGroup Value] [NormedSpace ℝ Value]
    {window channels : ℕ}
    (read_at : Position → Fin window → Stored)
    (each_offset_reads_each_place_once :
      ∀ offset, Function.Injective (fun position => read_at position offset))
    (queries other_queries : Position → EuclideanSpace ℝ (Fin channels))
    (keys other_keys : Stored → EuclideanSpace ℝ (Fin channels))
    (values other_values : Stored → Value)
    (offsets : Position → Fin window → ℝ)
    (value_size_limit : ℝ)
    (value_size_limit_nonneg : 0 ≤ value_size_limit)
    (other_values_are_clipped : ∀ place, ‖other_values place‖ ≤ value_size_limit)
    (weights other_weights : Position → EuclideanSpace ℝ (Fin window))
    (weights_are_allowed :
      ∀ position, weights position ∈ WEIGHTS_THAT_ARE_NOT_NEGATIVE_AND_SUM_TO_ONE window)
    (other_weights_are_allowed :
      ∀ position, other_weights position ∈ WEIGHTS_THAT_ARE_NOT_NEGATIVE_AND_SUM_TO_ONE window)
    (weights_are_sparsemax : ∀ position,
      ‖GET_WINDOW_MATCH (queries position) (fun offset => keys (read_at position offset))
            (offsets position) - weights position‖
        = ⨅ candidate : WEIGHTS_THAT_ARE_NOT_NEGATIVE_AND_SUM_TO_ONE window,
            ‖GET_WINDOW_MATCH (queries position) (fun offset => keys (read_at position offset))
              (offsets position) - candidate‖)
    (other_weights_are_sparsemax : ∀ position,
      ‖GET_WINDOW_MATCH (other_queries position)
            (fun offset => other_keys (read_at position offset))
            (offsets position) - other_weights position‖
        = ⨅ candidate : WEIGHTS_THAT_ARE_NOT_NEGATIVE_AND_SUM_TO_ONE window,
            ‖GET_WINDOW_MATCH (other_queries position)
              (fun offset => other_keys (read_at position offset))
              (offsets position) - candidate‖) :
    let output       := fun position =>
      ∑ offset, weights position offset • values (read_at position offset)
    let other_output := fun position =>
      ∑ offset, other_weights position offset • other_values (read_at position offset)
    let values_move  := Real.sqrt (∑ place, ‖values place - other_values place‖ ^ 2)
    let queries_and_keys_move := Real.sqrt
      (∑ position, ‖queries position - other_queries position‖ ^ 2
        + ∑ place, ‖keys place - other_keys place‖ ^ 2)
    Real.sqrt (∑ position, ‖output position - other_output position‖ ^ 2)
      ≤ Real.sqrt window * values_move
        + value_size_limit * window * queries_and_keys_move := by
  intro output other_output values_move queries_and_keys_move
  set value_move := fun place => ‖values place - other_values place‖ with value_move_def
  set query_move := fun position => ‖queries position - other_queries position‖
    with query_move_def
  set key_move := fun place => ‖keys place - other_keys place‖ with key_move_def
  -- every stored place is read at most once by each offset
  have read_once : ∀ (offset : Fin window) (amount : Stored → ℝ), (∀ place, 0 ≤ amount place) →
      ∑ position, amount (read_at position offset) ≤ ∑ place, amount place := by
    intro offset amount amount_nonneg
    classical
    rw [← Finset.sum_image (f := amount) (g := fun position => read_at position offset)
      (s := Finset.univ) (fun first _ second _ same =>
        each_offset_reads_each_place_once offset same)]
    exact Finset.sum_le_sum_of_subset_of_nonneg (Finset.subset_univ _)
      (fun place _ _ => amount_nonneg place)
  have read_at_most_window_times : ∀ amount : Stored → ℝ, (∀ place, 0 ≤ amount place) →
      ∑ position, ∑ offset, amount (read_at position offset)
        ≤ window * ∑ place, amount place := by
    intro amount amount_nonneg
    rw [Finset.sum_comm]
    refine (Finset.sum_le_sum fun offset _ => read_once offset amount amount_nonneg).trans ?_
    simp
  -- the matches of one position
  set matches_of := fun position =>
    GET_WINDOW_MATCH (queries position) (fun offset => keys (read_at position offset))
      (offsets position)
  set other_matches_of := fun position =>
    GET_WINDOW_MATCH (other_queries position)
      (fun offset => other_keys (read_at position offset)) (offsets position)
  have weights_move_no_further : ∀ position,
      ‖weights position - other_weights position‖ ^ 2
        ≤ ∑ offset, (query_move position ^ 2 + key_move (read_at position offset) ^ 2) := by
    intro position
    have allowed_is_convex : Convex ℝ (WEIGHTS_THAT_ARE_NOT_NEGATIVE_AND_SUM_TO_ONE window) := by
      intro first first_allowed second second_allowed a b a_nonneg b_nonneg add_to_one
      refine ⟨fun offset => ?_, ?_⟩
      · simp only [PiLp.add_apply, PiLp.smul_apply, smul_eq_mul]
        exact add_nonneg (mul_nonneg a_nonneg (first_allowed.1 offset))
          (mul_nonneg b_nonneg (second_allowed.1 offset))
      · simp only [PiLp.add_apply, PiLp.smul_apply, smul_eq_mul, Finset.sum_add_distrib,
          ← Finset.mul_sum, first_allowed.2, second_allowed.2, mul_one, add_to_one]
    have no_further :=
      the_nearest_point_of_a_convex_set_moves_no_more_than_the_point allowed_is_convex
        (weights_are_allowed position) (other_weights_are_allowed position)
        (weights_are_sparsemax position) (other_weights_are_sparsemax position)
    rw [dist_eq_norm, dist_eq_norm] at no_further
    refine (pow_le_pow_left₀ (norm_nonneg _) no_further 2).trans ?_
    rw [EuclideanSpace.norm_sq_eq]
    refine Finset.sum_le_sum fun offset _ => ?_
    have one_match :=
      one_gate_match_moves_no_further_than_its_query_and_key (queries position)
        (other_queries position) (keys (read_at position offset))
        (other_keys (read_at position offset))
    have the_offset_cancels :
        (matches_of position - other_matches_of position) offset
          = (∑ channel, min |queries position channel| |keys (read_at position offset) channel|)
                / Real.sqrt channels
            - (∑ channel, min |other_queries position channel|
                  |other_keys (read_at position offset) channel|) / Real.sqrt channels := by
      simp only [matches_of, other_matches_of, GET_WINDOW_MATCH, PiLp.sub_apply]
      ring
    rw [Real.norm_eq_abs, the_offset_cancels]
    refine (pow_le_pow_left₀ (abs_nonneg _) one_match 2).trans (le_of_eq ?_)
    exact Real.sq_sqrt (add_nonneg (sq_nonneg _) (sq_nonneg _))
  -- the two parts of the move of one position
  set from_values := fun position =>
    ∑ offset, weights position offset * value_move (read_at position offset)
    with from_values_def
  set from_weights := fun position =>
    value_size_limit * ∑ offset, |weights position offset - other_weights position offset|
    with from_weights_def
  have from_values_nonneg : ∀ position, 0 ≤ from_values position := fun position =>
    Finset.sum_nonneg fun offset _ =>
      mul_nonneg ((weights_are_allowed position).1 offset) (norm_nonneg _)
  have from_weights_nonneg : ∀ position, 0 ≤ from_weights position := fun position =>
    mul_nonneg value_size_limit_nonneg (Finset.sum_nonneg fun _ _ => abs_nonneg _)
  have one_position : ∀ position,
      ‖output position - other_output position‖ ≤ from_values position + from_weights position := by
    intro position
    have split : output position - other_output position
        = ∑ offset,
            (weights position offset
                • (values (read_at position offset) - other_values (read_at position offset))
              + (weights position offset - other_weights position offset)
                • other_values (read_at position offset)) := by
      simp only [output, other_output]
      rw [← Finset.sum_sub_distrib]
      refine Finset.sum_congr rfl fun offset _ => ?_
      rw [smul_sub, sub_smul]
      abel
    rw [split, from_values_def, from_weights_def]
    dsimp only
    rw [Finset.mul_sum, ← Finset.sum_add_distrib]
    refine (norm_sum_le _ _).trans (Finset.sum_le_sum fun offset _ => ?_)
    refine (norm_add_le _ _).trans (add_le_add ?_ ?_)
    · rw [norm_smul, Real.norm_of_nonneg ((weights_are_allowed position).1 offset)]
    · rw [norm_smul, Real.norm_eq_abs, mul_comm]
      exact mul_le_mul_of_nonneg_right (other_values_are_clipped _) (abs_nonneg _)
  have from_values_squared : ∑ position, from_values position ^ 2
      ≤ window * ∑ place, value_move place ^ 2 := by
    refine le_trans (Finset.sum_le_sum fun position _ => ?_)
      (read_at_most_window_times (fun place => value_move place ^ 2) fun _ => sq_nonneg _)
    have weight_at_most_one : ∀ offset, weights position offset ≤ 1 := fun offset =>
      (weights_are_allowed position).2 ▸
        Finset.single_le_sum (fun other _ => (weights_are_allowed position).1 other)
          (Finset.mem_univ offset)
    have cauchy_schwarz :
        from_values position ^ 2
          ≤ (∑ offset, weights position offset)
            * ∑ offset, weights position offset * value_move (read_at position offset) ^ 2 :=
      Finset.sum_sq_le_sum_mul_sum_of_sq_le_mul Finset.univ
        (fun offset _ => (weights_are_allowed position).1 offset)
        (fun offset _ => mul_nonneg ((weights_are_allowed position).1 offset) (sq_nonneg _))
        (fun offset _ => le_of_eq (by ring))
    rw [(weights_are_allowed position).2, one_mul] at cauchy_schwarz
    exact cauchy_schwarz.trans (Finset.sum_le_sum fun offset _ =>
      mul_le_of_le_one_left (sq_nonneg _) (weight_at_most_one offset))
  have from_weights_squared : ∑ position, from_weights position ^ 2
      ≤ (value_size_limit * window) ^ 2
        * (∑ position, query_move position ^ 2 + ∑ place, key_move place ^ 2) := by
    have one : ∀ position, from_weights position ^ 2
        ≤ value_size_limit ^ 2 * window
          * ∑ offset, (query_move position ^ 2 + key_move (read_at position offset) ^ 2) := by
      intro position
      have sum_against_squares :=
        sq_sum_le_card_mul_sum_sq (s := Finset.univ)
          (f := fun offset => |weights position offset - other_weights position offset|)
      rw [Finset.card_univ, Fintype.card_fin] at sum_against_squares
      have squares_are_the_norm :
          ∑ offset, |weights position offset - other_weights position offset| ^ 2
            = ‖weights position - other_weights position‖ ^ 2 := by
        rw [EuclideanSpace.norm_sq_eq]
        exact Finset.sum_congr rfl fun offset _ => by rw [PiLp.sub_apply, Real.norm_eq_abs]
      rw [squares_are_the_norm] at sum_against_squares
      rw [from_weights_def]
      dsimp only
      rw [mul_pow, mul_assoc]
      exact mul_le_mul_of_nonneg_left
        (sum_against_squares.trans (mul_le_mul_of_nonneg_left
          (weights_move_no_further position) (Nat.cast_nonneg _))) (sq_nonneg _)
    refine (Finset.sum_le_sum fun position _ => one position).trans ?_
    rw [← Finset.mul_sum]
    have all_reads : ∑ position, ∑ offset,
          (query_move position ^ 2 + key_move (read_at position offset) ^ 2)
        ≤ window * (∑ position, query_move position ^ 2 + ∑ place, key_move place ^ 2) := by
      simp only [Finset.sum_add_distrib]
      rw [mul_add]
      refine add_le_add (le_of_eq ?_)
        (read_at_most_window_times (fun place => key_move place ^ 2) fun _ => sq_nonneg _)
      simp [Finset.mul_sum]
    refine (mul_le_mul_of_nonneg_left all_reads
      (mul_nonneg (sq_nonneg _) (Nat.cast_nonneg _))).trans (le_of_eq ?_)
    ring
  -- add the two parts (Minkowski)
  have minkowski :=
    Real.Lp_add_le_of_nonneg (p := 2) Finset.univ (f := from_values) (g := from_weights)
      one_le_two (fun position _ => from_values_nonneg position)
      (fun position _ => from_weights_nonneg position)
  simp only [Real.rpow_two, ← Real.sqrt_eq_rpow] at minkowski
  refine (Real.sqrt_le_sqrt (Finset.sum_le_sum fun position _ =>
    pow_le_pow_left₀ (norm_nonneg _) (one_position position) 2)).trans (minkowski.trans ?_)
  refine add_le_add ?_ ?_
  · refine (Real.sqrt_le_sqrt from_values_squared).trans (le_of_eq ?_)
    rw [Real.sqrt_mul (Nat.cast_nonneg _)]
  · refine (Real.sqrt_le_sqrt from_weights_squared).trans (le_of_eq ?_)
    rw [Real.sqrt_mul (sq_nonneg _), Real.sqrt_sq
      (mul_nonneg value_size_limit_nonneg (Nat.cast_nonneg _))]

/-- **The number to divide the block by.** If the queries, the keys and the
values each move by at most `stream_move`, the outputs move by at most
`(sqrt window + size limit × window × sqrt 2) × stream_move`. A block divided
by the number in the bracket spends no more slope than its scale. For a window
of 16 and values clipped to length 1 the number is `4 + 16 × sqrt 2 = 26.6`. -/
theorem a_window_block_divided_by_root_window_plus_window_times_size_times_root_two_does_not_stretch
    (window value_size_limit values_move queries_move keys_move stream_move output_move : ℝ)
    (window_pos : 0 < window)
    (value_size_limit_nonneg : 0 ≤ value_size_limit)
    (stream_move_nonneg : 0 ≤ stream_move)
    (values_move_little : values_move ≤ stream_move)
    (queries_move_little : queries_move ^ 2 ≤ stream_move ^ 2)
    (keys_move_little : keys_move ^ 2 ≤ stream_move ^ 2)
    (block_bound : output_move ≤ Real.sqrt window * values_move
      + value_size_limit * window * Real.sqrt (queries_move ^ 2 + keys_move ^ 2)) :
    let steepness := Real.sqrt window + value_size_limit * window * Real.sqrt 2
    output_move / steepness ≤ stream_move := by
  intro steepness
  have steepness_pos : 0 < steepness :=
    add_pos_of_pos_of_nonneg (Real.sqrt_pos.mpr window_pos)
      (mul_nonneg (mul_nonneg value_size_limit_nonneg window_pos.le) (Real.sqrt_nonneg _))
  rw [div_le_iff₀ steepness_pos]
  have queries_and_keys :
      Real.sqrt (queries_move ^ 2 + keys_move ^ 2) ≤ Real.sqrt 2 * stream_move := by
    rw [← Real.sqrt_sq stream_move_nonneg, ← Real.sqrt_mul zero_le_two]
    exact Real.sqrt_le_sqrt (by linarith)
  refine block_bound.trans ?_
  have first := mul_le_mul_of_nonneg_left values_move_little (Real.sqrt_nonneg window)
  have second := mul_le_mul_of_nonneg_left queries_and_keys
    (mul_nonneg value_size_limit_nonneg window_pos.le)
  have regroup : stream_move * steepness
      = Real.sqrt window * stream_move
        + value_size_limit * window * (Real.sqrt 2 * stream_move) := by
    simp only [steepness]
    ring
  linarith

end SquigglyLine
