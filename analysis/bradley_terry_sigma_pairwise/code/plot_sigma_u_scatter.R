#### PLOT SIGMA_U/TAU SCATTER: TIME 1 VS TIME 2 (POOLED, ONE POINT PER PARTICIPANT) ####
# Test-retest of the two per-subject parameters that survive in this model.
# sigma_u replaces beta as the discriminability/consistency parameter; tau is now on
# the raw utility scale, reading as "how bad a symptom must be to beat opting out".

# ASSUMED[ambiguous whether per-participant colour is meaningful for a pooled
# 2-point-per-participant scatter]: use a single consistent colour per panel
# (Tol-muted blue/rose pair, same as plot-scatter/instructions.md's default),
# rather than per-participant colour, since colour-per-participant adds a
# legend with no interpretive value when there is only one point per person.
plot_df_sigma_u <- post_wave1$sigma_u |>
  select(participant, sigma_u_t1 = sigma_u_median) |>
  inner_join(post_wave2$sigma_u |> select(participant, sigma_u_t2 = sigma_u_median),
             by = "participant")

plot_df_tau <- post_wave1$tau_median |>
  select(participant, tau_t1 = tau_median) |>
  inner_join(post_wave2$tau_median |> select(participant, tau_t2 = tau_median),
             by = "participant")

plot_df_sigma_u <- plot_df_sigma_u[complete.cases(plot_df_sigma_u), ]
plot_df_tau     <- plot_df_tau[complete.cases(plot_df_tau), ]

stopifnot(length(plot_df_sigma_u$sigma_u_t1) == length(plot_df_sigma_u$sigma_u_t2))
stopifnot(length(plot_df_tau$tau_t1) == length(plot_df_tau$tau_t2))

build_param_scatter <- function(plot_df, x_var, y_var, axis_label) {
  shared_limits <- range(c(plot_df[[x_var]], plot_df[[y_var]]), na.rm = TRUE)
  axis_breaks   <- seq(shared_limits[1], shared_limits[2], length.out = 4)
  pearson_r     <- cor(plot_df[[x_var]], plot_df[[y_var]], method = "pearson")

  ggplot(plot_df, aes(x = .data[[x_var]], y = .data[[y_var]])) +
    geom_point(colour = "#4477AA", alpha = 0.75, size = 2.5) +
    geom_smooth(method = "lm", se = FALSE, colour = "#EE6677", linewidth = 0.8) +
    geom_abline(slope = 1, intercept = 0, linetype = "dashed", colour = "grey60") +
    annotate("text", x = Inf, y = Inf,
             label = sprintf("[Pearson r = %.2f]", pearson_r),
             hjust = 1.05, vjust = 1.4, size = 3.5, colour = "grey30") +
    scale_x_continuous(breaks = axis_breaks) +
    scale_y_continuous(breaks = axis_breaks) +
    coord_equal(xlim = shared_limits, ylim = shared_limits, clip = "off") +
    theme_minimal(base_size = 13) +
    theme(panel.grid.minor = element_blank()) +
    labs(x = paste0(axis_label, " (Time 1)"), y = paste0(axis_label, " (Time 2)"))
}

p_sigma_u <- build_param_scatter(plot_df_sigma_u, "sigma_u_t1", "sigma_u_t2", "sigma_u (median)")
p_tau     <- build_param_scatter(plot_df_tau, "tau_t1", "tau_t2", "tau (median)")

p_sigma_u_scatter <- (p_sigma_u | p_tau) +
  plot_annotation(tag_levels = "A") &
  theme(plot.tag = element_text(face = "bold", size = 14))

ggsave(file.path(output_dir, "sigma_u_scatter_time1_vs_time2.pdf"),
       plot = p_sigma_u_scatter, width = 10, height = 8, bg = "white")
ggsave(file.path(output_dir, "sigma_u_scatter_time1_vs_time2.png"),
       plot = p_sigma_u_scatter, width = 10, height = 8, dpi = 300, bg = "white")
