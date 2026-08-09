#### PLOT UTILITY SCATTER: TIME 1 VS TIME 2 (ONE PANEL PER PARTICIPANT) ####

tol_muted <- c("#332288", "#117733", "#44AA99", "#88CCEE",
               "#DDCC77", "#CC6677", "#AA4499", "#882255", "#999933")

df_participants <- df_subject_lookup |>
  left_join(post_wave1$sigma_u |> select(participant, sigma_u_t1 = sigma_u_median),
            by = "participant") |>
  left_join(post_wave2$sigma_u |> select(participant, sigma_u_t2 = sigma_u_median),
            by = "participant") |>
  left_join(post_wave1$tau_median, by = "participant") |>
  rename(tau_median_t1 = tau_median) |>
  left_join(post_wave2$tau_median, by = "participant") |>
  rename(tau_median_t2 = tau_median) |>
  arrange(desc(sigma_u_t1)) |>
  mutate(colour = tol_muted[row_number()])

scatter_panels <- map(df_participants$participant, function(pid) {
  pinfo <- df_participants |> filter(participant == pid)

  plot_df <- post_wave1$u_median |>
    filter(participant == pid) |>
    select(item, u_t1 = u_median) |>
    inner_join(post_wave2$u_median |> filter(participant == pid) |>
                 select(item, u_t2 = u_median),
               by = "item")

  stopifnot(nrow(plot_df) == n_items, length(plot_df$u_t1) == length(plot_df$u_t2))

  shared_limits <- range(c(plot_df$u_t1, plot_df$u_t2), na.rm = TRUE)
  axis_breaks   <- seq(shared_limits[1], shared_limits[2], length.out = 4)
  pearson_r     <- cor(plot_df$u_t1, plot_df$u_t2, method = "pearson")

  header_line <- sprintf("T1: sigma_u=%.2f, tau=%.2f  |  T2: sigma_u=%.2f, tau=%.2f",
                          pinfo$sigma_u_t1, pinfo$tau_median_t1,
                          pinfo$sigma_u_t2, pinfo$tau_median_t2)

  ggplot(plot_df, aes(x = u_t1, y = u_t2)) +
    geom_point(colour = pinfo$colour, alpha = 0.85, size = 2.5) +
    geom_smooth(method = "lm", se = FALSE, colour = "grey30", linewidth = 0.7) +
    geom_abline(slope = 1, intercept = 0, linetype = "dashed", colour = "grey60") +
    annotate("text", x = Inf, y = Inf,
             label = sprintf("[Pearson r = %.2f]", pearson_r),
             hjust = 1.05, vjust = 1.4, size = 3, colour = "grey30") +
    scale_x_continuous(breaks = axis_breaks) +
    scale_y_continuous(breaks = axis_breaks) +
    coord_equal(xlim = shared_limits, ylim = shared_limits, clip = "off") +
    theme_minimal(base_size = 10) +
    theme(panel.grid.minor = element_blank()) +
    labs(title = pid, subtitle = header_line, x = "utility (Time 1)", y = "utility (Time 2)")
})

p_scatter <- wrap_plots(scatter_panels, ncol = 3) +
  plot_annotation(tag_levels = "A") &
  theme(plot.tag = element_text(face = "bold", size = 14))

ggsave(file.path(output_dir, "utility_scatter_time1_vs_time2.pdf"),
       plot = p_scatter, width = 15, height = 13, bg = "white")
ggsave(file.path(output_dir, "utility_scatter_time1_vs_time2.png"),
       plot = p_scatter, width = 15, height = 13, dpi = 300, bg = "white")
