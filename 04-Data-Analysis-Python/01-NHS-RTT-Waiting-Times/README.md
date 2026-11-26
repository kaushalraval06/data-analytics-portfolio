# NHS Hospital Waiting Times Analysis — Python (pandas)

**Question:** How long are patients waiting for planned hospital treatment in England?
**Tools:** Python 3.12, pandas, numpy, matplotlib, seaborn (Spyder)
**Data:** [NHS England — Consultant-led Referral to Treatment (RTT) Waiting Times](https://www.england.nhs.uk/statistics/statistical-work-areas/rtt-waiting-times/), monthly full CSV files April 2025 – March 2026, combined into **2,194,667 rows × 121 columns (967 MB)**
**Built for:** SkillVersed PG Data Analytics, Python Phase 4, October 2026

![Waiting list trend](charts/01_waiting_list_trend.png)

## What I did
One script, `healthcare_analysis.py`, with one function per stage:

| Stage | Function | What it does |
|---|---|---|
| 1. Load | `load_data()` | Reads the combined CSV and confirms its size |
| 2. Explore | `explore_data()` | Column types, first/last rows, summary statistics, unique values |
| 3. Assess | `assess_quality()` | 8 data-quality checks: missing values and their pattern, duplicates, data types, negatives, renamed codes, subtotal rows, outliers, missing months |
| 4. Clean | `clean_data()` | Keeps the waiting-list pathway only, removes subtotal rows (71.6% of rows removed, patient count unchanged), fills blank week bands with 0, converts Period to a date, builds 18-week and 52-week measures, aggregates to 43,248 rows |
| 5. Analyse | `analyse()` | Answers 6 questions: overall position, specialties, monthly trend, provider ranking, correlation, NHS vs private providers |
| 6. Visualise | `visualise()` | Saves 6 charts to `charts/` |

`combine_rtt_months.py` stacked the 12 monthly files after checking all had identical columns; the combined row count equals the sum of the 12 files.

## Key findings
- **Trauma and orthopaedics** has the largest waiting list (**826,172 patients** in March 2026), and 40.9% have waited over 18 weeks.
- **Oral surgery** has the highest share of long waits (**44.4%** over 18 weeks).
- The share waiting over 18 weeks fell from **37.5% to 34.8%** in March 2026.
- **95,824 patients** were still waiting over a year (52+ weeks) in March 2026 — 1.4%, above the goal of under 1%.
- **Private providers** handle only 6.3% of waiting patients; their performance varies widely and their shorter waits partly reflect simpler cases.

## Recommendations
1. Prioritise trauma and orthopaedics, then oral surgery.
2. Keep up the capacity push seen in March 2026.
3. A dedicated effort to clear patients waiting over 52 weeks.
4. Use private providers for routine operations, carefully, so NHS hospitals can focus on complex cases.

## Charts
| | |
|---|---|
| ![](charts/02_18_week_performance.png) | ![](charts/03_specialty_long_waits.png) |
| ![](charts/05_size_vs_long_waits.png) | ![](charts/06_nhs_vs_private.png) |

## How to run
Download the 12 monthly "Full CSV data file" extracts from NHS England, run `combine_rtt_months.py`, then:
```bash
python healthcare_analysis.py
```
The script builds `charts/` and `nhs_rtt_cleaned.csv` on its own (tested from a clean folder).

## Files
| File | Description |
|---|---|
| `healthcare_analysis.py` | Full analysis pipeline (6 stages) |
| `combine_rtt_months.py` | Combines the 12 monthly files |
| `nhs_rtt_cleaned.csv` | Cleaned, aggregated output (43,248 rows) |
| `charts/` | The 6 charts |
| `Healthcare_Data_Analysis_Report.docx` | Full report, including cleaning log and obstacles |

The raw combined file (967 MB) is not included; download the monthly files from the NHS England link above.
