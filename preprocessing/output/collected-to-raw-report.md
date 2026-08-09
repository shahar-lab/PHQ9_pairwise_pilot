# Collected -> Raw Report

## Rows

| Metric | Value |
| --- | --- |
| Rows kept (data_raw.csv) | 5220 |
| Rows dropped (housekeeping) |    0 |
| Participants kept |   10 |

## Columns in `data_raw.csv`

| column | example |
| --- | --- |
| source_file | D:/OneDrive - Tel-Aviv University/github/PHQ9_pairwise_pilot/data/collected/first_wave/PHQ9_pairwise_09pwu7ef_SESSION_2026-07-26_19h45.38.8.csv, D:/OneDrive - Tel-Aviv University/github/PHQ9_pairwise_pilot/data/collected/first_wave/PHQ9_pairwise_406d9ta0_SESSION_2026-07-26_13h52.29.598.csv, D:/OneDrive - Tel-Aviv University/github/PHQ9_pairwise_pilot/data/collected/first_wave/PHQ9_pairwise_dukkyys4_SESSION_2026-07-26_19h50.43.201.csv, D:/OneDrive - Tel-Aviv University/github/PHQ9_pairwise_pilot/data/collected/first_wave/PHQ9_pairwise_ebcad961_SESSION_2026-07-26_18h51.06.454.csv, D:/OneDrive - Tel-Aviv University/github/PHQ9_pairwise_pilot/data/collected/first_wave/PHQ9_pairwise_fu6wkvzs_SESSION_2026-07-26_11h00.29.205.csv |
| trial_type | fullscreen, html-button-response, html-keyboard-response, pavlovia, survey-text |
| trial_index | 0 to 260 |
| plugin_version | 2.1.0, null |
| time_elapsed | 718 to 2023824 |
| session | 26ypf279, 29jqo5gw, 29zapfz1, 5wc02dfm, 7ow79cjw |
| participant | 5dcdb60be64aaa07c14065cc, 60aad516e34718d318bfb44d, 652bfffd086dd362bc297eb8, 6772e0f1846cebdd54673b53, 69ea53a90c6cacb935a68043 |
| prolific_study_id |  |
| prolific_session_id |  |
| screen_w | 1280 to 1920 |
| screen_h | 720 to 1080 |
| timestamp | 2026-07-26 17:34:59, 2026-07-26 17:35:05, 2026-07-26 17:35:09, 2026-07-26 17:35:11, 2026-07-26 17:35:13 |
| window_left_ms | 0 to 343492 |
| window_status | left, ok |
| rt | 1007, 10074, 10098, 10132, 10165 |
| stimulus | 
        <div class="screen-text reveal">
          <h1>Take a Break</h1>
          <p>You're halfway through! Feel free to take a break whenever you need.</p>
          <p>Click "Continue" when you're ready to proceed with the rest of the comparisons.</p>
        </div>, 
      <div class="likert-header">Over the last 2 weeks, how often have you been bothered by any of the following problems?</div>
      <div class="likert-item">Feeling bad about yourself</div>, 
      <div class="likert-header">Over the last 2 weeks, how often have you been bothered by any of the following problems?</div>
      <div class="likert-item">Feeling down or depressed</div>, 
      <div class="likert-header">Over the last 2 weeks, how often have you been bothered by any of the following problems?</div>
      <div class="likert-item">Feeling hopeless</div>, 
      <div class="likert-header">Over the last 2 weeks, how often have you been bothered by any of the following problems?</div>
      <div class="likert-item">Feeling that you are a failure</div> |
| response | {"feedback":""}, {"feedback":"Compensation should be more"}, {"feedback":"I would have liked a debriefing on the study. "}, {"feedback":"none"}, {"feedback":"None"} |
| success | TRUE |
| phase | feedback, iti, likert, pairwise |
| iti_phase | likert, pairwise |
| phase_trial_num | 1 to 105 |
| item_number | 1, 2a, 2b, 3a, 3b |
| item_text | Feeling bad about yourself, Feeling down or depressed, Feeling hopeless, Feeling that you are a failure, Feeling that you have let your family down |
| response_device | keyboard, mouse |
| stim_onset_ms | 20720 to 1983054 |
| clickable_onset_ms | 1000487, 100065, 1001542, 1003043, 1004758 |
| rt_from_stim_ms | 3083 to 189036 |
| rt_ms | 0 to 186036 |
| response_label | More than half the days, Nearly every day, Not at all, Several days |
| response_score | 0 to 3 |
| left_item_number | 1, 2a, 2b, 3a, 3b |
| left_item_text | Feeling bad about yourself, Feeling down or depressed, Feeling hopeless, Feeling that you are a failure, Feeling that you have let your family down |
| right_item_number | 1, 2a, 2b, 3a, 3b |
| right_item_text | Feeling bad about yourself, Feeling down or depressed, Feeling hopeless, Feeling that you are a failure, Feeling that you have let your family down |
| fixation_onset_ms | 127607 to 1983054 |
| chosen_side | left, right, skip |
| chosen_item_number | 1, 2a, 2b, 3a, 3b |
| chosen_item_text | Feeling bad about yourself, Feeling down or depressed, Feeling hopeless, Feeling that you are a failure, Feeling that you have let your family down |
| skipped | FALSE, TRUE |
| feedback_text | Compensation should be more, I would have liked a debriefing on the study., none, None, thank you |
| wave | 1 to 2 |

## Columns in `demographic.csv`

| column | example |
| --- | --- |
| participant | 5dcdb60be64aaa07c14065cc, 60aad516e34718d318bfb44d, 652bfffd086dd362bc297eb8, 6772e0f1846cebdd54673b53, 69ea53a90c6cacb935a68043 |
| age | 18 to 66 |
| sex | Female, Male |
| ethnicity_simplified | Black, Mixed, White |
| country_of_residence | Canada, Poland, South Africa, United Kingdom, United States |
| student_status | DATA_EXPIRED, No, Yes |
| employment_status | DATA_EXPIRED, Full-Time, Part-Time, Unemployed (and job seeking) |
| time_taken | 992 to 2070 |

## Columns in `likert.csv`

| column | example |
| --- | --- |
| participant | 5dcdb60be64aaa07c14065cc, 60aad516e34718d318bfb44d, 652bfffd086dd362bc297eb8, 6772e0f1846cebdd54673b53, 69ea53a90c6cacb935a68043 |
| wave | 1 to 2 |
| trial | 1 to 16 |
| item | 1 to 16 |
| likert_response | 0 to 3 |
| likert_response_lable | More than half the days, Nearly every day, Not at all, Several days |
| rt | 306 to 81464 |
| window_status | left, ok |
| item_phq_number | 1, 2a, 2b, 3a, 3b |
| item_phq_text | Feeling bad about yourself, Feeling down or depressed, Feeling hopeless, Feeling that you are a failure, Feeling that you have let your family down |

## Columns in `pairwise.csv`

| column | example |
| --- | --- |
| participant | 5dcdb60be64aaa07c14065cc, 60aad516e34718d318bfb44d, 652bfffd086dd362bc297eb8, 6772e0f1846cebdd54673b53, 69ea53a90c6cacb935a68043 |
| wave | 1 to 2 |
| trial | 1 to 105 |
| left_item | 1 to 15 |
| right_item | 1 to 15 |
| chosen_item | 1 to 15 |
| rt | 83 to 186036 |
| skipped | FALSE, TRUE |
| window_status | left, ok |
| left_item_phq_number | 1, 2a, 2b, 3a, 3b |
| right_item_phq_number | 1, 2a, 2b, 3a, 3b |
| left_item_phq_text | Feeling bad about yourself, Feeling down or depressed, Feeling hopeless, Feeling that you are a failure, Feeling that you have let your family down |
| right_item_phq_text | Feeling bad about yourself, Feeling down or depressed, Feeling hopeless, Feeling that you are a failure, Feeling that you have let your family down |
| chosen_side | left, right, skip |
| chosen_item_phq_number | 1, 2a, 2b, 3a, 3b |
| chosen_item_phq_text | Feeling bad about yourself, Feeling down or depressed, Feeling hopeless, Feeling that you are a failure, Feeling that you have let your family down |

## Columns in `item_lookup.csv`

| column | example |
| --- | --- |
| item_code | 1, 2a, 2b, 3a, 3b |
| item_text | Feeling bad about yourself, Feeling down or depressed, Feeling hopeless, Feeling that you are a failure, Feeling that you have let your family down |
| item | 1 to 16 |

