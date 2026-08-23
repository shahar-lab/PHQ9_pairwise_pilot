rm(list = ls())

#### SETUP ####

library(here)
library(tidyverse)
library(cmdstanr)
library(posterior)
library(ggdist)
library(patchwork)
library(bayesplot)
library(gridExtra)

project_root  <- here::here()
code_dir      <- file.path(project_root, "analysis", "beta_tau_pairwise", "code")
artifacts_dir <- file.path(project_root, "analysis", "beta_tau_pairwise", "artifacts")
output_dir    <- file.path(project_root, "analysis", "beta_tau_pairwise", "output")
data_path     <- file.path(project_root, "data", "processed")
model_path    <- file.path(project_root, "models", "bradley_terry_beta_tau", "bradley_terry_beta_tau.stan")

dir.create(artifacts_dir, showWarnings = FALSE, recursive = TRUE)
dir.create(output_dir, showWarnings = FALSE, recursive = TRUE)

#### EXECUTE PIPELINE ####

source(file.path(code_dir, "prep_data.R"))
source(file.path(code_dir, "fit_model.R"))
source(file.path(code_dir, "plot_diagnostics.R"))
source(file.path(code_dir, "summarise_posterior.R"))
source(file.path(code_dir, "prep_burden_threshold.R"))
source(file.path(code_dir, "prep_consistency.R"))
source(file.path(code_dir, "prep_clinical_report.R"))
source(file.path(code_dir, "prep_header.R"))
source(file.path(code_dir, "build_wave_panels.R"))
source(file.path(code_dir, "build_wave_column.R"))
source(file.path(code_dir, "plot_clinical_report.R"))
source(file.path(code_dir, "plot_utility_scatter.R"))
source(file.path(code_dir, "plot_beta_tau_scatter.R"))
source(file.path(code_dir, "plot_beta_tau_vs_likert.R"))
source(file.path(code_dir, "plot_beta_vs_consistency.R"))
source(file.path(code_dir, "prep_test_retest_r.R"))
source(file.path(code_dir, "plot_test_retest_utility_likert.R"))
source(file.path(code_dir, "plot_rt_by_deltau.R"))
