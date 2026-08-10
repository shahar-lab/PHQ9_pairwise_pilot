#### COMBINE COLLECTED CSVs ####

# Session files only - collected_dir also holds the Prolific demographic export
csv_files <- list.files(collected_dir, pattern = "_SESSION_.*\\.csv$", full.names = TRUE)

# Read every column as character first - some columns (e.g. clickable_onset_ms)
# are blank/"null" in some files and numeric in others, so per-file type
# guessing produces mismatched types that bind_rows() cannot combine.
# jsPsych writes the literal string "null" for unset fields; treat it as NA
# here so numeric columns (e.g. rt) infer as numeric when re-read downstream.
combined_data <- map_df(
  csv_files, read_csv,
  col_types = cols(.default = col_character()),
  na = c("", "NA", "null"),
  .id = "source_file"
)

data_raw_file <- file.path(raw_dir, "data_raw.csv")
write_csv(combined_data, data_raw_file)

cat("Combined", length(csv_files), "CSV files into", data_raw_file, "\n")
