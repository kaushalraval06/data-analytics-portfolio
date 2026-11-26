-- ============================================================
-- Kaushal_Queries.sql
-- Social-Impact SQL Analytics Project -- West Yorkshire Police Crime Data
-- Run against: wy_crime_project (street_crimes, outcomes)
-- ============================================================

USE wy_crime_project;

-- ============================================================
-- Q1 | PERSPECTIVE 1: Geographic Hotspot Analysis | EASY
-- Question: List all distinct LSOA names where at least one crime was
--           recorded, sorted alphabetically.
-- Concept:  Basic SELECT — DISTINCT, ORDER BY
-- ============================================================
SELECT DISTINCT lsoa_name
FROM wy_crime_project.street_crimes
ORDER BY lsoa_name;

-- ============================================================
-- Q2 | PERSPECTIVE 1: Geographic Hotspot Analysis | EASY
-- Question: Show all crimes recorded in LSOA "Bradford 001A", with
--           month and crime type.
-- Concept:  Basic WHERE
-- ============================================================
SELECT crime_month, crime_type, lsoa_name
FROM wy_crime_project.street_crimes
WHERE lsoa_name = 'Bradford 001A';

-- ============================================================
-- Q3 | PERSPECTIVE 1: Geographic Hotspot Analysis | EASY
-- Question: Retrieve crime type, month, and location for all
--           robberies in Leeds-area LSOAs.
-- Concept:  Basic WHERE — LIKE
-- ============================================================
SELECT crime_type, crime_month, location
FROM wy_crime_project.street_crimes
WHERE lsoa_name like 'leeds%' and crime_type = 'Robbery';

-- ============================================================
-- Q4 | PERSPECTIVE 1: Geographic Hotspot Analysis | EASY
-- Question: List the 20 most recent crime records with a known LSOA,
--           showing crime type, month, LSOA name, and location.
-- Concept:  Basic WHERE — IS NOT NULL, ORDER BY, LIMIT
-- ============================================================
SELECT lsoa_name, crime_type, crime_month, location 
FROM wy_crime_project.street_crimes
where lsoa_code is not null
order by crime_month desc ;

-- ============================================================
-- Q5 | PERSPECTIVE 1: Geographic Hotspot Analysis | EASY
-- Question: Show all distinct crime types that have occurred in LSOA
--           "Wakefield 015B".
-- Concept:  Basic WHERE + DISTINCT
-- ============================================================
SELECT distinct crime_type 
FROM wy_crime_project.street_crimes
where lsoa_name = 'Wakefield 015B' ;

-- ============================================================
-- Q6 | PERSPECTIVE 1: Geographic Hotspot Analysis | MEDIUM
-- Question: For each LSOA, count total crimes and show only LSOAs
--           with more than 500.
-- Concept:  GROUP BY, HAVING
-- ============================================================
SELECT lsoa_name, count(*) as total_count 
   FROM wy_crime_project.street_crimes
   group by lsoa_name 
   having total_count > 500 ;
   
-- ============================================================
-- Q7 | PERSPECTIVE 1: Geographic Hotspot Analysis | MEDIUM
-- Question: For each LSOA, count burglaries specifically, ordered
--           highest to lowest.
-- Concept:  GROUP BY + WHERE filter
-- ============================================================
SELECT lsoa_name, count(*) as total_count
   FROM wy_crime_project.street_crimes
   where crime_type = 'Burglary'
   group by lsoa_name
   order by total_count desc ;

-- ============================================================
-- Q8 | PERSPECTIVE 1: Geographic Hotspot Analysis | MEDIUM
-- Question: Count the number of distinct crime types present in each
--           LSOA, keeping only LSOAs with 10 or more distinct types.
-- Concept:  GROUP BY, COUNT DISTINCT, HAVING
-- ============================================================
SELECT count(distinct crime_type) as total_crime_count, lsoa_name
   FROM wy_crime_project.street_crimes
   group by lsoa_name
   having total_crime_count>=10 ;

-- ============================================================
-- Q9 | PERSPECTIVE 1: Geographic Hotspot Analysis | MEDIUM
-- Question: For each LSOA, calculate what percentage of its crimes
--           are "Violence and sexual offences".
-- Concept:  GROUP BY + conditional aggregation
-- ============================================================
SELECT lsoa_name, COUNT(*) AS total_crime_count,
    SUM(CASE WHEN crime_type = 'Violence and sexual offences' THEN 1 ELSE 0 END) AS total_crime_count_vs,
    ROUND((SUM(CASE WHEN crime_type = 'Violence and sexual offences' THEN 1 ELSE 0 END) / COUNT(*)) * 100, 2) AS violence_percentage
FROM wy_crime_project.street_crimes
GROUP BY lsoa_name;
-- Did with the help of AI, I was able to derive Total_crime_count and total_crime_count_vs(vs short for violence and sexual offences), I had the logic of dividing this two columns and multiplying it with 100 for percentage but I stuggled in how to put it as a correct query.
-- ============================================================
-- Q10 | PERSPECTIVE 1: Geographic Hotspot Analysis | MEDIUM
-- Question: For each LSOA, compare crime counts between the first 12
--           months and the second 12 months of the dataset to see
--           which areas are trending up.
-- Concept:  GROUP BY + conditional aggregation
-- ============================================================
SELECT lsoa_name, 
sum(case when crime_month between '2024-07' and '2025-06' then 1 else 0 end) as year1_count,
sum(case when crime_month between '2025-07' and '2026-06' then 1 else 0 end ) as year2_count,
(SUM(CASE WHEN crime_month BETWEEN '2025-07' AND '2026-06' THEN 1 ELSE 0 END) 
 - SUM(CASE WHEN crime_month BETWEEN '2024-07' AND '2025-06' THEN 1 ELSE 0 END)) AS crime_change
FROM wy_crime_project.street_crimes
group by lsoa_name ;

-- ============================================================
-- Q11 | PERSPECTIVE 1: Geographic Hotspot Analysis | DIFFICULT
-- Question: Rank all LSOAs by total crime volume and return the top
--           10 with their rank.
-- Concept:  CTE + window function — RANK
-- ============================================================
WITH t1 AS (
    SELECT lsoa_name, COUNT(*) AS total_crimes
    FROM wy_crime_project.street_crimes
    WHERE lsoa_name IS NOT NULL
    GROUP BY lsoa_name
)
SELECT lsoa_name, total_crimes,
    RANK() OVER (ORDER BY total_crimes DESC) AS crime_rank
FROM t1
ORDER BY total_crimes DESC
LIMIT 10;

-- ============================================================
-- Q12 | PERSPECTIVE 1: Geographic Hotspot Analysis | DIFFICULT
-- Question: For each LSOA, show what share of that LSOA total crime
--           each crime type represents.
-- Concept:  Window function — PARTITION BY
-- ============================================================
-- [ write and test your query here ]


-- ============================================================
-- Q13 | PERSPECTIVE 1: Geographic Hotspot Analysis | DIFFICULT
-- Question: Create a view summarising total crimes and total
--           burglaries per LSOA, then use it to find LSOAs where
--           burglary makes up more than 10% of all crime.
-- Concept:  VIEW
-- ============================================================
CREATE VIEW lsoa_crime_summary AS
SELECT lsoa_name,
    COUNT(*) AS total_crimes,
    SUM(CASE WHEN crime_type = 'Burglary' THEN 1 ELSE 0 END) AS burglary_count
FROM wy_crime_project.street_crimes
WHERE lsoa_name IS NOT NULL
GROUP BY lsoa_name;

SELECT lsoa_name, total_crimes, burglary_count,
    ROUND((burglary_count / total_crimes) * 100, 2) AS burglary_pct
FROM lsoa_crime_summary
WHERE (burglary_count / total_crimes) * 100 > 10
ORDER BY burglary_pct DESC;


-- ============================================================
-- Q14 | PERSPECTIVE 1: Geographic Hotspot Analysis | DIFFICULT
-- Question: Find the single most common crime type in each LSOA.
-- Concept:  CTE + window function — ROW_NUMBER, top-N-per-group
-- ============================================================
-- [ write and test your query here ]


-- ============================================================
-- Q15 | PERSPECTIVE 1: Geographic Hotspot Analysis | DIFFICULT
-- Question: Identify LSOAs where crime in the most recent 6 months is
--           at least 20% higher than in the prior 6 months.
-- Concept:  CTE, windowed comparison
-- ============================================================
-- [ write and test your query here ]


-- ============================================================
-- Q16 | PERSPECTIVE 2: Temporal & Seasonal Trends | EASY
-- Question: List all distinct months present in the dataset, in
--           chronological order.
-- Concept:  DISTINCT, ORDER BY
-- ============================================================
SELECT distinct crime_month
FROM wy_crime_project.street_crimes
order by crime_month;

-- ============================================================
-- Q17 | PERSPECTIVE 2: Temporal & Seasonal Trends | EASY
-- Question: Show all crimes recorded during December 2024, with crime
--           type and LSOA name.
-- Concept:  Basic WHERE
-- ============================================================
SELECT crime_type, lsoa_name 
FROM wy_crime_project.street_crimes
where crime_month = '2024-12';

-- ============================================================
-- Q18 | PERSPECTIVE 2: Temporal & Seasonal Trends | EASY
-- Question: Retrieve all vehicle crime records reported between
--           January and March 2026.
-- Concept:  Basic WHERE — date range
-- ============================================================
SELECT crime_type, crime_month
FROM wy_crime_project.street_crimes
WHERE crime_type = 'Vehicle crime' AND crime_month BETWEEN '2026-01' AND '2026-03';
--or
SELECT crime_month, COUNT(*)
   FROM wy_crime_project.street_crimes
   WHERE crime_type = 'Vehicle crime' AND crime_month BETWEEN '2026-01' AND '2026-03'
   GROUP BY crime_month;

-- ============================================================
-- Q19 | PERSPECTIVE 2: Temporal & Seasonal Trends | EASY
-- Question: List the 10 most recent robbery records, newest first.
-- Concept:  Basic WHERE, ORDER BY, LIMIT
-- ============================================================
SELECT *
FROM wy_crime_project.street_crimes
WHERE crime_type = 'Robbery'
ORDER BY crime_month DESC
LIMIT 10;

-- ============================================================
-- Q20 | PERSPECTIVE 2: Temporal & Seasonal Trends | EASY
-- Question: Show all distinct crime types that occurred during July
--           2024, the first month of data.
-- Concept:  Basic WHERE + DISTINCT
-- ============================================================
SELECT distinct crime_type 
FROM wy_crime_project.street_crimes
WHERE crime_month = '2024-07' ;

-- ============================================================
-- Q21 | PERSPECTIVE 2: Temporal & Seasonal Trends | MEDIUM
-- Question: For each month, count total crimes across the force, in
--           chronological order.
-- Concept:  GROUP BY, COUNT
-- ============================================================
SELECT crime_month, count(*) as total_crimes
FROM wy_crime_project.street_crimes
group by crime_month
order by crime_month ;

-- ============================================================
-- Q22 | PERSPECTIVE 2: Temporal & Seasonal Trends | MEDIUM
-- Question: For each month, count Burglary vs Vehicle crime side by
--           side.
-- Concept:  GROUP BY + conditional aggregation
-- ============================================================
SELECT crime_month,
sum(case when crime_type = 'Burglary' then 1 else 0 end) as Buglary_crime,
sum(case when crime_type = 'Vehicle crime' then 1 else 0 end) as Vehicle_crime 
FROM wy_crime_project.street_crimes
group by crime_month;

-- ============================================================
-- Q23 | PERSPECTIVE 2: Temporal & Seasonal Trends | MEDIUM
-- Question: For each crime type, show total count and number of
--           distinct months it appeared in.
-- Concept:  GROUP BY, COUNT DISTINCT
-- ============================================================
select crime_type, count(*) as total_count, count(distinct crime_month) as distinct_month_appearance
from wy_crime_project.street_crimes
group by crime_type ;

-- ============================================================
-- Q24 | PERSPECTIVE 2: Temporal & Seasonal Trends | MEDIUM
-- Question: Identify which single month had the highest total crime
--           count, and which had the lowest.
-- Concept:  GROUP BY, ORDER BY / MIN-MAX
-- ============================================================
(SELECT crime_month, COUNT(*) AS total_crimes
 FROM wy_crime_project.street_crimes
 GROUP BY crime_month
 ORDER BY total_crimes DESC
 LIMIT 1)
UNION
(SELECT crime_month, COUNT(*) AS total_crimes
 FROM wy_crime_project.street_crimes
 GROUP BY crime_month
 ORDER BY total_crimes ASC
 LIMIT 1);

-- ============================================================
-- Q25 | PERSPECTIVE 2: Temporal & Seasonal Trends | MEDIUM
-- Question: Group months into quarters and show total crime per
--           quarter.
-- Concept:  GROUP BY with CASE WHEN bucketing
-- ============================================================
SELECT 
    CASE 
        WHEN crime_month IN ('2024-07','2024-08','2024-09') THEN '2024 Jul-Sep'
        WHEN crime_month IN ('2024-10','2024-11','2024-12') THEN '2024 Oct-Dec'
        WHEN crime_month IN ('2025-01','2025-02','2025-03') THEN '2025 Jan-Mar'
        WHEN crime_month IN ('2025-04', '2025-05', '2025-06') THEN '2025 Apr-Jun'
        WHEN crime_month IN ('2025-07', '2025-08', '2025-09') THEN '2025 Jul-Sep'
        WHEN crime_month IN ('2025-10', '2025-11', '2025-12') THEN '2025 Oct-Dec'
        WHEN crime_month IN ('2026-01', '2026-02', '2026-03') THEN '2026 Jan-Mar'
        WHEN crime_month IN ('2026-04', '2026-05', '2026-06') THEN '2026 Apr-Jun'
    END AS quarter,
    COUNT(*) AS total_crimes
FROM wy_crime_project.street_crimes
GROUP BY quarter
ORDER BY quarter;
-- Did it with the help of AI just the group by and order by thing, the quadrant 
-- ============================================================
-- Q26 | PERSPECTIVE 2: Temporal & Seasonal Trends | DIFFICULT
-- Question: Calculate the month-over-month change in total crime
--           count.
-- Concept:  CTE + window function — LAG
-- ============================================================
-- [ write and test your query here ]


-- ============================================================
-- Q27 | PERSPECTIVE 2: Temporal & Seasonal Trends | DIFFICULT
-- Question: Compare each month crime count to the same month one year
--           earlier.
-- Concept:  CTE + window function — LAG with a 12-row offset
-- ============================================================
-- [ write and test your query here ]


-- ============================================================
-- Q28 | PERSPECTIVE 2: Temporal & Seasonal Trends | DIFFICULT
-- Question: Calculate a 3-month moving average of total crime count.
-- Concept:  Window function — moving average
-- ============================================================
-- [ write and test your query here ]


-- ============================================================
-- Q29 | PERSPECTIVE 2: Temporal & Seasonal Trends | DIFFICULT
-- Question: Create a view of monthly crime totals, then find the 3
--           highest months using it.
-- Concept:  VIEW + CTE
-- ============================================================
-- [ write and test your query here ]


-- ============================================================
-- Q30 | PERSPECTIVE 2: Temporal & Seasonal Trends | DIFFICULT
-- Question: Compute a running (cumulative) total of crimes across the
--           full two years.
-- Concept:  Window function — running total
-- ============================================================
-- [ write and test your query here ]


-- ============================================================
-- Q31 | PERSPECTIVE 3: Crime Type Mix & Severity | EASY
-- Question: List all distinct crime types recorded in the dataset.
-- Concept:  DISTINCT
-- ============================================================
SELECT distinct crime_type 
FROM wy_crime_project.street_crimes ;

-- ============================================================
-- Q32 | PERSPECTIVE 3: Crime Type Mix & Severity | EASY
-- Question: Show all "Possession of weapons" records, with month and
--           LSOA name.
-- Concept:  Basic WHERE
-- ============================================================
SELECT crime_type, crime_month, lsoa_name
FROM wy_crime_project.street_crimes 
where crime_type = 'possession of weapons' ;

-- ============================================================
-- Q33 | PERSPECTIVE 3: Crime Type Mix & Severity | EASY
-- Question: Retrieve all records where crime type is "Robbery" or
--           "Burglary".
-- Concept:  Basic WHERE — IN
-- ============================================================
SELECT *
FROM wy_crime_project.street_crimes 
where crime_type in ('Robbery', 'Burglary' ) ;

-- ============================================================
-- Q34 | PERSPECTIVE 3: Crime Type Mix & Severity | EASY
-- Question: List the first 15 "Drugs" records, ordered by month.
-- Concept:  Basic WHERE, ORDER BY, LIMIT
-- ============================================================
SELECT *
FROM wy_crime_project.street_crimes 
where crime_type = 'Drugs' 
order by Crime_month
limit 15 ;

-- ============================================================
-- Q35 | PERSPECTIVE 3: Crime Type Mix & Severity | EASY
-- Question: Show all distinct LSOA names where "Theft from the
--           person" has occurred.
-- Concept:  Basic WHERE + DISTINCT
-- ============================================================
SELECT distinct lsoa_name
FROM wy_crime_project.street_crimes 
where crime_type = 'Theft from the person' ;

-- ============================================================
-- Q36 | PERSPECTIVE 3: Crime Type Mix & Severity | MEDIUM
-- Question: Count total crimes for each crime type, most to least
--           common.
-- Concept:  GROUP BY, COUNT, ORDER BY
-- ============================================================
SELECT count(*) as total_crime, crime_type
FROM wy_crime_project.street_crimes
GROUP BY crime_type
ORDER BY total_crime desc ;

-- ============================================================
-- Q37 | PERSPECTIVE 3: Crime Type Mix & Severity | MEDIUM
-- Question: Calculate what percentage of all crimes each crime type
--           represents.
-- Concept:  GROUP BY + aggregate arithmetic
-- ============================================================
SELECT crime_type,
count(*) as crime_count,
round((count(*) / (select count(*) from wy_crime_project.street_crimes )) * 100, 2) as pct_of_total
FROM wy_crime_project.street_crimes
 group by crime_type ;

-- ============================================================
-- Q38 | PERSPECTIVE 3: Crime Type Mix & Severity | MEDIUM
-- Question: For each crime type, count how many distinct LSOAs it has
--           occurred in.
-- Concept:  GROUP BY, COUNT DISTINCT
-- ============================================================
SELECT crime_type, count(distinct lsoa_name) as count_of_crime
FROM wy_crime_project.street_crimes
 group by crime_type ;

-- ============================================================
-- Q39 | PERSPECTIVE 3: Crime Type Mix & Severity | MEDIUM
-- Question: Show crime types with fewer than 10,000 total records
--           over the two years.
-- Concept:  GROUP BY, HAVING
-- ============================================================
SELECT crime_type, count(*) as total_crime
FROM wy_crime_project.street_crimes 
group by crime_type 
having total_crime < 10000;

-- ============================================================
-- Q40 | PERSPECTIVE 3: Crime Type Mix & Severity | MEDIUM
-- Question: Compare monthly counts of "Violence and sexual offences"
--           vs "Anti-social behaviour".
-- Concept:  GROUP BY + conditional aggregation
-- ============================================================
SELECT crime_month,
sum(case when crime_type = 'Violence and sexual offences' then 1 else 0 end) as VS_crime,
sum(case when crime_type = 'Anti-social behaviour' then 1 else 0 end) as AS_crime 
FROM wy_crime_project.street_crimes
group by crime_month;

-- ============================================================
-- Q41 | PERSPECTIVE 3: Crime Type Mix & Severity | DIFFICULT
-- Question: Rank the 14 crime types by total volume, showing each one
--           rank.
-- Concept:  Window function — RANK
-- ============================================================
-- [ write and test your query here ]


-- ============================================================
-- Q42 | PERSPECTIVE 3: Crime Type Mix & Severity | DIFFICULT
-- Question: Calculate each crime type cumulative share of total crime
--           and flag which types make up the top 80%.
-- Concept:  CTE + running-total window function
-- ============================================================
-- [ write and test your query here ]


-- ============================================================
-- Q43 | PERSPECTIVE 3: Crime Type Mix & Severity | DIFFICULT
-- Question: Create a view of crime counts by type and month, then
--           find the month each crime type peaked.
-- Concept:  VIEW + window function, top-per-group
-- ============================================================
-- [ write and test your query here ]


-- ============================================================
-- Q44 | PERSPECTIVE 3: Crime Type Mix & Severity | DIFFICULT
-- Question: Calculate the month-over-month percentage change in
--           "Vehicle crime" specifically.
-- Concept:  CTE + window function — LAG
-- ============================================================
-- [ write and test your query here ]


-- ============================================================
-- Q45 | PERSPECTIVE 3: Crime Type Mix & Severity | DIFFICULT
-- Question: Identify crime types whose year-over-year total increased
--           by more than 15%.
-- Concept:  CTE, windowed comparison
-- ============================================================
-- [ write and test your query here ]


-- ============================================================
-- Q46 | PERSPECTIVE 4: Case Outcome & Resolution Effectiveness | EASY
-- Question: List all distinct outcome types recorded in the outcomes
--           table.
-- Concept:  DISTINCT
-- ============================================================
SELECT distinct outcome_type
FROM wy_crime_project.outcomes ;

-- ============================================================
-- Q47 | PERSPECTIVE 4: Case Outcome & Resolution Effectiveness | EASY
-- Question: Show all crimes with a "Last outcome category" of "Under
--           investigation", including crime type and LSOA name.
-- Concept:  Basic WHERE
-- ============================================================
SELECT last_outcome_category, crime_type, lsoa_name
   FROM wy_crime_project.street_crimes
   where last_outcome_category = 'Under investigation' ;

-- ============================================================
-- Q48 | PERSPECTIVE 4: Case Outcome & Resolution Effectiveness | EASY
-- Question: Retrieve all outcome records where the outcome type is
--           "Suspect charged".
-- Concept:  Basic WHERE
-- ============================================================
SELECT *
FROM wy_crime_project.outcomes
where outcome_type = 'Suspect charged' ;

-- ============================================================
-- Q49 | PERSPECTIVE 4: Case Outcome & Resolution Effectiveness | EASY
-- Question: List the first 15 crime records with a blank "Last
--           outcome category" (Anti-social behaviour with no formal
--           outcome), showing crime type and month.
-- Concept:  Basic WHERE — IS NULL, LIMIT
-- ============================================================
SELECT crime_type, crime_month 
FROM wy_crime_project.street_crimes
WHERE last_outcome_category = ''
limit 15 ;

-- ============================================================
-- Q50 | PERSPECTIVE 4: Case Outcome & Resolution Effectiveness | EASY
-- Question: Show all distinct "Last outcome category" values that
--           appear for Robbery specifically.
-- Concept:  Basic WHERE + DISTINCT
-- ============================================================
SELECT distinct last_outcome_category 
FROM wy_crime_project.street_crimes
WHERE crime_type = 'Robbery' ; 

-- ============================================================
-- Q51 | PERSPECTIVE 4: Case Outcome & Resolution Effectiveness | MEDIUM
-- Question: For each "Last outcome category", count how many crimes
--           fall into it, most to least common.
-- Concept:  GROUP BY, COUNT
-- ============================================================
SELECT Last_outcome_category, count(*) as total_count
FROM `wy_crime_project`.`street_crimes`
group by last_outcome_category 
order by total_count desc ;

-- ============================================================
-- Q52 | PERSPECTIVE 4: Case Outcome & Resolution Effectiveness | MEDIUM
-- Question: Join crimes and outcomes on Crime ID; for Burglary
--           specifically, count outcomes grouped by outcome type.
-- Concept:  JOIN + GROUP BY
-- ============================================================
SELECT o.outcome_type, COUNT(*) AS total_count
FROM wy_crime_project.street_crimes c
JOIN wy_crime_project.outcomes o
    ON c.crime_id = o.crime_id
WHERE c.crime_type = 'Burglary'
GROUP BY o.outcome_type;

-- ============================================================
-- Q53 | PERSPECTIVE 4: Case Outcome & Resolution Effectiveness | MEDIUM
-- Question: For each crime type, calculate the count and percentage
--           with "Last outcome category" = "Unable to prosecute
--           suspect".
-- Concept:  GROUP BY + conditional aggregation
-- ============================================================
SELECT crime_type,
    COUNT(*) AS total_count,
    SUM(CASE WHEN last_outcome_category = 'Unable to prosecute suspect' THEN 1 ELSE 0 END) AS unresolved_count,
    ROUND((SUM(CASE WHEN last_outcome_category = 'Unable to prosecute suspect' THEN 1 ELSE 0 END) / COUNT(*)) * 100, 2) AS unresolved_pct
FROM wy_crime_project.street_crimes
GROUP BY crime_type;

-- ============================================================
-- Q54 | PERSPECTIVE 4: Case Outcome & Resolution Effectiveness | MEDIUM
-- Question: Join crimes and outcomes; for Vehicle crime, show how
--           many resulted in "Suspect charged" vs other outcomes.
-- Concept:  JOIN + GROUP BY + WHERE
-- ============================================================
SELECT o. outcome_type, COUNT(*) AS total_count
FROM wy_crime_project.street_crimes c
JOIN wy_crime_project.outcomes o
    ON c.crime_id = o.crime_id
WHERE c.crime_type = 'Vehicle crime'
GROUP BY o. outcome_type;

-- ============================================================
-- Q55 | PERSPECTIVE 4: Case Outcome & Resolution Effectiveness | MEDIUM
-- Question: For each LSOA, count crimes with "Investigation complete;
--           no suspect identified", restricted to LSOAs with more
--           than 50 such cases.
-- Concept:  GROUP BY + HAVING
-- ============================================================
SELECT lsoa_name, 
    SUM(CASE WHEN last_outcome_category = 'Investigation complete; no suspect identified' THEN 1 ELSE 0 END) AS case_count
FROM wy_crime_project.street_crimes
GROUP BY lsoa_name
HAVING case_count> 50;

-- ============================================================
-- Q56 | PERSPECTIVE 4: Case Outcome & Resolution Effectiveness | DIFFICULT
-- Question: Using a business definition of "resolved" vs "unresolved"
--           outcomes of your own choosing, calculate a resolution
--           rate per crime type and rank crime types by it.
-- Concept:  CTE + JOIN + window function
-- ============================================================
-- [ write and test your query here ]


-- ============================================================
-- Q57 | PERSPECTIVE 4: Case Outcome & Resolution Effectiveness | DIFFICULT
-- Question: Create a view joining crimes and outcomes to summarise
--           outcomes per LSOA, then find the 10 LSOAs with the lowest
--           share of "Unable to prosecute suspect".
-- Concept:  VIEW
-- ============================================================
-- [ write and test your query here ]


-- ============================================================
-- Q58 | PERSPECTIVE 4: Case Outcome & Resolution Effectiveness | DIFFICULT
-- Question: For each crime type, find the single most common outcome.
-- Concept:  Window function — ROW_NUMBER, top-per-group
-- ============================================================
-- [ write and test your query here ]


-- ============================================================
-- Q59 | PERSPECTIVE 4: Case Outcome & Resolution Effectiveness | DIFFICULT
-- Question: Calculate the month-over-month trend in "Suspect charged"
--           outcomes across the two years.
-- Concept:  CTE + JOIN + LAG
-- ============================================================
-- [ write and test your query here ]


-- ============================================================
-- Q60 | PERSPECTIVE 4: Case Outcome & Resolution Effectiveness | DIFFICULT
-- Question: Identify crime types whose resolution rate (using your
--           own reasonable definition) falls below the force-wide
--           average.
-- Concept:  Subquery vs. an aggregate benchmark
-- ============================================================
-- [ write and test your query here ]


-- ============================================================
-- Q61 | PERSPECTIVE 5: Comparative Benchmarking | EASY
-- Question: List all crimes recorded in Leeds-area LSOAs during June
--           2026.
-- Concept:  Basic WHERE — LIKE + date filter
-- ============================================================
SELECT *
FROM wy_crime_project.street_crimes
WHERE lsoa_name like 'leeds%' and crime_month = '2026-06';

-- ============================================================
-- Q62 | PERSPECTIVE 5: Comparative Benchmarking | EASY
-- Question: Show all crimes recorded in "Bradford 001A" or "Wakefield
--           015B", with crime type and month.
-- Concept:  Basic WHERE — IN
-- ============================================================
SELECT lsoa_name, crime_type, crime_month 
FROM wy_crime_project.street_crimes
WHERE lsoa_name in ('Bradford 001A', 'Wakefield 015B') ;

-- ============================================================
-- Q63 | PERSPECTIVE 5: Comparative Benchmarking | EASY
-- Question: Retrieve all Burglary crimes reported during the first
--           year of data (Jul 2024–Jun 2025).
-- Concept:  Basic WHERE — date range
-- ============================================================
SELECT crime_type, crime_month
FROM wy_crime_project.street_crimes
WHERE crime_type = 'Burglary' and crime_month between '2024-07' and '2025-06' ;

-- ============================================================
-- Q64 | PERSPECTIVE 5: Comparative Benchmarking | EASY
-- Question: List the 10 most recent Criminal damage and arson records
--           in Kirklees-area LSOAs.
-- Concept:  Basic WHERE, ORDER BY, LIMIT
-- ============================================================
   SELECT crime_type,Lsoa_name, crime_month
   FROM wy_crime_project.street_crimes
   where crime_type = 'Criminal damage and arson' and lsoa_name like 'kirklees%'
   order by crime_month desc
   limit 10 ;

-- ============================================================
-- Q65 | PERSPECTIVE 5: Comparative Benchmarking | EASY
-- Question: Show all distinct LSOA names within Calderdale.
-- Concept:  Basic WHERE + DISTINCT
-- ============================================================
SELECT distinct lsoa_name
   FROM wy_crime_project.street_crimes
   where lsoa_name like 'calderdale%' ;

-- ============================================================
-- Q66 | PERSPECTIVE 5: Comparative Benchmarking | MEDIUM
-- Question: Compare total crime counts between the first 12 months
--           and the second 12 months of the dataset.
-- Concept:  GROUP BY + conditional aggregation
-- ============================================================
SELECT  
sum(case when crime_month between '2024-07' and '2025-06' then 1 else 0 end) as year1_count,
sum(case when crime_month between '2025-07' and '2026-06' then 1 else 0 end ) as year2_count
FROM wy_crime_project.street_crimes ;

-- ============================================================
-- Q67 | PERSPECTIVE 5: Comparative Benchmarking | MEDIUM
-- Question: For each of the five West Yorkshire districts, count
--           total crimes.
-- Concept:  GROUP BY with derived district grouping
-- ============================================================
SELECT 
CASE 
     WHEN lsoa_name LIKE 'Leeds%' THEN 'Leeds'
     WHEN lsoa_name LIKE 'Bradford%' THEN 'Bradford'
     WHEN lsoa_name LIKE 'Wakefield%' THEN 'Wakefield'
     WHEN lsoa_name LIKE 'Kirklees%' THEN 'Kirklees'
     WHEN lsoa_name LIKE 'Calderdale%' THEN 'Calderdale'
     END AS district,
     COUNT(*) AS total_crimes
FROM wy_crime_project.street_crimes
GROUP BY district
ORDER BY total_crimes DESC;


-- ============================================================
-- Q68 | PERSPECTIVE 5: Comparative Benchmarking | MEDIUM
-- Question: Compare average monthly crime counts between Leeds and
--           Wakefield.
-- Concept:  GROUP BY + AVG
-- ============================================================
SELECT 
    round(SUM(CASE WHEN lsoa_name LIKE 'Leeds%' THEN 1 ELSE 0 END) / COUNT(DISTINCT crime_month), 2) AS leeds_avg_per_month,
    round(SUM(CASE WHEN lsoa_name LIKE 'Wakefield%' THEN 1 ELSE 0 END) / COUNT(DISTINCT crime_month), 2) AS wakefield_avg_per_month
FROM wy_crime_project.street_crimes;

-- ============================================================
-- Q69 | PERSPECTIVE 5: Comparative Benchmarking | MEDIUM
-- Question: For each district, compare "Violence and sexual offences"
--           against total crime to see relative severity mix.
-- Concept:  GROUP BY + conditional aggregation
-- ============================================================
SELECT 
    CASE 
        WHEN lsoa_name LIKE 'Leeds%' THEN 'Leeds'
        WHEN lsoa_name LIKE 'Bradford%' THEN 'Bradford'
        WHEN lsoa_name LIKE 'Wakefield%' THEN 'Wakefield'
        WHEN lsoa_name LIKE 'Kirklees%' THEN 'Kirklees'
        WHEN lsoa_name LIKE 'Calderdale%' THEN 'Calderdale'
    END AS district,
    COUNT(*) AS total_crimes,
    SUM(CASE WHEN crime_type = 'Violence and sexual offences' THEN 1 ELSE 0 END) AS violence_count,
    ROUND((SUM(CASE WHEN crime_type = 'Violence and sexual offences' THEN 1 ELSE 0 END) / COUNT(*)) * 100, 2) AS violence_pct
FROM wy_crime_project.street_crimes
GROUP BY district;


-- ============================================================
-- Q70 | PERSPECTIVE 5: Comparative Benchmarking | MEDIUM
-- Question: Show the top 5 LSOAs by crime count in Bradford,
--           alongside the top 5 in Leeds.
-- Concept:  GROUP BY + UNION or two ranked subqueries
-- ============================================================
(SELECT lsoa_name, COUNT(*) AS crime_count
 FROM wy_crime_project.street_crimes
 WHERE lsoa_name LIKE 'Bradford%'
 GROUP BY lsoa_name
 ORDER BY crime_count DESC
 LIMIT 5)
UNION
(SELECT lsoa_name, COUNT(*) AS crime_count
 FROM wy_crime_project.street_crimes
 WHERE lsoa_name LIKE 'Leeds%'
 GROUP BY lsoa_name
 ORDER BY crime_count DESC
 LIMIT 5);

-- ============================================================
-- Q71 | PERSPECTIVE 5: Comparative Benchmarking | DIFFICULT
-- Question: Rank the five districts by total crime count, and
--           separately by year-over-year growth rate, to see whether
--           the highest-crime district is also the fastest-growing.
-- Concept:  CTE + window function
-- ============================================================
-- [ write and test your query here ]


-- ============================================================
-- Q72 | PERSPECTIVE 5: Comparative Benchmarking | DIFFICULT
-- Question: Create a view mapping each crime to its district and
--           aggregating monthly totals, then compute each district
--           3-month moving average from it.
-- Concept:  VIEW + window function
-- ============================================================
-- [ write and test your query here ]


-- ============================================================
-- Q73 | PERSPECTIVE 5: Comparative Benchmarking | DIFFICULT
-- Question: Using a 12-month offset comparison, compute
--           year-over-year percentage change for each district and
--           identify which improved the most.
-- Concept:  CTE + window function — LAG, PARTITION BY district
-- ============================================================
-- [ write and test your query here ]


-- ============================================================
-- Q74 | PERSPECTIVE 5: Comparative Benchmarking | DIFFICULT
-- Question: For each district, compute crime count and resolution
--           rate side by side (via the outcomes join), and rank
--           districts by resolution rate.
-- Concept:  CTE + JOIN + window function
-- ============================================================
-- [ write and test your query here ]


-- ============================================================
-- Q75 | PERSPECTIVE 5: Comparative Benchmarking | DIFFICULT
-- Question: Identify which district crime count exceeds the
--           force-wide average district crime count by the largest
--           margin.
-- Concept:  Subquery vs. an aggregate benchmark
-- ============================================================
-- [ write and test your query here ]

