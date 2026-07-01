CREATE DATABASE IF NOT EXISTS EMPLOYEE_MANAGEMENT;
USE EMPLOYEE_MANAGEMENT;
-- Table 1: Job Department
CREATE TABLE JobDepartment (
    Job_ID INT PRIMARY KEY,
    jobdept VARCHAR(50),
    name VARCHAR(100),
    description TEXT,
    salaryrange VARCHAR(50)
);
SELECT * FROM jobdepartment;
describe jobdepartment;
-- Table 2: Salary/Bonus
CREATE TABLE SalaryBonus (
    salary_ID INT PRIMARY KEY,
    Job_ID INT,
    amount DECIMAL(10,2),
    annual DECIMAL(10,2),
    bonus DECIMAL(10,2),
    CONSTRAINT fk_salary_job FOREIGN KEY (job_ID) REFERENCES JobDepartment(Job_ID)
        ON DELETE CASCADE ON UPDATE CASCADE
);
SELECT * FROM salarybonus;
-- Table 3: Employee
CREATE TABLE Employee (
    emp_ID INT PRIMARY KEY,
    firstname VARCHAR(50),
    lastname VARCHAR(50),
    gender VARCHAR(10),
    age INT,
    contact_add VARCHAR(100),
    emp_email VARCHAR(100) UNIQUE,
    emp_pass VARCHAR(50),
    Job_ID INT,
    CONSTRAINT fk_employee_job FOREIGN KEY (Job_ID)
        REFERENCES JobDepartment(Job_ID)
        ON DELETE SET NULL
        ON UPDATE CASCADE
);
SELECT * FROM employee;
-- Table 4: Qualification
CREATE TABLE Qualification (
    QualID INT PRIMARY KEY,
    Emp_ID INT,
    Position VARCHAR(50),
    Requirements VARCHAR(255),
    Date_In DATE,
    CONSTRAINT fk_qualification_emp FOREIGN KEY (Emp_ID)
        REFERENCES Employee(emp_ID)
        ON DELETE CASCADE
        ON UPDATE CASCADE
);
SELECT * FROM qualification;
-- Table 5: Leaves
CREATE TABLE Leaves (
    leave_ID INT PRIMARY KEY,
    emp_ID INT,
    date DATE,
    reason TEXT,
    CONSTRAINT fk_leave_emp FOREIGN KEY (emp_ID) REFERENCES Employee(emp_ID)
        ON DELETE CASCADE ON UPDATE CASCADE
);
-- Table 6: Payroll
CREATE TABLE Payroll (
    payroll_ID INT PRIMARY KEY,
    emp_ID INT,
    job_ID INT,
    salary_ID INT,
    leave_ID INT,
    date DATE,
    report TEXT,
    total_amount DECIMAL(10,2),
    CONSTRAINT fk_payroll_emp FOREIGN KEY (emp_ID) REFERENCES Employee(emp_ID)
        ON DELETE CASCADE ON UPDATE CASCADE,
    CONSTRAINT fk_payroll_job FOREIGN KEY (job_ID) REFERENCES JobDepartment(job_ID)
        ON DELETE CASCADE ON UPDATE CASCADE,
    CONSTRAINT fk_payroll_salary FOREIGN KEY (salary_ID) REFERENCES SalaryBonus(salary_ID)
        ON DELETE CASCADE ON UPDATE CASCADE,
    CONSTRAINT fk_payroll_leave FOREIGN KEY (leave_ID) REFERENCES Leaves(leave_ID)
        ON DELETE SET NULL ON UPDATE CASCADE
);
SELECT * FROM payroll;

-- EMPLOYEE INSIGHTS
-- How many unique employees are currently in the system?
SELECT COUNT(DISTINCT emp_ID) AS total_unique_employees 
FROM Employee;
-- Which departments have the highest number of employees?
SELECT jobdept, COUNT(emp_ID) AS employee_count
FROM JobDepartment jd
JOIN Employee e ON jd.Job_ID = e.Job_ID
GROUP BY jobdept
ORDER BY employee_count DESC;
-- What is the average salary per department?
SELECT jd.jobdept, AVG(sb.annual) AS avg_annual_salary
FROM JobDepartment jd
JOIN SalaryBonus sb ON jd.Job_ID = sb.Job_ID
GROUP BY jd.jobdept;
-- Who are the top 5 highest-paid employees?
SELECT e.firstname, e.lastname, sb.annual
FROM Employee e
JOIN SalaryBonus sb ON e.Job_ID = sb.Job_ID
ORDER BY sb.annual DESC
LIMIT 5;
-- What is the total salary expenditure across the company?
SELECT SUM(annual) AS total_annual_expenditure 
FROM SalaryBonus;
-- 2. Job Role and Department Analysis
-- How many different job roles exist in each department?
SELECT jobdept, COUNT(DISTINCT name) AS unique_roles
FROM JobDepartment
GROUP BY jobdept;
-- What is the average salary range per department?
SELECT jobdept, GROUP_CONCAT(DISTINCT salaryrange) AS salary_ranges
FROM JobDepartment
GROUP BY jobdept;
-- Which job roles offer the highest salary?
SELECT jd.name AS job_role, sb.annual
FROM JobDepartment jd
JOIN SalaryBonus sb ON jd.Job_ID = sb.Job_ID
ORDER BY sb.annual DESC;
-- Which departments have the highest total salary allocation?
SELECT jd.jobdept, SUM(sb.annual) AS total_allocation
FROM JobDepartment jd
JOIN SalaryBonus sb ON jd.Job_ID = sb.Job_ID
GROUP BY jd.jobdept
ORDER BY total_allocation DESC;
-- 3. Qualification and Skills Analysis
-- How many employees have at least one qualification listed?
SELECT COUNT(DISTINCT Emp_ID) AS employees_with_qualifications
FROM Qualification;
-- Which positions require the most qualifications?
SELECT Position, COUNT(QualID) AS qualification_count
FROM Qualification
GROUP BY Position
ORDER BY qualification_count DESC;
-- Which employees have the highest number of qualifications?
SELECT e.firstname, e.lastname, COUNT(q.QualID) AS total_qualifications
FROM Employee e
JOIN Qualification q ON e.emp_ID = q.Emp_ID
GROUP BY e.emp_ID, e.firstname, e.lastname
ORDER BY total_qualifications DESC;
-- 4. Leave and Absence Patterns
-- Year with the most employees taking leaves:
SELECT YEAR(date) AS leave_year, COUNT(DISTINCT emp_ID) AS employee_count
FROM Leaves
GROUP BY leave_year
ORDER BY employee_count DESC
LIMIT 1;
-- Average number of leave days per department:
SELECT jd.jobdept, COUNT(l.leave_ID) / COUNT(DISTINCT e.emp_ID) AS avg_leaves_per_employee
FROM JobDepartment jd
JOIN Employee e ON jd.Job_ID = e.Job_ID
LEFT JOIN Leaves l ON e.emp_ID = l.emp_ID
GROUP BY jd.jobdept;
-- Employees who have taken the most leaves:
SELECT e.firstname, e.lastname, COUNT(l.leave_ID) AS total_leave_days
FROM Employee e
JOIN Leaves l ON e.emp_ID = l.emp_ID
GROUP BY e.emp_ID, e.firstname, e.lastname
ORDER BY total_leave_days DESC;
-- Total number of leave days company-wide:
SELECT COUNT(leave_ID) AS total_company_leave_days 
FROM Leaves;
-- Correlation between leave days and payroll amounts:
SELECT e.emp_ID, COUNT(DISTINCT l.leave_ID) AS total_leaves, SUM(p.total_amount) AS total_paid
FROM Employee e
LEFT JOIN Leaves l ON e.emp_ID = l.emp_ID
LEFT JOIN Payroll p ON e.emp_ID = p.emp_ID
GROUP BY e.emp_ID;
-- 5. Payroll and Compensation Analysis
-- Total monthly payroll processed:
SELECT MONTH(date) AS month, YEAR(date) AS year, SUM(total_amount) AS monthly_total
FROM Payroll
GROUP BY year, month;
-- Average bonus given per department:
SELECT jd.jobdept, AVG(sb.bonus) AS avg_bonus
FROM JobDepartment jd
JOIN SalaryBonus sb ON jd.Job_ID = sb.Job_ID
GROUP BY jd.jobdept;
-- Department receiving the highest total bonuses:
SELECT jd.jobdept, SUM(sb.bonus) AS total_bonuses
FROM JobDepartment jd
JOIN SalaryBonus sb ON jd.Job_ID = sb.Job_ID
GROUP BY jd.jobdept
ORDER BY total_bonuses DESC
LIMIT 1;
-- Average value of total_amount after considering leave deductions:
SELECT AVG(total_amount) AS avg_final_payroll_amount 
FROM Payroll;

CREATE VIEW Employee_Master_Report AS
SELECT 
    e.emp_ID,
    CONCAT(e.firstname, ' ', e.lastname) AS full_name,
    jd.jobdept AS department,
    jd.name AS job_role,
    sb.annual AS annual_salary,
    sb.bonus,
    (SELECT COUNT(*) FROM Leaves l WHERE l.emp_ID = e.emp_ID) AS total_leave_days,
    p.total_amount AS last_payroll_amount
FROM Employee e
JOIN JobDepartment jd ON e.Job_ID = jd.Job_ID
JOIN SalaryBonus sb ON jd.Job_ID = sb.Job_ID
LEFT JOIN Payroll p ON e.emp_ID = p.emp_ID;
ALTER TABLE Qualification ADD UNIQUE (Emp_ID, Position, Requirements);