#### PREP BURDEN THRESHOLD (PER WAVE) ####
# In the flex_sd likelihood beta multiplies the None weight too, so an item beats
# "None" iff beta*u > beta*tau, i.e. iff u > tau. The threshold on the utility
# ladder is therefore tau itself, not tau/beta as in bradley_terry_beta_tau.
# n_above is still counted per posterior draw (not from medians) so it inherits
# the joint tau/u uncertainty.

prep_burden_threshold <- function(fit, post, df_wave, wave_label) {
  u_mat    <- fit$draws("u_matrix", format = "draws_matrix")
  tau_mat  <- fit$draws("tau", format = "draws_matrix")
  n_items  <- nrow(df_item_lookup)

  df_skips <- df_wave |>
    group_by(subject) |>
    summarise(n_trials = n(), n_skips = sum(choice == 3), .groups = "drop") |>
    mutate(never_skipped = n_skips == 0)

  # the subject's own utility spread, needed to scale the verdict cutoffs now that
  # utilities are no longer standardised to sd = 1. summarise_posterior.R already
  # derives this per draw from the same u_matrix draws, so reuse it rather than
  # recomputing: post$u_spread$u_spread_median is median(sd(u)) over draws.
  df_u_spread <- post$u_spread |> select(subject, u_spread = u_spread_median)

  df_thr <- map_dfr(df_subject_lookup$subject, function(s) {
    u_s   <- u_mat[, sprintf("u_matrix[%d,%d]", s, seq_len(n_items))]
    tau_s <- as.numeric(tau_mat[, sprintf("tau[%d]", s)])

    thr_draws     <- tau_s
    n_above_draws <- rowSums(u_s > thr_draws)

    tibble(subject    = s,
           thr        = median(thr_draws),
           thr_lo     = quantile(thr_draws, 0.05),
           # one-sided upper bound on thr when never_skipped (see mutate below);
           # otherwise the 0.95 quantile endpoint of the symmetric 90% interval
           thr_hi     = quantile(thr_draws, 0.95),
           n_above    = quantile(n_above_draws, 0.50, type = 1),
           n_above_lo = quantile(n_above_draws, 0.05, type = 1),
           n_above_hi = quantile(n_above_draws, 0.95, type = 1))
  }) |>
    left_join(df_u_spread, by = "subject") |>
    left_join(df_subject_lookup, by = "subject") |>
    left_join(df_skips, by = "subject") |>
    # thr_hi is kept as-is for never_skipped rows, reframed as a one-sided
    # upper bound ("threshold is at or below this value") rather than a CI
    # endpoint, since tau is otherwise unidentified for these subjects
    mutate(thr     = if_else(never_skipped, NA_real_, thr),
           thr_lo  = if_else(never_skipped, NA_real_, thr_lo),
           # ASSUMED[no rescaled cutoffs given for the permissive/balanced/selective
           # verdict]: the source used fixed +/-0.5 cutoffs, which were half a
           # standard deviation only because utilities were hard-standardised to
           # sd = 1. Utilities now carry a real scale, so the same "half the
           # person's own symptom spread" meaning is preserved by expressing the
           # cutoffs as +/-0.5 * u_spread rather than +/-0.5 raw.
           verdict = case_when(
             never_skipped        ~ "never declined a pair - one-sided upper bound only",
             thr < -0.5 * u_spread ~ "permissive",
             thr <=  0.5 * u_spread ~ "balanced",
             TRUE                  ~ "selective"))

  write_csv(df_thr, file.path(artifacts_dir, paste0("burden_threshold_summary_", wave_label, ".csv")))
  df_thr
}

burden_wave1 <- prep_burden_threshold(fit_wave1, post_wave1, df_pairwise_wave1, "wave1")
burden_wave2 <- prep_burden_threshold(fit_wave2, post_wave2, df_pairwise_wave2, "wave2")
