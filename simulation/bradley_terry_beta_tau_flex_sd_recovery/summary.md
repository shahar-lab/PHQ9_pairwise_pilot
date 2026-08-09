# Simulation Notebook: Bradley-Terry Beta Tau Flex-SD -- Parameter Recovery

**Model:** `models/bradley_terry_beta_tau_flex_sd/bradley_terry_beta_tau_flex_sd.stan`
**Date Created:** 2026-07-28

## 1. Hypotheses

Two questions, not one.

1. **Parameter recovery.** Can the flex-SD parameterization recover per-subject utilities
   (u), choice sensitivity (beta), the no-choice burden threshold (tau), and the single
   sample-level utility scale (sigma_u) from simulated 3-way (A / B / None) choice data?
2. **Artifact removal.** Is recovered beta no longer confounded with per-subject utility
   spread? In the predecessor model (`bradley_terry_beta_tau`) each subject's utilities were
   hard-standardised to mean 0 / sd 1, which turned beta into a noise-relative-to-own-spread
   ratio rather than an absolute discriminability, and produced a spurious beta-vs-severity
   correlation in the empirical data (r = -0.70 vs Likert sumscore, r = -0.85 vs Likert SD).
   Freeing the scale should move that severity relationship out of beta and into the utility
   spread, where it belongs.

## 2. Design

* N_subjects = 20, N_options = 15, N_trials per subject = 200 (4000 trials total).
* True utility spread varies widely by design: `subject_spread <- seq(0.3, 2.5, length.out = 20)`,
  and `true_u[s, ]` is centred standard-normal draws multiplied by `subject_spread[s]`. Some
  subjects therefore have near-flat symptom profiles and others widely separated ones - exactly
  the between-subject variation the predecessor model destroyed.
* `true_beta` is drawn independently of `subject_spread`: `rlnorm(20, meanlog = 0, sdlog = 0.5)`.
  That independence is what makes the artifact check diagnostic - any recovered beta-vs-spread
  correlation must come from the estimator, not from the truth.
* `true_tau <- rnorm(20, 0, 1)`.
* `true_sigma_u <- mean(subject_spread)`. The model estimates a single shared sigma_u while the
  truth varies per subject, so sigma_u can only recover the average scale. This is deliberate:
  a free per-subject scale multiplied by a free per-subject beta is the same product, so the
  posterior would be a non-identified ridge.
* `mu_log_beta` is fixed at 0 in the Stan model rather than estimated, pinning the population
  median beta at 1. This breaks the residual global trade-off between the scalar sigma_u and
  the beta population location; subject-level beta then expresses relative discriminability
  around that fixed reference.
* beta scales the "None" weight as well (`log_weights[3] = beta[s] * tau[s]`), so skipped
  trials inform beta instead of letting high-skip subjects estimate it from a self-selected
  subset of easy trials.
* No `set.seed()` used anywhere (lab convention) - each run draws fresh truth.
* Data simulated via `sim.block()` per subject, choice factor (A/B/None) recoded to integer
  1/2/3 for Stan's `categorical_logit`.
* Fit via cmdstanr: 4 chains, parallel_chains = 4, iter_warmup = 1000, iter_sampling = 1000.

## 3. Outputs

* Recovery scatter plots in `output/`: `u_recovery`, `beta_recovery`, `tau_recovery` - true (x)
  vs posterior-mean recovered (y), with `coord_equal`, shared limits, four axis breaks, dashed
  1:1 line, lm trend line, and `[Pearson r = ...]` annotated. PDF + PNG at 10x8in, 300 DPI.
* `sigma_u_recovery` is a single scalar, so it is drawn as the posterior mean with its 90%
  credible interval against the true value as a dashed horizontal reference line, with both
  values stated in the subtitle.
* Artifact-diagnostic table: `artifacts/artifact_check.rds` and `output/artifact_check.csv`
  carry, per subject, the true utility spread (`sd(true_u[s, ])`), the recovered spread (`sd`
  of the posterior-mean `u_matrix[s, ]`), `true_beta`, and `recovered_beta`.
  `recover_compare.R` prints `cor(recovered_beta, true_spread)` alongside
  `cor(true_beta, true_spread)` - the first should sit near the second (i.e. near zero) if the
  confound is gone.
* Artifacts: simulated dataset, true-parameter list, cmdstanr fit object, and true-vs-recovered
  data frames for u / beta / tau / sigma_u, all as `.rds`.

## 4. Findings / Summary

* (Leave this section blank until the simulation is completely run and evaluated.)
