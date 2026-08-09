# Analysis Notebook: Bradley-Terry Beta-Tau Flex-SD Model (Pairwise PHQ Pilot, Two-Wave Test-Retest)

**Model:** `models/bradley_terry_beta_tau_flex_sd/bradley_terry_beta_tau_flex_sd.stan`
**Date Created:** 2026-07-28
**Cloned from:** `analysis/beta_tau_pairwise/`

## 0. Why this clone exists

`analysis/beta_tau_pairwise` fits `bradley_terry_beta_tau`, which hard-standardises every
subject's utilities to mean 0 / sd 1. That made subject-level beta non-comparable across
people - beta became noise relative to that subject's own utility spread rather than absolute
discriminability - and produced a spurious beta-vs-severity correlation (r = -0.70 vs Likert
sumscore, r = -0.85 vs Likert SD). Subjects with sparse/binary symptom profiles had their small
utility gaps inflated to unit SD and so showed high beta, while high-severity subjects with
genuinely many close-together items showed low beta.

This clone fits the flex-SD variant instead, which centres utilities per subject but applies a
single sample-level scale `sigma_u` shared by all subjects, and puts beta on the "None" weight
so skipped trials inform beta.

## 1. Changes from the source pipeline

* `model_path` points at `models/bradley_terry_beta_tau_flex_sd/bradley_terry_beta_tau_flex_sd.stan`;
  `code_dir`/`artifacts_dir`/`output_dir` re-pointed to `analysis/beta_tau_pairwise_flex_sd/`.
  `artifacts/` and `output/` start empty - no fits or figures carried over from the source.
* `mu_log_beta` no longer exists as a parameter (fixed at 0, population median beta = 1), so it
  is dropped from `fit_model.R`'s summary call, from `plot_diagnostics.R`'s monitored set, and
  from `summarise_posterior.R`. `sigma_u` takes its place in all three.
* `summarise_posterior.R` adds a per-subject utility spread (`u_spread`), computed within each
  posterior draw as `sd(u_matrix[s, ])` and summarised as median + 90% interval. This quantity
  did not exist in the source model, where it was pinned to 1 by construction. Written to
  `artifacts/u_spread_summary_wave{1,2}.csv`.
* `prep_burden_threshold.R`: because beta now multiplies the None weight, an item beats "None"
  iff `beta*u > beta*tau`, i.e. iff `u > tau`. The ladder threshold is therefore `tau` itself,
  not `tau/beta`. The permissive/balanced/selective cutoffs are rescaled to the subject's own
  utility spread (see the `ASSUMED` note in that file), since utilities are no longer unit-scale.
* `prep_consistency.R`: the 3-way softmax's None log-weight is `beta * tau`, matching the new
  likelihood.
* `plot_beta_tau_vs_likert.R` gains two panels (E, F): utility spread vs Likert sumscore and
  utility spread vs Likert SD. These are the direct test of whether the severity relationship
  has moved out of beta and into the utility spread. Figure height raised to 12in for six panels.
* Data prep, clinical report, ladder/tier logic, header text, and the utility and beta/tau
  test-retest scatters are unchanged from the source.

## 2. Data & Stan Structure

* Reads `data/processed/pairwise_processed.csv` and `data/processed/likert_processed.csv` via
  `data_path` (no data copied locally), split into wave 1 and wave 2 rows and modeled
  independently per wave.
* `choice` coding for Stan's `categorical_logit`: 1 = A (`chosen_side == "left"`),
  2 = B (`chosen_side == "right"`), 3 = None (`chosen_side == "skip"`). Skipped trials are kept,
  not dropped.
* `subject` and `item` indices are built once from the shared participant / 15-item set and
  reused identically in both waves' `stan_data`; `subject_lookup.csv` and `item_lookup.csv` are
  written once. Likert item 16 is an attention check, excluded from the severity total.
* Sampling: cmdstanr, 4 chains, 1000 warmup / 1000 sampling, run independently per wave. Fits to
  `artifacts/beta_tau_fit_wave{1,2}.rds`; `fit$diagnostic_summary()` to
  `artifacts/diagnostic_summary_wave{1,2}.rds`; diagnostics PDF (ess/rhat table, trankplot, pairs
  plot over `sigma_log_beta`, `mu_tau`, `sigma_tau`, `sigma_u`) to `output/diagnostic_wave{1,2}.pdf`.

## 3. Findings / Summary

* (Leave this section blank until the model is completely fitted and evaluated.)
