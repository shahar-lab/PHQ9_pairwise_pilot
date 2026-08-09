# Analysis Notebook: Bradley-Terry Beta-Tau-Per Model (Pairwise PHQ Pilot, Two-Wave Test-Retest)

**Model:** `models/bradley_terry_beta_tau_per/bradley_terry_beta_tau_per.stan` (extends `bradley_terry_beta_tau` with a per-outcome perseveration process: a `key_value` running weight on A/B/None that decays every trial by subject-level `key_decay` and bumps up by subject-level `rho` on the chosen slot)
**Date Updated:** 2026-08-05

## 0. Design note: what this analysis adds relative to `analysis/beta_tau_pairwise`

This analysis is the same two-wave, real pairwise PHQ pilot data (`data/processed/pairwise_processed.csv`, `data/processed/likert_processed.csv`), fit independently per wave, with the same subject/item indexing, burden-threshold (`u* = tau/beta`), and choice-consistency logic as `analysis/beta_tau_pairwise`. What is new:

* **Perseveration estimation.** Two additional subject-level parameters, `rho` (increment to the chosen option's running weight) and `key_decay` (per-trial decay of that running weight, constrained to (0, 1) via a logit-scale hyperprior), are estimated per wave alongside `beta` and `tau`. Both are summarised the same way as `beta`/`tau` (median + 90% CI per subject, plus each parameter's population median from its group-level hyperparameter: `plogis(mu_logit_key_decay)` for `key_decay`, `mu_rho` directly for `rho`).
* **Header-line additions to panel B.** Rather than a standalone header panel (already removed in `beta_tau_pairwise`, per its own `build_wave_panels.R`), the per-subject `rho`/`key_decay` median + 90% CI are appended as a second caption line under panel B's existing "positions are relative to this person's own symptoms" caption, computed once in `prep_header.R` and threaded into `build_panel_b()` / `build_wave_column()` / `plot_clinical_report.R`.
* **Test-retest parameter scatter.** A new multi-page figure (`test_retest_param_scatter.pdf`), extending `beta_tau_pairwise`'s `plot_beta_tau_scatter.R` pattern to all subject-level parameters this model adds: `beta`, `tau`, `rho`, `key_decay`, and each of the 15 `u_matrix` items (per-item median utility), pooled one point per participant per panel, Time 1 vs Time 2. 19 panels total, assembled 6 per page (3x2 grid) via `patchwork::wrap_plots()` and a `pdf(); for(...) print(...); dev.off()` multi-page device, PDF-only (no PNG equivalent for a multi-page composite).
* `beta_tau_pairwise`'s `prep_test_retest_r.R` / `plot_test_retest_utility_likert.R` (Likert vs. utility test-retest r) are not part of this folder - different measure, not requested for this analysis.

## 1. Hypotheses

* Extends `analysis/beta_tau_pairwise`'s Bradley-Terry model (subject-level utility, choice sensitivity `beta`, no-choice/burden threshold `tau`) with a trial-history-dependent perseveration term, testing whether recently-chosen options (A, B, or None) carry an additional short-lived weight beyond their standing utility/threshold.
* `beta`, `tau`, and the item utilities should behave consistently with the base model once perseveration is accounted for; `rho` and `key_decay` should separate subjects who show stickier/more autocorrelated choice sequences from those who do not.
* Test-retest: `beta`, `tau`, `rho`, `key_decay`, and per-item utilities should each show some degree of within-person stability across the two waves, examined here via a scatter plot per parameter rather than a formal reliability statistic.

## 2. Data & Stan Structure

* Reads `data/processed/pairwise_processed.csv` and `data/processed/likert_processed.csv` (no data copied locally), split into wave 1 and wave 2 rows and modeled independently per wave - unchanged from `beta_tau_pairwise`.
* `choice` coding for Stan's `categorical_logit`: 1 = A (`chosen_side == "left"`), 2 = B (`chosen_side == "right"`), 3 = None (`chosen_side == "skip"`) - unchanged.
* `subject` (1..9) and `item` (1..15) indices are shared across both waves, built once from the shared participant/item set; `subject_lookup.csv` and `item_lookup.csv` written once to `artifacts/` - unchanged.
* New to this model: `first_trial_in_block`, a per-trial flag (1 on each subject's first trial in the wave, 0 otherwise) computed in `prep_data.R` - lets the `.stan` file's `key_value` running reconstruction reset at each subject's block boundary with a single flat loop over all trials.
* Sampling: cmdstanr, 4 chains, 1000 warmup / 1000 sampling, run independently per wave; fits saved to `artifacts/beta_tau_per_fit_wave1.rds` / `_wave2.rds`; `fit$diagnostic_summary()` saved to `artifacts/diagnostic_summary_wave1.rds` / `_wave2.rds`; a diagnostics PDF (ess/rhat summary table, trankplot, pairs plot over the four hyperparameter pairs) saved per wave to `output/diagnostic_wave1.pdf` / `_wave2.pdf`.

## 3. Figures (output/)

* `diagnostic_wave1.pdf` / `diagnostic_wave2.pdf` - MCMC diagnostics per wave (summary table, rank-overlay trace plot, pairs plot over `mu_log_beta`/`sigma_log_beta`/`mu_tau`/`sigma_tau`/`mu_logit_key_decay`/`sigma_key_decay`/`mu_rho`/`sigma_rho`).
* `clinical_report.pdf` (+ per-participant PNGs) - one page per participant, left half = Time 1 panels, right half = Time 2 panels, combined with patchwork: (B) burden ladder with the threshold line and the new rho/key_decay caption line; (C) overall-depression thermometer; (D) consistency gauge. Structure otherwise unchanged from `beta_tau_pairwise`'s clinical report.
* `test_retest_param_scatter.pdf` - new to this analysis; multi-page, 3x2-grid Time 1 vs Time 2 scatter covering `beta`, `tau`, `rho`, `key_decay`, and each of the 15 per-item median utilities, one point per participant per panel.

## 4. Findings / Summary

*(Leave this section blank until the model is completely fitted and evaluated - no sampling diagnostics or posterior estimates have been produced yet for this model.)*
