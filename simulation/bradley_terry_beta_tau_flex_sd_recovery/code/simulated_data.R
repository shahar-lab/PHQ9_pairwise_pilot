#### GENERATE TRUE PARAMETERS ####

N_subjects <- 100
N_options  <- 15
N_trials   <- 200

sigma_log_beta <- 0.5
mu_tau         <- 0
sigma_tau      <- 1

# True utilities live on a COMMON scale but with DELIBERATELY VARYING per-subject
# spread - reproducing the original artifact's setting is the whole point of this
# study. Subject spread sweeps 0.3 to 2.5 so some subjects have near-flat and
# others have widely separated symptom utilities.
subject_spread <- seq(0.3, 2.5, length.out = N_subjects)

true_u_raw <- matrix(rnorm(N_subjects * N_options), nrow = N_subjects, ncol = N_options)
true_u     <- (true_u_raw - rowMeans(true_u_raw)) * subject_spread

# The model estimates a SINGLE shared sigma_u while the truth varies per subject,
# so sigma_u can only recover the average scale, not any individual subject's.
true_sigma_u <- mean(subject_spread)

# true_beta is drawn INDEPENDENTLY of subject_spread, so any recovered
# beta-vs-spread correlation is diagnostic of the artifact rather than built in.
true_beta <- rlnorm(N_subjects, meanlog = 0, sdlog = sigma_log_beta)
true_tau  <- rnorm(N_subjects, mean = mu_tau, sd = sigma_tau)

#### SIMULATE CHOICE DATA ####

sim_list <- vector("list", N_subjects)

for (s in 1:N_subjects) {
  sim_list[[s]] <- sim.block(
    subject = s,
    u       = true_u[s, ],
    beta    = true_beta[s],
    tau     = true_tau[s],
    cfg     = list(Noffer = N_options, Ntrials = N_trials)
  )
}

df <- bind_rows(sim_list)

# Stan's categorical_logit needs an integer-coded choice (1 = A, 2 = B, 3 = None),
# not the "choice" factor returned by sim.block().
df <- df |>
  mutate(choice_int = case_when(
    choice == "A"    ~ 1L,
    choice == "B"    ~ 2L,
    choice == "None" ~ 3L
  ))

stan_data <- list(
  N_trials   = nrow(df),
  N_subjects = N_subjects,
  N_options  = N_options,
  subject    = df$subject,
  offer_A    = df$offer_A,
  offer_B    = df$offer_B,
  choice     = df$choice_int
)

saveRDS(df, file.path(artifacts_dir, "simulated_data.rds"))
saveRDS(list(true_u         = true_u,
             true_beta      = true_beta,
             true_tau       = true_tau,
             true_sigma_u   = true_sigma_u,
             subject_spread = subject_spread),
        file.path(artifacts_dir, "true_parameters.rds"))
