rm(list = ls())

#### SETUP ####

library(here)
library(tidyverse)
library(readr)
library(purrr)

project_root  <- here::here()
collected_dir <- file.path(project_root, "data", "collected")
raw_dir       <- file.path(project_root, "data", "raw")
processed_dir <- file.path(project_root, "data", "processed")
code_dir      <- file.path(project_root, "preprocessing", "code")
output_dir    <- file.path(project_root, "preprocessing", "output")
artifacts_dir <- file.path(project_root, "preprocessing", "artifacts")

if (!dir.exists(artifacts_dir)) dir.create(artifacts_dir, recursive = TRUE)

#### EXECUTE PIPELINE ####

#### STAGE 1: Collected -> Raw ####

source(file.path(code_dir, "01_making_a_unified_collected.R"))
source(file.path(code_dir, "02_build_item_lookup.R"))
source(file.path(code_dir, "03_build_demographics_raw.R"))
source(file.path(code_dir, "04_extract_feedback.R"))
source(file.path(code_dir, "05_converting_likert_pairwise.R"))
source(file.path(code_dir, "06_collected_to_raw_report.R"))

#### STAGE 2: Raw -> Processed ####

source(file.path(code_dir, "07_filter_bad_trials_likert.R"))
source(file.path(code_dir, "08_filter_bad_trials_pairwise.R"))
source(file.path(code_dir, "09_filter_demographics.R"))
source(file.path(code_dir, "10_raw_to_processed_report.R"))
source(file.path(code_dir, "11_manuscript_paragraph.R"))
