#### PLOT TEST-RETEST PARAMETER SCATTER: TIME 1 VS TIME 2 (POOLED, ONE POINT PER PARTICIPANT) ####
# Extends beta_tau_pairwise's plot_beta_tau_scatter.R to every subject-level
# parameter this model adds: beta, tau, rho, key_decay, and each of the 15
# u_matrix items (per-item median utility). 19 panels total.

# ASSUMED[ambiguous whether per-participant colour is meaningful for a pooled
# 2-point-per-participant scatter]: use a single consistent colour per panel
# (Tol-muted blue/rose pair, same as beta_tau_pairwise's plot_beta_tau_scatter.R),
# rather than per-participant colour, since colour-per-participant adds a
# legend with no interpretive value when there is only one point per person.
plot_df_beta <- post_wave1$beta_median |>
  select(participant, beta_t1 = beta_median) |>
  inner_join(post_wave2$beta_median |> select(participant, beta_t2 = beta_median),
             by = "participant")

plot_df_tau <- post_wave1$tau_median |>
  select(participant, tau_t1 = tau_median) |>
  inner_join(post_wave2$tau_median |> select(participant, tau_t2 = tau_median),
             by = "participant")

plot_df_rho <- post_wave1$rho_median |>
  select(participant, rho_t1 = rho_median) |>
  inner_join(post_wave2$rho_median |> select(participant, rho_t2 = rho_median),
             by = "participant")

plot_df_key_decay <- post_wave1$key_decay_median |>
  select(participant, key_decay_t1 = key_decay_median) |>
  inner_join(post_wave2$key_decay_median |> select(participant, key_decay_t2 = key_decay_median),
             by = "participant")

plot_df_beta       <- plot_df_beta[complete.cases(plot_df_beta), ]
plot_df_tau        <- plot_df_tau[complete.cases(plot_df_tau), ]
plot_df_rho        <- plot_df_rho[complete.cases(plot_df_rho), ]
plot_df_key_decay  <- plot_df_key_decay[complete.cases(plot_df_key_decay), ]

stopifnot(length(plot_df_beta$beta_t1) == length(plot_df_beta$beta_t2))
stopifnot(length(plot_df_tau$tau_t1) == length(plot_df_tau$tau_t2))
stopifnot(length(plot_df_rho$rho_t1) == length(plot_df_rho$rho_t2))
stopifnot(length(plot_df_key_decay$key_decay_t1) == length(plot_df_key_decay$key_decay_t2))

# u_median per item, pooled across subjects into one Time1/Time2 pair per
# participant per item - inner_join on both participant and item so a panel's
# points only include subjects present for that item in both waves
plot_df_u_item <- post_wave1$u_median |>
  select(participant, item, u_t1 = u_median) |>
  inner_join(post_wave2$u_median |> select(participant, item, u_t2 = u_median),
             by = c("participant", "item")) |>
  left_join(df_item_short, by = "item")

build_param_scatter <- function(plot_df, x_var, y_var, axis_label) {
  stopifnot(length(plot_df[[x_var]]) == length(plot_df[[y_var]]))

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

p_beta       <- build_param_scatter(plot_df_beta, "beta_t1", "beta_t2", "beta (median)")
p_tau        <- build_param_scatter(plot_df_tau, "tau_t1", "tau_t2", "tau (median)")
p_rho        <- build_param_scatter(plot_df_rho, "rho_t1", "rho_t2", "rho (median)")
p_key_decay  <- build_param_scatter(plot_df_key_decay, "key_decay_t1", "key_decay_t2", "key_decay (median)")

p_u_items <- map(1:15, function(item_i) {
  df_item <- plot_df_u_item |> filter(item == item_i)
  build_param_scatter(df_item, "u_t1", "u_t2",
                       paste0("u (median): ", df_item$item_short[1]))
})

all_panels <- c(list(p_beta, p_tau, p_rho, p_key_decay), p_u_items)

# ASSUMED[no orientation given]: 3x2 grid (3 rows, 2 columns) per page over
# 2x3, since the panels are individually coord_equal()-square and a taller
# page holds 3 rows of square panels more comfortably at the shared 10x8 export
# size than 2 wide rows would.
panels_per_page <- 6
n_pages         <- ceiling(length(all_panels) / panels_per_page)

build_page <- function(page_i) {
  idx        <- ((page_i - 1) * panels_per_page + 1):min(page_i * panels_per_page, length(all_panels))
  page_panels <- all_panels[idx]
  # pad the last page to a full 3x2 grid with empty placeholders so
  # wrap_plots() lays out a consistent 3-row, 2-column grid throughout
  if (length(page_panels) < panels_per_page) {
    page_panels <- c(page_panels,
                      rep(list(plot_spacer()), panels_per_page - length(page_panels)))
  }
  wrap_plots(page_panels, ncol = 2, nrow = 3) +
    plot_annotation(tag_levels = "A") &
    theme(plot.tag = element_text(face = "bold", size = 14))
}

pages_test_retest_param <- map(1:n_pages, build_page)

# PDF-only - no PNG. ASSUMED[deviation from EXPORT_STANDARD.md's usual dual
# PDF+PNG export]: a multi-page composite has no single-image PNG equivalent,
# matching plot_clinical_report.R's own pdf(); for(...) print(...); dev.off()
# pattern for its own multi-page output.
pdf(file.path(output_dir, "test_retest_param_scatter.pdf"), width = 10, height = 8)
for (page_i in seq_len(n_pages)) print(pages_test_retest_param[[page_i]])
dev.off()
