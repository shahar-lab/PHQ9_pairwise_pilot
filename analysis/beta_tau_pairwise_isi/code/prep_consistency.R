#### PREP CLINICAL REPORT: CONSISTENCY + HEADER ####

# Choice consistency: for each trial and posterior draw, evaluate the 3-way
# softmax (A / B / None) at whichever outcome the participant actually chose,
# then average across trials (per draw) and summarise across draws. This
# replaces the binary plogis(beta * abs(u_left - u_right)) formula, which does
# not generalise to the 3-way categorical likelihood.
#
# Numerically stable via log-sum-exp: with only n_pairwise_items = 3 items,
# a handful of divergent-transition draws can push beta into the thousands,
# and exp(beta * u) then overflows to Inf in double precision before the
# ratio is taken - Inf/Inf is NaN, which crashes the quantile() call below.
# Subtracting the row-wise max log-weight before exponentiating leaves the
# resulting probabilities mathematically identical (softmax is shift-
# invariant) but keeps every exponentiated term <= 1, so it never overflows.
df_consistency <- map_dfr(df_subject_lookup$subject, function(s) {
  trials  <- df |> filter(subject == s)
  u_left  <- u_draws_mat[, sprintf("u_matrix[%d,%d]", s, trials$left_item)]
  u_right <- u_draws_mat[, sprintf("u_matrix[%d,%d]", s, trials$right_item)]
  beta_s  <- as.numeric(beta_draws_mat[, sprintf("beta[%d]", s)])
  tau_s   <- as.numeric(tau_draws_mat[, sprintf("tau[%d]", s)])

  log_w_A    <- beta_s * u_left
  log_w_B    <- beta_s * u_right
  log_w_none <- tau_s

  prob_chosen <- matrix(NA_real_, nrow = nrow(u_left), ncol = ncol(u_left))
  for (t in seq_len(ncol(u_left))) {
    log_w_max <- pmax(log_w_A[, t], log_w_B[, t], log_w_none)
    exp_A     <- exp(log_w_A[, t]    - log_w_max)
    exp_B     <- exp(log_w_B[, t]    - log_w_max)
    exp_none  <- exp(log_w_none      - log_w_max)
    denom     <- exp_A + exp_B + exp_none

    prob_chosen[, t] <- switch(trials$choice[t],
                               exp_A / denom,
                               exp_B / denom,
                               exp_none / denom)
  }

  cons_draws <- rowMeans(prob_chosen)
  tibble(subject     = s,
         consistency = median(cons_draws),
         cons_lo     = quantile(cons_draws, 0.05),
         cons_hi     = quantile(cons_draws, 0.95))
}) |>
  left_join(df_subject_lookup, by = "subject") |>
  mutate(verdict = case_when(
    consistency < 0.70 ~ "low - choices near random; rely on severity score and interview",
    consistency < 0.85 ~ "moderate - broad tiers informative, exact positions less so",
    TRUE               ~ "high - ordering can be discussed with confidence"))

write_csv(df_consistency |> select(participant_id, consistency, cons_lo, cons_hi, verdict),
          file.path(artifacts_dir, "consistency_summary.csv"))

df_header <- map_dfr(df_subject_lookup$participant_id, function(pid) {
  cons <- df_consistency |> filter(participant_id == pid)
  sev  <- df_severity |> filter(participant_id == pid)
  thr  <- df_threshold |> filter(participant_id == pid)

  minimal_note <- if (sev$band == "No clinically significant insomnia")
    "Note: minimal overall burden - ladder shows relative ranking only" else
      NULL

  tibble(participant_id = pid, header_text = paste(c(
    paste0("Participant ", pid),
    "",
    paste0("Overall severity: ", toupper(sev$band),
           "  (likert total ", sev$likert_total, "/28)"),
    paste0("Choice consistency: ", sprintf("%.0f%%", cons$consistency * 100),
           " - ", cons$verdict),
    paste0("Burden threshold: ", thr$n_above, " of ", n_pairwise_items,
           " symptoms clear it [", thr$n_above_lo, "-", thr$n_above_hi, "]",
           " - ", thr$verdict),
    minimal_note), collapse = "\n"))
})
