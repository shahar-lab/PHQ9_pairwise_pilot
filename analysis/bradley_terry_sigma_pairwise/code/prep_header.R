#### PREP CLINICAL REPORT HEADER TEXT (PER WAVE) ####

prep_header <- function(severity_wave, consistency_wave, burden_wave, time_label) {
  map_dfr(df_subject_lookup$participant, function(pid) {
    sev  <- severity_wave |> filter(participant == pid)
    cons <- consistency_wave |> filter(participant == pid)
    thr  <- burden_wave |> filter(participant == pid)

    minimal_note <- if (sev$band == "Minimal")
      "Note: minimal overall burden - ladder shows relative ranking only" else NULL

    thr_line <- if (thr$never_skipped) {
      paste0("Burden threshold: never declined a pair - one-sided upper bound only (",
             thr$n_above, " of 15 symptoms clear the bar [", thr$n_above_lo, ", ", thr$n_above_hi, "])")
    } else {
      paste0("Burden threshold: ", thr$n_above, " of 15 symptoms clear the bar [",
             thr$n_above_lo, ", ", thr$n_above_hi, "] - ", thr$verdict)
    }

    tibble(participant = pid, header_text = paste(c(
      paste0(time_label, " - Participant ", pid),
      "",
      paste0("Overall severity: ", toupper(sev$band),
             "  (likert total ", sev$likert_total, "/45)"),
      # consistency is sigma_u itself, printed on the utility scale with its 90% CI
      paste0("Symptom differentiation (sigma_u): ",
             sprintf("%.2f [%.2f, %.2f]", cons$sigma_u_median, cons$sigma_u_lo, cons$sigma_u_hi),
             " - ", cons$verdict),
      thr_line,
      minimal_note), collapse = "\n"))
  })
}

header_wave1 <- prep_header(severity_wave1, consistency_wave1, burden_wave1, "Time 1")
header_wave2 <- prep_header(severity_wave2, consistency_wave2, burden_wave2, "Time 2")

# ASSUMED[no plotting consumer remains once the header panel is removed from
# the clinical report]: keep prep_header.R computing and write its per-subject
# summary text as a CSV artifact, since the underlying data (not just the
# panel) still has independent value.
write_csv(header_wave1, file.path(artifacts_dir, "header_summary_wave1.csv"))
write_csv(header_wave2, file.path(artifacts_dir, "header_summary_wave2.csv"))
