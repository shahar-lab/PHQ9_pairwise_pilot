#### PLOT UTILITY TEST-RETEST r AGAINST LIKERT TEST-RETEST r (ONE POINT PER PARTICIPANT) ####

# df_plot, participant_palette and subject_labels come from prep_test_retest_r.R

# ASSUMED[no axis breaks given]: ticks every 0.25 over the fixed 0 to 1 span of both
# axes, so the identity diagonal's ends fall on labelled ticks and the span is not
# left with only three ticks
# The 0..1 span is applied through coord_equal() rather than scale limits, so a point
# outside it would still be drawn and still enter the fit instead of being dropped;
# prep_test_retest_r.R asserts that no r falls outside 0..1 in the first place.
shared_limits <- c(0, 1)
axis_breaks   <- seq(0, 1, by = 0.25)

# across-participant correlation of the nine Likert r's with the nine utility r's -
# a summary of the point cloud, not any participant's own test-retest r
pearson_r_across <- cor(df_plot$pearson_r_likert, df_plot$pearson_r_utility,
                        method = "pearson")

p_test_retest <- ggplot(df_plot, aes(x = pearson_r_likert, y = pearson_r_utility,
                                     colour = participant)) +
  geom_abline(slope = 1, intercept = 0, linetype = "dashed", colour = "grey60") +
  geom_point(size = 3.2, alpha = 0.90) +
  geom_text(aes(label = sprintf("n = %d", n_paired_items)),
            vjust = 2.2, size = 2.6, show.legend = FALSE) +
  # one fit across all nine points, in grey so it does not read as a participant colour
  geom_smooth(aes(group = 1), method = "lm", se = FALSE, colour = "grey30", linewidth = 0.8) +
  annotate("text", x = Inf, y = Inf,
           label = sprintf("[Pearson r = %.2f]", pearson_r_across),
           hjust = 1.05, vjust = 1.4, size = 3.5, colour = "grey30") +
  scale_x_continuous(breaks = axis_breaks) +
  scale_y_continuous(breaks = axis_breaks) +
  scale_colour_manual(values = participant_palette, labels = subject_labels, drop = FALSE,
                      guide = guide_legend(nrow = 1, override.aes = list(alpha = 1, size = 2.5))) +
  coord_equal(xlim = shared_limits, ylim = shared_limits, clip = "off") +
  theme_minimal(base_size = 13) +
  theme(panel.grid.minor = element_blank(), legend.position = "bottom") +
  labs(x = "Likert test-retest Pearson r (Time 1 vs Time 2)",
       y = "utility test-retest Pearson r (Time 1 vs Time 2)",
       colour = "subject")

ggsave(file.path(output_dir, "test_retest_utility_likert.pdf"),
       plot = p_test_retest, width = 8, height = 8, bg = "white")
ggsave(file.path(output_dir, "test_retest_utility_likert.png"),
       plot = p_test_retest, width = 8, height = 8, dpi = 300, bg = "white")
