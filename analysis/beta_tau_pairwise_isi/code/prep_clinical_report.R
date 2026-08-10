#### PREP CLINICAL REPORT: LADDER ####

df_u_hdi <- df_u_draws |>
  group_by(subject, item) |>
  median_hdi(u, .width = 0.90) |>
  ungroup() |>
  left_join(df_subject_lookup, by = "subject") |>
  left_join(df_item_lookup, by = "item") |>
  left_join(df_likert |> select(participant_id, item, likert_response),
            by = c("participant_id", "item")) |>
  mutate(hdi_label = sprintf("[%.2f, %.2f]", .lower, .upper))

u_draws_mat    <- fit$draws("u_matrix", format = "draws_matrix")
beta_draws_mat <- fit$draws("beta", format = "draws_matrix")
tau_draws_mat  <- fit$draws("tau", format = "draws_matrix")

# Two distinct item counts: severity is scored from all 7 ISI-7 likert items,
# while the ladder/threshold logic below only ever sees the 3 items that
# appear in the pairwise task (df_item_lookup). Keeping them separate avoids
# silently filtering likert to 3 items or ranking 7 items on a 3-item ladder.
n_severity_items <- 7
n_pairwise_items <- nrow(df_item_lookup)
tier_threshold   <- 0.90

# ISI-7 standard severity classification: items scored 0-4 each, total 0-28
# (confirmed against data: likert_response ranges 0-4 for the 7 ISI items,
# item 8 has zero rows, item 9 is attn_check and excluded below).
severity_bands <- tibble(
  band  = c("No clinically significant insomnia", "Subthreshold insomnia",
            "Moderate clinical insomnia", "Severe clinical insomnia"),
  lower = c(0, 8, 15, 22),
  upper = c(7, 14, 21, 28))

df_severity <- df_likert |>
  filter(item <= n_severity_items) |>
  group_by(participant_id) |>
  summarise(likert_total = sum(likert_response),
            total_se     = sqrt(n_severity_items * var(likert_response)),
            .groups = "drop") |>
  rowwise() |>
  mutate(band = severity_bands$band[likert_total >= severity_bands$lower &
                                      likert_total <= severity_bands$upper]) |>
  ungroup()

df_item_short <- tibble(
  item = 1:3,
  item_short = c("Falling asleep", "Staying asleep", "Waking early"))

df_tiers <- map_dfr(df_subject_lookup$subject, function(s) {
  U      <- u_draws_mat[, sprintf("u_matrix[%d,%d]", s, seq_len(n_pairwise_items))]
  ord    <- order(apply(U, 2, median), decreasing = TRUE)
  Uo     <- U[, ord]
  p_next <- sapply(seq_len(n_pairwise_items - 1), function(k) mean(Uo[, k] > Uo[, k + 1]))
  ranks  <- t(apply(Uo, 1, function(x) rank(-x)))
  tibble(subject  = s,
         item     = ord,
         position = seq_len(n_pairwise_items),
         tier     = cumsum(c(1, as.integer(p_next >= tier_threshold))),
         rank_lo  = apply(ranks, 2, quantile, 0.05, type = 1),
         rank_hi  = apply(ranks, 2, quantile, 0.95, type = 1))
})

df_ladder <- df_u_hdi |>
  left_join(df_tiers, by = c("subject", "item")) |>
  left_join(df_severity, by = "participant_id") |>
  left_join(df_item_short, by = "item")
