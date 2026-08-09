#### MANUSCRIPT DATA TREATMENT PARAGRAPH ####

n_subj_raw        <- n_distinct(c(likert$participant, pairwise$participant))
n_missing_wave    <- length(missing_wave_participants)
n_quality_excluded <- length(setdiff(excluded_participants, missing_wave_participants))
n_subj_processed  <- n_distinct(c(likert_processed$participant, pairwise_processed$participant))
n_likert_trials   <- nrow(likert_processed)
n_pairwise_trials <- nrow(pairwise_processed)

paragraph <- paste0(
  "Data treatment. During data preprocessing, we first required that a ",
  "participant completed a session in both the first-wave (time1) and ",
  "second-wave (time2) data collections; of ", n_subj_raw, " participants who ",
  "completed at least one session, ", n_missing_wave, " completed only one ",
  "wave and were excluded on this basis. Among the remaining participants, we ",
  "examined the quality of the behavioral data. Poor quality was defined by ",
  "having either (a) 2 or more window-abort events (task window losing focus) ",
  "across the Likert and pairwise-comparison phases combined, or (b) failing ",
  "the attention check item (\"I participated in the Olympic Games of 1974\"), ",
  "for which the only correct response is the lowest scale option. ",
  n_quality_excluded, " participants were excluded on this basis, leaving ",
  n_subj_processed, " participants in the analyzed sample. From the remaining ",
  "participants, we additionally omitted individual trials in which the ",
  "participant left the task window (window_status != \"ok\"), and trials with ",
  "implausibly fast (< 200ms) or implausibly slow (> 10000ms) response times. ",
  "This resulted in ", n_likert_trials, " Likert trials and ", n_pairwise_trials,
  " pairwise-comparison trials retained for analysis."
)

writeLines(paragraph, file.path(output_dir, "data_treatment_paragraph.md"))

cat("Wrote data_treatment_paragraph.md\n")
