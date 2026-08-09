// MODEL: bradley_terry_sigma
// Stan fitting code. Lives in models/bradley_terry_sigma/ (project_rules §2.III).
//
// Successor to bradley_terry_beta_tau_flex_sd that REMOVES beta entirely. In the
// older models only the product beta[i] * (utility spread) entered the likelihood,
// so a free per-subject beta and a free per-subject utility scale were the same
// product and the posterior was a non-identified ridge; flex_sd only worked around
// this by pinning the scale to a single sample-level scalar and fixing the beta
// population location at 1.
//
// Here there is no beta. Each subject's utilities are centred standard-normal
// draws multiplied by that subject's OWN freely-estimated spread sigma_u[i].
// Nothing multiplies sigma_u[i], so it is the single per-subject discriminability /
// consistency parameter and it has a clean identified posterior with usable
// credible intervals. tau[i] stays on the raw utility scale (no beta multiplier),
// so it reads directly as how bad a symptom must be to beat opting out.

data {
  int<lower=1> N_trials;     // Total number of trials
  int<lower=1> N_subjects;   // Number of unique subjects
  int<lower=1> N_options;    // Number of available options (symptoms)

  array[N_trials] int<lower=1, upper=N_subjects> subject; // Subject ID for each trial
  array[N_trials] int<lower=1, upper=N_options> offer_A;  // Option A ID
  array[N_trials] int<lower=1, upper=N_options> offer_B;  // Option B ID

  // Choice tracks 3 possible states (1 = A, 2 = B, 3 = None)
  array[N_trials] int<lower=1, upper=3> choice;
}

parameters {
  // Standard-normal base for the utilities
  matrix[N_subjects, N_options] z;

  // Per-subject utility spread. Freely estimated and identified because nothing
  // else multiplies the utilities.
  vector<lower=0>[N_subjects] sigma_u;

  // Group-level parameters for the per-subject spread
  real mu_log_sigma_u;
  real<lower=0> sigma_log_sigma_u;

  // Subject-level taus (Burden Threshold) and their group-level parameters
  vector[N_subjects] tau;
  real mu_tau;
  real<lower=0> sigma_tau;
}

transformed parameters {
  // Declared here rather than as a local so the utilities are saved in the draws;
  // downstream code reads "u_matrix[i,k]" by name.
  matrix[N_subjects, N_options] u_matrix;

  // Centre each subject's raw draws, then apply that subject's own scale
  for (i in 1:N_subjects) {
    u_matrix[i, ] = (z[i, ] - mean(to_vector(z[i, ]))) * sigma_u[i];
  }
}

model {
  // Hierarchical priors for the per-subject utility spread
  mu_log_sigma_u ~ normal(0, 1);
  sigma_log_sigma_u ~ exponential(2);
  sigma_u ~ lognormal(mu_log_sigma_u, sigma_log_sigma_u);

  // Hierarchical priors for tau
  mu_tau ~ normal(0, 2);
  sigma_tau ~ exponential(2);
  tau ~ normal(mu_tau, sigma_tau);

  to_vector(z) ~ std_normal();

  // Likelihood function
  for (t in 1:N_trials) {
    vector[3] log_weights;

    log_weights[1] = u_matrix[subject[t], offer_A[t]];
    log_weights[2] = u_matrix[subject[t], offer_B[t]];

    // tau sits on the raw utility scale, unmultiplied
    log_weights[3] = tau[subject[t]];

    choice[t] ~ categorical_logit(log_weights);
  }
}
