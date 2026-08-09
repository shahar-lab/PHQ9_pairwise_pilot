// MODEL: bradley_terry_beta_tau_flex_sd
// Stan fitting code. Lives in models/bradley_terry_beta_tau_flex_sd/ (project_rules §2.III).
//
// Variant of bradley_terry_beta_tau that frees the utility scale onto a COMMON
// scale instead of hard-standardising each subject to sd = 1. In the original,
// dividing each subject's utilities by their own sd made beta a noise-to-own-spread
// ratio rather than an absolute discriminability, which produced a spurious
// beta-vs-severity correlation. Here utilities are centred per subject and then
// multiplied by a SINGLE sample-level scale sigma_u, so per-subject utility spread
// becomes a real estimated quantity that varies between people.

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
  // Raw, unconstrained utility parameters
  matrix[N_subjects, N_options] u_raw;

  // Single sample-level utility scale, shared by ALL subjects. This must stay a
  // scalar: only the product beta * (u_i - u_j) enters the likelihood, so a free
  // per-subject scale times a free per-subject beta is the same product and the
  // posterior becomes a non-identified ridge. Do NOT make this a vector.
  real<lower=0> sigma_u;

  // Group-level beta spread. mu_log_beta is deliberately FIXED at 0 (not a
  // parameter) to break the residual global trade-off between sigma_u and the
  // beta population location: with beta ~ lognormal(0, sigma_log_beta) the
  // population median beta is pinned at 1, subject-level beta expresses relative
  // discriminability around that fixed reference, and sigma_u alone carries the
  // absolute utility scale.
  real<lower=0> sigma_log_beta;

  // Subject-level betas
  vector<lower=0>[N_subjects] beta;

  // Group-level tau (Burden Threshold) parameters
  real mu_tau;
  real<lower=0> sigma_tau;

  // Subject-level taus
  vector[N_subjects] tau;
}

transformed parameters {
  matrix[N_subjects, N_options] u_matrix;

  // Centre only, then apply the SHARED scale. No per-subject sd division, so
  // each subject's utility spread is free to differ from every other subject's.
  for (i in 1:N_subjects) {
    u_matrix[i, ] = (u_raw[i, ] - mean(to_vector(u_raw[i, ]))) * sigma_u;
  }
}

model {
  // Hierarchical priors for beta, with the population location fixed at 0
  sigma_log_beta ~ exponential(2);
  beta ~ lognormal(0, sigma_log_beta);

  // Hierarchical priors for tau
  mu_tau ~ normal(0, 2);
  sigma_tau ~ exponential(2);
  tau ~ normal(mu_tau, sigma_tau);

  // Standard-normal base for the utilities, plus the shared scale
  to_vector(u_raw) ~ std_normal();
  sigma_u ~ exponential(1);

  // Likelihood function
  for (t in 1:N_trials) {
    vector[3] log_weights;

    log_weights[1] = beta[subject[t]] * u_matrix[subject[t], offer_A[t]];
    log_weights[2] = beta[subject[t]] * u_matrix[subject[t], offer_B[t]];

    // beta now scales the skip weight too, so skipped trials inform beta rather
    // than letting high-skip subjects estimate it from a self-selected subset
    log_weights[3] = beta[subject[t]] * tau[subject[t]];

    choice[t] ~ categorical_logit(log_weights);
  }
}
