#### MCMC DIAGNOSTICS PDF (PER WAVE) ####

plot_diagnostics_wave <- function(fit, wave_label) {
  # beta and sigma_log_beta are gone; the sigma_u group-level pair takes their place
  pop_params <- c("mu_log_sigma_u", "sigma_log_sigma_u", "mu_tau", "sigma_tau")

  draws         <- fit$draws(c(pop_params, "sigma_u", "tau"))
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
