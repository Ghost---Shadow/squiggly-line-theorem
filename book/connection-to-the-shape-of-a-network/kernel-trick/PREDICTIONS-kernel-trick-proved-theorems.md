# Predictions for the theorem proved after the first run

Written before the run of the section "C12" of `kernel_trick.ipynb`. Not edited after it.
Theorem: `ridge_on_features_equals_ridge_on_the_kernel` in `PushThrough.lean`,
(AᵀA + λ)⁻¹ Aᵀ = Aᵀ (AAᵀ + λ)⁻¹ when both inverses exist. float64, CPU, one seed.

| # | What is computed | Pass if | Control, which must fail |
|---|---|---|---|
| C12 | random feature tables of shapes (examples × features) 10×200, 30×30, 80×15; penalties 1e-3, 1e-2, 0.1, 1, 10; 20 tables each; largest entry of the difference of the two sides over the largest entry of the feature side | below 1e-8 in every case | the kernel side with penalty 2λ: the same ratio is above 1e-3 in every case |
