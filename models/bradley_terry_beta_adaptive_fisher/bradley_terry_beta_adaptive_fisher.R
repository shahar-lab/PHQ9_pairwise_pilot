sim.block <- function(subject, u, beta, cfg){
  
  # --- OBJECT DIMENSIONS ---
  # subject:           scalar [1]
  # u:                 numeric vector [Nitems]
  # beta:              scalar [1]
  # cfg:               list/data.frame containing Noffer and Ntrials
  # Noffer:            scalar [1]
  # Ntrials:           scalar [1]
  # Nitems:            scalar [1]
  # lr:                scalar [1]
  # u_est:             numeric vector [Nitems]
  # all_pairs:         matrix [2 rows x choose(Nitems, Noffer) columns]
  # df:                data.frame [grows to Ntrials rows x 11 columns]
  # trial:             scalar [1]
  # deltas:            numeric vector [choose(Nitems, Noffer)]
  # candidate_indices: integer vector [variable length, 1 to choose(Nitems, Noffer)]
  # selected_idx:      scalar [1]
  # offer:             integer vector [2]
  # u1:                scalar [1]
  # u2:                scalar [1]
  # choice_prob:       scalar [1]
  # choice_num:        scalar [1]
  # choice:            factor [1]
  # is_choice_A:       scalar [1]
  # p_est:             scalar [1]
  # -------------------------
  
  Noffer  <- cfg$Noffer
  Ntrials <- cfg$Ntrials
  Nitems  <- length(u)
  
  # Learning rate to simulate the Bayesian posterior shift
  lr <- 0.5 
  
  u_est <- rep(0, Nitems)
  all_pairs <- combn(1:Nitems, Noffer)
  
  df <- data.frame()
  
  for (trial in 1:Ntrials) {
    
    # 2. Fisher Information Selection (The Variance Shortcut)
    # Calculate the absolute difference (Delta) between current internal estimates
    deltas <- abs(u_est[all_pairs[1, ]] - u_est[all_pairs[2, ]])
    
    # Identify the pair(s) with the smallest Delta (closest to P = 0.50)
    candidate_indices <- which(deltas == min(deltas))
    
    # Break ties randomly (crucial for Trial 1 when all Deltas equal 0)
    selected_idx <- if(length(candidate_indices) > 1) sample(candidate_indices, 1) else candidate_indices
    offer <- all_pairs[, selected_idx]
    
    # 3. Ground Truth Generation (The Participant's Mind)
    u1 <- u[offer[1]]
    u2 <- u[offer[2]]
    
    choice_prob <- plogis(beta * (u1 - u2))
    
    choice_num <- sample(c(1, 2), size = 1, prob = c(choice_prob, 1 - choice_prob))
    
    choice <- factor(
      ifelse(choice_num == 1, "A", "B"),
      levels = c("A", "B"))
    
    is_choice_A <- as.numeric(choice_num == 1)
    
    # 4. Fast Internal Update (The Algorithm's Learning)
    # Calculate what the adaptive engine *expected* the probability to be
    p_est <- plogis(beta * (u_est[offer[1]] - u_est[offer[2]]))
    
    # Shift the expected values based on the prediction error (Prediction vs. Reality)
    if (is_choice_A == 1) {
      u_est[offer[1]] <- u_est[offer[1]] + lr * (1 - p_est)
      u_est[offer[2]] <- u_est[offer[2]] - lr * (1 - p_est)
    } else {
      u_est[offer[1]] <- u_est[offer[1]] - lr * p_est
      u_est[offer[2]] <- u_est[offer[2]] + lr * p_est
    }
    
    # Re-impose the mathematical constraint (Force mean = 0)
    u_est <- u_est - mean(u_est)
    
    # 5. Log the data
    df <- rbind(df, data.frame(
      subject = subject,
      trial = trial,
      offer_A = offer[1],
      offer_B = offer[2],
      u1 = u1,
      u2 = u2,
      est_u1 = u_est[offer[1]], # Track the algorithm's active estimate for debugging
      est_u2 = u_est[offer[2]],
      choice_prob = choice_prob,
      choice = choice,
      is_choice_A = is_choice_A
    ))
  }
  
  return(df)
}