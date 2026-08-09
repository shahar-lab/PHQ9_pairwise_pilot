# Analysis Notebook: Bradley-Terry Sigma Model (Pairwise PHQ Pilot, Two-Wave Test-Retest)

**Model:** `models/bradley_terry_sigma/bradley_terry_sigma.stan`
**Date Created:** 2026-07-30
**Cloned from:** `analysis/beta_tau_pairwise_flex_sd/`

## 0. Why this clone exists

In `bradley_terry_beta_tau_flex_sd`, `beta[i]` and the utility spread both scaled the same product
and were not separately identified, so flex_sd had to pin the utility scale to a single
sample-level scalar and fix the beta population location at 1. `bradley_terry_sigma` removes
`beta` entirely: each subject's utilities are centred standard-normal draws times their own
freely-estimated `sigma_u[i]`. Nothing multiplies `sigma_u[i]`, so it is the single per-subject
discriminability / consistency parameter and it has a clean identified posterior with usable
credible intervals that can go straight into the clinical report.

## 1. Changes from the source pipeline

* `model_path` points at `models/bradley_terry_sigma/bradley_terry_sigma.stan`;
  `code_dir`/`artifacts_dir`/`output_dir` re-pointed to `analysis/bradley_terry_sigma_pairwise/`.
  `artifacts/` and `output/` start empty -- no fits or figures carried over from the source.
* `beta`, `sigma_log_beta`, and `pop_beta_reference` are gone everywhere. `mu_log_sigma_u` and
  `sigma_log_sigma_u` replace them in `fit_model.R`'s summary call and `plot_diagnostics.R`'s
  monitored set.
* `summarise_posterior.R` extracts `u_matrix`, `sigma_u`, `tau`, `mu_log_sigma_u`,
  `sigma_log_sigma_u`, `mu_tau`, `sigma_tau`, and returns per-subject `sigma_u` median with 5%/95%
  quantiles. Written to `artifacts/sigma_u_summary_wave{1,2}.csv`. The flex_sd version's
  reconstructed `u_spread` (sd of `u_matrix` within each draw) is no longer needed, since
  `sigma_u[i]` is that quantity as a directly estimated parameter.
* **`prep_consistency.R` is deleted.** `sigma_u[i]` IS the consistency measure, and its posterior
  median + 90% CI goes straight into the clinical report's consistency row, read off
  `summarise_posterior.R`. The sample-relative verdict bands (tertiles of the pooled two-wave
  `sigma_u` medians) live in `prep_clinical_report.R`.
* **Interpretive asymmetry, encoded deliberately in the verdict wording and panel D.** HIGH
  `sigma_u` is strong positive evidence the person was attending, responding consistently, and
  differentiating between symptoms. LOW `sigma_u` is AMBIGUOUS: it cannot distinguish someone who
  genuinely experiences their symptoms as similarly burdensome from someone who was not attending.
  The low-band verdict text therefore says the measure cannot separate those two readings, and
  never asserts inattention.
* `prep_burden_threshold.R`: with no beta at all, an item beats "None" iff `u > tau` directly, so
  the ladder threshold is `tau`. `tau` is on the raw utility scale and reads as "how bad a symptom
  must be to beat opting out". The permissive/balanced/selective cutoffs stay at +/-0.5 of the
  person's own spread, which is now the estimated `sigma_u` rather than a derived sd.
* `build_wave_column.R` panel D is rebuilt: the source's ordering-consistency bar was a
  probability with a 50% chance anchor, but `sigma_u` is on the raw utility scale, so the panel now
  spans the sample's pooled `sigma_u` range with the verdict tertile cuts drawn as dotted
  reference marks, labelled "less / more differentiation".
* `plot_beta_tau_scatter.R` -> `plot_sigma_u_scatter.R` (wave-1 vs wave-2 test-retest of per-subject
  `sigma_u`, plus the `tau` test-retest panel retained from the source).
* `plot_beta_tau_vs_likert.R` -> `plot_sigma_u_vs_likert.R`. The source had six panels (beta, tau,
  and a separately reconstructed utility spread, each against Likert sum and SD); since `sigma_u`
  IS the utility spread and beta is gone, the beta and spread pairs collapse into one and the
  figure is four panels at the standard 10x8in.
* `prep_data.R`, `prep_header.R`, `build_wave_panels.R`, `plot_clinical_report.R`, and
  `plot_utility_scatter.R` are ports; only parameter names in printed/subtitle text changed.

## 2. Data & Stan Structure

* Reads `data/processed/pairwise_processed.csv` and `data/processed/likert_processed.csv` via
  `data_path` (no data copied locally), split into wave 1 and wave 2 rows and modeled independently
  per wave (`fit_wave1`, `fit_wave2`).
* `choice` coding for Stan's `categorical_logit`: 1 = A (`chosen_side == "left"`),
  2 = B (`chosen_side == "right"`), 3 = None (`chosen_side == "skip"`). Skipped trials are kept,
  not dropped.
* `subject` and `item` indices are built once from the shared participant / 15-item set and reused
  identically in both waves' `stan_data`; `subject_lookup.csv` and `item_lookup.csv` are written
  once. Likert item 16 is an attention check, excluded from the severity total.
* Sampling: cmdstanr, 4 chains, 1000 warmup / 1000 sampling, run independently per wave. Fits to
  `artifacts/sigma_fit_wave{1,2}.rds`; `fit$diagnostic_summary()` to
  `artifacts/diagnostic_summary_wave{1,2}.rds`; diagnostics PDF (ess/rhat table, trankplot, pairs
  plot over `mu_log_sigma_u`, `sigma_log_sigma_u`, `mu_tau`, `sigma_tau`) to
  `output/diagnostic_wave{1,2}.pdf`.

## 3. Findings / Summary

* (Leave this section blank until the model is completely fitted and evaluated.)
