/-
What one attention head can and cannot do: four statements for the page
"Attention: a weighted average, and one step of training".

In plain English.

* **A halved skip slows the merging and does not stop it.** A layer that
  returns the average of a token and of what attention gives for it,
  `(token + attention) / 2`, keeps half of the old spread and adds half of the
  spread of the attention outputs. Attention alone keeps at most
  `1 - exp (-2 * score_bound)` of the spread, so the layer with the skip keeps
  at most `1 - exp (-2 * score_bound) / 2` of it: a number below one. After
  many layers the tokens still merge.
* **The lead that a pick needs.** If the top score leads every other by
  `temperature * log ((choice_count - 1) / allowed_miss)`, its share is at
  least `1 - allowed_miss`. This is `cold_softmax_picks_the_top_score` solved
  for the lead.
* **A stack of linear heads is gradient descent.** The prediction after some
  number of steps of gradient descent from zero weights is the sum of the
  outputs of that many linear heads, the head of each layer reading the errors
  that the layers before it left.
* **The slope of a head is a covariance.** Let the score of token `i` for the
  query `q` be `score_size * key i * q`. The output of the head, as a function
  of `q`, has slope `score_size` times the covariance of the keys and the
  values under the shares of the softmax. A covariance of two bounded lists is
  at most a quarter of the product of their ranges, so the slope is at most
  `score_size * key_range * value_range / 4`. The slope is not zero in
  general: a head whose shares move with the query can be steep, and the
  score size sets how steep.

  The bound on the covariance uses no square root. With `x` the distance of
  the average key from the lowest key and `y` that of the average value from
  the lowest value, the covariance is at most `x * (value_range - y)` and at
  most `(key_range - x) * y`, because each of the four products
  `(key - lowest) * (highest - value)`, ... is at least zero on average. The
  product of the two bounds is at most the square of a quarter of the product
  of the ranges, so the smaller of them is at most that quarter.

Definitions: `APPLY_ATTENTION_LAYER_WITH_A_HALVED_SKIP`,
`GET_WEIGHTED_COVARIANCE`.

Theorems:
* `attention_with_a_halved_skip_still_merges_the_tokens`
* `a_lead_of_temperature_times_a_log_gives_the_top_score_all_but_the_miss`
* `a_stack_of_linear_heads_is_gradient_descent_from_zero`
* `the_smaller_of_two_crossed_products_is_at_most_a_quarter`
* `covariance_of_two_bounded_lists_is_at_most_a_quarter_of_the_ranges`
* `slope_of_a_head_is_the_score_size_times_a_covariance`
* `slope_of_a_head_is_at_most_score_size_times_a_quarter_of_the_ranges`
-/
import «fundamentals-attention».attention.AttentionRate
import «fundamentals-attention».«attention-one-step-of-training».HardChoices

namespace SquigglyLine

open Real

/-! ### A halved skip -/

section HalvedSkip

variable {Tokens : Type*} [Fintype Tokens] [Nonempty Tokens]

/-- A layer of attention with a skip, halved: each token becomes the average
of itself and of what attention gives for it.
Python: `(tokens + attention(tokens)) / 2`. -/
noncomputable def APPLY_ATTENTION_LAYER_WITH_A_HALVED_SKIP
    (score : TokenScorer Tokens ℝ)
    (tokens : Tokens → ℝ) : Tokens → ℝ :=
  fun query => (tokens query + APPLY_ATTENTION_LAYER score tokens query) / 2

/-- **A halved skip slows the merging and does not stop it.** With scores at
most `score_bound` in size at every layer, after `layer_count` layers of
attention with a halved skip any two tokens differ by at most
`(1 - exp (-2 * score_bound) / 2) ^ layer_count` times the range they started
in. -/
theorem attention_with_a_halved_skip_still_merges_the_tokens
    (score : TokenScorer Tokens ℝ)
    {score_bound : ℝ}
    (scores_are_bounded :
      ∀ any_tokens query token,
        |score any_tokens query token| ≤ score_bound)
    {tokens : Tokens → ℝ}
    {lower_bound upper_bound : ℝ}
    (tokens_above_lower : ∀ i, lower_bound ≤ tokens i)
    (tokens_below_upper : ∀ i, tokens i ≤ upper_bound)
    (layer_count : ℕ)
    (first_token second_token : Tokens) :
    let final_tokens  :=
      (APPLY_ATTENTION_LAYER_WITH_A_HALVED_SKIP score)^[layer_count] tokens
    let disagreement  := |final_tokens first_token - final_tokens second_token|
    let shrink_factor := 1 - exp (-2 * score_bound) / 2  -- half of the spread is kept, half is shrunk by attention
    let value_range   := upper_bound - lower_bound
    let shrunk_range  := shrink_factor ^ layer_count * value_range
    disagreement ≤ shrunk_range := by
  intro final_tokens disagreement shrink_factor value_range shrunk_range
  have exp_le_one : exp (-2 * score_bound) ≤ 1 := by
    have score_bound_nonneg : 0 ≤ score_bound :=
      (abs_nonneg _).trans (scores_are_bounded tokens first_token first_token)
    rw [← exp_zero]
    exact exp_le_exp.mpr (by linarith)
  have exp_pos' : 0 < exp (-2 * score_bound) := exp_pos _
  have shrink_factor_nonneg : 0 ≤ shrink_factor := by
    show 0 ≤ 1 - exp (-2 * score_bound) / 2
    linarith
  -- Carry a range of width at most `shrink_factor ^ layers * value_range`
  -- through the layers.
  have range_after : ∀ layers : ℕ, ∃ new_lower new_upper : ℝ,
      (∀ i, new_lower
        ≤ (APPLY_ATTENTION_LAYER_WITH_A_HALVED_SKIP score)^[layers] tokens i) ∧
      (∀ i, (APPLY_ATTENTION_LAYER_WITH_A_HALVED_SKIP score)^[layers] tokens i
        ≤ new_upper) ∧
      new_upper - new_lower ≤ shrink_factor ^ layers * value_range := by
    intro layers
    induction layers with
    | zero =>
      exact ⟨lower_bound, upper_bound, tokens_above_lower,
        tokens_below_upper, by simp [value_range]⟩
    | succ previous_layers range_before =>
      obtain ⟨old_lower, old_upper, tokens_above_old, tokens_below_old,
        old_width⟩ := range_before
      set old_tokens :=
        (APPLY_ATTENTION_LAYER_WITH_A_HALVED_SKIP score)^[previous_layers] tokens
        with old_tokens_def
      -- The lowest and the highest answer of attention alone.
      obtain ⟨lowest_token, -, lowest_is_lowest⟩ :=
        Finset.exists_min_image Finset.univ
          (fun token => APPLY_ATTENTION_LAYER score old_tokens token)
          Finset.univ_nonempty
      obtain ⟨highest_token, -, highest_is_highest⟩ :=
        Finset.exists_max_image Finset.univ
          (fun token => APPLY_ATTENTION_LAYER score old_tokens token)
          Finset.univ_nonempty
      have gap_bound :
          |APPLY_ATTENTION_LAYER score old_tokens highest_token
              - APPLY_ATTENTION_LAYER score old_tokens lowest_token|
            ≤ (1 - exp (-2 * score_bound)) * (old_upper - old_lower) :=
        one_attention_layer_shrinks_the_spread
          (scores_are_bounded old_tokens highest_token)
          (scores_are_bounded old_tokens lowest_token)
          tokens_above_old tokens_below_old
      have gap_le := (le_abs_self _).trans gap_bound
      refine ⟨(old_lower + APPLY_ATTENTION_LAYER score old_tokens lowest_token) / 2,
        (old_upper + APPLY_ATTENTION_LAYER score old_tokens highest_token) / 2,
        ?_, ?_, ?_⟩
      · intro token
        rw [Function.iterate_succ_apply']
        show _ ≤ (old_tokens token
          + APPLY_ATTENTION_LAYER score old_tokens token) / 2
        linarith [tokens_above_old token,
          lowest_is_lowest token (Finset.mem_univ token)]
      · intro token
        rw [Function.iterate_succ_apply']
        show (old_tokens token
          + APPLY_ATTENTION_LAYER score old_tokens token) / 2 ≤ _
        linarith [tokens_below_old token,
          highest_is_highest token (Finset.mem_univ token)]
      · have new_width :
            (old_upper + APPLY_ATTENTION_LAYER score old_tokens highest_token) / 2
              - (old_lower
                + APPLY_ATTENTION_LAYER score old_tokens lowest_token) / 2
              ≤ shrink_factor * (old_upper - old_lower) := by
          show _ ≤ (1 - exp (-2 * score_bound) / 2) * (old_upper - old_lower)
          linarith
        calc (old_upper + APPLY_ATTENTION_LAYER score old_tokens highest_token) / 2
              - (old_lower
                + APPLY_ATTENTION_LAYER score old_tokens lowest_token) / 2
            ≤ shrink_factor * (old_upper - old_lower) := new_width
          _ ≤ shrink_factor * (shrink_factor ^ previous_layers * value_range) :=
              mul_le_mul_of_nonneg_left old_width shrink_factor_nonneg
          _ = shrink_factor ^ (previous_layers + 1) * value_range := by ring
  obtain ⟨final_lower, final_upper, tokens_above_final, tokens_below_final,
    final_width⟩ := range_after layer_count
  show |final_tokens first_token - final_tokens second_token|
    ≤ shrink_factor ^ layer_count * value_range
  rw [abs_le]
  constructor <;> linarith [tokens_above_final first_token,
    tokens_below_final first_token, tokens_above_final second_token,
    tokens_below_final second_token]

end HalvedSkip

/-! ### The lead that a pick needs -/

section Lead

variable {Choices : Type*} [Fintype Choices]

/-- **The lead that a pick needs.** If the top score leads every other by at
least `temperature * log ((choice_count - 1) / allowed_miss)`, then at
temperature `temperature` its share is at least `1 - allowed_miss`. -/
theorem a_lead_of_temperature_times_a_log_gives_the_top_score_all_but_the_miss
    [DecidableEq Choices] [Nonempty Choices]
    {scores : Choices → ℝ}
    {top : Choices}
    {temperature allowed_miss : ℝ}
    (temperature_pos : 0 < temperature)
    (allowed_miss_pos : 0 < allowed_miss)
    (at_least_two_choices : 2 ≤ Fintype.card Choices)
    (top_leads : ∀ j, j ≠ top →
      scores j
        + temperature * log ((Fintype.card Choices - 1) / allowed_miss)
        ≤ scores top) :
    let cold_scores := fun j => scores j / temperature
    let top_share   := APPLY_SOFTMAX cold_scores top
    1 - allowed_miss ≤ top_share := by
  intro cold_scores top_share
  have others_pos : (0 : ℝ) < Fintype.card Choices - 1 := by
    have : (2 : ℝ) ≤ Fintype.card Choices := by exact_mod_cast at_least_two_choices
    linarith
  have ratio_pos : 0 < (Fintype.card Choices - 1 : ℝ) / allowed_miss :=
    div_pos others_pos allowed_miss_pos
  have miss_bound := cold_softmax_picks_the_top_score temperature_pos top_leads
  simp only at miss_bound
  have bound_is_the_miss :
      (Fintype.card Choices - 1 : ℝ)
          * exp (-(temperature
              * log ((Fintype.card Choices - 1) / allowed_miss)) / temperature)
        = allowed_miss := by
    have cancel_temperature :
        -(temperature * log ((Fintype.card Choices - 1) / allowed_miss))
            / temperature
          = -log ((Fintype.card Choices - 1) / allowed_miss) := by
      field_simp
    rw [cancel_temperature, exp_neg, exp_log ratio_pos]
    field_simp
  rw [bound_is_the_miss] at miss_bound
  show 1 - allowed_miss ≤ APPLY_SOFTMAX (fun j => scores j / temperature) top
  linarith

end Lead

/-! ### A stack of linear heads -/

section StackOfHeads

variable {Weights : Type*}
  [NormedAddCommGroup Weights] [InnerProductSpace ℝ Weights]
  [CompleteSpace Weights]

variable {Examples : Type*} [Fintype Examples]

/-- **A stack of linear heads is gradient descent.** The prediction after
`layer_count` steps of gradient descent from zero weights is the sum of the
outputs of `layer_count` linear heads. The head of each layer scores an
example by its overlap with the query, and its value is the error that the
layers before it left on that example. -/
theorem a_stack_of_linear_heads_is_gradient_descent_from_zero
    (predict : Weights →L[ℝ] ExampleScores Examples)
    (labels : ExampleScores Examples)
    (learning_rate : ℝ)
    (query_features : Weights)
    (layer_count : ℕ) :
    let weights_after := fun step_count : ℕ =>
      (TAKE_GRADIENT_STEP predict labels learning_rate)^[step_count] 0
    let prediction    := inner ℝ query_features (weights_after layer_count)
    let head_output   := fun layer : ℕ =>
      learning_rate * ATTEND_LINEARLY (predict query_features) fun i =>
        GET_RESIDUAL (predict : Weights →ₗ[ℝ] ExampleScores Examples)
          labels (weights_after layer) i
    prediction = ∑ layer ∈ Finset.range layer_count, head_output layer := by
  intro weights_after prediction head_output
  show inner ℝ query_features (weights_after layer_count)
    = ∑ layer ∈ Finset.range layer_count, head_output layer
  induction layer_count with
  | zero => simp [weights_after]
  | succ previous_layers stack_so_far =>
    have one_more_step :
        weights_after (previous_layers + 1)
          = TAKE_GRADIENT_STEP predict labels learning_rate
              (weights_after previous_layers) := by
      show (TAKE_GRADIENT_STEP predict labels learning_rate)^[previous_layers + 1] 0
        = _
      rw [Function.iterate_succ_apply']
    rw [one_more_step, Finset.sum_range_succ, ← stack_so_far]
    exact further_gradient_step_is_a_head_that_reads_the_errors
      predict labels learning_rate (weights_after previous_layers) query_features

end StackOfHeads

/-! ### The slope of a head -/

section Slope

/-- **The smaller of two crossed products is at most a quarter.** For `x`
between 0 and `width` and `y` between 0 and `height`, a number below both
`x * (height - y)` and `(width - x) * y` is at most `width * height / 4`. -/
theorem the_smaller_of_two_crossed_products_is_at_most_a_quarter
    {x y width height below_both : ℝ}
    (x_nonneg : 0 ≤ x)
    (x_le_width : x ≤ width)
    (y_nonneg : 0 ≤ y)
    (y_le_height : y ≤ height)
    (below_first : below_both ≤ x * (height - y))
    (below_second : below_both ≤ (width - x) * y) :
    below_both ≤ width * height / 4 := by
  by_contra above_quarter
  rw [not_le] at above_quarter
  have quarter_nonneg : 0 ≤ width * height / 4 := by
    have : 0 ≤ width * height :=
      mul_nonneg (x_nonneg.trans x_le_width) (y_nonneg.trans y_le_height)
    linarith
  have first_above : width * height / 4 < x * (height - y) :=
    above_quarter.trans_le below_first
  have second_above : width * height / 4 < (width - x) * y :=
    above_quarter.trans_le below_second
  have product_above :
      width * height / 4 * (width * height / 4)
        < x * (height - y) * ((width - x) * y) :=
    mul_lt_mul'' first_above second_above quarter_nonneg quarter_nonneg
  have x_part : x * (width - x) ≤ width ^ 2 / 4 := by
    nlinarith [sq_nonneg (x - width / 2)]
  have y_part : y * (height - y) ≤ height ^ 2 / 4 := by
    nlinarith [sq_nonneg (y - height / 2)]
  have x_part_nonneg : 0 ≤ x * (width - x) :=
    mul_nonneg x_nonneg (sub_nonneg.mpr x_le_width)
  have y_part_nonneg : 0 ≤ y * (height - y) :=
    mul_nonneg y_nonneg (sub_nonneg.mpr y_le_height)
  have product_below :
      x * (width - x) * (y * (height - y))
        ≤ width ^ 2 / 4 * (height ^ 2 / 4) :=
    mul_le_mul x_part y_part y_part_nonneg (by positivity)
  nlinarith

variable {Tokens : Type*} [Fintype Tokens]

/-- The covariance of two lists of numbers under the shares `shares`: the
average of the product minus the product of the averages.
Python: `sum(p * a * b) - sum(p * a) * sum(p * b)`. -/
def GET_WEIGHTED_COVARIANCE
    (shares first_list second_list : Tokens → ℝ) : ℝ :=
  ∑ i, shares i * first_list i * second_list i
    - (∑ i, shares i * first_list i) * (∑ i, shares i * second_list i)

/-- **A covariance is at most a quarter of the product of the ranges.** For
shares that are at least zero and add to one, and two lists that stay inside
`[first_lower, first_upper]` and `[second_lower, second_upper]`. -/
theorem covariance_of_two_bounded_lists_is_at_most_a_quarter_of_the_ranges
    {shares first_list second_list : Tokens → ℝ}
    {first_lower first_upper second_lower second_upper : ℝ}
    (shares_nonneg : ∀ i, 0 ≤ shares i)
    (shares_add_to_one : ∑ i, shares i = 1)
    (first_above_lower : ∀ i, first_lower ≤ first_list i)
    (first_below_upper : ∀ i, first_list i ≤ first_upper)
    (second_above_lower : ∀ i, second_lower ≤ second_list i)
    (second_below_upper : ∀ i, second_list i ≤ second_upper) :
    let covariance   := GET_WEIGHTED_COVARIANCE shares first_list second_list
    let first_range  := first_upper - first_lower
    let second_range := second_upper - second_lower
    |covariance| ≤ first_range * second_range / 4 := by
  intro covariance first_range second_range
  set first_average := ∑ i, shares i * first_list i with first_average_def
  set second_average := ∑ i, shares i * second_list i with second_average_def
  set product_average := ∑ i, shares i * first_list i * second_list i
    with product_average_def
  have covariance_is : covariance = product_average - first_average * second_average := rfl
  -- The four crossed products are at least zero on average.
  have expand : ∀ a b c d : ℝ,
      ∑ i, shares i * ((a * first_list i + b) * (c * second_list i + d))
        = a * c * product_average + a * d * first_average
          + b * c * second_average + b * d := by
    intro a b c d
    have : ∑ i, shares i * ((a * first_list i + b) * (c * second_list i + d))
        = a * c * product_average + a * d * first_average
          + b * c * second_average + b * d * ∑ i, shares i := by
      simp only [product_average_def, first_average_def, second_average_def,
        Finset.mul_sum, ← Finset.sum_add_distrib]
      exact Finset.sum_congr rfl fun i _ => by ring
    rw [this, shares_add_to_one, mul_one]
  have low_high :
      0 ≤ ∑ i, shares i
        * ((1 * first_list i + -first_lower) * (-1 * second_list i + second_upper)) :=
    Finset.sum_nonneg fun i _ => mul_nonneg (shares_nonneg i)
      (mul_nonneg (by linarith [first_above_lower i])
        (by linarith [second_below_upper i]))
  have high_low :
      0 ≤ ∑ i, shares i
        * ((-1 * first_list i + first_upper) * (1 * second_list i + -second_lower)) :=
    Finset.sum_nonneg fun i _ => mul_nonneg (shares_nonneg i)
      (mul_nonneg (by linarith [first_below_upper i])
        (by linarith [second_above_lower i]))
  have low_low :
      0 ≤ ∑ i, shares i
        * ((1 * first_list i + -first_lower) * (1 * second_list i + -second_lower)) :=
    Finset.sum_nonneg fun i _ => mul_nonneg (shares_nonneg i)
      (mul_nonneg (by linarith [first_above_lower i])
        (by linarith [second_above_lower i]))
  have high_high :
      0 ≤ ∑ i, shares i
        * ((-1 * first_list i + first_upper) * (-1 * second_list i + second_upper)) :=
    Finset.sum_nonneg fun i _ => mul_nonneg (shares_nonneg i)
      (mul_nonneg (by linarith [first_below_upper i])
        (by linarith [second_below_upper i]))
  rw [expand] at low_high high_low low_low high_high
  -- The averages stay inside the ranges.
  have first_average_above : first_lower ≤ first_average := by
    have : first_lower = ∑ i, shares i * first_lower := by
      rw [← Finset.sum_mul, shares_add_to_one, one_mul]
    rw [this]
    exact Finset.sum_le_sum fun i _ =>
      mul_le_mul_of_nonneg_left (first_above_lower i) (shares_nonneg i)
  have first_average_below : first_average ≤ first_upper := by
    have : first_upper = ∑ i, shares i * first_upper := by
      rw [← Finset.sum_mul, shares_add_to_one, one_mul]
    rw [this]
    exact Finset.sum_le_sum fun i _ =>
      mul_le_mul_of_nonneg_left (first_below_upper i) (shares_nonneg i)
  have second_average_above : second_lower ≤ second_average := by
    have : second_lower = ∑ i, shares i * second_lower := by
      rw [← Finset.sum_mul, shares_add_to_one, one_mul]
    rw [this]
    exact Finset.sum_le_sum fun i _ =>
      mul_le_mul_of_nonneg_left (second_above_lower i) (shares_nonneg i)
  have second_average_below : second_average ≤ second_upper := by
    have : second_upper = ∑ i, shares i * second_upper := by
      rw [← Finset.sum_mul, shares_add_to_one, one_mul]
    rw [this]
    exact Finset.sum_le_sum fun i _ =>
      mul_le_mul_of_nonneg_left (second_below_upper i) (shares_nonneg i)
  rw [covariance_is, abs_le]
  constructor
  · -- From below: minus the covariance is under two crossed products.
    have minus_bound :
        -(product_average - first_average * second_average)
          ≤ (first_upper - first_lower) * (second_upper - second_lower) / 4 :=
      the_smaller_of_two_crossed_products_is_at_most_a_quarter
        (x := first_average - first_lower)
        (y := second_upper - second_average)
        (sub_nonneg.mpr first_average_above)
        (by linarith) (sub_nonneg.mpr second_average_below) (by linarith)
        (by nlinarith) (by nlinarith)
    show -(first_range * second_range / 4) ≤ _
    show -((first_upper - first_lower) * (second_upper - second_lower) / 4) ≤ _
    linarith
  · exact the_smaller_of_two_crossed_products_is_at_most_a_quarter
      (x := first_average - first_lower)
      (y := second_average - second_lower)
      (sub_nonneg.mpr first_average_above)
      (by linarith) (sub_nonneg.mpr second_average_above) (by linarith)
      (by nlinarith) (by nlinarith)

variable [Nonempty Tokens]

/-- **The slope of a head is a covariance.** Let the score of token `i` for
the query `query` be `score_size * keys i * query`. As a function of the
query, the output of the head has slope `score_size` times the covariance of
the keys and the values under the shares of the softmax. -/
theorem slope_of_a_head_is_the_score_size_times_a_covariance
    (keys values : Tokens → ℝ)
    (score_size query : ℝ) :
    let head_output := fun any_query : ℝ =>
      ATTEND (fun i => score_size * keys i * any_query) values
    let shares := APPLY_SOFTMAX fun i => score_size * keys i * query
    let slope  := score_size * GET_WEIGHTED_COVARIANCE shares keys values
    HasDerivAt head_output slope query := by
  intro head_output shares slope
  set total := ∑ j, exp (score_size * keys j * query) with total_def
  have total_pos : 0 < total :=
    Finset.sum_pos (fun j _ => exp_pos _) Finset.univ_nonempty
  -- The head is a ratio of two sums of exponentials.
  have head_is_a_ratio : head_output = fun any_query : ℝ =>
      (∑ i, values i * exp (score_size * keys i * any_query))
        / ∑ j, exp (score_size * keys j * any_query) := by
    funext any_query
    show ATTEND (fun i => score_size * keys i * any_query) values = _
    simp only [ATTEND, APPLY_SOFTMAX, smul_eq_mul, Finset.sum_div]
    exact Finset.sum_congr rfl fun i _ => by ring
  have exp_slope : ∀ i : Tokens,
      HasDerivAt (fun any_query : ℝ => exp (score_size * keys i * any_query))
        (exp (score_size * keys i * query) * (score_size * keys i)) query := by
    intro i
    have inner_slope :
        HasDerivAt (fun any_query : ℝ => score_size * keys i * any_query)
          (score_size * keys i) query := by
      simpa using (hasDerivAt_id query).const_mul (score_size * keys i)
    exact inner_slope.exp
  have top_slope :
      HasDerivAt (fun any_query : ℝ =>
          ∑ i, values i * exp (score_size * keys i * any_query))
        (∑ i, values i
          * (exp (score_size * keys i * query) * (score_size * keys i))) query :=
    HasDerivAt.fun_sum fun i _ => (exp_slope i).const_mul (values i)
  have bottom_slope :
      HasDerivAt (fun any_query : ℝ =>
          ∑ j, exp (score_size * keys j * any_query))
        (∑ j, exp (score_size * keys j * query) * (score_size * keys j)) query :=
    HasDerivAt.fun_sum fun j _ => exp_slope j
  have ratio_slope := top_slope.div bottom_slope total_pos.ne'
  rw [head_is_a_ratio]
  convert ratio_slope using 1
  -- The slope of the ratio is the covariance.
  show score_size * GET_WEIGHTED_COVARIANCE shares keys values = _
  have share_is : ∀ i, shares i = exp (score_size * keys i * query) / total :=
    fun i => rfl
  simp only [GET_WEIGHTED_COVARIANCE, share_is]
  have product_sum :
      ∑ i, exp (score_size * keys i * query) / total * keys i * values i
        = (∑ i, values i * (exp (score_size * keys i * query) * keys i)) / total := by
    rw [Finset.sum_div]
    exact Finset.sum_congr rfl fun i _ => by ring
  have key_sum :
      ∑ i, exp (score_size * keys i * query) / total * keys i
        = (∑ i, exp (score_size * keys i * query) * keys i) / total := by
    rw [Finset.sum_div]
    exact Finset.sum_congr rfl fun i _ => by ring
  have value_sum :
      ∑ i, exp (score_size * keys i * query) / total * values i
        = (∑ i, values i * exp (score_size * keys i * query)) / total := by
    rw [Finset.sum_div]
    exact Finset.sum_congr rfl fun i _ => by ring
  have top_slope_is :
      ∑ i, values i * (exp (score_size * keys i * query) * (score_size * keys i))
        = score_size
          * ∑ i, values i * (exp (score_size * keys i * query) * keys i) := by
    rw [Finset.mul_sum]
    exact Finset.sum_congr rfl fun i _ => by ring
  have bottom_slope_is :
      ∑ j, exp (score_size * keys j * query) * (score_size * keys j)
        = score_size * ∑ j, exp (score_size * keys j * query) * keys j := by
    rw [Finset.mul_sum]
    exact Finset.sum_congr rfl fun i _ => by ring
  rw [product_sum, key_sum, value_sum, top_slope_is, bottom_slope_is, ← total_def]
  have total_ne_zero : total ≠ 0 := total_pos.ne'
  generalize (∑ i, values i * (exp (score_size * keys i * query) * keys i)) = product_total
  generalize (∑ i, exp (score_size * keys i * query) * keys i) = key_total
  generalize (∑ i, values i * exp (score_size * keys i * query)) = value_total
  clear_value total
  field_simp

/-- **How steep a head can be.** With keys inside `[key_lower, key_upper]`
and values inside `[value_lower, value_upper]`, the slope of the head in the
query is at most `|score_size|` times a quarter of the product of the two
ranges. -/
theorem slope_of_a_head_is_at_most_score_size_times_a_quarter_of_the_ranges
    {keys values : Tokens → ℝ}
    {key_lower key_upper value_lower value_upper : ℝ}
    (keys_above_lower : ∀ i, key_lower ≤ keys i)
    (keys_below_upper : ∀ i, keys i ≤ key_upper)
    (values_above_lower : ∀ i, value_lower ≤ values i)
    (values_below_upper : ∀ i, values i ≤ value_upper)
    (score_size query : ℝ) :
    let shares      := APPLY_SOFTMAX fun i => score_size * keys i * query
    let slope       := score_size * GET_WEIGHTED_COVARIANCE shares keys values
    let key_range   := key_upper - key_lower
    let value_range := value_upper - value_lower
    |slope| ≤ |score_size| * (key_range * value_range / 4) := by
  intro shares slope key_range value_range
  have covariance_bound :=
    covariance_of_two_bounded_lists_is_at_most_a_quarter_of_the_ranges
      (shares := shares)
      (fun i => (softmax_share_is_greater_than_zero _ i).le)
      (softmax_shares_add_to_one _)
      keys_above_lower keys_below_upper values_above_lower values_below_upper
  show |score_size * GET_WEIGHTED_COVARIANCE shares keys values| ≤ _
  rw [abs_mul]
  exact mul_le_mul_of_nonneg_left covariance_bound (abs_nonneg _)

end Slope

end SquigglyLine
