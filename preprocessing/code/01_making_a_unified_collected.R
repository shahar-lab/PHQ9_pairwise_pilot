#### COMBINE COLLECTED CSVs ####

# Session files live in per-wave subfolders - collected_dir itself also holds
# the Prolific demographic export, so we glob within each wave folder only
first_wave_files  <- list.files(file.path(collected_dir, "first_wave"), pattern = "_SESSION_.*\\.csv$", full.names = TRUE)
second_wave_files <- list.files(file.path(collected_dir, "second_wave"), pattern = "_SESSION_.*\\.csv$", full.names = TRUE)

first_wave_data  <- map_df(set_names(first_wave_files), read_csv, .id = "source_file")  |> mutate(wave = 1)
second_wave_data <- map_df(set_names(second_wave_files), read_csv, .id = "source_file") |> mutate(wave = 2)

combined_data <- bind_rows(first_wave_data, second_wave_data) |>
  rename(participant = prolific_pid) |>
  select(-participant_id)

data_raw_file <- file.path(artifacts_dir, "data_raw.csv")
write_csv(combined_data, data_raw_file)

cat("Combined", length(first_wave_files) + length(second_wave_files),
    "CSV files (", length(first_wave_files), "wave 1,", length(second_wave_files), "wave 2 ) into",
    data_raw_file, "\n")
