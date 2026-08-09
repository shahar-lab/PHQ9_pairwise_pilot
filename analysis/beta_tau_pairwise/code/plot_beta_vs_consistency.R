#### PLOT BETA/TAU/SUMSCORE/SDSCORE VS CHOICE CONSISTENCY (POOLED ACROSS WAVES, ONE POINT PER PARTICIPANT) ####

# ASSUMED[prep_clinical_report.R and plot_beta_tau_vs_likert.R run before this
# script in main.R's source order]: reuse severity_wave1/severity_wave2 and
# df_likert for sumscore/sdscore rather than recomputing, matching
# plot_beta_tau_vs_likert.R's treatment of those objects.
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
# in both waves for all predictors and consistency alike via inner_join,
# matching plot_beta_tau_scatter.R and plot_beta_tau_vs_likert.R.
plot_df_cons <- post_wave1$beta_median |>
  select(participant, beta_t1 = beta_median) |>
  inner_join(post_wave2$beta_median |> select(participant, beta_t2 = beta_median),
             by = "participant") |>
  inner_join(post_wave1$tau_median |> select(participant, tau_t1 = tau_median),
             by = "participant") |>
  inner_join(post_wave2$tau_median |> select(participant, tau_t2 = tau_median),
             by = "participant") |>
  inner_join(sumscore_wave1, by = "participant") |>
  inner_join(sumscore_wave2, by = "participant", suffix = c("_1", "_2")) |>
  inner_join(sdscore_wave1, by = "participant") |>
  inner_join(sdscore_wave2, by = "participant", suffix = c("_1", "_2")) |>
  inner_join(consistency_wave1 |> select(participant, ordering_consistency_t1 = ordering_consistency),
             by = "participant") |>
  inner_join(consistency_wave2 |> select(participant, ordering_consistency_t2 = ordering_consistency),
             by = "participant") |>
  mutate(beta_mean                 = (beta_t1 + beta_t2) / 2,
         tau_mean                  = (tau_t1 + tau_t2) / 2,
         sumscore_mean             = (sumscore_1 + sumscore_2) / 2,
         sdscore_mean              = (sdscore_1 + sdscore_2) / 2,
         ordering_consistency_mean = (ordering_consistency_t1 + ordering_consistency_t2) / 2)

build_consistency_scatter <- function(plot_df, x_var, x_label) {
  plot_df   <- plot_df[complete.cases(plot_df[[x_var]], plot_df$ordering_consistency_mean), ]
  stopifnot(length(plot_df[[x_var]]) == length(plot_df$ordering_consistency_mean))
  pearson_r <- cor(plot_df[[x_var]], plot_df$ordering_consistency_mean, method = "pearson")

  ggplot(plot_df, aes(x = .data[[x_var]], y = ordering_consistency_mean)) +
    geom_point(colour = "#4477AA", alpha = 0.75, size = 2.5) +
    geom_smooth(method = "lm", se = FALSE, colour = "#EE6677", linewidth = 0.8) +
    annotate("text", x = Inf, y = Inf,
             label = sprintf("[Pearson r = %.2f]", pearson_r),
             hjust = 1.05, vjust = 1.4, size = 3.5, colour = "grey30") +
    theme_minimal(base_size = 13) +
    theme(panel.grid.minor = element_blank()) +
    labs(x = x_label, y = "Ordering consistency (mean across waves)")
}

p_beta_cons     <- build_consistency_scatter(plot_df_cons, "beta_mean", "beta (mean across waves)")
p_tau_cons      <- build_consistency_scatter(plot_df_cons, "tau_mean", "tau (mean across waves)")
p_sumscore_cons <- build_consistency_scatter(plot_df_cons, "sumscore_mean", "Likert sumscore (mean across waves)")
p_sdscore_cons  <- build_consistency_scatter(plot_df_cons, "sdscore_mean", "Likert sdscore (mean across waves)")

p_vs_consistency <- (p_beta_cons | p_tau_cons) / (p_sumscore_cons | p_sdscore_cons) +
  plot_annotation(tag_levels = "A") &
  theme(plot.tag = element_text(face = "bold", size = 14))

ggsave(file.path(output_dir, "beta_tau_likert_vs_consistency.pdf"),
       plot = p_vs_consistency, width = 10, height = 8, bg = "white")
ggsave(file.path(output_dir, "beta_tau_likert_vs_consistency.png"),
       plot = p_vs_consistency, width = 10, height = 8, dpi = 300, bg = "white")
