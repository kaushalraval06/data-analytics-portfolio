# UK Road Safety Dashboard (2005–2010) — Excel

**Tools:** Microsoft Excel (PivotTables, PivotCharts, slicers, KPI cards)
**Data:** [UK Road Safety: Accidents and Vehicles — Kaggle](https://www.kaggle.com/datasets/tsiaras/uk-road-safety-accidents-and-vehicles) (police-reported accidents published by the Department for Transport), 1,048,416 accidents, 16 variables
**Built for:** SkillVersed PG Data Analytics, Phase 2 (supervised project), submitted July 2026

![Dashboard](dashboard.png)

## Business problem
Local council transport planners and Department for Transport policy teams need to know where serious accidents happen, under what conditions, and whether things are improving, so they can decide where to put lighting, speed limits, crossings and enforcement.

## What I did
- Worked with a 1M+ row dataset in Excel, checking blanks and "unknown" categories before analysis.
- Built PivotTables for trend, district, light, weather and time-of-day analysis.
- Designed a one-page interactive dashboard: 4 KPI cards, 5 charts, a key-insights panel and slicers for Year, Weather and Severity.
- Wrote a full project report (dataset choice, evaluation, audience, design decisions) — see `UK_Road_Safety_Project_Report.docx`.

## Key findings
- **1,048,416 accidents** and **1,425,760 casualties** over six years; **14.56%** were serious or fatal.
- Accidents fell every year, from **198,735 in 2005 to 144,419 in 2010**.
- **Birmingham** had the most accidents of any district (21,384), followed by Leeds and Manchester.
- **Evening rush hour** has the highest accident share (26.3%).
- Accidents in darkness — even on lit streets — are **22% more likely** to be serious or fatal than those in daylight.
- Wet or damp road surfaces appear in **28.8%** of serious and fatal accidents.

## Files
| File | Description |
|---|---|
| `dashboard.png` | Screenshot of the dashboard |
| `UK_Road_Safety_Project_Report.docx` | Full project report |

The Excel workbook (147 MB) is too large for GitHub; the data can be downloaded from the Kaggle link above.
