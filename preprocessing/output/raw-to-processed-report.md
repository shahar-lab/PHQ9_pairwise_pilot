# Raw -> Processed Report

## Filter criteria and remaining participants

| Criterion | Omitted | Remaining |
| --- | --- | --- |
| Start (raw) | 0 | 10 |
| Missing a session in wave 1 or wave 2 | 0 | 10 |
| 2+ window aborts or failed attention check (likert or pairwise) | 1 |  9 |

## Trial-level filtering and remaining trials

| Dataset | Criterion | Omitted | Remaining |
| --- | --- | --- | --- |
| likert | Trial left the window (window_status != "ok") |  0 |  270 |
| likert | Implausible rt (< 200ms or > 10000ms) |  8 |  262 |
| pairwise | Trial left the window (window_status != "ok") |  2 | 1888 |
| pairwise | Implausible rt (< 200ms or > 10000ms) | 72 | 1816 |

