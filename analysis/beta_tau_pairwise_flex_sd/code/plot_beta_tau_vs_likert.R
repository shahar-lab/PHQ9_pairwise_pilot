#### PLOT BETA/TAU/UTILITY-SPREAD VS LIKERT SUM/SD SCORE (POOLED ACROSS WAVES) ####
# Panels E and F are the direct test of the flex_sd fix: if the severity signal
# has moved out of beta and into the utility scale, the spread-vs-Likert panels
# should now carry the relationship that beta carried in beta_tau_pairwise.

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
# in both waves for beta, tau, sumscore, and sdscore alike via inner_join,
# matching plot_beta_tau_scatter.R's treatment of post_wave1/post_wave2.
plot_df_likert <- post_wave1$beta_median |>
  select(participant, beta_t1 = beta_median) |>
  inner_join(post_wave2$beta_median |> select(participant, beta_t2 = beta_median),
             by = "participant") |>
  inner_join(post_wave1$tau_median |> select(participant, tau_t1 = tau_median),
             by = "participant") |>
  inner_join(post_wave2$tau_median |> select(participant, tau_t2 = tau_median),
             by = "participant") |>
  inner_join(post_wave1$u_spread |> select(participant, spread_t1 = u_spread_median),
             by = "participant") |>
  inner_join(post_wave2$u_spread |> select(participant, spread_t2 = u_spread_median),
             by = "participant") |>
  inner_join(sumscore_wave1, by = "participant") |>
  inner_join(sumscore_wave2, by = "participant", suffix = c("_1", "_2")) |>
  inner_join(sdscore_wave1, by = "participant") |>
  inner_join(sdscore_wave2, by = "participant", suffix = c("_1", "_2")) |>
  mutate(beta_mean     = (beta_t1 + beta_t2) / 2,
         tau_mean      = (tau_t1 + tau_t2) / 2,
         spread_mean   = (spread_t1 + spread_t2) / 2,
         sumscore_mean = (sumscore_1 + sumscore_2) / 2,
         sdscore_mean  = (sdscore_1 + sdscore_2) / 2)

plot_df_likert <- plot_df_likert[complete.cases(plot_df_likert), ]

build_likert_scatter <- function(plot_df, x_var, y_var, x_label, y_label) {
  plot_df   <- plot_df[complete.cases(plot_df[[x_var]], plot_df[[y_var]]), ]
  stopifnot(length(plot_df[[x_var]]) == length(plot_df[[y_var]]))
  pearson_r <- cor(plot_df[[x_var]], plot_df[[y_var]], method = "pearson")

  ggplot(plot_df, aes(x = .data[[x_var]], y = .data[[y_var]])) +
    geom_point(colour = "#4477AA", alpha = 0.75, size = 2.5) +
    geom_smooth(method = "lm", se = FALSE, colour = "#EE6677", linewidth = 0.8) +
    annotate("text", x = Inf, y = Inf,
             label = sprintf("[Pearson r = %.2f]", pearson_r),
             hjust = 1.05, vjust = 1.4, size = 3.5, colour = "grey30") +
    theme_minimal(base_size = 13) +
    theme(panel.grid.minor = element_blank()) +
    labs(x = x_label, y = y_label)
}

p_beta_sum   <- build_likert_scatter(plot_df_likert, "sumscore_mean", "beta_mean",
                                     "Likert sumscore (mean across waves)", "beta (mean across waves)")
p_tau_sum    <- build_likert_scatter(plot_df_likert, "sumscore_mean", "tau_mean",
                                     "Likert sumscore (mean across waves)", "tau (mean across waves)")
p_beta_sd    <- build_likert_scatter(plot_df_likert, "sdscore_mean", "beta_mean",
                                     "Likert sdscore (mean across waves)", "beta (mean across waves)")
p_tau_sd     <- build_likert_scatter(plot_df_likert, "sdscore_mean", "tau_mean",
                                     "Likert sdscore (mean across waves)", "tau (mean across waves)")
p_spread_sum <- build_likert_scatter(plot_df_likert, "sumscore_mean", "spread_mean",
                                     "Likert sumscore (mean across waves)", "utility spread (mean across waves)")
p_spread_sd  <- build_likert_scatter(plot_df_likert, "sdscore_mean", "spread_mean",
                                     "Likert sdscore (mean across waves)", "utility spread (mean across waves)")

p_beta_tau_vs_likert <- (p_beta_sum | p_tau_sum) /
  (p_beta_sd | p_tau_sd) /
  (p_spread_sum | p_spread_sd) +
  plot_annotation(tag_levels = "A") &
  theme(plot.tag = element_text(face = "bold", size = 14))

# ASSUMED[no size given for the enlarged figure]: height raised from 8 to 12in to
# keep six panels legible at the export standard's 10in width; the 300 DPI, white
# background, and dual PDF+PNG export are unchanged.
ggsave(file.path(output_dir, "beta_tau_vs_likert.pdf"),
       plot = p_beta_tau_vs_likert, width = 10, height = 12, bg = "white")
ggsave(file.path(output_dir, "beta_tau_vs_likert.png"),
       plot = p_beta_tau_vs_likert, width = 10, height = 12, dpi = 300, bg = "white")
