#### EXTRACT OPEN FEEDBACK ####

data_raw <- read_csv(file.path(artifacts_dir, "data_raw.csv"), show_col_types = FALSE)

feedback_raw <- data_raw |>
  filter(phase == "feedback") |>
  select(participant, session, feedback_text) |>
  arrange(participant)

feedback_file <- file.path(raw_dir, "feedback_raw.csv")
write_csv(feedback_raw, feedback_file)

cat("Wrote", nrow(feedback_raw), "feedback rows to", feedback_file, "\n")
