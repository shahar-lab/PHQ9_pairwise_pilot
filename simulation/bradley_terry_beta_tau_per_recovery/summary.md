# Simulation Notebook: Bradley-Terry Beta Tau Perseveration -- Parameter Recovery

**Model:** `models/bradley_terry_beta_tau_per/bradley_terry_beta_tau_per.stan`
**Date Created:** 2026-08-04

## 1. Hypotheses
Full parameter-recovery check for the Bradley-Terry Beta Tau Perseveration model: can the
hierarchical Stan model recover per-subject utilities (u), choice sensitivity (beta), the
no-choice burden threshold (tau), the per-outcome perseveration decay (key_decay), and the
perseveration bump (rho) from simulated 3-way (A / B / None) choice data with trial-to-trial
choice history dependence?

## 2. Design
* N_subjects = 20, N_options = 15, N_trials per subject = 200 (4000 trials total).
* Ground-truth group-level hyperparameters (fixed, not randomly drawn):
  `mu_log_beta = 0.5`, `sigma_log_beta = 1`, `mu_tau = 0`, `sigma_tau = 1`,
  `mu_logit_key_decay = 1`, `sigma_key_decay = 0.5`, `mu_rho = 0`, `sigma_rho = 1`.
* Per-subject true utilities: `rnorm(N_options)` standardized per subject to mean 0 / sd 1.
* Per-subject true beta: `rlnorm(N_subjects, meanlog = mu_log_beta, sdlog = sigma_log_beta)`.
* Per-subject true tau: `rnorm(N_subjects, mean = mu_tau, sd = sigma_tau)`.
* Per-subject true key_decay: `plogis(rnorm(N_subjects, mean = mu_logit_key_decay, sd = sigma_key_decay))`
  (ASSUMED[no scale given] -- see `code/simulated_data.R`).
* Per-subject true rho: `rnorm(N_subjects, mean = mu_rho, sd = sigma_rho)`
  (ASSUMED[no scale given] -- see `code/simulated_data.R`).
* No `set.seed()` used anywhere (explicit user instruction) -- each run draws fresh truth.
* Data simulated via `sim.block()` per subject, passing `key_decay` and `rho` alongside the
  base model's arguments; choice factor (A/B/None) recoded to integer 1/2/3 for Stan's
  `categorical_logit`.
* Fit via cmdstanr: 4 chains, parallel_chains = 4, iter_warmup = 1000, iter_sampling = 1000.

## 3. Findings / Summary
* (Leave this section blank until the model is completely fitted and evaluated).
* Recovery scatter plots to be produced at `output/u_recovery.pdf`/`.png`,
  `output/beta_recovery.pdf`/`.png`, `output/tau_recovery.pdf`/`.png`,
  `output/key_decay_recovery.pdf`/`.png`, `output/rho_recovery.pdf`/`.png`
  (per shaharlab plot-scatter spec: coord_equal, shared limits, 4 axis breaks, lm trend +
  identity line, Pearson r annotated).
