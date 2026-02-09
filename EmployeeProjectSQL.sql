CREATE TABLE JobDepartment (
    Job_ID INT PRIMARY KEY,
    jobdept VARCHAR(50),
    name VARCHAR(100),
    description TEXT,
    salaryrange VARCHAR(50)
);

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

use project;
select * from JobDepartment;
select * from Salary_Bonus;
select * from Employee;
select * from Qualification;
select * from Leaves;
select * from Payroll;


-- 1. EMPLOYEE INSIGHTS
-- How many unique employees are currently in the system?
SELECT COUNT(DISTINCT EmpID) AS UniqueEmployeeCount
FROM Employee;

-- Which departments have the highest number of employees?
SELECT jd.JobDept, COUNT(e.EmpID) AS EmployeeCount
FROM Employee e
JOIN JobDepartment jd
ON e.JobID = jd.JobID
GROUP BY jd.JobDept
ORDER BY EmployeeCount DESC;


-- What is the average salary per department?
SELECT jd.JobDept, AVG(p.TotalAmount) AS AvgSalary
FROM Employee e
JOIN Payroll p ON e.EmpID = p.EmpID
JOIN JobDepartment jd ON e.JobID = jd.JobID
GROUP BY jd.JobDept
ORDER BY AvgSalary DESC;

-- Who are the top 5 highest-paid employees?
SELECT e.FirstName,e.LastName,p.TotalAmount
FROM Employee e
JOIN Payroll p ON e.EmpID = p.EmpID
ORDER BY p.TotalAmount DESC
LIMIT 5;

-- What is the total salary expenditure across the company?
SELECT SUM(TotalAmount) AS TotalSalaryExpenditure
FROM Payroll;


-- 2. JOB ROLE AND DEPARTMENT ANALYSIS
-- How many different job roles exist in each department?
SELECT JobDept, COUNT(DISTINCT Description) AS JobRoleCount
FROM JobDepartment
GROUP BY JobDept
ORDER BY JobRoleCount DESC;

-- What is the average salary range per department?
SELECT JobDept,
    AVG(CAST(REPLACE(SUBSTRING_INDEX(SalaryRange, ' - ', 1), '$', '') AS UNSIGNED)) AS Avg_Min_Salary,
    AVG(CAST(REPLACE(SUBSTRING_INDEX(SalaryRange, ' - ', -1), '$', '') AS UNSIGNED)) AS Avg_Max_Salary
FROM JobDepartment
GROUP BY JobDept
ORDER BY JobDept;

-- Which job roles offer the highest salary?
SELECT Name, JobDept, SalaryRange
FROM JobDepartment
ORDER BY CAST(SUBSTRING_INDEX(SalaryRange, ' - ', -1) AS UNSIGNED) DESC
LIMIT 10;

-- Which departments have the highest total salary allocation?
SELECT jd.JobDept,SUM(sb.Annual) AS Total_Annual_Salary
FROM Employee e
JOIN Salary_Bonus sb ON e.JobID = sb.JobID
JOIN JobDepartment jd ON e.JobID = jd.JobID
GROUP BY jd.JobDept
ORDER BY Total_Annual_Salary DESC;


-- 3. QUALIFICATION AND SKILLS ANALYSIS
-- How many employees have at least one qualification listed?
SELECT COUNT(DISTINCT EmpID) AS Qualified_Employees
FROM Qualification;


-- Which positions require the most qualifications?
SELECT Position,Requirements,
LENGTH(Requirements) - LENGTH(REPLACE(Requirements, ' ', '')) + 1 AS Qualification_Count
FROM Qualification
ORDER BY Qualification_Count DESC;

-- Which employees have the highest number of qualifications?
SELECT EmpID,COUNT(*) AS Qualification_Count
FROM Qualification
GROUP BY EmpID
ORDER BY Qualification_Count DESC;

-- 4. LEAVE AND ABSENCE PATTERNS
-- Which year had the most employees taking leaves?
SELECT YEAR(Date) AS Leave_Year,COUNT(DISTINCT EmpID) AS Employees_Took_Leave
FROM Leaves
GROUP BY Leave_Year
ORDER BY Employees_Took_Leave DESC;

-- What is the average number of leave days taken by its employees per department?
SELECT jd.JobDept,ROUND(AVG(LeaveCount), 2) AS Avg_Leave_Days_Per_Employee
FROM (SELECT EmpID,COUNT(*) AS LeaveCount
FROM Leaves
GROUP BY EmpID) AS emp_leaves
JOIN Employee e ON emp_leaves.EmpID = e.EmpID
JOIN JobDepartment jd ON e.JobID = jd.JobID
GROUP BY jd.JobDept
ORDER BY Avg_Leave_Days_Per_Employee DESC;

-- Which employees have taken the most leaves?
SELECT empID,COUNT(*) AS Leave_Count
FROM Leaves
GROUP BY EmpID
ORDER BY Leave_Count DESC;

-- What is the total number of leave days taken company-wide?
SELECT COUNT(*) AS Total_Leave_Days
FROM Leaves;

-- 5. PAYROLL AND COMPENSATION ANALYSIS
-- How do leave days correlate with payroll amounts?
SELECT l.EmpID,COUNT(*) AS Leave_Count,p.TotalAmount
FROM Leaves l
JOIN Payroll p ON l.EmpID = p.EmpID
GROUP BY l.EmpID, p.TotalAmount
ORDER BY Leave_Count DESC;

-- What is the total monthly payroll processed?
SELECT SUM(TotalAmount) AS Total_Monthly_Payroll
FROM Payroll;

-- What is the average bonus given per department?
SELECT jd.JobDept,ROUND(AVG(sb.Bonus), 2) AS Avg_Bonus
FROM Salary_Bonus sb
JOIN JobDepartment jd ON sb.JobID = jd.JobID
GROUP BY jd.JobDept
ORDER BY Avg_Bonus DESC;

-- Which department receives the highest total bonuses?
SELECT jd.JobDept,SUM(sb.Bonus) AS Total_Bonus
FROM Salary_Bonus sb
JOIN JobDepartment jd ON sb.JobID = jd.JobID
GROUP BY jd.JobDept
ORDER BY Total_Bonus DESC;

-- What is the average value of total_amount after considering leave deductions?
SELECT ROUND(AVG(TotalAmount), 2) AS Avg_Leave_Adjusted_Payroll
FROM Payroll;