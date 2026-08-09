#### FILTER BAD TRIALS: LIKERT ####

likert <- read_csv(file.path(raw_dir, "likert.csv"), show_col_types = FALSE)

pairwise_for_exclusion <- read_csv(file.path(raw_dir, "pairwise.csv"), show_col_types = FALSE) |>
  select(participant, window_status)

#### PARTICIPANT-LEVEL EXCLUSION ####
# Excluded if: 2 or more window aborts (likert or pairwise), failed the
# attention check (item_phq_number == "attn_check": "I participated in the
# Olympic Games of 1974", correct answer is always "Not at all" / score 0),
# or did not submit a session in both wave 1 (first_wave) and wave 2 (second_wave)

window_aborts <- bind_rows(
  likert |> select(participant, window_status),
  pairwise_for_exclusion
) |>
  group_by(participant) |>
  summarise(n_window_aborted = sum(window_status != "ok", na.rm = TRUE), .groups = "drop")

failed_attn_check <- likert |>
  filter(item_phq_number == "attn_check", likert_response != 0) |>
  distinct(participant) |>
  pull(participant)

cat("Participants failing attention check:", length(failed_attn_check), "\n")

participant_waves <- bind_rows(
  likert |> select(participant, wave),
  read_csv(file.path(raw_dir, "pairwise.csv"), show_col_types = FALSE) |> select(participant, wave)
) |>
  distinct(participant, wave)

participants_both_waves <- participant_waves |>
  group_by(participant) |>
  summarise(n_waves = n_distinct(wave), .groups = "drop") |>
  filter(n_waves == 2) |>
  pull(participant)

missing_wave_participants <- participant_waves |>
  distinct(participant) |>
  filter(!participant %in% participants_both_waves) |>
  pull(participant)

cat("Participants missing a session in wave 1 or wave 2:",
    length(missing_wave_participants), "\n")

excluded_participants <- Reduce(union, list(
  window_aborts |> filter(n_window_aborted >= 2) |> pull(participant),
  failed_attn_check,
  missing_wave_participants
))

cat("Participants excluded:", length(excluded_participants),
    "of", nrow(window_aborts), "\n")

#### APPLY PARTICIPANT EXCLUSION ####

likert_processed <- likert |>
  filter(!participant %in% excluded_participants, item_phq_number != "attn_check")

cat("likert:", nrow(likert), "->", nrow(likert_processed),
    "rows (", nrow(likert) - nrow(likert_processed), "removed )\n")

#### FILTER TRIALS WHERE THE PARTICIPANT LEFT THE WINDOW ####

n_likert_before_window <- nrow(likert_processed)

likert_processed <- likert_processed |>
  filter(window_status == "ok")

n_likert_after_window <- nrow(likert_processed)

cat("likert: dropped", n_likert_before_window - n_likert_after_window,
    "trials with window_status != \"ok\" (", n_likert_after_window, "remaining )\n")

#### FILTER TRIALS WITH IMPLAUSIBLE RT ####

likert_processed <- likert_processed |>
  filter(rt >= 200, rt <= 10000)

cat("likert: dropped", n_likert_after_window - nrow(likert_processed),
    "trials with rt < 200ms or rt > 10000ms (", nrow(likert_processed), "remaining )\n")

write_csv(likert_processed, file.path(processed_dir, "likert_processed.csv"))
