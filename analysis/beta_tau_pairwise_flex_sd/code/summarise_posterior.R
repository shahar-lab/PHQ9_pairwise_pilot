#### SUMMARISE POSTERIOR (PER WAVE) ####

summarise_beta_tau_posterior <- function(fit) {
  # .draw is retained here (unlike the source version) because the per-subject
  # utility spread below must be computed within each draw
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

  df_beta_draws <- fit$draws("beta") |>
    as_draws_df() |>
    pivot_longer(starts_with("beta"), names_to = "variable", values_to = "beta") |>
    mutate(subject = as.integer(str_extract(variable, "\\d+"))) |>
    left_join(df_subject_lookup, by = "subject") |>
    mutate(distribution = participant)

  df_tau_draws <- fit$draws("tau") |>
    as_draws_df() |>
    pivot_longer(starts_with("tau"), names_to = "variable", values_to = "tau") |>
    mutate(subject = as.integer(str_extract(variable, "\\d+"))) |>
    left_join(df_subject_lookup, by = "subject") |>
    mutate(distribution = participant)

  # ASSUMED[no replacement specified for the exp(mu_log_beta) population-median
  # distribution]: mu_log_beta is fixed at 0 in the flex_sd model, so the
  # population beta reference is the constant 1 and has no posterior spread. The
  # draws-shaped "population median" distribution is therefore dropped and
  # replaced by the scalar reference plus the utility-scale posterior sigma_u,
  # which is the population quantity that actually carries uncertainty here.
  pop_beta_reference <- 1

  df_sigma_u_draws <- fit$draws("sigma_u") |>
    as_draws_df() |>
    mutate(distribution = "utility scale (sigma_u)")

  df_pop_tau_draws <- fit$draws("mu_tau") |>
    as_draws_df() |>
    mutate(tau = mu_tau, distribution = "population median")

  # Per-subject utility spread: informative in this parameterization (it was
  # pinned to 1 by the old hard standardisation). Computed within each draw so
  # the summary carries the posterior uncertainty of the spread itself.
  df_u_spread <- u_draws |>
    group_by(.draw, subject) |>
    summarise(u_spread = sd(u), .groups = "drop") |>
    group_by(subject) |>
    summarise(u_spread_median = median(u_spread),
              u_spread_lo     = quantile(u_spread, 0.05),
              u_spread_hi     = quantile(u_spread, 0.95),
              .groups = "drop") |>
    left_join(df_subject_lookup, by = "subject")

  df_beta_median <- fit$summary("beta", beta_median = ~ median(.x)) |>
    mutate(subject = as.integer(str_extract(variable, "\\d+"))) |>
    left_join(df_subject_lookup, by = "subject") |>
    select(participant, beta_median)

  df_tau_median <- fit$summary("tau", tau_median = ~ median(.x)) |>
    mutate(subject = as.integer(str_extract(variable, "\\d+"))) |>
    left_join(df_subject_lookup, by = "subject") |>
    select(participant, tau_median)

  list(u_draws            = u_draws,
       u_median           = df_u_median,
       u_spread           = df_u_spread,
       beta_draws         = df_beta_draws,
       tau_draws          = df_tau_draws,
       sigma_u_draws      = df_sigma_u_draws,
       pop_beta_reference = pop_beta_reference,
       pop_tau_draws      = df_pop_tau_draws,
       beta_median        = df_beta_median,
       tau_median         = df_tau_median)
}

post_wave1 <- summarise_beta_tau_posterior(fit_wave1)
post_wave2 <- summarise_beta_tau_posterior(fit_wave2)

write_csv(post_wave1$u_median, file.path(artifacts_dir, "u_median_summary_wave1.csv"))
write_csv(post_wave2$u_median, file.path(artifacts_dir, "u_median_summary_wave2.csv"))

write_csv(post_wave1$u_spread, file.path(artifacts_dir, "u_spread_summary_wave1.csv"))
write_csv(post_wave2$u_spread, file.path(artifacts_dir, "u_spread_summary_wave2.csv"))
