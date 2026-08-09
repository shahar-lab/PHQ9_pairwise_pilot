#### RAW-TO-PROCESSED REPORT ####

n_subj_raw       <- n_distinct(c(likert$participant, pairwise$participant))
n_subj_processed <- n_distinct(c(likert_processed$participant, pairwise_processed$participant))

quality_excluded_participants <- setdiff(excluded_participants, missing_wave_participants)
n_after_wave_filter <- n_subj_raw - length(missing_wave_participants)

participant_filter_log <- tibble(
  Criterion = c(
    "Start (raw)",
    "Missing a session in wave 1 or wave 2",
    "2+ window aborts or failed attention check (likert or pairwise)"
  ),
  Omitted   = c(0L, length(missing_wave_participants), length(quality_excluded_participants)),
  Remaining = c(n_subj_raw, n_after_wave_filter, n_subj_processed)
)

trial_filter_log <- tibble(
  Dataset   = rep(c("likert", "pairwise"), each = 2),
  Criterion = rep(c("Trial left the window (window_status != \"ok\")",
                     "Implausible rt (< 200ms or > 10000ms)"), times = 2),
  Omitted   = c(n_likert_before_window - n_likert_after_window,
                n_likert_after_window - nrow(likert_processed),
                n_pairwise_before_window - n_pairwise_after_window,
                n_pairwise_after_window - nrow(pairwise_processed)),
  Remaining = c(n_likert_after_window, nrow(likert_processed),
                n_pairwise_after_window, nrow(pairwise_processed))
)

md_table <- function(df) {
  header <- paste0("| ", paste(names(df), collapse = " | "), " |")
  sep    <- paste0("| ", paste(rep("---", ncol(df)), collapse = " | "), " |")
  rows   <- apply(df, 1, function(r) paste0("| ", paste(r, collapse = " | "), " |"))
  paste(c(header, sep, rows), collapse = "\n")
}

lines <- c(
  "# Raw -> Processed Report", "",
  "## Filter criteria and remaining participants", "",
  md_table(participant_filter_log), "",
  "## Trial-level filtering and remaining trials", "",
  md_table(trial_filter_log), ""
)

writeLines(lines, file.path(output_dir, "raw-to-processed-report.md"))

cat("Wrote raw-to-processed-report.md\n")
