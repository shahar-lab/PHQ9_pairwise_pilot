#### PLOT MEAN RT AS A FUNCTION OF ABS(DELTA U) PER SUBJECT ####

tol_muted <- c("#332288", "#117733", "#44AA99", "#88CCEE",
               "#DDCC77", "#CC6677", "#AA4499", "#882255", "#999933")

# Get PHQ-9 sumscore for each participant (wave 1 only)
df_likert_local <- read_csv(
  file.path(data_path, "likert_processed.csv"),
  show_col_types = FALSE
)
df_phq_sums <- df_likert_local |>
  filter(wave == 1) |>
  group_by(participant) |>
  summarise(phq_sumscore = sum(likert_response), .groups = "drop") |>
  select(participant, phq_sumscore)

df_participants <- df_subject_lookup |>
  left_join(df_phq_sums, by = "participant") |>
  left_join(post_wave1$beta_median, by = "participant") |>
  arrange(desc(beta_median)) |>
  mutate(colour = tol_muted[row_number()])

rt_panels <- map(df_participants$participant, function(pid) {
  pinfo <- df_participants |> filter(participant == pid)

  # Get trial-level data for this participant
  df_trials <- df_pairwise_wave1 |>
    filter(participant == pid) |>
    select(participant, left_item, right_item, rt)

  # Get utilities for each item
  df_u_left <- post_wave1$u_median |>
    filter(participant == pid) |>
    select(item, u_left = u_median)

  df_u_right <- post_wave1$u_median |>
    filter(participant == pid) |>
    select(item, u_right = u_median)

  # Merge utilities with trials
  plot_df <- df_trials |>
    left_join(df_u_left, by = c("left_item" = "item")) |>
    left_join(df_u_right, by = c("right_item" = "item")) |>
    mutate(delta_u = u_left - u_right,
           abs_delta_u = abs(delta_u),
           abs_delta_u_bin = cut(abs_delta_u,
                                  breaks = seq(0, max(abs_delta_u, na.rm = TRUE) + 0.1, by = 0.15),
                                  include.lowest = TRUE)) |>
    drop_na(abs_delta_u_bin)

  if (nrow(plot_df) == 0) {
    return(ggplot() + theme_void())
  }

  # Calculate mean RT per bin
  plot_summary <- plot_df |>
    group_by(abs_delta_u_bin) |>
    summarise(mean_rt = mean(rt, na.rm = TRUE),
              n_trials = n(),
              .groups = "drop") |>
    mutate(bin_midpoint = as.numeric(gsub(".*,(.*)]", "\\1", abs_delta_u_bin)),
           bin_midpoint = (as.numeric(gsub("\\(", "", gsub(",.*", "", abs_delta_u_bin))) + bin_midpoint) / 2)

  ggplot(plot_summary, aes(x = bin_midpoint, y = mean_rt)) +
    geom_point(colour = pinfo$colour, size = 3, alpha = 0.8) +
    geom_line(colour = pinfo$colour, alpha = 0.6, linewidth = 0.8) +
    geom_smooth(method = "lm", se = FALSE, colour = "grey30",
                linewidth = 0.7) +
    scale_y_continuous(limits = c(0, NA)) +
    theme_minimal(base_size = 10) +
    theme(panel.grid.minor = element_blank()) +
    labs(title = pid,
         subtitle = sprintf("PHQ-9 = %d", pinfo$phq_sumscore),
         x = "abs(ΔU)",
         y = "mean RT (ms)")
})

p_rt_deltau <- wrap_plots(rt_panels, ncol = 3) +
  plot_annotation(tag_levels = "A") &
  theme(plot.tag = element_text(face = "bold", size = 14))

ggsave(file.path(output_dir, "rt_by_abs_delta_u.pdf"),
       plot = p_rt_deltau, width = 15, height = 13, bg = "white")
ggsave(file.path(output_dir, "rt_by_abs_delta_u.png"),
       plot = p_rt_deltau, width = 15, height = 13, dpi = 300, bg = "white")
