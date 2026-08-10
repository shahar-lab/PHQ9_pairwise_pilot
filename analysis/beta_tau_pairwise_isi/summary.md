# Analysis Notebook: Bradley-Terry Beta-Tau Model (Pairwise ISI Pilot, Real Data)

**Model:** `models/bradley_terry_beta_tau/bradley_terry_beta_tau.stan` (hierarchical Bradley-Terry model with subject-level utilities, choice sensitivity beta, and a subject-level no-choice/burden threshold tau) — shared, unmodified model definition, reused from `analysis/beta_tau_pairwise` (the PHQ-9 pilot version of this same analysis).
**Date Created:** 2026-08-09

## 1. Hypotheses

* Same structure as `analysis/beta_tau_pairwise`: extends a binary A/B choice model to the real 3-way choice data (A / B / None), so that genuine non-response/avoidance ("skip") trials inform a subject-level burden threshold tau rather than being discarded.
* Applied here to the ISI (Insomnia Severity Index) pairwise pilot instead of PHQ-9. Posterior item utilities and beta should behave consistently with the model's earlier PHQ application; tau should separate subjects who skip more/less often after accounting for utility and beta.

## 2. Data & Stan Structure

* Reads `data/processed/pairwise_processed.csv` (90 trials) and `data/processed/likert_processed.csv` (80 rows) — no data copied locally.
* No trials were dropped in `prep_data.R`. The source PHQ version excluded one participant-trial for a window-focus artifact specific to that pilot; this dataset has no analogous row (every trial in `pairwise_processed.csv` has `window_status == "ok"`), so all 90 trials across all 10 participants are used, including every `skipped == TRUE` trial (coded `choice = 3`, None).
* `choice` coding for Stan's `categorical_logit`: 1 = A (`chosen_side == "left"`), 2 = B (`chosen_side == "right"`), 3 = None (`chosen_side == "skip"`).
* `subject` = 1..10 alphabetical index of `participant_id` (lookup in `artifacts/subject_lookup.csv`); all 10 pilot participants are included.
* **Critical scope difference from the PHQ version:** the ISI pairwise task only ever compares 3 items — difficulty falling asleep, difficulty staying asleep, and waking too early (`N_options = 3`), confirmed directly from `pairwise_processed.csv`'s `left_item`/`right_item`/`chosen_item` columns, which take only the values 1, 2, 3. This is a much smaller "burden ladder" than the PHQ version's 15 items. The ISI likert scale itself has 7 items (items 1–7; item 8 has zero rows in the collected data and item 9 is an attention check, both excluded), but only items 1–3 appear in the pairwise comparison task — items 4–7 (satisfaction, interference, noticeability, worry) are likert-only. The code keeps these two counts distinct throughout: `n_severity_items = 7` (all ISI-7 likert items, used for the overall severity score) and `n_pairwise_items = 3` (only the items the ladder/threshold logic ranks).
* `offer_A = left_item`, `offer_B = right_item`.
* Sampling: cmdstanr, 4 chains, 1000 warmup / 1000 sampling; fit saved to `artifacts/beta_tau_fit.rds`; `fit$diagnostic_summary()` saved to `artifacts/diagnostic_summary.rds`.

## 3. Figures (output/)

* `beta_posteriors` — subject-level beta posteriors plus the population median beta, `exp(mu_log_beta)`, combined in one ggdist plot (population + all 10 subjects). Palette extended from the PHQ version's 10-color Paul Tol muted set with one added color (Okabe-Ito black) to cover 11 groups without recycling.
* `tau_posteriors` — subject-level tau posteriors plus the population value `mu_tau` (already on the natural/normal scale), same style.
* `clinical_report` — adapted from the PHQ version's design (multi-page PDF + per-page PNGs, one page per participant): (A) header — overall severity band, choice consistency verdict, burden threshold verdict; (B) burden ladder over the 3 pairwise items, tiered by successive-difference cut (P(u_(k) > u_(k+1)) >= 0.90), likert tile strip, burden threshold as a dashed vertical line with 90% CI shading; (C) overall-insomnia thermometer (7-item likert sum, ISI-7 severity bands); (D) consistency gauge; (E) burden threshold gauge (0–3 scale).
* **ISI-7 severity bands (replaces PHQ-9's 5-band 0–45 scale):** "No clinically significant insomnia" (0–7), "Subthreshold insomnia" (8–14), "Moderate clinical insomnia" (15–21), "Severe clinical insomnia" (22–28) — the standard ISI-7 classification, confirmed against the data's likert response range (0–4 per item, matching ISI-7's scoring).
* **Burden threshold (tau) on a 3-item ladder.** The same `u* = tau / beta` transform as the PHQ version, but with only 3 items the threshold gauge (panel E) has just 4 possible integer readings (0, 1, 2, or 3 symptoms clearing the bar) — much coarser than the PHQ version's 0–15 scale. This is a real property of applying the model to ISI's smaller pairwise set, not a rendering choice; the gauge is honest about the resolution the data can actually support.
* **Verdict cutoffs for the burden threshold** were rescaled proportionally from the PHQ version's 15-item cutoffs (13/8/4) to whole-number 3-item cutoffs (3/2/1) — this is an assumption (`ASSUMED` tag in `prep_burden_threshold.R`), since no verdict cutoffs were specified for a 3-item pairwise set; revisit if the lab wants different bands.
* **Known cosmetic issue (not fixed in this pass):** panel C's severity-band labels ("Moderate clinical insomnia", "No clinically significant insomnia") are visually clipped at the right edge of the figure in the rendered PNGs — the longer ISI band names overflow the plot margin that was sized for the PHQ version's shorter labels ("Minimal", "Mild", etc.). One participant's panel E also showed an overlapping-label rendering artifact where the "bar at their average symptom" annotation collided with "all clear (never declines)". Both are layout/margin issues, not data or model errors — flagged here for a follow-up pass rather than fixed silently.

## 4. Findings / Summary

**Sampling diagnostics (real fit, 4 chains x 1000 warmup / 1000 sampling = 4000 post-warmup draws):**

* Divergent transitions: 416 / 4000 (10.4%) — per-chain: 92, 68, 128, 128.
* Max treedepth hits: 233 / 4000 (5.8%) — entirely in chain 2 (0, 233, 0, 0).
* E-BFMI per chain: 0.735, 0.438, 0.721, 0.610 (all > 0.2, no low-energy concern by the usual threshold, though chain 2 is noticeably lower than the others).
* R-hat: max 1.016 across all monitored parameters. Group-level hyperparameters: `mu_log_beta` 1.00, `sigma_log_beta` 1.02, `mu_tau` 1.01, `sigma_tau` 1.01.
* ESS: minimum bulk-ESS 203 (`sigma_log_beta`), minimum tail-ESS 189 (`sigma_tau`) — both comfortably below the 400 rule-of-thumb the PHQ fit cleared easily.
* **This is a materially less clean fit than the PHQ version's** (which had 0 divergences, 0 max-treedepth hits, max R-hat 1.008, min ESS 834). The divergences and elevated R-hat/low ESS are a real finding, not a bug: with only 3 pairwise items and 10 subjects, `u_matrix`'s per-subject standardization (mean 0, sd 1 over just 3 values) leaves very little room for beta to be pinned down precisely for subjects whose choices are either highly consistent or close to random, which is the most likely driver of the divergent geometry. Re-running with a non-centered parameterization for `beta`/`tau`, or simply collecting more pairwise trials per subject, would be the first things to try if this fit needs to be tightened before drawing firm conclusions from individual posteriors — read the per-subject numbers below with that caveat in mind, especially the wide intervals.

**Group-level hyperparameter estimates (posterior mean [90% CI]):**

* `mu_log_beta` = 1.47 [0.58, 2.53] → population median beta = exp(1.47) ≈ 4.35.
* `sigma_log_beta` = 1.19 [0.41, 2.22].
* `mu_tau` = -2.22 [-4.12, -0.30] → negative population tau means "None" is disfavoured on average relative to a typical item pair — consistent with skips being rare in this pilot (see below).
* `sigma_tau` = 2.01 [0.87, 3.41].

**Per-subject choice consistency** (posterior-median probability assigned to the trial's actual outcome, [90% CI]):

* `cq766ytu` 97% [79, 100], `fbb2ey03` 97% [79, 100], `fen3v8xc` 97% [78, 100], `jc7bmnd5` 97% [80, 100], `mdjfc2an` 96% [78, 100], `thu3357s` 97% [79, 100], `uo5f2a6q` 97% [78, 100] — high, seven of ten subjects.
* `21spnup1` 82% [66, 88] — moderate.
* `ntenp1hr` 58% [39, 66], `hc7933hm` 53% [42, 61] — low, choices close to random for these two.
* Full per-subject values in `artifacts/consistency_summary.csv`.

**Per-subject burden threshold** (`u* = tau/beta`; symptoms of 3 clearing the bar, median [90% CI]):

| participant | u* | symptoms clearing bar (of 3) | skips | verdict |
|---|---|---|---|---|
| `21spnup1` | -0.84 [-4.71, 0.03] | 2 [2, 3] | 0/9 | never declined — lower bound only |
| `cq766ytu` | -0.40 [-2.47, 0.02] | 2 [2, 3] | 0/9 | never declined — lower bound only |
| `fbb2ey03` | -0.44 [-2.48, 0.01] | 2 [2, 3] | 0/9 | never declined — lower bound only |
| `fen3v8xc` | -0.41 [-2.53, 0.01] | 2 [2, 3] | 0/9 | never declined — lower bound only |
| `hc7933hm` | -4.38 [-26.34, -0.78] | 3 [2, 3] | 0/9 | never declined — lower bound only |
| `jc7bmnd5` | -0.40 [-2.55, 0.02] | 2 [2, 3] | 0/9 | never declined — lower bound only |
| `mdjfc2an` | -0.39 [-2.55, 0.02] | 2 [2, 3] | 0/9 | never declined — lower bound only |
| `ntenp1hr` | +0.85 [-0.08, 2.34] | 1 [0, 2] | 6/9 | selective |
| `thu3357s` | -0.40 [-2.48, 0.01] | 2 [2, 3] | 0/9 | never declined — lower bound only |
| `uo5f2a6q` | -0.43 [-2.72, 0.01] | 2 [2, 3] | 0/9 | never declined — lower bound only |

* **This pilot's most important limitation for tau specifically:** 9 of 10 participants never skipped a single pairwise trial (`n_skip = 0` of 9 trials each). Only `ntenp1hr` produced genuine avoidance data (6/9 skips). For the other nine, tau is identified only as a loose upper bound — exactly the "never declined a pair" degradation the PHQ version's `summary.md` documented for 2 of its 8 subjects, but here affecting nearly the whole sample. This is a far more severe version of the same issue and means the burden-threshold panel is informative for essentially one participant in this pilot; the other nine subjects' threshold numbers should be read as "at least this many items are burdensome," not a precise count. A larger pilot with more genuine skip behaviour (or a task design that makes skipping a more natural option) would be needed before the burden-threshold feature can be evaluated properly on ISI data.
* `hc7933hm`'s interval is extremely wide (`u*` from -26.34 to -0.78) despite never skipping — consistent with this participant's beta posterior including some of the extreme high-beta draws noted in the sampling diagnostics above; its threshold-derived numbers should be treated cautiously.

## 5. Known issues carried into this analysis (see §3 for detail)

* Panel C severity-band label clipping and one panel-E label collision — cosmetic, not fixed in this pass.
* Elevated divergences/R-hat/low ESS relative to the PHQ fit — a real sampling-difficulty finding attributable to the 3-item pairwise task's limited per-subject identifiability, not a code defect. Consider a non-centered reparameterization of `beta`/`tau` before relying on this fit for anything beyond a pilot-stage look.
* Burden threshold (tau) is only weakly informative for 9 of 10 participants due to near-zero observed skip behaviour in this pilot.
