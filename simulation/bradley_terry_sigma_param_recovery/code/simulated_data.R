#### GENERATE TRUE PARAMETERS ####

N_subjects <- 100
N_options  <- 15
N_trials   <- 200

# ASSUMED[no group-level values given for the sigma_u lognormal]: mu_log_sigma_u = 0
# and sigma_log_sigma_u = 0.6 give per-subject spreads mostly between roughly 0.3
# and 3, i.e. a real range from near-flat to widely separated symptom utilities,
# which is what makes recovery of sigma_u[i] a meaningful test.
mu_log_sigma_u    <- 0
sigma_log_sigma_u <- 0.6
mu_tau            <- 0
sigma_tau         <- 1

true_sigma_u <- rlnorm(N_subjects, meanlog = mu_log_sigma_u, sdlog = sigma_log_sigma_u)
true_tau     <- rnorm(N_subjects, mean = mu_tau, sd = sigma_tau)

# Each subject's utilities are centred standard-normal draws times their OWN
# sigma_u, exactly as the transformed parameters block builds u_matrix.
true_z <- matrix(rnorm(N_subjects * N_options), nrow = N_subjects, ncol = N_options)
true_u <- (true_z - rowMeans(true_z)) * true_sigma_u

#### SIMULATE CHOICE DATA ####

sim_list <- vector("list", N_subjects)

for (s in 1:N_subjects) {
  sim_list[[s]] <- sim.block(
    subject = s,
    u       = true_u[s, ],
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
saveRDS(list(true_u       = true_u,
             true_sigma_u = true_sigma_u,
             true_tau     = true_tau),
        file.path(artifacts_dir, "true_parameters.rds"))
