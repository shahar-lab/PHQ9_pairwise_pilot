#### BUILD ONE WAVE'S LADDER (B) PANEL ####
# ASSUMED[panel A (plain-text header) removed from the clinical report and had
# no other caller]: build_panel_a is removed as dead code rather than kept
# unused, per the constitution's cleanliness preference - matching
# beta_tau_pairwise's build_wave_panels.R.

# ASSUMED[no exact hex given for the minimal/severe gradient endpoints]:
# minimal reuses the report's existing neutral blue ("#4477AA", already used
# for panel C/D's non-warm accents), severe is a saturated vermillion
# ("#CC3311") reused as the single warm hue for panel C's thermometer ramp
# (item 3 below), so panels B and C read as one consistent minimal->severe
# warm ramp across the report.
grad_lo <- "#4477AA"
grad_hi <- "#CC3311"

build_panel_b <- function(pid, ladder_wave, burden_wave, perseveration_wave) {
  df_l <- ladder_wave |>
    filter(participant == pid) |>
    arrange(position) |>
    mutate(y = n() - position + 1)

  thr <- burden_wave |> filter(participant == pid)
  per <- perseveration_wave |> filter(participant == pid)

  # clamp the ladder's x-range to the threshold CI only when the threshold is
  # actually drawn - a never-skipped subject's tau is unidentified and its CI
  # can run arbitrarily wide, which would otherwise stretch the axis
  x_lo    <- if (thr$never_skipped) min(df_l$.lower) else min(df_l$.lower, thr$thr_lo)
  x_hi    <- if (thr$never_skipped) max(df_l$.upper) else max(df_l$.upper, thr$thr_hi)
  strip_x <- x_lo - 0.10 * (x_hi - x_lo)

  # fine-grained background strip for the minimal->severe gradient (item 2):
  # a series of thin full-height rects along x, each a slightly different
  # fill, read together as a smooth continuous gradient
  df_grad_bg <- tibble(gx = seq(x_lo, x_hi, length.out = 200)) |>
    mutate(gx_w = (x_hi - x_lo) / 199)

  # ASSUMED[no exact spacing/sizing given]: 3 dots occupy the same margin
  # width the single likert tile used (0.05 * (x_hi - x_lo)), spaced
  # 0.028 * (x_hi - x_lo) apart center-to-center around strip_x
  dot_step   <- 0.028 * (x_hi - x_lo)
  df_dots <- df_l |>
    select(y, likert_response) |>
    crossing(dot_idx = 0:2) |>
    mutate(dot_x  = strip_x + (dot_idx - 1) * dot_step,
           filled = dot_idx < likert_response)

  # perseveration line, added to panel B's existing caption/margin area rather
  # than a new panel (per spec) - reuses the rho/key_decay medians + 90% CI
  # already computed in prep_header.R's prep_perseveration_summary(); the dot
  # legend note (item 1) is folded into the same caption rather than a
  # separate ggplot legend, since a 2-swatch filled/unfilled legend would not
  # explain the 0-of-3..3-of-3 count encoding as clearly as one line of text
  perseveration_caption <- sprintf(
    "self-rated frequency shown as 0-3 filled dots (dark = filled, light = unfilled)\npositions are relative to this person's own symptoms\nperseveration (rho): %.2f [%.2f, %.2f]  |  decay (key_decay): %.2f [%.2f, %.2f]",
    per$rho_median, per$rho_lo, per$rho_hi,
    per$key_decay_median, per$key_decay_lo, per$key_decay_hi)

  p_b <- ggplot(df_l) +
    geom_rect(data = df_grad_bg,
              aes(xmin = gx - gx_w / 2, xmax = gx + gx_w / 2, ymin = -Inf, ymax = Inf,
                  fill = gx),
              alpha = 0.14) +
    scale_fill_gradient(low = grad_lo, high = grad_hi, guide = "none") +
    geom_segment(aes(x = .lower, xend = .upper, y = y, yend = y),
                 colour = "grey55", linewidth = 1) +
    geom_point(aes(x = u, y = y), colour = "grey20", size = 3) +
    geom_point(data = df_dots, aes(x = dot_x, y = y, colour = filled), size = 1.8) +
    scale_colour_manual(values = c("TRUE" = "grey20", "FALSE" = "grey85"), guide = "none") +
    scale_y_continuous(breaks = df_l$y, labels = df_l$item_short) +
    scale_x_continuous(breaks = NULL, expand = expansion(mult = c(0.08, 0.06))) +
    theme_minimal(base_size = 11) +
    theme(panel.grid      = element_blank(),
          axis.line.x     = element_line(colour = "grey30"),
          axis.title.y    = element_blank(),
          plot.caption    = element_text(size = 7, lineheight = 1.1)) +
    labs(x = "relative burden (median, 90% HDI)",
         caption = perseveration_caption)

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
