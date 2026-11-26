# West Yorkshire Crime & Outcomes Analysis — SQL (MySQL)

**Tools:** MySQL, MySQL Workbench
**Data:** [data.police.uk](https://data.police.uk/data/) — West Yorkshire Police street-level crimes and case outcomes, July 2024 – June 2026 (24 months): **600,525 crime records** and **536,505 outcome records**, joined on Crime ID
**Built for:** SkillVersed PG Data Analytics, SQL Phase 2, August 2026

## Business problem
A Basic Command Unit (BCU) commander at West Yorkshire Police has to decide how to allocate neighbourhood patrols and which crime types need a targeted operation. I wrote SQL to answer their questions from five perspectives:

1. **Geographic hotspots** — which neighbourhoods (LSOAs) carry the most crime, and of which type?
2. **Temporal and seasonal trends** — month to month, quarter to quarter, year over year
3. **Crime type mix** — which categories dominate, and how the mix is shifting
4. **Case outcomes** — how resolution varies by crime type and area (crimes joined to outcomes)
5. **Benchmarking** — how areas, crime types and periods compare with the force average

## What I did
- Imported 24 monthly crime and outcome files into MySQL (two tables: `street_crimes`, `outcomes`) and renamed columns for clean querying.
- Designed a **75-question bank** (15 per perspective, easy → difficult) — `75_Question_Bank_West_Yorkshire_Crime.txt`.
- Wrote and documented **52 queries**, each with the question, the SQL concept and a plain-English interpretation for the commander — `Kaushal_Queries.sql` and `Project_Report.docx`.
- SQL used: filtering (`WHERE`, `LIKE`, `IS NULL`), `GROUP BY` / `HAVING`, `CASE WHEN` bucketing (including quarter labels), `JOIN`s, `UNION`, CTEs, a `VIEW`, and window functions (`LAG`, `RANK`, `PARTITION BY`).

## Data quality checks
- About **99.2%** of source rows imported; the 0.8% gap (rows missing coordinates) is spread evenly across crime types, so it does not change the results.
- Found that MySQL Workbench silently limits results to 1,000 rows — early "broken" results were correct but truncated in the display.
- Found that "empty" outcome values were stored as empty strings, not NULL, so `IS NULL` matched nothing; fixed the filters accordingly.

## Key findings
- Over **56,000 anti-social behaviour records** never receive a Crime ID or a formal outcome — a large share of recorded crime that cannot be tracked to resolution.
- A small number of LSOAs in Leeds and Bradford stand out as hotspots well above the rest, making them clear first priorities for patrol allocation.
- Crime mix differs by district (for example Kirklees and Bradford have a different mix from Leeds), so policing priorities should differ by district.

## Status
52 of the 75 planned questions are answered, covering all five perspectives and every required SQL technique. The remaining 23 (mostly advanced window-function questions) are listed in the question bank as next steps.

## Files
| File | Description |
|---|---|
| `Kaushal_Queries.sql` | All queries, commented by perspective and difficulty |
| `Project_Report.docx` | Report with each query, its output and interpretation |
| `75_Question_Bank_West_Yorkshire_Crime.txt` | Full question bank |

The raw data (24 monthly folders) is not included because of its size; it can be downloaded from data.police.uk (force: West Yorkshire Police).
