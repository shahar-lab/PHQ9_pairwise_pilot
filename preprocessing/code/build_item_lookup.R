#### BUILD ITEM CODE -> INTEGER LOOKUP ####

data_raw_file <- file.path(raw_dir, "data_raw.csv")
data_raw <- read_csv(data_raw_file, show_col_types = FALSE, guess_max = Inf)

# ASSUMED[ISI item order confirmed from data/raw/data_raw.csv]: likert phase now carries
# item_number codes "1"-"8" (ISI items) plus "attn_check", replacing the old 16-code PHQ-9 scheme
item_order <- c("1", "2", "3", "4", "5", "6", "7", "8", "attn_check")

item_text_lookup <- data_raw |>
  filter(!is.na(phase) & phase == "likert") |>
  distinct(item_code = as.character(item_number), item_text)

item_lookup <- tibble(item_code = item_order) |>
  left_join(item_text_lookup, by = "item_code") |>
  mutate(item = row_number())

write_csv(item_lookup, file.path(raw_dir, "item_lookup.csv"))

cat("Saved item lookup (", nrow(item_lookup), "items ) to",
    file.path(raw_dir, "item_lookup.csv"), "\n")
