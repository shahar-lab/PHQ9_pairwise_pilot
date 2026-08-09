#### BUILD ONE WAVE'S PANEL COLUMN (A/B/C/D) FOR THE CLINICAL REPORT ####

pal_band <- c("Minimal"           = "#B8B8B8",
              "Mild"              = "#CCBB44",
              "Moderate"          = "#EE8866",
              "Moderately severe" = "#EE6677",
              "Severe"            = "#994455")

build_panel_c <- function(pid, severity_wave) {
  sev <- severity_wave |> filter(participant == pid)

  df_bands_rect <- severity_bands |> mutate(band = factor(band, levels = severity_bands$band))
  df_grad <- if (sev$total_se > 0) {
    tibble(yy = seq(max(0, sev$likert_total - 3 * sev$total_se),
                    min(45, sev$likert_total + 3 * sev$total_se),
                    length.out = 200)) |>
      mutate(a = dnorm(yy, sev$likert_total, sev$total_se), a = a / max(a) * 0.85)
  } else NULL

  ggplot() +
    geom_rect(data = df_bands_rect,
              aes(xmin = 0.7, xmax = 1.3, ymin = lower - 0.5, ymax = upper + 0.5),
              fill = pal_band[as.character(df_bands_rect$band)], alpha = 0.30) +
    geom_text(data = df_bands_rect,
              aes(x = 1.38, y = (lower + upper) / 2, label = band),
              hjust = 0, size = 2.6, colour = "grey40") +
    {if (!is.null(df_grad))
      geom_tile(data = df_grad, aes(x = 1, y = yy, alpha = a), width = 0.6, fill = "#4477AA")} +
    scale_alpha_identity() +
    annotate("segment", x = 0.7, xend = 1.3, y = sev$likert_total, yend = sev$likert_total,
             colour = "grey10", linewidth = 1.1) +
    annotate("text", x = 0.62, y = sev$likert_total, label = sev$likert_total,
             hjust = 1, fontface = "bold", size = 3.4) +
    scale_y_continuous(limits = c(-0.5, 45.5), breaks = c(0, 45), expand = c(0, 0)) +
    coord_cartesian(xlim = c(0.35, 2.35), clip = "off") +
    theme_minimal(base_size = 11) +
    theme(panel.grid = element_blank(), axis.text.x = element_blank(), axis.title.x = element_blank()) +
    labs(y = "overall depression (likert sum score)")
}

# Panel D: symptom differentiation = sigma_u, median + 90% CI. Unlike the source's
# ordering-consistency panel this is NOT a probability, so there is no 50% chance
# anchor; the axis is the sample's own pooled sigma_u range with the tertile cuts
# used by the verdict drawn in as reference marks.
sigma_u_axis_limits <- range(df_sigma_u_pooled$sigma_u_median, na.rm = TRUE)

build_panel_d <- function(pid, consistency_wave) {
  cons <- consistency_wave |> filter(participant == pid)

  x_lo <- min(sigma_u_axis_limits[1], cons$sigma_u_lo, na.rm = TRUE)
  x_hi <- max(sigma_u_axis_limits[2], cons$sigma_u_hi, na.rm = TRUE)
  pad  <- 0.08 * (x_hi - x_lo)

  ggplot() +
    annotate("segment", x = x_lo, xend = x_hi, y = 0, yend = 0,
             colour = "grey85", linewidth = 6, lineend = "round") +
    annotate("segment", x = cons$sigma_u_lo, xend = cons$sigma_u_hi, y = 0, yend = 0,
             colour = "#4477AA", linewidth = 6, lineend = "round") +
    annotate("point", x = cons$sigma_u_median, y = 0, size = 4, colour = "grey20") +
    annotate("text", x = cons$sigma_u_median, y = 0.75,
             label = sprintf("%.2f", cons$sigma_u_median), fontface = "bold", size = 3.8) +
    annotate("segment", x = sigma_u_cuts, xend = sigma_u_cuts, y = -0.35, yend = 0.35,
             colour = "grey45", linetype = "dotted", linewidth = 0.5) +
    annotate("text", x = x_lo, y = -0.85, label = "less\ndifferentiation",
             hjust = 0, size = 2.7, colour = "grey40", lineheight = 0.9) +
    annotate("text", x = x_hi, y = -0.85, label = "more\ndifferentiation",
             hjust = 1, size = 2.7, colour = "grey40", lineheight = 0.9) +
    annotate("text", x = (x_lo + x_hi) / 2, y = 1.7,
             label = "Symptom differentiation (sigma_u, 90% CI)", size = 3.2, colour = "grey20") +
    coord_cartesian(xlim = c(x_lo - pad, x_hi + pad), ylim = c(-1.4, 2.1)) +
    theme_void()
}

build_wave_column <- function(pid, ladder_wave, severity_wave, consistency_wave,
                               burden_wave) {
  p_b <- build_panel_b(pid, ladder_wave, burden_wave)
  p_c <- build_panel_c(pid, severity_wave)
  p_d <- build_panel_d(pid, consistency_wave)

  ((p_b + p_c + plot_layout(widths = c(3.2, 1))) / p_d) +
    plot_layout(heights = c(4, 1))
}
