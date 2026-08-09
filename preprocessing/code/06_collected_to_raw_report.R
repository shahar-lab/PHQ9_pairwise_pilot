#### COLLECTED-TO-RAW REPORT ####

raw_tables <- list(
  data_raw    = read_csv(file.path(artifacts_dir, "data_raw.csv"), show_col_types = FALSE, guess_max = Inf),
  demographic = read_csv(file.path(raw_dir, "demographic.csv"), show_col_types = FALSE),
  likert      = read_csv(file.path(raw_dir, "likert.csv"),      show_col_types = FALSE),
  pairwise    = read_csv(file.path(raw_dir, "pairwise.csv"),    show_col_types = FALSE),
  item_lookup = read_csv(file.path(raw_dir, "item_lookup.csv"), show_col_types = FALSE)
)

collected_files <- c(
  list.files(file.path(collected_dir, "first_wave"),  pattern = "_SESSION_.*\\.csv$", full.names = TRUE),
  list.files(file.path(collected_dir, "second_wave"), pattern = "_SESSION_.*\\.csv$", full.names = TRUE)
)
n_collected_rows <- collected_files |> map_int(~ nrow(read_csv(.x, show_col_types = FALSE))) |> sum()

column_summary_table <- function(tbl) {
  map_dfr(names(tbl), function(col_name) {
    col_values <- tbl[[col_name]]
    example <- if (is.numeric(col_values)) {
      paste0(round(min(col_values, na.rm = TRUE), 2), " to ", round(max(col_values, na.rm = TRUE), 2))
    } else {
      paste(head(sort(unique(na.omit(col_values))), 5), collapse = ", ")
    }
    tibble(column = col_name, example = example)
  })
}

md_table <- function(df) {
  header <- paste0("| ", paste(names(df), collapse = " | "), " |")
  sep    <- paste0("| ", paste(rep("---", ncol(df)), collapse = " | "), " |")
  rows   <- apply(df, 1, function(r) paste0("| ", paste(r, collapse = " | "), " |"))
  paste(c(header, sep, rows), collapse = "\n")
}

row_summary <- tibble(
  Metric = c("Rows kept (data_raw.csv)", "Rows dropped (housekeeping)", "Participants kept"),
  Value  = c(
    nrow(raw_tables$data_raw),
    n_collected_rows - nrow(raw_tables$data_raw),
    n_distinct(raw_tables$data_raw$participant)
  )
)

sections <- c(
  "# Collected -> Raw Report", "",
  "## Rows", "", md_table(row_summary), ""
)

for (tbl_name in names(raw_tables)) {
  sections <- c(
    sections,
    paste0("## Columns in `", tbl_name, ".csv`"), "",
    md_table(column_summary_table(raw_tables[[tbl_name]])), ""
  )
}

writeLines(sections, file.path(output_dir, "collected-to-raw-report.md"))

cat("Wrote collected-to-raw-report.md\n")
