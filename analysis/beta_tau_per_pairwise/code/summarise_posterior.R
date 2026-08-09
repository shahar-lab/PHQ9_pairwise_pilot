#### SUMMARISE POSTERIOR (PER WAVE) ####

summarise_beta_tau_per_posterior <- function(fit) {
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

  # key_decay is a plain vector<lower=0,upper=1>[N_subjects] parameter (the
  # constrained quantity itself), summarised the same way as beta/tau -
  # logit_key_decay is the unconstrained parallel of u_raw and is not summarised here
  df_key_decay_draws <- fit$draws("key_decay") |>
    as_draws_df() |>
    pivot_longer(starts_with("key_decay"), names_to = "variable", values_to = "key_decay") |>
    mutate(subject = as.integer(str_extract(variable, "\\d+"))) |>
    left_join(df_subject_lookup, by = "subject") |>
    mutate(distribution = participant)

  df_rho_draws <- fit$draws("rho") |>
    as_draws_df() |>
    pivot_longer(starts_with("rho"), names_to = "variable", values_to = "rho") |>
    mutate(subject = as.integer(str_extract(variable, "\\d+"))) |>
    left_join(df_subject_lookup, by = "subject") |>
    mutate(distribution = participant)

  df_pop_beta_draws <- fit$draws("mu_log_beta") |>
    as_draws_df() |>
    mutate(beta = exp(mu_log_beta), distribution = "population median")

  df_pop_tau_draws <- fit$draws("mu_tau") |>
    as_draws_df() |>
    mutate(tau = mu_tau, distribution = "population median")

  # ASSUMED[no R-side inv_logit given]: use base R's plogis(), the lab's
  # existing convention for this exact transform (see
  # simulation/bradley_terry_beta_tau_per_recovery/), matching Stan's
  # inv_logit(mu_logit_key_decay) used for the same quantity in the .stan file
  df_pop_key_decay_draws <- fit$draws("mu_logit_key_decay") |>
    as_draws_df() |>
    mutate(key_decay = plogis(mu_logit_key_decay), distribution = "population median")

  df_pop_rho_draws <- fit$draws("mu_rho") |>
    as_draws_df() |>
    mutate(rho = mu_rho, distribution = "population median")

  df_beta_median <- fit$summary("beta", beta_median = ~ median(.x)) |>
    mutate(subject = as.integer(str_extract(variable, "\\d+"))) |>
    left_join(df_subject_lookup, by = "subject") |>
    select(participant, beta_median)

  df_tau_median <- fit$summary("tau", tau_median = ~ median(.x)) |>
    mutate(subject = as.integer(str_extract(variable, "\\d+"))) |>
    left_join(df_subject_lookup, by = "subject") |>
    select(participant, tau_median)

  df_key_decay_median <- fit$summary("key_decay", key_decay_median = ~ median(.x)) |>
    mutate(subject = as.integer(str_extract(variable, "\\d+"))) |>
    left_join(df_subject_lookup, by = "subject") |>
    select(participant, key_decay_median)

  df_rho_median <- fit$summary("rho", rho_median = ~ median(.x)) |>
    mutate(subject = as.integer(str_extract(variable, "\\d+"))) |>
    left_join(df_subject_lookup, by = "subject") |>
    select(participant, rho_median)

  list(u_draws             = u_draws,
       u_median             = df_u_median,
       beta_draws           = df_beta_draws,
       tau_draws            = df_tau_draws,
       key_decay_draws      = df_key_decay_draws,
       rho_draws            = df_rho_draws,
       pop_beta_draws       = df_pop_beta_draws,
       pop_tau_draws        = df_pop_tau_draws,
       pop_key_decay_draws  = df_pop_key_decay_draws,
       pop_rho_draws        = df_pop_rho_draws,
       beta_median          = df_beta_median,
       tau_median           = df_tau_median,
       key_decay_median     = df_key_decay_median,
       rho_median           = df_rho_median)
}

post_wave1 <- summarise_beta_tau_per_posterior(fit_wave1)
post_wave2 <- summarise_beta_tau_per_posterior(fit_wave2)

write_csv(post_wave1$u_median, file.path(artifacts_dir, "u_median_summary_wave1.csv"))
write_csv(post_wave2$u_median, file.path(artifacts_dir, "u_median_summary_wave2.csv"))
