#### BUILD ONE WAVE'S LADDER (B) PANEL ####
# ASSUMED[panel A (plain-text header) removed from the clinical report and had
# no other caller]: build_panel_a is removed as dead code rather than kept
# unused, per the constitution's cleanliness preference.

pal_likert    <- c("Not at all"              = "#DDDDDD",
                    "Several days"            = "#88CCEE",
                    "More than half the days" = "#4477AA",
                    "Nearly every day"        = "#AA3377")
likert_labels <- c("0" = "Not at all", "1" = "Several days",
                    "2" = "More than half the days", "3" = "Nearly every day")

build_panel_b <- function(pid, ladder_wave, burden_wave) {
  df_l <- ladder_wave |>
    filter(participant == pid) |>
    arrange(position) |>
    mutate(y = n() - position + 1,
           likert_label = factor(likert_labels[as.character(likert_response)],
                                  levels = likert_labels))

  df_tier_bands <- df_l |>
    group_by(tier) |>
    summarise(ymin = min(y) - 0.5, ymax = max(y) + 0.5, .groups = "drop") |>
    mutate(fill = colorRampPalette(c("#EE6677", "#CCBB44", "#4477AA"))(n()),
           label = if_else(tier == 1, "Tier 1\n(most\nburdensome)",
                            paste0("Tier ", tier)))

  thr <- burden_wave |> filter(participant == pid)

  # clamp the ladder's x-range to the threshold CI only when the threshold is
  # actually drawn - a never-skipped subject's tau is unidentified and its CI
  # can run arbitrarily wide, which would otherwise stretch the axis
  x_lo    <- if (thr$never_skipped) min(df_l$.lower) else min(df_l$.lower, thr$thr_lo)
  x_hi    <- if (thr$never_skipped) max(df_l$.upper) else max(df_l$.upper, thr$thr_hi)
  strip_x <- x_lo - 0.10 * (x_hi - x_lo)
  tier_x  <- x_hi + 0.10 * (x_hi - x_lo)

  p_b <- ggplot(df_l) +
    geom_rect(data = df_tier_bands,
              aes(xmin = -Inf, xmax = Inf, ymin = ymin, ymax = ymax),
              fill = df_tier_bands$fill, alpha = 0.10) +
    geom_segment(aes(x = .lower, xend = .upper, y = y, yend = y),
                 colour = "grey55", linewidth = 1) +
    geom_point(aes(x = u, y = y), colour = "grey20", size = 3) +
    geom_tile(aes(x = strip_x, y = y, fill = likert_label),
              width = 0.05 * (x_hi - x_lo), height = 0.8) +
    geom_text(data = df_tier_bands,
              aes(x = tier_x, y = (ymin + ymax) / 2, label = label),
              hjust = 0, size = 2.8, fontface = "bold", colour = "grey35",
              lineheight = 0.9) +
    scale_fill_manual(values = pal_likert, drop = FALSE, name = "self-rated\nfrequency") +
    scale_y_continuous(breaks = df_l$y, labels = df_l$item_short) +
    scale_x_continuous(breaks = NULL, expand = expansion(mult = c(0.08, 0.24))) +
    theme_minimal(base_size = 11) +
    theme(panel.grid      = element_blank(),
          axis.line.x     = element_line(colour = "grey30"),
          axis.title.y    = element_blank(),
          legend.position = "bottom",
          legend.title    = element_text(size = 8)) +
    labs(x = "relative burden (median, 90% HDI)",
         caption = "positions are relative to this person's own symptoms")

  if (!thr$never_skipped) {
    p_b <- p_b +
      annotate("rect", xmin = thr$thr_lo, xmax = thr$thr_hi, ymin = -Inf, ymax = Inf,
                fill = "#661100", alpha = 0.12) +
      geom_vline(xintercept = thr$thr, linetype = "dashed", colour = "#661100", linewidth = 0.8)
  } else {
    p_b <- p_b +
      annotate("text", x = strip_x, y = max(df_l$y) + 1.2,
                label = "burden threshold sits below every symptom",
                hjust = 0, size = 2.6, fontface = "italic", colour = "#661100") +
      # ASSUMED[not required by spec, added for informativeness]: annotate the
      # one-sided upper bound on thr (thr_hi) since thr/thr_lo are unidentified
      geom_vline(xintercept = thr$thr_hi, linetype = "dotted", colour = "#661100", linewidth = 0.6)
  }

  p_b
}
