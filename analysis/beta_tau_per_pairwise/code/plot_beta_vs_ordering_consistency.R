#### PLOT BETA VS ORDERING CONSISTENCY (PER WAVE, ONE PANEL PER WAVE) ####
# Unlike plot_test_retest_param_scatter.R (same parameter, Time1 vs Time2) and
# plot_beta_vs_consistency.R in beta_tau_pairwise (beta pooled/averaged across
# waves), this figure keeps beta and ordering_consistency as two DIFFERENT
# variables within a single wave, shown separately per wave (no pooling).

plot_df_wave1 <- post_wave1$beta_median |>
  inner_join(consistency_wave1 |> select(participant, ordering_consistency),
             by = "participant")

plot_df_wave2 <- post_wave2$beta_median |>
  inner_join(consistency_wave2 |> select(participant, ordering_consistency),
             by = "participant")

plot_df_wave1 <- plot_df_wave1[complete.cases(plot_df_wave1$beta_median, plot_df_wave1$ordering_consistency), ]
plot_df_wave2 <- plot_df_wave2[complete.cases(plot_df_wave2$beta_median, plot_df_wave2$ordering_consistency), ]

stopifnot(length(plot_df_wave1$beta_median) == length(plot_df_wave1$ordering_consistency))
stopifnot(length(plot_df_wave2$beta_median) == length(plot_df_wave2$ordering_consistency))

# ASSUMED[reading of plot-scatter/instructions.md's "Equal Axis Length" vs.
# "Same-Scale Limits" sections, revised per reviewer finding round 1]: beta
# (positive-real, typically >>1) and ordering_consistency (a probability
# bounded [0.5, 1]) are not on the same measurement scale, so the shared-
# limits / diagonal-reference-line requirement does not apply (that rule is
# scoped to same-scale, equality-meaningful comparisons: observed-vs-
# predicted, parameter recovery, repeated-measure Time1-vs-Time2), and no
# geom_abline(slope=1, intercept=0) is added. coord_equal() is also omitted
# here rather than used unbounded: beta_median's span (~4+) and
# ordering_consistency's span (~0.45) differ ~9:1, so an unbounded
# coord_equal() either stretches the panel far outside its composite slot or
# compresses the point cloud into an unreadable sliver. This matches the
# sibling folder's prior instance of this exact comparison
# (analysis/beta_tau_pairwise/code/plot_beta_vs_consistency.R), which
# resolves the same mismatch by omitting coord_equal() and manual breaks
# entirely and relying on ggplot2's own per-panel default scaling.
# ASSUMED[panel-identifying title vs. plot-scatter/instructions.md's default
# "no titles unless requested" rule]: since the two panels differ only in
# which wave they show, and the A/B patchwork tag alone does not say which
# letter maps to which wave, a short "Wave 1"/"Wave 2" title is load-bearing
# here for reading the composite rather than decorative, so it is kept
# despite the general no-titles default.
build_beta_consistency_scatter <- function(plot_df, wave_label) {
  stopifnot(length(plot_df$beta_median) == length(plot_df$ordering_consistency))

  pearson_r <- cor(plot_df$beta_median, plot_df$ordering_consistency, method = "pearson")

  ggplot(plot_df, aes(x = beta_median, y = ordering_consistency)) +
    geom_point(colour = "#4477AA", alpha = 0.75, size = 2.5) +
    geom_smooth(method = "lm", se = FALSE, colour = "#EE6677", linewidth = 0.8) +
    annotate("text", x = Inf, y = Inf,
             label = sprintf("[Pearson r = %.2f]", pearson_r),
             hjust = 1.05, vjust = 1.4, size = 3.5, colour = "grey30") +
    theme_minimal(base_size = 13) +
    theme(panel.grid.minor = element_blank()) +
    labs(x = "beta (median)", y = "Ordering consistency (median)",
         title = paste0("Wave ", wave_label))
}

p_wave1 <- build_beta_consistency_scatter(plot_df_wave1, "1")
p_wave2 <- build_beta_consistency_scatter(plot_df_wave2, "2")

p_beta_vs_ordering_consistency <- (p_wave1 | p_wave2) +
  plot_annotation(tag_levels = "A") &
  theme(plot.tag = element_text(face = "bold", size = 14))

ggsave(file.path(output_dir, "beta_vs_ordering_consistency.pdf"),
       plot = p_beta_vs_ordering_consistency, width = 10, height = 8, bg = "white")
ggsave(file.path(output_dir, "beta_vs_ordering_consistency.png"),
       plot = p_beta_vs_ordering_consistency, width = 10, height = 8, dpi = 300, bg = "white")
