#### FIT MODEL (PER WAVE) ####

bt_model <- cmdstan_model(model_path)

fit_sigma_wave <- function(stan_data, wave_label) {
  fit <- bt_model$sample(
    data            = stan_data,
    chains          = 4,
    parallel_chains = 4,
    iter_warmup     = 1000,
    iter_sampling   = 1000,
    refresh         = 500
  )

  fit$save_object(file.path(artifacts_dir, paste0("sigma_fit_", wave_label, ".rds")))
  saveRDS(fit$diagnostic_summary(),
          file.path(artifacts_dir, paste0("diagnostic_summary_", wave_label, ".rds")))

  message("---- ", wave_label, " ----")
  print(fit$diagnostic_summary())
  # beta no longer exists; the per-subject sigma_u replaces it as the subject-level
  # discriminability parameter, with its own group-level location and spread
  print(fit$summary(c("mu_log_sigma_u", "sigma_log_sigma_u", "mu_tau", "sigma_tau",
                      "sigma_u", "tau")))

  fit
}

fit_wave1 <- fit_sigma_wave(stan_data_wave1, "wave1")
fit_wave2 <- fit_sigma_wave(stan_data_wave2, "wave2")
