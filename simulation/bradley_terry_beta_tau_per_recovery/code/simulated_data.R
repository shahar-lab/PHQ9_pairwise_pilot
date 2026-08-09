#### GENERATE TRUE PARAMETERS ####

N_subjects <- 20
N_options  <- 15
N_trials   <- 200

mu_log_beta    <- 0.5
sigma_log_beta <- 1
mu_tau         <- 0
sigma_tau      <- 1

# ASSUMED[no scale given]: key_decay truth drawn on the logit scale with a mean
# skewed positive (mu_logit_key_decay = 1) so the implied decay factor sits well
# inside (0, 1) rather than near the boundaries, then inverse-logit transformed.
mu_logit_key_decay <- 0
sigma_key_decay    <- 1

# ASSUMED[no scale given]: rho truth drawn unconstrained, same normal-hyperprior
# convention used for tau.
mu_rho    <- 0
sigma_rho <- 1

# Per-subject true utilities: raw draws standardized per subject (mean 0, sd 1),
# matching the u_matrix scale enforced in the Stan model.
true_u_raw <- matrix(rnorm(N_subjects * N_options), nrow = N_subjects, ncol = N_options)
true_u     <- matrix(t(scale(t(true_u_raw))), nrow = N_subjects, ncol = N_options)

true_beta      <- rlnorm(N_subjects, meanlog = mu_log_beta, sdlog = sigma_log_beta)
true_tau       <- rnorm(N_subjects, mean = mu_tau, sd = sigma_tau)
true_key_decay <- plogis(rnorm(N_subjects, mean = mu_logit_key_decay, sd = sigma_key_decay))
true_rho       <- rnorm(N_subjects, mean = mu_rho, sd = sigma_rho)

#### SIMULATE CHOICE DATA ####

sim_list <- vector("list", N_subjects)

for (s in 1:N_subjects) {
  sim_list[[s]] <- sim.block(
    subject   = s,
    u         = true_u[s, ],
    beta      = true_beta[s],
    tau       = true_tau[s],
    key_decay = true_key_decay[s],
    rho       = true_rho[s],
    cfg       = list(Noffer = N_options, Ntrials = N_trials)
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
  N_trials             = nrow(df),
  N_subjects           = N_subjects,
  N_options            = N_options,
  subject_index        = df$subject,
  offer_A              = df$offer_A,
  offer_B              = df$offer_B,
  choice               = df$choice_int,
  first_trial_in_block = as.integer(!duplicated(df$subject))
)

saveRDS(df, file.path(artifacts_dir, "simulated_data.rds"))
