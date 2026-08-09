# Simulation Notebook: Bradley-Terry Sigma -- Parameter Recovery

**Model:** `models/bradley_terry_sigma/bradley_terry_sigma.stan`
**Date Created:** 2026-07-30
**Cloned from:** `simulation/bradley_terry_beta_tau_flex_sd_recovery/`

## 0. Why this clone exists

`bradley_terry_beta_tau_flex_sd` carried both a per-subject `beta` and a utility scale, and only
the product of the two entered the likelihood. That product is unchanged under any rescaling of
its factors, so the pair was not separately identified; flex_sd worked around it by pinning the
scale to a single sample-level scalar `sigma_u` and fixing the beta population location at 1. The
cost was that no per-subject utility scale could be estimated at all.

`bradley_terry_sigma` removes `beta` entirely and gives each subject their own freely-estimated
spread `sigma_u[i]`. Nothing multiplies it, so it is the single per-subject discriminability /
consistency parameter and should have a clean identified posterior. This simulation asks whether
that is true in practice.

## 1. Hypotheses

1. **Parameter recovery.** Can the model recover per-subject utilities (u), per-subject utility
   spread (`sigma_u[i]`), and the per-subject no-choice burden threshold (`tau[i]`) from simulated
   3-way (A / B / None) choice data?
2. **sigma_u / tau identifiability.** `sigma_u[i]` and `tau[i]` are coupled by design: `tau` sits
   on a fixed scale while `sigma_u` scales only the utilities, so a subject with compressed
   utilities is mechanically more likely to skip. Do the two nonetheless recover independently,
   both across subjects and within a single subject's joint posterior?

## 2. Design

* N_subjects = 100, N_options = 15, N_trials per subject = 200 (20,000 trials total).
* `true_sigma_u <- rlnorm(100, meanlog = 0, sdlog = 0.6)`, matching the model's own
  `lognormal(mu_log_sigma_u, sigma_log_sigma_u)` prior form. This puts most per-subject spreads
  between roughly 0.3 and 3, so the sample spans near-flat to widely separated symptom profiles
  (see the `ASSUMED` note in `simulated_data.R` for the choice of these two values).
* `true_u[s, ]` is centred standard-normal draws multiplied by `true_sigma_u[s]` -- the same
  construction as the Stan model's transformed parameters block, so the truth lies inside the
  model's support.
* `true_tau <- rnorm(100, 0, 1)`.
* There is no `beta` in the truth, in `sim.block()`'s signature, or in the Stan model. The softmax
  weights are `exp(u1)`, `exp(u2)`, `exp(tau)`, all on the raw utility scale.
* No `set.seed()` used anywhere (lab convention) -- each run draws fresh truth.
* Data simulated via `sim.block()` per subject, choice factor (A/B/None) recoded to integer 1/2/3
  for Stan's `categorical_logit`.
* Fit via cmdstanr: 4 chains, parallel_chains = 4, iter_warmup = 1000, iter_sampling = 1000.
* Recovery uses posterior **medians**, not means, since `sigma_u`'s posterior is right-skewed.

## 3. Outputs

* Recovery scatter plots in `output/`: `u_recovery`, `sigma_u_recovery`, `tau_recovery` -- true (x)
  vs posterior-median recovered (y), with `coord_equal`, shared limits, four axis breaks, dashed
  1:1 line, lm trend line, and `[Pearson r = ...]` annotated. PDF + PNG at 10x8in, 300 DPI. Unlike
  the flex_sd study, `sigma_u_recovery` is a real per-subject scatter rather than a single scalar
  interval, because `sigma_u` is now a vector. There is no `beta_recovery` plot.
* `sigma_u_tau_identifiability` (two panels): panel A plots each subject's `sigma_u` recovery error
  against their `tau` recovery error -- a strong relationship would mean the estimator trades one
  against the other; panel B plots the joint posterior draws of `sigma_u[i]` and `tau[i]` for a
  representative subject (the one whose true `sigma_u` is closest to the sample median) -- a tight
  ridge would mean the two are not separately identified within a person even if across-subject
  errors look clean.
* Artifacts: simulated dataset, true-parameter list, cmdstanr fit object, and true-vs-recovered
  data frames for u / sigma_u / tau, all as `.rds`. The `sigma_u` and `tau` frames carry 5%/95%
  quantile columns alongside the median.

## 4. Findings / Summary

* (Leave this section blank until the simulation is completely run and evaluated.)
