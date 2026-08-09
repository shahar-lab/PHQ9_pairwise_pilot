#### PLOT SIGMA_U RECOVERY ####
# sigma_u is a single scalar, so a scatter with a 1:1 diagonal would be one point
# on an empty panel. Rendered instead as the posterior mean with its 90% credible
# interval against the true value drawn as a dashed horizontal reference line.

plot_df <- sigma_u_recovery |>
  mutate(label = "sigma_u")

p_sigma_u <- ggplot(plot_df, aes(x = label, y = recovered_value)) +
  geom_hline(yintercept = plot_df$true_value,
             linetype = "dashed", colour = "grey60", linewidth = 0.6) +
  geom_linerange(aes(ymin = recovered_lo, ymax = recovered_hi),
                 colour = "#4477AA", linewidth = 1.2) +
  geom_point(colour = "#4477AA", size = 4) +
  annotate("text", x = 1.12, y = plot_df$true_value,
           label = "true value", hjust = 0, size = 3.5, colour = "grey30") +
  scale_x_discrete(expand = expansion(add = c(0.6, 0.9))) +
  theme_minimal(base_size = 13) +
  theme(panel.grid.minor = element_blank(),
        axis.title.x     = element_blank()) +
  labs(y = "sigma_u",
       subtitle = sprintf("true sigma_u = %.3f; recovered = %.3f [%.3f, %.3f]",
                          plot_df$true_value, plot_df$recovered_value,
                          plot_df$recovered_lo, plot_df$recovered_hi))

ggsave(file.path(output_dir, "sigma_u_recovery.pdf"), plot = p_sigma_u, width = 10, height = 8, bg = "white")
ggsave(file.path(output_dir, "sigma_u_recovery.png"), plot = p_sigma_u, width = 10, height = 8, dpi = 300, bg = "white")
