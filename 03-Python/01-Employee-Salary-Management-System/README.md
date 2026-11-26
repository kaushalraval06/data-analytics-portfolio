# Employee Salary Management System — Python

**Tools:** Python 3 (standard library only), Spyder
**Built for:** SkillVersed PG Data Analytics, Python Phase 3, September 2026

A menu-driven console program (a small ERP-style prototype) that stores employee records and calculates salaries.

## How to run
```bash
python employee_salary_system.py
```
The program starts with 10 sample employees and shows a numbered menu until you choose Exit.

## Features (8 modules)
| # | Module | What it does |
|---|---|---|
| 1 | Add Employee | Adds a new employee with full input validation and a duplicate-ID check |
| 2 | View All Employees | Prints every employee in aligned columns |
| 3 | Search | Finds an employee by ID or name |
| 4 | Calculate Salary | Shows gross and net salary for one employee |
| 5 | Salary Analysis | Highest, lowest and average salaries |
| 6 | Department Analysis | Headcount and salary totals by department |
| 7 | Update Employee | Changes any field; a blank entry keeps the current value |
| 8 | Delete Employee | Removes an employee after confirmation |

## Design decisions
- **Data structure:** each employee is a dictionary (ID, name, department, basic, allowance, bonus, deduction), and all employees sit in one list. Named keys (`emp["basic"]`) keep the code readable, and the list lets every module loop over however many employees exist.
- **Calculated, not stored:** gross and net salary are always calculated fresh by `calculate_gross()` and `calculate_net()`, so they can never go out of date after an update.
- **Input validation:** two reusable functions (`get_valid_number`, `get_number_or_keep`) use `while True` + `try/except` to reject text and negative numbers, so the program never crashes on bad input and validation is identical everywhere.
- **Hardest bug:** the duplicate-ID check returned too early because a `return False` was indented inside the loop; moving it after the loop fixed it.

## Files
| File | Description |
|---|---|
| `employee_salary_system.py` | The program (15 functions, menu loop) |
| `Output_Evidence.docx` | Screenshots of every module working |
| `Short_Report.docx` | Approach, design choices and problems solved |
