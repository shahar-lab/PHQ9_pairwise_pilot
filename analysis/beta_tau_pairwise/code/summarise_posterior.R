#### SUMMARISE POSTERIOR (PER WAVE) ####

summarise_beta_tau_posterior <- function(fit) {
  u_draws <- fit$draws("u_matrix") |>
    as_draws_df() |>
    pivot_longer(starts_with("u_matrix"), names_to = "variable", values_to = "u") |>
    mutate(idx     = str_match(variable, "u_matrix\\[(\\d+),(\\d+)\\]"),
           subject = as.integer(idx[, 2]),
           item    = as.integer(idx[, 3])) |>
    select(subject, item, u)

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

  df_pop_beta_draws <- fit$draws("mu_log_beta") |>
    as_draws_df() |>
    mutate(beta = exp(mu_log_beta), distribution = "population median")

  df_pop_tau_draws <- fit$draws("mu_tau") |>
    as_draws_df() |>
    mutate(tau = mu_tau, distribution = "population median")

  df_beta_median <- fit$summary("beta", beta_median = ~ median(.x)) |>
    mutate(subject = as.integer(str_extract(variable, "\\d+"))) |>
    left_join(df_subject_lookup, by = "subject") |>
    select(participant, beta_median)

  df_tau_median <- fit$summary("tau", tau_median = ~ median(.x)) |>
    mutate(subject = as.integer(str_extract(variable, "\\d+"))) |>
    left_join(df_subject_lookup, by = "subject") |>
    select(participant, tau_median)

  list(u_draws          = u_draws,
       u_median          = df_u_median,
       beta_draws        = df_beta_draws,
       tau_draws         = df_tau_draws,
       pop_beta_draws    = df_pop_beta_draws,
       pop_tau_draws     = df_pop_tau_draws,
       beta_median       = df_beta_median,
       tau_median        = df_tau_median)
}

post_wave1 <- summarise_beta_tau_posterior(fit_wave1)
post_wave2 <- summarise_beta_tau_posterior(fit_wave2)

write_csv(post_wave1$u_median, file.path(artifacts_dir, "u_median_summary_wave1.csv"))
write_csv(post_wave2$u_median, file.path(artifacts_dir, "u_median_summary_wave2.csv"))
