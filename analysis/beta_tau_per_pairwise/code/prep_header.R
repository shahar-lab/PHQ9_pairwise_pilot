#### PREP CLINICAL REPORT HEADER TEXT (PER WAVE) ####

# per-subject rho/key_decay median + 90% CI, matching the [lo, hi] convention
# already used for thr_lo/thr_hi in prep_burden_threshold.R
prep_perseveration_summary <- function(fit) {
  rho_mat       <- fit$draws("rho", format = "draws_matrix")
  key_decay_mat <- fit$draws("key_decay", format = "draws_matrix")

  map_dfr(df_subject_lookup$subject, function(s) {
    rho_s       <- as.numeric(rho_mat[, sprintf("rho[%d]", s)])
    key_decay_s <- as.numeric(key_decay_mat[, sprintf("key_decay[%d]", s)])

    tibble(subject             = s,
           rho_median          = median(rho_s),
           rho_lo              = quantile(rho_s, 0.05),
           rho_hi              = quantile(rho_s, 0.95),
           key_decay_median    = median(key_decay_s),
           key_decay_lo        = quantile(key_decay_s, 0.05),
           key_decay_hi        = quantile(key_decay_s, 0.95))
  }) |>
    left_join(df_subject_lookup, by = "subject")
}

perseveration_wave1 <- prep_perseveration_summary(fit_wave1)
perseveration_wave2 <- prep_perseveration_summary(fit_wave2)

prep_header <- function(severity_wave, consistency_wave, burden_wave, perseveration_wave, time_label) {
  map_dfr(df_subject_lookup$participant, function(pid) {
    sev  <- severity_wave |> filter(participant == pid)
    cons <- consistency_wave |> filter(participant == pid)
    thr  <- burden_wave |> filter(participant == pid)
    per  <- perseveration_wave |> filter(participant == pid)

    minimal_note <- if (sev$band == "Minimal")
      "Note: minimal overall burden - ladder shows relative ranking only" else NULL

    thr_line <- if (thr$never_skipped) {
      paste0("Burden threshold: never declined a pair - one-sided upper bound only (",
             thr$n_above, " of 15 symptoms clear the bar [", thr$n_above_lo, ", ", thr$n_above_hi, "])")
    } else {
      paste0("Burden threshold: ", thr$n_above, " of 15 symptoms clear the bar [",
             thr$n_above_lo, ", ", thr$n_above_hi, "] - ", thr$verdict)
    }

    rho_line       <- sprintf("Perseveration (rho): %.2f [%.2f, %.2f]", per$rho_median, per$rho_lo, per$rho_hi)
    key_decay_line <- sprintf("Decay (key_decay): %.2f [%.2f, %.2f]",
                               per$key_decay_median, per$key_decay_lo, per$key_decay_hi)

    tibble(participant = pid, header_text = paste(c(
      paste0(time_label, " - Participant ", pid),
      "",
      paste0("Overall severity: ", toupper(sev$band),
             "  (likert total ", sev$likert_total, "/45)"),
      paste0("Choice consistency: ", sprintf("%.0f%%", cons$ordering_consistency * 100),
             " - ", cons$verdict),
      thr_line,
      rho_line,
      key_decay_line,
      minimal_note), collapse = "\n"))
  })
}

header_wave1 <- prep_header(severity_wave1, consistency_wave1, burden_wave1, perseveration_wave1, "Time 1")
header_wave2 <- prep_header(severity_wave2, consistency_wave2, burden_wave2, perseveration_wave2, "Time 2")

# ASSUMED[no plotting consumer remains once the header panel is removed from
# the clinical report]: keep prep_header.R computing and write its per-subject
# summary text as a CSV artifact, since the underlying data (not just the
# panel) still has independent value.
write_csv(header_wave1, file.path(artifacts_dir, "header_summary_wave1.csv"))
write_csv(header_wave2, file.path(artifacts_dir, "header_summary_wave2.csv"))
