#### PREP CHOICE CONSISTENCY (PER WAVE) ####
# two distinct metrics, both per subject:
# (1) ordering_consistency - 2-way {beta*u_A, beta*u_B} softmax restricted to
#     non-skip trials only, so it isolates how reliably the subject orders
#     symptoms from how often they decline to choose. chance = 0.50.
# (2) model_fit - 3-way softmax {beta*u_A, beta*u_B, tau} over ALL trials
#     (including skips), i.e. overall posterior-predictive fit of the model
#     to this subject's full response pattern, not an ordering measure.
# Formula unchanged from beta_tau_pairwise - the perseveration term changes how
# u/beta/tau were estimated (trial-history dependence), not this definition.
# Neither metric includes key_contrib: both describe the utility/threshold
# ordering itself, independent of the perseveration process layered on top.

prep_consistency <- function(fit, df_wave, wave_label) {
  u_mat    <- fit$draws("u_matrix", format = "draws_matrix")
  beta_mat <- fit$draws("beta", format = "draws_matrix")
  tau_mat  <- fit$draws("tau", format = "draws_matrix")

  df_cons <- map_dfr(df_subject_lookup$subject, function(s) {
    trials <- df_wave |> filter(subject == s)

    u_A    <- u_mat[, sprintf("u_matrix[%d,%d]", s, trials$left_item)]
    u_B    <- u_mat[, sprintf("u_matrix[%d,%d]", s, trials$right_item)]
    beta_s <- as.numeric(beta_mat[, sprintf("beta[%d]", s)])
    tau_s  <- as.numeric(tau_mat[, sprintf("tau[%d]", s)])

    log_w_A    <- beta_s * u_A
    log_w_B    <- beta_s * u_B
    log_w_none <- matrix(tau_s, nrow = nrow(u_A), ncol = ncol(u_A))

    # 3-way model fit (all trials, including skips)
    denom_3way <- exp(log_w_A) + exp(log_w_B) + exp(log_w_none)
    p_A_3way    <- exp(log_w_A) / denom_3way
    p_B_3way    <- exp(log_w_B) / denom_3way
    p_none_3way <- exp(log_w_none) / denom_3way

    p_chosen_3way <- matrix(NA_real_, nrow = nrow(u_A), ncol = ncol(u_A))
    for (k in seq_len(ncol(u_A))) {
      p_chosen_3way[, k] <- switch(as.character(trials$choice[k]),
                                   "1" = p_A_3way[, k],
                                   "2" = p_B_3way[, k],
                                   "3" = p_none_3way[, k])
    }
    model_fit_draws <- rowMeans(p_chosen_3way)

    # 2-way ordering-only fit (non-skip trials only, tau/None dropped entirely)
    non_skip <- trials$choice != 3
    if (sum(non_skip) == 0) {
      ordering_draws <- NA_real_
    } else {
      denom_2way <- exp(log_w_A[, non_skip, drop = FALSE]) + exp(log_w_B[, non_skip, drop = FALSE])
      p_A_2way   <- exp(log_w_A[, non_skip, drop = FALSE]) / denom_2way
      p_B_2way   <- exp(log_w_B[, non_skip, drop = FALSE]) / denom_2way

      choice_non_skip <- trials$choice[non_skip]
      p_chosen_2way <- matrix(NA_real_, nrow = nrow(u_A), ncol = sum(non_skip))
      for (k in seq_len(sum(non_skip))) {
        p_chosen_2way[, k] <- if (choice_non_skip[k] == 1) p_A_2way[, k] else p_B_2way[, k]
      }
      ordering_draws <- rowMeans(p_chosen_2way)
    }

    tibble(subject             = s,
           model_fit           = median(model_fit_draws),
           model_fit_lo        = quantile(model_fit_draws, 0.05),
           model_fit_hi        = quantile(model_fit_draws, 0.95),
           ordering_consistency = if (all(is.na(ordering_draws))) NA_real_ else median(ordering_draws),
           ordering_cons_lo     = if (all(is.na(ordering_draws))) NA_real_ else quantile(ordering_draws, 0.05),
           ordering_cons_hi     = if (all(is.na(ordering_draws))) NA_real_ else quantile(ordering_draws, 0.95),
           n_non_skip           = sum(non_skip))
  }) |>
    left_join(df_subject_lookup, by = "subject") |>
    mutate(verdict = case_when(
      n_non_skip == 0             ~ "no ordering choices made - skipped every pair",
      ordering_consistency < 0.60  ~ "low - choices near random; rely on severity score and interview",
      ordering_consistency <= 0.80 ~ "moderate - broad tiers informative, exact positions less so",
      TRUE                         ~ "high - ordering can be discussed with confidence"))
  # ASSUMED[no wording given]: model_fit has no verdict text of its own since
  # it is a diagnostic of overall model fit (including skip behaviour), not a
  # clinician-facing ordering-reliability judgement.

  write_csv(df_cons, file.path(artifacts_dir, paste0("consistency_summary_", wave_label, ".csv")))
  df_cons
}

consistency_wave1 <- prep_consistency(fit_wave1, df_pairwise_wave1, "wave1")
consistency_wave2 <- prep_consistency(fit_wave2, df_pairwise_wave2, "wave2")
