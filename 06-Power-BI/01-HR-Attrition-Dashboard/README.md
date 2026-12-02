# HR Attrition Dashboard (Power BI)

An interactive Power BI dashboard on 1,470 employees that answers one question: **who leaves the company, and what is linked to leaving?**

**Headline finding:** 16.1% of employees left (237 of 1,470). Attrition is three times higher for people who work overtime (30.5% vs 10.4%), and highest among Sales Representatives (39.8%), employees aged 18 to 25 (35.8%) and people in their first two years (29.8%).

![Dashboard](Screenshots/03_dashboard.png)

## Dataset

IBM HR Analytics Employee Attrition & Performance (Kaggle, open data):
https://www.kaggle.com/datasets/pavansubhasht/ibm-hr-analytics-attrition-dataset

One table, 1,470 employees and 35 columns: age, department, job role, overtime, income, tenure, satisfaction scores and whether the employee left (Attrition = Yes/No). No missing values and no duplicates.

## Tools and skills

- **Power BI Desktop** (run in Windows 11 on VMware Fusion on a Mac)
- **Power Query (M):** removing constant columns, custom columns with if / else if logic, data types
- **DAX measures:** COUNTROWS, SUM, DIVIDE, AVERAGE
- **Report design:** KPI cards, bar and column charts, sort-by-column, dropdown slicers

## 1. Data preparation (Power Query)

- Removed 3 columns that hold the same value for every employee and add nothing: EmployeeCount, Over18, StandardHours
- Added **Attrition Flag** (1 if the employee left, 0 if not), set as a whole number so it can be summed
- Added **Age Band** (18-25, 26-35, 36-45, 46-60) and **Tenure Band** (0-2, 3-5, 6-10, 11+ years at the company)
- Added **Tenure Order** (1 to 4) and used *Sort by column* so the tenure bands show in the right order instead of alphabetical order

![New columns](Screenshots/01_power_query_columns.png)
![Applied steps](Screenshots/02_applied_steps.png)

## 2. DAX measures

```
Total Employees    = COUNTROWS(HR)
Employees Left     = SUM(HR[Attrition Flag])
Active Employees   = [Total Employees] - [Employees Left]
Attrition Rate     = DIVIDE([Employees Left], [Total Employees])
Avg Monthly Income = AVERAGE(HR[MonthlyIncome])
Avg Age            = AVERAGE(HR[Age])
```

DIVIDE is used instead of "/" so the measure returns blank rather than an error if a filter leaves no employees.

## 3. Dashboard

- **KPI cards:** Attrition Rate 16.1%, Avg Age 36.9, Avg Monthly Income $6,503, Employees Left 237, Total Employees 1,470
- **Charts:** attrition rate by department, overtime, job role, tenure band and age band
- **Slicers:** marital status, gender and department, which filter every visual

## 4. Findings

| Factor | Highest attrition | Lowest attrition |
|---|---|---|
| Overtime | Works overtime: **30.5%** | No overtime: 10.4% |
| Job role | Sales Representative: **39.8%** | Research Director: 2.5% |
| Department | Sales: **20.6%** | Research & Development: 13.8% |
| Age | 18-25: **35.8%** | 36-45: 9.2% |
| Tenure | 0-2 years: **29.8%** | 11+ years: 8.1% |

Leavers also earned less on average ($4,787 a month against $6,833 for those who stayed).

## Recommendations

1. **Reduce overtime.** It is the strongest single factor: people working overtime leave at three times the rate of those who do not.
2. **Focus on Sales Representatives and Laboratory Technicians,** the two roles with the highest attrition, with pay reviews and clearer career paths.
3. **Strengthen onboarding and the first two years,** with mentoring and regular check-ins, since nearly 30% of new joiners leave in that time.
4. **Support young employees (18-25)** with development plans, as over a third of them leave.

## Limits

This is a sample dataset (created by IBM data scientists) from one point in time, so it shows which groups leave more but not why, and it cannot show trends over time.

## Files

- `HR_Attrition.pbix`: the Power BI report (Power Query steps, measures and dashboard)
- `WA_Fn-UseC_-HR-Employee-Attrition.csv`: the source data
- `Screenshots/`: Power Query and dashboard screenshots
