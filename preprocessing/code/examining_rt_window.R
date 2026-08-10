#### EXAMINING RT AND WINDOW-LEAVING BEHAVIOR (RAW, NO EXCLUSIONS) ####

likert <- read_csv(file.path(raw_dir, "likert.csv"), show_col_types = FALSE)
pairwise <- read_csv(file.path(raw_dir, "pairwise.csv"), show_col_types = FALSE)

#### RT SUMMARY: LIKERT ####

likert_rt <- likert |>
  group_by(participant_id) |>
  summarise(
    min_rt    = round(min(rt, na.rm = TRUE), 0),
    median_rt = round(median(rt, na.rm = TRUE), 0),
    mean_rt   = round(mean(rt, na.rm = TRUE), 0),
    max_rt    = round(max(rt, na.rm = TRUE), 0),
    sd_rt     = round(sd(rt, na.rm = TRUE), 0),
    .groups = "drop"
  )

#### RT SUMMARY: PAIRWISE ####

pairwise_rt <- pairwise |>
  group_by(participant_id) |>
  summarise(
    min_rt    = round(min(rt, na.rm = TRUE), 0),
    median_rt = round(median(rt, na.rm = TRUE), 0),
    mean_rt   = round(mean(rt, na.rm = TRUE), 0),
    max_rt    = round(max(rt, na.rm = TRUE), 0),
    sd_rt     = round(sd(rt, na.rm = TRUE), 0),
    .groups = "drop"
  )

#### WINDOW EXITS: LIKERT ####

likert_window <- likert |>
  arrange(participant_id, trial) |>
  group_by(participant_id) |>
  mutate(
    left_window = window_status == "left",
    exit_starts = left_window & !lag(left_window, default = FALSE)
  ) |>
  summarise(
    n_window_exits = sum(exit_starts),
    trials_left    = sum(left_window),
    time_away_s    = round(sum(window_left_ms, na.rm = TRUE) / 1000, 1),
    .groups = "drop"
  ) |>
  arrange(desc(n_window_exits))

#### WINDOW EXITS: PAIRWISE ####

pairwise_window <- pairwise |>
  arrange(participant_id, trial) |>
  group_by(participant_id) |>
  mutate(
    left_window = window_status == "left",
    exit_starts = left_window & !lag(left_window, default = FALSE)
  ) |>
  summarise(
    n_window_exits = sum(exit_starts),
    trials_left    = sum(left_window),
    time_away_s    = round(sum(window_left_ms, na.rm = TRUE) / 1000, 1),
    .groups = "drop"
  ) |>
  arrange(desc(n_window_exits))

#### BUILD PER-PARTICIPANT TABLES ####

likert_report   <- left_join(likert_rt, likert_window, by = "participant_id")
pairwise_report <- left_join(pairwise_rt, pairwise_window, by = "participant_id")

likert_file   <- file.path(output_dir, "examining_rt_window_likert.csv")
pairwise_file <- file.path(output_dir, "examining_rt_window_pairwise.csv")
write_csv(likert_report, likert_file)
write_csv(pairwise_report, pairwise_file)

#### ASSEMBLE PDF ####

pdf_file <- file.path(output_dir, "examining_rt_window.pdf")
pdf(pdf_file, width = 8.5, height = 11)

grid.newpage()
grid.table(likert_report, rows = NULL)

grid.newpage()
grid.table(pairwise_report, rows = NULL)

likert_rt_plot <- ggplot(likert, aes(x = rt)) +
  geom_histogram(bins = 40) +
  facet_wrap(~ participant_id, scales = "free_y") +
  labs(title = "RT distribution per participant - likert", x = "rt (ms)", y = "count")
print(likert_rt_plot)

pairwise_rt_plot <- ggplot(pairwise, aes(x = rt)) +
  geom_histogram(bins = 40) +
  facet_wrap(~ participant_id, scales = "free_y") +
  labs(title = "RT distribution per participant - pairwise", x = "rt (ms)", y = "count")
print(pairwise_rt_plot)

likert_rt_by_trial_plot <- ggplot(likert, aes(x = trial, y = rt)) +
  geom_line() +
  geom_point(size = 0.8) +
  facet_wrap(~ participant_id) +
  labs(title = "RT across trials per participant - likert", x = "trial", y = "rt (ms)")
print(likert_rt_by_trial_plot)

pairwise_rt_by_trial_plot <- ggplot(pairwise, aes(x = trial, y = rt)) +
  geom_line() +
  geom_point(size = 0.8) +
  facet_wrap(~ participant_id) +
  labs(title = "RT across trials per participant - pairwise", x = "trial", y = "rt (ms)")
print(pairwise_rt_by_trial_plot)

dev.off()

cat("Saved:", likert_file, "\n")
cat("Saved:", pairwise_file, "\n")
cat("Saved:", pdf_file, "\n")
