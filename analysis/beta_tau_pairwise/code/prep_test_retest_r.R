#### PREPARE PER-PARTICIPANT TEST-RETEST r FOR UTILITY AND LIKERT ####

# same nine colours and same beta-ordering as plot_utility_scatter.R, so a colour
# means the same person in both figures
tol_muted <- c("#332288", "#117733", "#44AA99", "#88CCEE",
               "#DDCC77", "#CC6677", "#AA4499", "#882255", "#999933")

# df_subject_lookup is the authoritative participant set; wave-1 beta only orders the
# palette, so it is joined in with left_join and cannot drop anyone
df_participant_colour <- df_subject_lookup |>
  left_join(post_wave1$beta_median, by = "participant") |>
  rename(beta_median_t1 = beta_median) |>
  arrange(desc(beta_median_t1)) |>
  mutate(colour = tol_muted[row_number()])

stopifnot(setequal(df_participant_colour$participant, df_subject_lookup$participant),
          nrow(df_participant_colour) <= length(tol_muted),
          !any(is.na(df_participant_colour$colour)))

participant_levels  <- df_participant_colour$participant
participant_palette <- setNames(df_participant_colour$colour, participant_levels)
subject_labels      <- setNames(as.character(df_participant_colour$subject), participant_levels)

# Two participants are missing Likert rows for some items (rows absent, not NA),
# while the posterior gives utilities for every participant x item. Approved
# handling: restrict both measures to each participant's paired item set - the
# items that participant answered in both waves - derived once here and applied to
# both measures, so the two coordinates of a participant's point rest on identical
# items. All 9 participants stay in.
df_item_pairs <- df_likert |>
  filter(item <= n_items, wave %in% c(1, 2)) |>
  distinct(participant, wave, item) |>
  count(participant, item, name = "n_waves") |>
  filter(n_waves == 2, participant %in% participant_levels) |>
  select(participant, item)

df_utility_paired <- post_wave1$u_median |>
  select(participant, item, value_t1 = u_median) |>
  inner_join(post_wave2$u_median |> select(participant, item, value_t2 = u_median),
             by = c("participant", "item")) |>
  inner_join(df_item_pairs, by = c("participant", "item"))

df_likert_paired <- df_likert |>
  filter(wave == 1, item <= n_items) |>
  select(participant, item, value_t1 = likert_response) |>
  inner_join(df_likert |> filter(wave == 2, item <= n_items) |>
               select(participant, item, value_t2 = likert_response),
             by = c("participant", "item")) |>
  inner_join(df_item_pairs, by = c("participant", "item"))

stopifnot(nrow(df_utility_paired) == nrow(df_item_pairs),
          nrow(df_likert_paired) == nrow(df_item_pairs),
          setequal(paste(df_utility_paired$participant, df_utility_paired$item),
                   paste(df_likert_paired$participant, df_likert_paired$item)))

df_retest_r <- bind_rows(utility = df_utility_paired, likert = df_likert_paired,
                         .id = "measure") |>
  group_by(measure, participant) |>
  summarise(pearson_r      = cor(value_t1, value_t2, method = "pearson"),
            n_paired_items = n(),
            .groups        = "drop")

# ASSUMED[no minimum item count or variance criterion given]: require at least 3
# paired items and a defined r for both measures of every participant, so a
# constant wave - where cor() returns NA with a zero-standard-deviation warning -
# stops the pipeline instead of silently dropping that participant's point.
# The 0..1 bound exists because the figure's axes are zoomed to 0..1: a negative
# correlation would fall off the canvas, so it must fail here instead.
stopifnot(all(df_retest_r$n_paired_items >= 3),
          !any(is.na(df_retest_r$pearson_r)),
          all(df_retest_r$pearson_r >= 0 & df_retest_r$pearson_r <= 1))

df_plot <- df_retest_r |>
  pivot_wider(names_from = measure, values_from = c(pearson_r, n_paired_items)) |>
  rename(n_paired_items = n_paired_items_likert) |>
  mutate(participant = factor(participant, levels = participant_levels))

stopifnot(nrow(df_plot) == length(participant_levels),
          !any(duplicated(df_plot$participant)),
          setequal(df_plot$participant, df_subject_lookup$participant),
          all(df_plot$n_paired_items == df_plot$n_paired_items_utility),
          length(df_plot$pearson_r_likert) == length(df_plot$pearson_r_utility),
          !any(is.na(df_plot$pearson_r_likert)),
          !any(is.na(df_plot$pearson_r_utility)))

write_csv(df_plot, file.path(artifacts_dir, "test_retest_r_per_participant.csv"))
