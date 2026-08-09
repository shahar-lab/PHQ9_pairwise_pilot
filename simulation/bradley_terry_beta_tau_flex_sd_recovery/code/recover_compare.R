#### RECOVER PARAMETERS ####

draws_summary <- fit$summary()

u_recovery <- draws_summary |>
  filter(str_detect(variable, "^u_matrix\\[")) |>
  mutate(
    subject = as.integer(str_match(variable, "u_matrix\\[(\\d+),(\\d+)\\]")[, 2]),
    option  = as.integer(str_match(variable, "u_matrix\\[(\\d+),(\\d+)\\]")[, 3])
  ) |>
  transmute(subject, option,
            true_value      = true_u[cbind(subject, option)],
            recovered_value = mean)

beta_recovery <- draws_summary |>
  filter(str_detect(variable, "^beta\\[")) |>
  mutate(subject = as.integer(str_match(variable, "beta\\[(\\d+)\\]")[, 2])) |>
  transmute(subject,
            true_value      = true_beta[subject],
            recovered_value = mean)

tau_recovery <- draws_summary |>
  filter(str_detect(variable, "^tau\\[")) |>
  mutate(subject = as.integer(str_match(variable, "tau\\[(\\d+)\\]")[, 2])) |>
  transmute(subject,
            true_value      = true_tau[subject],
            recovered_value = mean)

# sigma_u is a single scalar shared across subjects; the 5%/95% columns carry the
# credible interval used by plot_sigma_u_recovery.R
sigma_u_recovery <- draws_summary |>
  filter(variable == "sigma_u") |>
  transmute(true_value      = true_sigma_u,
            recovered_value = mean,
            recovered_lo    = q5,
            recovered_hi    = q95)

saveRDS(u_recovery, file.path(artifacts_dir, "u_recovery.rds"))
saveRDS(beta_recovery, file.path(artifacts_dir, "beta_recovery.rds"))
saveRDS(tau_recovery, file.path(artifacts_dir, "tau_recovery.rds"))
saveRDS(sigma_u_recovery, file.path(artifacts_dir, "sigma_u_recovery.rds"))

#### ARTIFACT CHECK: IS BETA STILL CONFOUNDED WITH UTILITY SPREAD? ####
# Per-subject utility spread is a free quantity in this parameterization (it was
# pinned to 1 in bradley_terry_beta_tau). If the fix worked, recovered beta should
# be uncorrelated with true spread, since true_beta was drawn independently of it.

df_recovered_spread <- u_recovery |>
  group_by(subject) |>
  summarise(recovered_spread = sd(recovered_value), .groups = "drop")

# both spreads come from a group_by(subject) summarise and are joined on subject,
# so the two columns line up by subject id rather than by row position
df_true_spread <- u_recovery |>
  group_by(subject) |>
  summarise(true_spread = sd(true_value), .groups = "drop")

artifact_check <- df_true_spread |>
  left_join(df_recovered_spread, by = "subject") |>
  left_join(beta_recovery |> select(subject,
                                    true_beta      = true_value,
                                    recovered_beta = recovered_value),
            by = "subject") |>
  select(subject, true_spread, recovered_spread, true_beta, recovered_beta)

saveRDS(artifact_check, file.path(artifacts_dir, "artifact_check.rds"))
write_csv(artifact_check, file.path(output_dir, "artifact_check.csv"))

message("cor(recovered_beta, true_spread) = ",
        round(cor(artifact_check$recovered_beta, artifact_check$true_spread), 3))
message("cor(true_beta, true_spread)      = ",
        round(cor(artifact_check$true_beta, artifact_check$true_spread), 3))
