#### PREP CLINICAL REPORT DATA (PER WAVE) ####

tier_threshold <- 0.90
n_items        <- nrow(df_item_lookup)

severity_bands <- tibble(
  band  = c("Minimal", "Mild", "Moderate", "Moderately severe", "Severe"),
  lower = c(0, 9, 17, 25, 34),
  upper = c(8, 16, 24, 33, 45))

df_item_short <- tibble(
  item = 1:15,
  item_short = c("Little interest", "Feeling down", "Hopeless", "Insomnia",
                 "Oversleeping", "Fatigue", "Poor appetite", "Overeating",
                 "Bad about self", "Feeling a failure", "Let self down",
                 "Let family down", "Concentration", "Slowed down",
                 "Restless"))

prep_severity <- function(wave_val) {
  df_likert |>
    filter(wave == wave_val, item <= n_items) |>
    group_by(participant) |>
    summarise(likert_total = sum(likert_response),
              total_se     = sqrt(n_items * var(likert_response)),
              .groups = "drop") |>
    rowwise() |>
    mutate(band = severity_bands$band[likert_total >= severity_bands$lower &
                                        likert_total <= severity_bands$upper]) |>
    ungroup()
}

prep_ladder <- function(fit, likert_wave) {
  u_mat <- fit$draws("u_matrix", format = "draws_matrix")

  df_u_hdi <- fit$draws("u_matrix") |>
    as_draws_df() |>
    pivot_longer(starts_with("u_matrix"), names_to = "variable", values_to = "u") |>
    mutate(idx     = str_match(variable, "u_matrix\\[(\\d+),(\\d+)\\]"),
           subject = as.integer(idx[, 2]),
           item    = as.integer(idx[, 3])) |>
    select(subject, item, u) |>
    group_by(subject, item) |>
    median_hdi(u, .width = 0.90) |>
    ungroup() |>
    left_join(df_subject_lookup, by = "subject") |>
    left_join(df_item_lookup, by = "item") |>
    left_join(likert_wave |> select(participant, item, likert_response),
              by = c("participant", "item"))

  df_tiers <- map_dfr(df_subject_lookup$subject, function(s) {
    U      <- u_mat[, sprintf("u_matrix[%d,%d]", s, seq_len(n_items))]
    ord    <- order(apply(U, 2, median), decreasing = TRUE)
    Uo     <- U[, ord]
    p_next <- sapply(seq_len(n_items - 1), function(k) mean(Uo[, k] > Uo[, k + 1]))
    tibble(subject  = s,
           item     = ord,
           position = seq_len(n_items),
           tier     = cumsum(c(1, as.integer(p_next >= tier_threshold))))
  })

  df_u_hdi |>
    left_join(df_tiers, by = c("subject", "item")) |>
    left_join(df_item_short, by = "item")
}

likert_wave1 <- df_likert |> filter(wave == 1)
likert_wave2 <- df_likert |> filter(wave == 2)

severity_wave1 <- prep_severity(1)
severity_wave2 <- prep_severity(2)

ladder_wave1 <- prep_ladder(fit_wave1, likert_wave1)
ladder_wave2 <- prep_ladder(fit_wave2, likert_wave2)
