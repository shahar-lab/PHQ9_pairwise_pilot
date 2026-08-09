#### FIT MODEL (PER WAVE) ####

bt_model <- cmdstan_model(model_path)

fit_beta_tau_per_wave <- function(stan_data, wave_label) {
  fit <- bt_model$sample(
    data            = stan_data,
    chains          = 4,
    parallel_chains = 4,
    iter_warmup     = 1000,
    iter_sampling   = 1000,
    refresh         = 500
  )

  fit$save_object(file.path(artifacts_dir, paste0("beta_tau_per_fit_", wave_label, ".rds")))
  saveRDS(fit$diagnostic_summary(),
          file.path(artifacts_dir, paste0("diagnostic_summary_", wave_label, ".rds")))

  message("---- ", wave_label, " ----")
  print(fit$diagnostic_summary())
  print(fit$summary(c("mu_log_beta", "sigma_log_beta", "mu_tau", "sigma_tau",
                       "mu_logit_key_decay", "sigma_key_decay", "mu_rho", "sigma_rho",
                       "beta", "tau", "key_decay", "rho")))

  fit
}

fit_wave1 <- fit_beta_tau_per_wave(stan_data_wave1, "wave1")
fit_wave2 <- fit_beta_tau_per_wave(stan_data_wave2, "wave2")
