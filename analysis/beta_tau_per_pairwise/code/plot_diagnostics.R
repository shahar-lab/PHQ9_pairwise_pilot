#### MCMC DIAGNOSTICS PDF (PER WAVE) ####

plot_diagnostics_wave <- function(fit, wave_label) {
  draws <- fit$draws(c("mu_log_beta", "sigma_log_beta", "mu_tau", "sigma_tau",
                        "mu_logit_key_decay", "sigma_key_decay", "mu_rho", "sigma_rho",
                        "beta", "tau", "key_decay", "rho"))
  summary_table <- summarise_draws(draws, ess_bulk, ess_tail, rhat)
  summary_table[-1] <- round(summary_table[-1], 2)

  trank_plot <- mcmc_rank_overlay(draws)
  # pairs plot stays at the group-level hyperparameters only, matching the base
  # model's scope, now extended with the two new hyperparameter pairs
  pairs_plot <- mcmc_pairs(fit$draws(c("mu_log_beta", "sigma_log_beta", "mu_tau", "sigma_tau",
                                        "mu_logit_key_decay", "sigma_key_decay",
                                        "mu_rho", "sigma_rho")))

  pdf(file.path(output_dir, paste0("diagnostic_", wave_label, ".pdf")), width = 8, height = 6)
  gridExtra::grid.arrange(gridExtra::tableGrob(summary_table))
  print(trank_plot)
  print(pairs_plot)
  dev.off()
}

plot_diagnostics_wave(fit_wave1, "wave1")
plot_diagnostics_wave(fit_wave2, "wave2")
