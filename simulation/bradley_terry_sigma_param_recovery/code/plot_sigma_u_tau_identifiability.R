#### PLOT SIGMA_U / TAU IDENTIFIABILITY ####
# sigma_u[i] and tau[i] are coupled by design: tau sits on a fixed scale while
# sigma_u scales only the utilities, so compressing a subject's utilities makes
# skipping mechanically more likely. Two views of whether they still recover
# independently:
#   Panel A - across subjects, recovery error in sigma_u against recovery error in
#             tau. A strong relationship means the estimator trades one off the other.
#   Panel B - within one representative subject, the joint posterior draws of
#             sigma_u[i] and tau[i]. A tight ridge means the two are not separately
#             identified for that person even if the across-subject errors look clean.

df_error <- sigma_u_recovery |>
  transmute(subject, sigma_u_error = recovered_value - true_value) |>
  inner_join(tau_recovery |> transmute(subject, tau_error = recovered_value - true_value),
             by = "subject")

df_error <- df_error[complete.cases(df_error), ]
stopifnot(length(df_error$sigma_u_error) == length(df_error$tau_error))

error_limits <- range(c(df_error$sigma_u_error, df_error$tau_error), na.rm = TRUE)
error_breaks <- seq(error_limits[1], error_limits[2], length.out = 4)
error_r      <- cor(df_error$sigma_u_error, df_error$tau_error, method = "pearson")

p_error <- ggplot(df_error, aes(x = sigma_u_error, y = tau_error)) +
  geom_point(colour = "#4477AA", alpha = 0.75, size = 2.5) +
  geom_smooth(method = "lm", se = FALSE, colour = "#EE6677", linewidth = 0.8) +
  geom_abline(slope = 1, intercept = 0, linetype = "dashed", colour = "grey60", linewidth = 0.6) +
  annotate("text", x = Inf, y = Inf,
           label = sprintf("[Pearson r = %.2f]", error_r),
           hjust = 1.05, vjust = 1.4, size = 3.5, colour = "grey30") +
  scale_x_continuous(breaks = error_breaks) +
  scale_y_continuous(breaks = error_breaks) +
  coord_equal(xlim = error_limits, ylim = error_limits, clip = "off") +
  theme_minimal(base_size = 13) +
  theme(panel.grid.minor = element_blank()) +
  labs(x = "sigma_u recovery error (recovered - true)",
       y = "tau recovery error (recovered - true)")

# ASSUMED[no rule given for choosing the representative subject]: take the subject
# whose true sigma_u is closest to the sample median, so the within-subject
# posterior shown is typical rather than drawn from either tail.
representative_subject <- sigma_u_recovery$subject[
  which.min(abs(sigma_u_recovery$true_value - median(sigma_u_recovery$true_value)))]

df_joint <- fit$draws(c(sprintf("sigma_u[%d]", representative_subject),
                        sprintf("tau[%d]", representative_subject))) |>
  as_draws_df() |>
  rename(sigma_u_draw = 1, tau_draw = 2)

stopifnot(length(df_joint$sigma_u_draw) == length(df_joint$tau_draw))
joint_r <- cor(df_joint$sigma_u_draw, df_joint$tau_draw, method = "pearson")

p_joint <- ggplot(df_joint, aes(x = sigma_u_draw, y = tau_draw)) +
  geom_point(colour = "#4477AA", alpha = 0.15, size = 1.2) +
  geom_smooth(method = "lm", se = FALSE, colour = "#EE6677", linewidth = 0.8) +
  geom_abline(slope = 1, intercept = 0, linetype = "dashed", colour = "grey60", linewidth = 0.6) +
  annotate("text", x = Inf, y = Inf,
           label = sprintf("[Pearson r = %.2f]", joint_r),
           hjust = 1.05, vjust = 1.4, size = 3.5, colour = "grey30") +
  scale_x_continuous(breaks = seq(min(df_joint$sigma_u_draw), max(df_joint$sigma_u_draw), length.out = 4)) +
  scale_y_continuous(breaks = seq(min(df_joint$tau_draw), max(df_joint$tau_draw), length.out = 4)) +
  coord_equal(clip = "off") +
  theme_minimal(base_size = 13) +
  theme(panel.grid.minor = element_blank()) +
  labs(x = sprintf("sigma_u[%d] (posterior draws)", representative_subject),
       y = sprintf("tau[%d] (posterior draws)", representative_subject))

p_identifiability <- (p_error | p_joint) +
  plot_annotation(tag_levels = "A") &
  theme(plot.tag = element_text(face = "bold", size = 14))

ggsave(file.path(output_dir, "sigma_u_tau_identifiability.pdf"),
       plot = p_identifiability, width = 10, height = 8, bg = "white")
ggsave(file.path(output_dir, "sigma_u_tau_identifiability.png"),
       plot = p_identifiability, width = 10, height = 8, dpi = 300, bg = "white")
