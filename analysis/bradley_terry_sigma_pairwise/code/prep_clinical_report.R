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

#### CONSISTENCY = SIGMA_U (REPLACES THE SOURCE'S prep_consistency.R) ####
# sigma_u[i] IS the consistency measure in this model, read straight off
# summarise_posterior.R rather than reconstructed from a posterior-predictive
# softmax. Verdict bands are sample-relative (tertiles of the pooled two-wave
# sigma_u medians), because sigma_u is on the raw utility scale and has no
# absolute "chance" reference the way a 2-way choice probability had 0.50.
#
# Interpretive constraint, deliberate and asymmetric: HIGH sigma_u is strong
# positive evidence the person attended, responded consistently, and differentiated
# between symptoms. LOW sigma_u is AMBIGUOUS - it cannot separate a person who
# genuinely experiences their symptoms as similarly burdensome from a person who
# was not attending. The wording below must never assert inattention from low
# sigma_u alone.

df_sigma_u_pooled <- bind_rows(
  post_wave1$sigma_u |> mutate(wave = 1),
  post_wave2$sigma_u |> mutate(wave = 2))

sigma_u_cuts <- quantile(df_sigma_u_pooled$sigma_u_median, c(1/3, 2/3), na.rm = TRUE)

prep_consistency_sigma_u <- function(post, wave_label) {
  df_cons <- post$sigma_u |>
    mutate(verdict = case_when(
      sigma_u_median >= sigma_u_cuts[2] ~
        "high - clearly differentiated between symptoms; ordering can be discussed with confidence",
      sigma_u_median >= sigma_u_cuts[1] ~
        "moderate - broad tiers informative, exact positions less so",
      TRUE ~
        "low - little differentiation between symptoms; may reflect genuinely similar burden across symptoms or reduced engagement, which this measure cannot distinguish"))

  write_csv(df_cons, file.path(artifacts_dir, paste0("consistency_summary_", wave_label, ".csv")))
  df_cons
}

likert_wave1 <- df_likert |> filter(wave == 1)
likert_wave2 <- df_likert |> filter(wave == 2)

severity_wave1 <- prep_severity(1)
severity_wave2 <- prep_severity(2)

ladder_wave1 <- prep_ladder(fit_wave1, likert_wave1)
ladder_wave2 <- prep_ladder(fit_wave2, likert_wave2)

consistency_wave1 <- prep_consistency_sigma_u(post_wave1, "wave1")
consistency_wave2 <- prep_consistency_sigma_u(post_wave2, "wave2")
