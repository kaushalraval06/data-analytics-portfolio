#!/usr/bin/env python3
# -*- coding: utf-8 -*-
"""
Created on Thu Sep 10 16:45:49 2026

@author: kaushalraval
"""

# ============================================================
# Employee Salary Management System
# SkillVersed - Python Phase 3, Level 2
# ============================================================

def calculate_gross(employee):
    # Calculates gross salary as basic + allowance + bonus
    gross = employee["basic"] + employee["allowance"] + employee["bonus"]
    return gross


def calculate_net(employee):
    # Calculates net salary as gross salary minus deduction
    gross = calculate_gross(employee)
    net = gross - employee["deduction"]
    return net


def id_exists(employees, emp_id):
    # Checks whether an Employee ID already exists in the list
    for emp in employees:
        if emp["id"] == emp_id:
            return True
    return False


def find_employee_by_id(employees, emp_id):
    # Finds and returns the employee dictionary matching this ID, or None
    for emp in employees:
        if emp["id"] == emp_id:
            return emp
    return None


def find_employee_by_name(employees, name):
    # Finds and returns the employee dictionary matching this name (case-insensitive), or None
    for emp in employees:
        if emp["name"].lower() == name.lower():
            return emp
    return None


def get_valid_number(prompt):
    # Repeatedly asks for a number until a valid, non-negative number is entered
    while True:
        try:
            value = int(input(prompt))
            if value < 0:
                print("Invalid entry. Value cannot be negative. Please try again.")
            else:
                return value
        except ValueError:
            print("Invalid entry. Must be a number. Please try again.")


def get_number_or_keep(prompt, current_value):
    # Asks for a number, but keeps the current value if the user presses Enter with nothing typed
    while True:
        value = input(prompt)
        if value == "":
            return current_value
        try:
            number = int(value)
            if number < 0:
                print("Invalid entry. Value cannot be negative. Please try again.")
            else:
                return number
        except ValueError:
            print("Invalid entry. Must be a number. Please try again.")


def add_employee(employees):
    # Module 1: prompts for all seven fields and adds a new employee
    emp_id = input("Enter Employee ID: ")
    if id_exists(employees, emp_id):
        print("Employee ID already exists")
        return
    name = input("Enter Employee Name: ")
    department = input("Enter Department Name: ")
    basic = get_valid_number("Enter basic salary: ")
    allowance = get_valid_number("Enter allowance: ")
    bonus = get_valid_number("Enter bonus: ")
    deduction = get_valid_number("Enter deduction: ")
    employee = {
        "id": emp_id,
        "name": name,
        "department": department,
        "basic": basic,
        "allowance": allowance,
        "bonus": bonus,
        "deduction": deduction
    }
    employees.append(employee)
    print("Employee added successfully.")
    print("Gross Salary: ", calculate_gross(employee), "| Net Salary: ", calculate_net(employee))


def view_all_employees(employees):
    # Module 2: displays every employee in an aligned table
    if not employees:
        print("No employees have been added yet.")
        return
    print(f"{'ID':<8}{'NAME':<20}{'DEPARTMENT':<15}{'BASIC':<10}{'GROSS':<10}{'NET':<10}")
    for emp in employees:
        print(f"{emp['id']:<8}{emp['name']:<20}{emp['department']:<15}{emp['basic']:<10}{calculate_gross(emp):<10}{calculate_net(emp):<10}")


def search_employee(employees):
    # Module 3: searches by Employee ID or Employee Name
    print("Search by: 1. Employee ID  2. Employee Name")
    choice = input("Enter choice (1 or 2): ")
    if choice == "1":
        emp_id = input("Enter Employee ID: ")
        emp = find_employee_by_id(employees, emp_id)
    elif choice == "2":
        name = input("Enter Employee Name: ")
        emp = find_employee_by_name(employees, name)
    else:
        print("Invalid choice.")
        return
    if emp is None:
        print("No matching employee found.")
        return
    print("--- EMPLOYEE FOUND ---")
    print("ID:", emp["id"])
    print("Name:", emp["name"])
    print("Department:", emp["department"])
    print("Gross Salary:", calculate_gross(emp))
    print("Net Salary:", calculate_net(emp))


def calculate_salary_display(employees):
    # Module 4: shows the full salary breakdown for one selected employee
    emp_id = input("Enter Employee ID: ")
    emp = find_employee_by_id(employees, emp_id)
    if emp is None:
        print("No employee found with that ID.")
        return
    print("--- SALARY BREAKDOWN ---")
    print("Basic Salary:", emp["basic"])
    print("Allowance:", emp["allowance"])
    print("Bonus:", emp["bonus"])
    print("Gross Salary:", calculate_gross(emp))
    print("Deduction:", emp["deduction"])
    print("Net Salary:", calculate_net(emp))


def salary_analysis(employees):
    # Module 5: answers workforce-wide salary analysis questions
    if not employees:
        print("No employees to analyze.")
        return

    highest = employees[0]
    lowest = employees[0]
    total = 0
    above_50000 = 0
    below_30000 = 0

    for emp in employees:
        net = calculate_net(emp)
        total += net
        if net > calculate_net(highest):
            highest = emp
        if net < calculate_net(lowest):
            lowest = emp
        if net > 50000:
            above_50000 += 1
        if net < 30000:
            below_30000 += 1

    average = total / len(employees)

    print("========== SALARY ANALYSIS ==========")
    print("Total Employees           :", len(employees))
    print("Highest Net Salary        :", highest["name"], f"({highest['id']}) - £{calculate_net(highest)}")
    print("Lowest Net Salary         :", lowest["name"], f"({lowest['id']}) - £{calculate_net(lowest)}")
    print("Average Net Salary        : £" + str(round(average, 2)))
    print("Earning more than £50,000 :", above_50000, "employees")
    print("Earning less than £30,000 :", below_30000, "employees")
    print("Total Annual Payroll Cost : £" + str(total))
    print("=====================================")


def department_analysis(employees):
    # Module 6: reports on one selected department
    dept_name = input("Enter Department: ")
    dept_employees = []
    for emp in employees:
        if emp["department"].lower() == dept_name.lower():
            dept_employees.append(emp)

    if not dept_employees:
        print("No employees found in that department.")
        return

    total = 0
    highest = dept_employees[0]
    lowest = dept_employees[0]

    for emp in dept_employees:
        net = calculate_net(emp)
        total += net
        if net > calculate_net(highest):
            highest = emp
        if net < calculate_net(lowest):
            lowest = emp

    average = total / len(dept_employees)

    print(f"DEPARTMENT ANALYSIS — {dept_name.upper()}")
    print("-----------------------------------------")
    print("Number of Employees :", len(dept_employees))
    print("Total Salary        : £" + str(total), "(annual)")
    print("Average Salary       : £" + str(round(average, 2)))
    print("Highest Salary       : £" + str(calculate_net(highest)), f"({highest['name']})")
    print("Lowest Salary        : £" + str(calculate_net(lowest)), f"({lowest['name']})")


def update_employee(employees):
    # Module 7: locates an employee by ID and allows updating department/salary fields
    emp_id = input("Enter Employee ID to update: ")
    emp = find_employee_by_id(employees, emp_id)
    if emp is None:
        print("No employee found with that ID.")
        return

    print("--- CURRENT DETAILS ---")
    print("Department:", emp["department"])
    print("Basic:", emp["basic"], "| Allowance:", emp["allowance"], "| Bonus:", emp["bonus"], "| Deduction:", emp["deduction"])
    print("Net Salary:", calculate_net(emp))
    print("(Press Enter on any field to keep its current value.)")

    new_dept = input(f"Department [{emp['department']}]: ")
    if new_dept != "":
        emp["department"] = new_dept

    emp["basic"] = get_number_or_keep(f"Basic Salary [{emp['basic']}]: ", emp["basic"])
    emp["allowance"] = get_number_or_keep(f"Allowance [{emp['allowance']}]: ", emp["allowance"])
    emp["bonus"] = get_number_or_keep(f"Bonus [{emp['bonus']}]: ", emp["bonus"])
    emp["deduction"] = get_number_or_keep(f"Deduction [{emp['deduction']}]: ", emp["deduction"])

    print("--- UPDATED DETAILS ---")
    print("Department:", emp["department"])
    print("Basic:", emp["basic"], "| Allowance:", emp["allowance"], "| Bonus:", emp["bonus"], "| Deduction:", emp["deduction"])
    print("Net Salary:", calculate_net(emp))


def delete_employee(employees):
    # Module 8: removes an employee after confirmation
    emp_id = input("Enter Employee ID to delete: ")
    emp = find_employee_by_id(employees, emp_id)
    if emp is None:
        print("No employee found with that ID.")
        return

    print("--- EMPLOYEE TO DELETE ---")
    print("ID:", emp["id"], "| Name:", emp["name"], "| Department:", emp["department"])
    confirm = input("Are you sure you want to delete this employee? (yes/no): ")

    if confirm.lower() == "yes":
        employees.remove(emp)
        print("Employee deleted successfully.")
    else:
        print("Deletion cancelled.")


employees = [
    {"id": "E101", "name": "James Whitfield", "department": "Sales", "basic": 35000, "allowance": 5000, "bonus": 3000, "deduction": 2000},
    {"id": "E102", "name": "Charlotte Bennett", "department": "HR", "basic": 40000, "allowance": 4000, "bonus": 3500, "deduction": 1500},
    {"id": "E103", "name": "Daniel Okonkwo", "department": "IT", "basic": 50000, "allowance": 6000, "bonus": 4000, "deduction": 3000},
    {"id": "E104", "name": "Sophie Hargreaves", "department": "IT", "basic": 62000, "allowance": 7000, "bonus": 5000, "deduction": 4000},
    {"id": "E105", "name": "Callum Fraser", "department": "Finance", "basic": 28000, "allowance": 3000, "bonus": 1500, "deduction": 1200},
    {"id": "E106", "name": "Amelia Clarke", "department": "Sales", "basic": 24000, "allowance": 2500, "bonus": 1000, "deduction": 800},
    {"id": "E107", "name": "Omar Rahman", "department": "IT", "basic": 45000, "allowance": 5000, "bonus": 2500, "deduction": 2500},
    {"id": "E108", "name": "Grace Adeyemi", "department": "HR", "basic": 30000, "allowance": 3500, "bonus": 2000, "deduction": 1500},
    {"id": "E109", "name": "Thomas Barlow", "department": "Operations", "basic": 55000, "allowance": 6000, "bonus": 4500, "deduction": 3500},
    {"id": "E110", "name": "Niamh O'Sullivan", "department": "Finance", "basic": 38000, "allowance": 4000, "bonus": 2000, "deduction": 1800},
]

while True:
    print("=========================================")
    print(" EMPLOYEE SALARY MANAGEMENT SYSTEM")
    print("=========================================")
    print(" 1. Add Employee")
    print(" 2. View All Employees")
    print(" 3. Search Employee")
    print(" 4. Calculate Salary")
    print(" 5. Salary Analysis")
    print(" 6. Department Analysis")
    print(" 7. Update Employee")
    print(" 8. Delete Employee")
    print(" 9. Exit")
    print("=========================================")
    choice = input("Enter your choice (1-9): ")

    if choice == "1":
        add_employee(employees)
    elif choice == "2":
        view_all_employees(employees)
    elif choice == "3":
        search_employee(employees)
    elif choice == "4":
        calculate_salary_display(employees)
    elif choice == "5":
        salary_analysis(employees)
    elif choice == "6":
        department_analysis(employees)
    elif choice == "7":
        update_employee(employees)
    elif choice == "8":
        delete_employee(employees)
    elif choice == "9":
        print("Exiting program. Goodbye!")
        break
    else:
        print("Invalid choice. Please enter a number between 1 and 9.")