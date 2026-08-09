#### FIT MODEL ####

model <- cmdstan_model(model_path)

fit <- model$sample(
  data            = stan_data,
  chains          = 4,
  parallel_chains = 4,
  iter_warmup     = 1000,
  iter_sampling   = 1000,
  refresh         = 500
)

fit$save_object(file.path(artifacts_dir, "bt_beta_tau_flex_sd_fit.rds"))

diagnostics <- fit$diagnostic_summary()
saveRDS(diagnostics, file.path(artifacts_dir, "diagnostic_summary.rds"))

print(diagnostics)

# mu_log_beta is fixed at 0 in this model and is not a parameter, so it is not requested
print(fit$summary(c("sigma_log_beta", "mu_tau", "sigma_tau", "sigma_u")))
