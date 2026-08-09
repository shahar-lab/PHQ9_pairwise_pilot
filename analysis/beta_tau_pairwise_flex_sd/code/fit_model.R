#### FIT MODEL (PER WAVE) ####

bt_model <- cmdstan_model(model_path)

fit_beta_tau_wave <- function(stan_data, wave_label) {
  fit <- bt_model$sample(
    data            = stan_data,
    chains          = 4,
    parallel_chains = 4,
    iter_warmup     = 1000,
    iter_sampling   = 1000,
    refresh         = 500
  )

  fit$save_object(file.path(artifacts_dir, paste0("beta_tau_fit_", wave_label, ".rds")))
  saveRDS(fit$diagnostic_summary(),
          file.path(artifacts_dir, paste0("diagnostic_summary_", wave_label, ".rds")))

  message("---- ", wave_label, " ----")
  print(fit$diagnostic_summary())
  # mu_log_beta is fixed at 0 in the flex_sd model and is not a parameter; sigma_u
  # (the shared utility scale) takes its place among the population parameters
  print(fit$summary(c("sigma_log_beta", "mu_tau", "sigma_tau", "sigma_u", "beta", "tau")))

  fit
}

fit_wave1 <- fit_beta_tau_wave(stan_data_wave1, "wave1")
fit_wave2 <- fit_beta_tau_wave(stan_data_wave2, "wave2")
