#### MCMC DIAGNOSTICS PDF (PER WAVE) ####

plot_diagnostics_wave <- function(fit, wave_label) {
  # mu_log_beta is fixed at 0 in the flex_sd model, so sigma_u replaces it here
  pop_params <- c("sigma_log_beta", "mu_tau", "sigma_tau", "sigma_u")

  draws         <- fit$draws(c(pop_params, "beta", "tau"))
  summary_table <- summarise_draws(draws, ess_bulk, ess_tail, rhat)
  summary_table[-1] <- round(summary_table[-1], 2)

  trank_plot <- mcmc_rank_overlay(draws)
  pairs_plot <- mcmc_pairs(fit$draws(pop_params))

  pdf(file.path(output_dir, paste0("diagnostic_", wave_label, ".pdf")), width = 8, height = 6)
  gridExtra::grid.arrange(gridExtra::tableGrob(summary_table))
  print(trank_plot)
  print(pairs_plot)
  dev.off()
}

plot_diagnostics_wave(fit_wave1, "wave1")
plot_diagnostics_wave(fit_wave2, "wave2")
