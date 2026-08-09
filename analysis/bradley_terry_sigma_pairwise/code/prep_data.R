#### PREPARE STAN DATA (SHARED LOOKUPS + PER-WAVE STAN_DATA) ####
# The data block is unchanged from the flex_sd model, so this script is a direct port.

df_likert   <- read_csv(file.path(data_path, "likert_processed.csv"), show_col_types = FALSE)
df_pairwise <- read_csv(file.path(data_path, "pairwise_processed.csv"), show_col_types = FALSE)

# ASSUMED[artifact trial p3j7wasb/window_status=="left" no longer exists under the
# `participant` key]: no rows dropped for this reason; skipped==TRUE trials kept, coded choice=3.
df_pairwise <- df_pairwise |>
  mutate(choice = case_when(chosen_side == "left"  ~ 1L,
                             chosen_side == "right" ~ 2L,
                             chosen_side == "skip"  ~ 3L))

# subject index 1..9 and item index 1..15 shared across both waves so the same
# person/item maps to the same index in both fits
df_subject_lookup <- df_pairwise |>
  distinct(participant) |>
  arrange(participant) |>
  mutate(subject = row_number())

item_ids <- sort(union(df_pairwise$left_item, df_pairwise$right_item))
stopifnot(identical(as.integer(item_ids), seq_along(item_ids)))

df_item_lookup <- bind_rows(
  df_pairwise |> select(item = left_item, item_phq_text = left_item_phq_text),
  df_pairwise |> select(item = right_item, item_phq_text = right_item_phq_text)
) |>
  distinct() |>
  arrange(item)

write_csv(df_subject_lookup, file.path(artifacts_dir, "subject_lookup.csv"))
write_csv(df_item_lookup, file.path(artifacts_dir, "item_lookup.csv"))

df_pairwise <- df_pairwise |> left_join(df_subject_lookup, by = "participant")

build_stan_data <- function(df_wave) {
  list(
    N_trials   = nrow(df_wave),
    N_subjects = nrow(df_subject_lookup),
    N_options  = max(item_ids),
    subject    = df_wave$subject,
    offer_A    = df_wave$left_item,
    offer_B    = df_wave$right_item,
    choice     = df_wave$choice
  )
}

df_pairwise_wave1 <- df_pairwise |> filter(wave == 1)
df_pairwise_wave2 <- df_pairwise |> filter(wave == 2)

stan_data_wave1 <- build_stan_data(df_pairwise_wave1)
stan_data_wave2 <- build_stan_data(df_pairwise_wave2)
