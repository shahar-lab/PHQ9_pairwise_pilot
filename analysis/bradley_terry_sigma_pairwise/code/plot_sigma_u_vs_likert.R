#### PLOT SIGMA_U / TAU VS LIKERT SUM AND SD SCORE (POOLED ACROSS WAVES) ####
# In the flex_sd source this figure had six panels: beta, tau, and a separately
# reconstructed per-subject utility spread, each against Likert sum and SD. Here
# sigma_u IS the per-subject utility spread and beta no longer exists, so the beta
# and spread panels collapse into one pair and the figure has four panels.

# ASSUMED[prep_clinical_report.R runs before this script in main.R's source
# order]: reuse severity_wave1/severity_wave2 (likert_total) rather than
# recomputing sumscore from df_likert, since those objects are already in
# scope and defined identically to what this script would compute.
sumscore_wave1 <- severity_wave1 |> select(participant, sumscore = likert_total)
sumscore_wave2 <- severity_wave2 |> select(participant, sumscore = likert_total)

sdscore_wave1 <- df_likert |>
  filter(wave == 1, item <= n_items) |>
  group_by(participant) |>
  summarise(sdscore = sd(likert_response), .groups = "drop")

sdscore_wave2 <- df_likert |>
  filter(wave == 2, item <= n_items) |>
  group_by(participant) |>
  summarise(sdscore = sd(likert_response), .groups = "drop")

# ASSUMED[no criterion given for partial-wave participants]: require presence
# in both waves for sigma_u, tau, sumscore, and sdscore alike via inner_join,
# matching plot_sigma_u_scatter.R's treatment of post_wave1/post_wave2.
plot_df_likert <- post_wave1$sigma_u |>
  select(participant, sigma_u_t1 = sigma_u_median) |>
  inner_join(post_wave2$sigma_u |> select(participant, sigma_u_t2 = sigma_u_median),
             by = "participant") |>
  inner_join(post_wave1$tau_median |> select(participant, tau_t1 = tau_median),
             by = "participant") |>
  inner_join(post_wave2$tau_median |> select(participant, tau_t2 = tau_median),
             by = "participant") |>
  inner_join(sumscore_wave1, by = "participant") |>
  inner_join(sumscore_wave2, by = "participant", suffix = c("_1", "_2")) |>
  inner_join(sdscore_wave1, by = "participant") |>
  inner_join(sdscore_wave2, by = "participant", suffix = c("_1", "_2")) |>
  mutate(sigma_u_mean  = (sigma_u_t1 + sigma_u_t2) / 2,
         tau_mean      = (tau_t1 + tau_t2) / 2,
         sumscore_mean = (sumscore_1 + sumscore_2) / 2,
         sdscore_mean  = (sdscore_1 + sdscore_2) / 2)

plot_df_likert <- plot_df_likert[complete.cases(plot_df_likert), ]

build_likert_scatter <- function(plot_df, x_var, y_var, x_label, y_label) {
  plot_df   <- plot_df[complete.cases(plot_df[[x_var]], plot_df[[y_var]]), ]
  stopifnot(length(plot_df[[x_var]]) == length(plot_df[[y_var]]))
  pearson_r <- cor(plot_df[[x_var]], plot_df[[y_var]], method = "pearson")

  x_limits <- range(plot_df[[x_var]])
  y_limits <- range(plot_df[[y_var]])
  x_breaks <- seq(x_limits[1], x_limits[2], length.out = 4)
  y_breaks <- seq(y_limits[1], y_limits[2], length.out = 4)

  ggplot(plot_df, aes(x = .data[[x_var]], y = .data[[y_var]])) +
    geom_point(colour = "#4477AA", alpha = 0.75, size = 2.5) +
    geom_smooth(method = "lm", se = FALSE, colour = "#EE6677", linewidth = 0.8) +
    geom_abline(slope = 1, intercept = 0, linetype = "dashed", colour = "grey60") +
    annotate("text", x = Inf, y = Inf,
             label = sprintf("[Pearson r = %.2f]", pearson_r),
             hjust = 1.05, vjust = 1.4, size = 3.5, colour = "grey30") +
    scale_x_continuous(breaks = x_breaks, labels = ~ sprintf("%.2f", .x)) +
    scale_y_continuous(breaks = y_breaks, labels = ~ sprintf("%.2f", .x)) +
    # ASSUMED[no ratio given for axes on different scales]: coord_fixed with the ratio of
    # the x and y data ranges, which renders the two axes at equal visual length as the
    # standard requires while keeping both variables' own scales visible.
    coord_fixed(ratio = diff(x_limits) / diff(y_limits),
                xlim = x_limits, ylim = y_limits, clip = "off") +
    theme_minimal(base_size = 13) +
    theme(panel.grid.minor = element_blank()) +
    labs(x = x_label, y = y_label)
}

p_sigma_u_sum <- build_likert_scatter(plot_df_likert, "sumscore_mean", "sigma_u_mean",
                                      "Likert sumscore (mean across waves)", "sigma_u (mean across waves)")
p_tau_sum     <- build_likert_scatter(plot_df_likert, "sumscore_mean", "tau_mean",
                                      "Likert sumscore (mean across waves)", "tau (mean across waves)")
p_sigma_u_sd  <- build_likert_scatter(plot_df_likert, "sdscore_mean", "sigma_u_mean",
                                      "Likert sdscore (mean across waves)", "sigma_u (mean across waves)")
p_tau_sd      <- build_likert_scatter(plot_df_likert, "sdscore_mean", "tau_mean",
                                      "Likert sdscore (mean across waves)", "tau (mean across waves)")

p_sigma_u_vs_likert <- (p_sigma_u_sum | p_tau_sum) /
  (p_sigma_u_sd | p_tau_sd) +
  plot_annotation(tag_levels = "A") &
  theme(plot.tag = element_text(face = "bold", size = 14))

ggsave(file.path(output_dir, "sigma_u_vs_likert.pdf"),
       plot = p_sigma_u_vs_likert, width = 10, height = 8, bg = "white")
ggsave(file.path(output_dir, "sigma_u_vs_likert.png"),
       plot = p_sigma_u_vs_likert, width = 10, height = 8, dpi = 300, bg = "white")
