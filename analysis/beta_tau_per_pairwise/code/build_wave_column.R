#### BUILD ONE WAVE'S PANEL COLUMN (B/C/D) FOR THE CLINICAL REPORT ####

# ASSUMED[no exact light-hue endpoint given for the Mild->Severe ramp]: the
# ramp's light end is the same "#CC3311" hue (grad_hi, defined in
# build_wave_panels.R and reused here for cross-panel consistency) blended
# toward white, so the whole 4-step ramp is one genuinely perceptually
# ordered hue rather than 4 hand-picked colors; Minimal stays the existing
# neutral gray
band_ramp_light <- colorRampPalette(c("white", grad_hi))(10)[3]
band_ramp       <- colorRampPalette(c(band_ramp_light, grad_hi))(4)

pal_band <- c("Minimal"           = "#B8B8B8",
              "Mild"              = band_ramp[1],
              "Moderate"          = band_ramp[2],
              "Moderately severe" = band_ramp[3],
              "Severe"            = band_ramp[4])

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

build_panel_d <- function(pid, consistency_wave) {
  cons <- consistency_wave |> filter(participant == pid)

  if (is.na(cons$ordering_consistency)) {
    return(
      ggplot() +
        annotate("text", x = 0.75, y = 0.4,
                 label = "consistency undefined\n(every pair skipped)",
                 size = 2.9, fontface = "italic", colour = "grey40", lineheight = 0.9) +
        annotate("text", x = 0.75, y = 1.7, label = "Choice consistency", size = 3.2, colour = "grey20") +
        coord_cartesian(xlim = c(0.30, 1.04), ylim = c(-1.4, 2.1)) +
        theme_void()
    )
  }

  ggplot() +
    annotate("segment", x = 0.5, xend = 1, y = 0, yend = 0,
             colour = "grey85", linewidth = 6, lineend = "round") +
    annotate("segment", x = cons$ordering_cons_lo, xend = cons$ordering_cons_hi, y = 0, yend = 0,
             colour = "#4477AA", linewidth = 6, lineend = "round") +
    annotate("point", x = cons$ordering_consistency, y = 0, size = 4, colour = "grey20") +
    annotate("text", x = cons$ordering_consistency, y = 0.75,
             label = sprintf("%.0f%%", cons$ordering_consistency * 100), fontface = "bold", size = 3.8) +
    annotate("text", x = 0.5, y = -0.85, label = "random\n(50%)", size = 2.7, colour = "grey40", lineheight = 0.9) +
    annotate("text", x = 1, y = -0.85, label = "perfect\nconsistency (100%)", size = 2.7, colour = "grey40", lineheight = 0.9) +
    annotate("text", x = 0.75, y = 1.7, label = "Choice consistency", size = 3.2, colour = "grey20") +
    coord_cartesian(xlim = c(0.30, 1.04), ylim = c(-1.4, 2.1)) +
    theme_void()
}

build_wave_column <- function(pid, ladder_wave, severity_wave, consistency_wave,
                               burden_wave, perseveration_wave) {
  p_b <- build_panel_b(pid, ladder_wave, burden_wave, perseveration_wave)
  p_c <- build_panel_c(pid, severity_wave)
  p_d <- build_panel_d(pid, consistency_wave)

  ((p_b + p_c + plot_layout(widths = c(3.2, 1))) / p_d) +
    plot_layout(heights = c(4, 1))
}
