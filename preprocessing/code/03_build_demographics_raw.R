#### LOAD PROLIFIC EXPORT ####

# Hardcoded to the tracked export - a second, untracked
# prolific_demographic_export_*.csv also sits in collected_dir and must not be read
demographic_file <- file.path(collected_dir, "prolific_demographic_export_6a65d1787d10f371b96ad43c.csv")

prolific_export <- read_csv(demographic_file, show_col_types = FALSE)

participant_key <- read_csv(
  file.path(artifacts_dir, "data_raw.csv"),
  show_col_types = FALSE,
  guess_max      = Inf
) |>
  distinct(participant)

#### BUILD DEMOGRAPHICS ####

demographics_raw <- prolific_export |>
  select(
    participant          = `Participant id`,
    age                  = Age,
    sex                  = Sex,
    ethnicity_simplified = `Ethnicity simplified`,
    country_of_residence = `Country of residence`,
    student_status       = `Student status`,
    employment_status    = `Employment status`,
    time_taken           = `Time taken`
  ) |>
  inner_join(participant_key, by = "participant") |>
  arrange(participant)

demographics_file <- file.path(raw_dir, "demographic.csv")
write_csv(demographics_raw, demographics_file)

#### VALIDATION SUMMARY ####

unmatched_pid <- setdiff(prolific_export$`Participant id`, participant_key$participant)
missing_task_demographics <- setdiff(participant_key$participant, demographics_raw$participant)

cat("demographic.csv:", nrow(demographics_raw), "participants of",
    nrow(prolific_export), "Prolific submissions\n")
cat("Prolific submissions with no session data:", length(unmatched_pid), "\n")
cat("Session participants with no demographics:", length(missing_task_demographics), "\n")
print(colSums(is.na(demographics_raw)))
