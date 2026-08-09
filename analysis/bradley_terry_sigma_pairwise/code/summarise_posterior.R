#### SUMMARISE POSTERIOR (PER WAVE) ####
# sigma_u[i] is now a directly estimated per-subject parameter, so the utility
# spread no longer has to be reconstructed as sd(u_matrix[s, ]) within each draw:
# its own posterior median and 90% interval are read straight off the fit, and
# they are what the clinical report uses as the consistency measure.

summarise_sigma_posterior <- function(fit) {
  u_draws <- fit$draws("u_matrix") |>
    as_draws_df() |>
    pivot_longer(starts_with("u_matrix"), names_to = "variable", values_to = "u") |>
    mutate(idx     = str_match(variable, "u_matrix\\[(\\d+),(\\d+)\\]"),
           subject = as.integer(idx[, 2]),
           item    = as.integer(idx[, 3])) |>
    select(.draw, subject, item, u)

  df_u_median <- u_draws |>
    group_by(subject, item) |>
    summarise(u_median = median(u), .groups = "drop") |>
    left_join(df_subject_lookup, by = "subject") |>
    left_join(df_item_lookup, by = "item")

  df_sigma_u_draws <- fit$draws("sigma_u") |>
    as_draws_df() |>
    pivot_longer(starts_with("sigma_u"), names_to = "variable", values_to = "sigma_u") |>
    mutate(subject = as.integer(str_extract(variable, "\\d+"))) |>
    left_join(df_subject_lookup, by = "subject") |>
    mutate(distribution = participant)

  df_tau_draws <- fit$draws("tau") |>
    as_draws_df() |>
    pivot_longer(starts_with("tau"), names_to = "variable", values_to = "tau") |>
    mutate(subject = as.integer(str_extract(variable, "\\d+"))) |>
    left_join(df_subject_lookup, by = "subject") |>
    mutate(distribution = participant)

  # Per-subject sigma_u summary: median plus the 5%/95% quantiles that the clinical
  # report prints as the consistency row's 90% credible interval.
  df_sigma_u <- df_sigma_u_draws |>
    group_by(subject) |>
    summarise(sigma_u_median = median(sigma_u),
              sigma_u_lo     = quantile(sigma_u, 0.05),
              sigma_u_hi     = quantile(sigma_u, 0.95),
              .groups = "drop") |>
    left_join(df_subject_lookup, by = "subject")

  df_tau_median <- fit$summary("tau", tau_median = ~ median(.x)) |>
    mutate(subject = as.integer(str_extract(variable, "\\d+"))) |>
    left_join(df_subject_lookup, by = "subject") |>
    select(participant, tau_median)

  df_pop_sigma_u_draws <- fit$draws("mu_log_sigma_u") |>
    as_draws_df() |>
    mutate(sigma_u = exp(mu_log_sigma_u), distribution = "population median")

  df_pop_tau_draws <- fit$draws("mu_tau") |>
    as_draws_df() |>
    mutate(tau = mu_tau, distribution = "population median")

  df_sigma_log_sigma_u_draws <- fit$draws("sigma_log_sigma_u") |>
    as_draws_df() |>
    mutate(distribution = "group-level spread")

  df_sigma_tau_draws <- fit$draws("sigma_tau") |>
    as_draws_df() |>
    mutate(distribution = "group-level spread")

  list(u_draws                 = u_draws,
       u_median                = df_u_median,
       sigma_u_draws           = df_sigma_u_draws,
       sigma_u                 = df_sigma_u,
       tau_draws               = df_tau_draws,
       tau_median              = df_tau_median,
       pop_sigma_u_draws       = df_pop_sigma_u_draws,
       pop_tau_draws           = df_pop_tau_draws,
       sigma_log_sigma_u_draws = df_sigma_log_sigma_u_draws,
       sigma_tau_draws         = df_sigma_tau_draws)
}

post_wave1 <- summarise_sigma_posterior(fit_wave1)
post_wave2 <- summarise_sigma_posterior(fit_wave2)

write_csv(post_wave1$u_median, file.path(artifacts_dir, "u_median_summary_wave1.csv"))
write_csv(post_wave2$u_median, file.path(artifacts_dir, "u_median_summary_wave2.csv"))

write_csv(post_wave1$sigma_u, file.path(artifacts_dir, "sigma_u_summary_wave1.csv"))
write_csv(post_wave2$sigma_u, file.path(artifacts_dir, "sigma_u_summary_wave2.csv"))
