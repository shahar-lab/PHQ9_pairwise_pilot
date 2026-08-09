#### RECOVER PARAMETERS ####
# Posterior medians rather than means, since sigma_u is lognormally distributed and
# its posterior is right-skewed.

# quantile() returns a named vector, which posterior would turn into columns
# named "5%"/"95%"; unname() keeps the lo/hi names supplied here.
draws_summary <- fit$summary(NULL, median_value = ~ median(.x),
                            lo = ~ unname(quantile(.x, 0.05)),
                            hi = ~ unname(quantile(.x, 0.95)))

u_recovery <- draws_summary |>
  filter(str_detect(variable, "^u_matrix\\[")) |>
  mutate(
    subject = as.integer(str_match(variable, "u_matrix\\[(\\d+),(\\d+)\\]")[, 2]),
    option  = as.integer(str_match(variable, "u_matrix\\[(\\d+),(\\d+)\\]")[, 3])
  ) |>
  transmute(subject, option,
            true_value      = true_u[cbind(subject, option)],
            recovered_value = median_value)

# sigma_u is a per-subject vector in this model (it was a single shared scalar in
# flex_sd), so it gets a real true-vs-recovered scatter with a credible interval.
sigma_u_recovery <- draws_summary |>
  filter(str_detect(variable, "^sigma_u\\[")) |>
  mutate(subject = as.integer(str_match(variable, "sigma_u\\[(\\d+)\\]")[, 2])) |>
  transmute(subject,
            true_value      = true_sigma_u[subject],
            recovered_value = median_value,
            recovered_lo    = lo,
            recovered_hi    = hi)

tau_recovery <- draws_summary |>
  filter(str_detect(variable, "^tau\\[")) |>
  mutate(subject = as.integer(str_match(variable, "tau\\[(\\d+)\\]")[, 2])) |>
  transmute(subject,
            true_value      = true_tau[subject],
            recovered_value = median_value,
            recovered_lo    = lo,
            recovered_hi    = hi)

saveRDS(u_recovery, file.path(artifacts_dir, "u_recovery.rds"))
saveRDS(sigma_u_recovery, file.path(artifacts_dir, "sigma_u_recovery.rds"))
saveRDS(tau_recovery, file.path(artifacts_dir, "tau_recovery.rds"))

message("cor(true, recovered) sigma_u = ",
        round(cor(sigma_u_recovery$true_value, sigma_u_recovery$recovered_value), 3))
message("cor(true, recovered) tau     = ",
        round(cor(tau_recovery$true_value, tau_recovery$recovered_value), 3))
