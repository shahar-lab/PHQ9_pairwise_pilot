#### PLOT CLINICAL REPORT ####

# ISI response scale confirmed from likert_response_lable in the data: 0-4,
# 5 levels (None / Mild / Moderate / Severe / Very Severe). Only 0-3 are
# directly observed for items 1-3 in this pilot; "Very Severe" is included for
# completeness since the ISI-7 scale defines it and other items (4-7) do show
# a value-4 response in the data.
likert_labels <- c("0" = "None", "1" = "Mild", "2" = "Moderate",
                   "3" = "Severe", "4" = "Very Severe")
# single flat accent colour for panel D's severity bar (replaces the old
# 4-colour pal_band fill); the density tile overlay uses a distinct hue
# ("#EE6677", tol_bright rose) so the two layers stay visually separable.
# marker_col (Okabe-Ito orange) is reserved for the likert_total marker line
# only, kept distinct from band_col/grad_col and from the grey15/white
# divider strokes so the marker never fuses with a nearby divider.
band_col   <- "#4477AA"
grad_col   <- "#EE6677"
marker_col <- "#E69F00"

# fixed 1x4 die-face layout for the likert dot cluster in panel B: 4 dots in a
# row, filled left-to-right up to likert_response (0-4)
dot_dx <- c(-1.5, -0.5, 0.5, 1.5)

pages <- list()

for (pid in df_subject_lookup$participant_id) {

  df_l <- df_ladder |>
    filter(participant_id == pid) |>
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

  cons <- df_consistency |> filter(participant_id == pid)
  sev  <- df_severity |> filter(participant_id == pid)
  thr  <- df_threshold |> filter(participant_id == pid)
  header_text <- paste0("Participant ", pid)

  x_lo    <- min(df_l$.lower)
  x_hi    <- max(df_l$.upper)
  strip_x <- x_lo - 0.10 * (x_hi - x_lo)
  tier_x  <- x_hi + 0.10 * (x_hi - x_lo)
  label_y  <- max(df_l$y) + 0.75
  # never_skipped participants have no data anchoring tau from below, so the
  # threshold is identified only as a loose upper bound - draw no line for
  # them regardless of where the (unreliable) median happens to fall.
  thr_on   <- !thr$never_skipped && thr$thr > x_lo
  thr_col  <- "#6B4C82"

  # one row per dot (4 dots per item, die-face style): dot is filled solid
  # black once its position index is within the item's likert_response count
  df_dots <- df_l |>
    select(y, likert_response) |>
    crossing(dot_i = 1:4) |>
    mutate(filled = dot_i <= likert_response,
           dot_x  = strip_x + dot_dx[dot_i] * 0.018 * (x_hi - x_lo))

  p_a <- ggplot() +
    annotate("text", x = 0, y = 0.5, label = header_text,
             hjust = 0, vjust = 0.5, size = 4.2, fontface = "bold") +
    coord_cartesian(xlim = c(0, 1), ylim = c(0, 1), clip = "off") +
    theme_void()

  p_b <- ggplot(df_l) +
    geom_rect(data = df_tier_bands,
              aes(xmin = -Inf, xmax = Inf, ymin = ymin, ymax = ymax),
              fill = df_tier_bands$fill, alpha = 0.10) +
    {if (thr_on) list(
      annotate("rect", xmin = max(thr$thr_lo, x_lo), xmax = min(thr$thr_hi, x_hi),
               ymin = -Inf, ymax = Inf, fill = thr_col, alpha = 0.12),
      annotate("segment", x = thr$thr, xend = thr$thr, y = -Inf, yend = Inf,
               colour = thr_col, linetype = "dashed", linewidth = 0.7),
      annotate("text", x = thr$thr, y = label_y, label = "burden threshold",
               colour = thr_col, size = 2.7, fontface = "bold", hjust = 0.5))} +
    {if (!thr_on)
      annotate("text", x = x_lo, y = label_y, colour = thr_col,
               label = "burden threshold sits below every symptom",
               size = 2.7, fontface = "italic", hjust = 0)} +
    geom_segment(aes(x = .lower, xend = .upper, y = y, yend = y),
                 colour = "grey55", linewidth = 1) +
    geom_point(aes(x = u, y = y), colour = "grey20", size = 3) +
    geom_point(data = df_dots, aes(x = dot_x, y = y, fill = filled),
               shape = 21, colour = "black", size = 2.1, stroke = 0.6) +
    geom_text(data = df_tier_bands,
              aes(x = tier_x, y = (ymin + ymax) / 2, label = label),
              hjust = 0, size = 3, fontface = "bold", colour = "grey35",
              lineheight = 0.9) +
    scale_fill_manual(values = c("TRUE" = "black", "FALSE" = "white"),
                      guide = "none") +
    scale_y_continuous(breaks = df_l$y, labels = df_l$item_short) +
    scale_x_continuous(breaks = NULL,
                       expand = expansion(mult = c(0.08, 0.24))) +
    theme_minimal(base_size = 12) +
    theme(panel.grid      = element_blank(),
          axis.line.x     = element_line(colour = "grey30"),
          axis.title.y    = element_blank()) +
    labs(x = "relative burden (median, 90% HDI)",
         caption = "positions are relative to this person's own symptoms; items within a tier are statistically tied\ndots = likert rating, 0-4 (filled = higher)")

  df_bands_rect <- severity_bands |>
    mutate(band = factor(band, levels = severity_bands$band))
  # divider lines at each severity-band boundary (midpoint between adjacent
  # bands' upper/lower, e.g. (7+8)/2 = 7.5), dropping the outer edges of the
  # full 0-28 bar since those aren't boundaries between two bands
  df_dividers <- tibble(y = head(df_bands_rect$upper, -1) + 0.5)
  df_grad <- if (sev$total_se > 0) {
    tibble(yy = seq(max(0, sev$likert_total - 3 * sev$total_se),
                    min(28, sev$likert_total + 3 * sev$total_se),
                    length.out = 200)) |>
      mutate(a = dnorm(yy, sev$likert_total, sev$total_se),
             a = a / max(a) * 0.85)
  } else NULL

  p_d <- ggplot() +
    geom_rect(data = df_bands_rect,
              aes(xmin = 0.7, xmax = 1.3, ymin = lower - 0.5,
                  ymax = upper + 0.5),
              fill = band_col, alpha = 0.55) +
    # density tile is drawn on top of the flat band but before the dividers
    # and band text, uses a distinct hue (grad_col) from band_col, and is
    # narrower (width 0.36 inside the 0.7-1.3 rect) so it reads as a cloud
    # sitting inside the bar rather than a second coat over the whole width
    {if (!is.null(df_grad))
      geom_tile(data = df_grad,
                aes(x = 1, y = yy, alpha = a),
                width = 0.36, fill = grad_col)} +
    scale_alpha_identity() +
    # dividers are drawn after the density tile so they stay visible
    # regardless of where the density cloud falls; dark outline colour plus
    # a thin white core keeps them legible against both the flat band and
    # the density tile
    geom_segment(data = df_dividers, aes(x = 0.7, xend = 1.3, y = y, yend = y),
                 colour = "grey15", linewidth = 1.4) +
    geom_segment(data = df_dividers, aes(x = 0.7, xend = 1.3, y = y, yend = y),
                 colour = "white", linewidth = 0.6) +
    geom_text(data = df_bands_rect,
              aes(x = 1.38, y = (lower + upper) / 2, label = band),
              hjust = 0, size = 2.3, colour = "grey40") +
    # marker line keeps its own colour (marker_col, distinct from the
    # grey15/white divider stroke) and extends beyond the 0.7-1.3 bar width
    # on both sides, so a marker landing next to a boundary differs from the
    # nearby divider in both hue and x-span and the two can't fuse into one
    # stroke even when they sit within ~1 unit of each other in y
    annotate("segment", x = 0.55, xend = 1.45, y = sev$likert_total,
             yend = sev$likert_total, colour = marker_col, linewidth = 1.1) +
    annotate("text", x = 0.46, y = sev$likert_total,
             label = sev$likert_total, hjust = 1, fontface = "bold",
             size = 3.6, colour = marker_col) +
    scale_y_continuous(limits = c(-0.5, 28.5), breaks = c(0, 28),
                       expand = c(0, 0)) +
    # ISI-7's longest band name ("No clinically significant insomnia") is well
    # past the PHQ version's longest ("Moderately severe"), so the right edge
    # is pushed out further to keep the label on-canvas instead of clipped.
    coord_cartesian(xlim = c(0.35, 3.15), clip = "off") +
    theme_minimal(base_size = 12) +
    theme(panel.grid   = element_blank(),
          axis.text.x  = element_blank(),
          axis.title.x = element_blank()) +
    labs(y = "overall insomnia (likert sum score)")

  p_c <- ggplot() +
    annotate("segment", x = 0.5, xend = 1, y = 0, yend = 0,
             colour = "grey85", linewidth = 6, lineend = "round") +
    annotate("segment", x = cons$cons_lo, xend = cons$cons_hi, y = 0, yend = 0,
             colour = "#4477AA", linewidth = 6, lineend = "round") +
    annotate("point", x = cons$consistency, y = 0, size = 4, colour = "grey20") +
    annotate("text", x = cons$consistency, y = 0.75,
             label = sprintf("%.0f%%", cons$consistency * 100),
             fontface = "bold", size = 4) +
    annotate("text", x = 0.5, y = -0.85, label = "random\n(50%)",
             size = 2.9, colour = "grey40", lineheight = 0.9) +
    annotate("text", x = 1, y = -0.85, label = "perfect\nconsistency (100%)",
             size = 2.9, colour = "grey40", lineheight = 0.9) +
    annotate("text", x = 0.75, y = 1.7, label = "Choice consistency",
             size = 3.4, colour = "grey20") +
    coord_cartesian(xlim = c(0.46, 1.04), ylim = c(-2.1, 2.1)) +
    theme_void()

  pages[[pid]] <- (p_a / (p_b + p_d + plot_layout(widths = c(3.2, 1))) /
                     p_c) +
    plot_layout(heights = c(0.4, 4, 1.15)) +
    plot_annotation(tag_levels = "A") &
    theme(plot.tag = element_text(face = "bold", size = 14))
}

pdf(file.path(output_dir, "clinical_report.pdf"), width = 11, height = 8)
for (pid in names(pages)) print(pages[[pid]])
dev.off()

for (pid in names(pages)) {
  ggsave(file.path(output_dir, paste0("clinical_report_", pid, ".png")),
         plot = pages[[pid]], width = 11, height = 8, dpi = 300, bg = "white")
}
