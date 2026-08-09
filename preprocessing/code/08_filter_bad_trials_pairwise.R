#### FILTER BAD TRIALS: PAIRWISE ####

pairwise <- read_csv(file.path(raw_dir, "pairwise.csv"), show_col_types = FALSE)

#### APPLY PARTICIPANT EXCLUSION ####
# excluded_participants computed in filter_bad_trials_likert.R (must run first)

pairwise_processed <- pairwise |>
  filter(!participant %in% excluded_participants)

cat("pairwise:", nrow(pairwise), "->", nrow(pairwise_processed),
    "rows (", nrow(pairwise) - nrow(pairwise_processed), "removed )\n")

#### FILTER TRIALS WHERE THE PARTICIPANT LEFT THE WINDOW ####

n_pairwise_before_window <- nrow(pairwise_processed)

pairwise_processed <- pairwise_processed |>
  filter(window_status == "ok")

n_pairwise_after_window <- nrow(pairwise_processed)

cat("pairwise: dropped", n_pairwise_before_window - n_pairwise_after_window,
    "trials with window_status != \"ok\" (", n_pairwise_after_window, "remaining )\n")

#### FILTER TRIALS WITH IMPLAUSIBLE RT ####

pairwise_processed <- pairwise_processed |>
  filter(rt >= 200, rt <= 10000)

cat("pairwise: dropped", n_pairwise_after_window - nrow(pairwise_processed),
    "trials with rt < 200ms or rt > 10000ms (", nrow(pairwise_processed), "remaining )\n")

write_csv(pairwise_processed, file.path(processed_dir, "pairwise_processed.csv"))
