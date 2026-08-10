#### FILTER BAD TRIALS AND SAVE PROCESSED DATA ####

likert <- read_csv(file.path(raw_dir, "likert.csv"), show_col_types = FALSE)
pairwise <- read_csv(file.path(raw_dir, "pairwise.csv"), show_col_types = FALSE)

#### PARTICIPANT-LEVEL EXCLUSION ####
# Excluded if: 2 or more window aborts (likert or pairwise)

window_aborts <- bind_rows(
  likert |> select(participant_id, window_status),
  pairwise |> select(participant_id, window_status)
) |>
  group_by(participant_id) |>
  summarise(n_window_aborted = sum(window_status != "ok", na.rm = TRUE), .groups = "drop")

skip_counts <- pairwise |>
  group_by(participant_id) |>
  summarise(n_skipped = sum(skipped, na.rm = TRUE), .groups = "drop")

participant_exclusion <- window_aborts |>
  left_join(skip_counts, by = "participant_id") |>
  mutate(
    excluded = n_window_aborted >= 2
  )

excluded_participants <- participant_exclusion |>
  filter(excluded) |>
  pull(participant_id)

cat("Participants excluded:", length(excluded_participants),
    "of", nrow(participant_exclusion), "\n")
if (length(excluded_participants) > 0) {
  print(participant_exclusion |> filter(excluded))
}

#### APPLY PARTICIPANT EXCLUSION ####

likert_after_participant <- likert |>
  filter(!participant_id %in% excluded_participants)

pairwise_after_participant <- pairwise |>
  filter(!participant_id %in% excluded_participants)

cat("likert:   ", nrow(likert), "->", nrow(likert_after_participant),
    "rows (", nrow(likert) - nrow(likert_after_participant), "removed )\n")
cat("pairwise: ", nrow(pairwise), "->", nrow(pairwise_after_participant),
    "rows (", nrow(pairwise) - nrow(pairwise_after_participant), "removed )\n")

#### TRIAL-LEVEL EXCLUSION ####
# Excluded if: rt < rt_min_ms (drops the trial, not the participant)

likert_processed <- likert_after_participant |>
  filter(rt >= rt_min_ms)

pairwise_processed <- pairwise_after_participant |>
  filter(rt >= rt_min_ms)

cat("likert:   ", nrow(likert_after_participant), "->", nrow(likert_processed),
    "rows (", nrow(likert_after_participant) - nrow(likert_processed), "fast-RT trials removed )\n")
cat("pairwise: ", nrow(pairwise_after_participant), "->", nrow(pairwise_processed),
    "rows (", nrow(pairwise_after_participant) - nrow(pairwise_processed), "fast-RT trials removed )\n")

write_csv(likert_processed, file.path(processed_dir, "likert_processed.csv"))
write_csv(pairwise_processed, file.path(processed_dir, "pairwise_processed.csv"))
