-- ============================================================
-- HR Analytics Dashboard (SQL)
-- Author: R. Balaganesh — fresher Data Analyst portfolio project
-- Dataset: SYNTHETIC sample data generated with a fixed seed (42).
--          This is not real employee/company data.
-- Dialect: standard SQL (works in MySQL / PostgreSQL with minor tweaks).
-- Load data/hr_employees.csv and data/departments.csv below.
-- ============================================================

CREATE TABLE departments (
    department_id   VARCHAR(10) PRIMARY KEY,
    department_name VARCHAR(40)
);

CREATE TABLE hr_employees (
    employee_id             VARCHAR(10) PRIMARY KEY,
    age                     INT,
    gender                  VARCHAR(10),
    department_id           VARCHAR(10),
    job_role                VARCHAR(30),
    hire_date               DATE,
    years_at_company        INT,
    monthly_salary          DECIMAL(12,2),
    overtime                VARCHAR(3),
    job_satisfaction        INT,    -- 1 (low) to 5 (high)
    performance_rating      INT,    -- 1 to 5
    training_hours_last_year INT,
    distance_from_home_km   INT,
    attrition               VARCHAR(3),  -- Yes = left, No = stayed
    FOREIGN KEY (department_id) REFERENCES departments(department_id)
);

-- Q1. Headline KPIs
SELECT COUNT(*) AS total_employees,
       SUM(CASE WHEN attrition = 'Yes' THEN 1 ELSE 0 END) AS employees_left,
       ROUND(AVG(CASE WHEN attrition = 'Yes' THEN 1 ELSE 0 END) * 100, 1) AS attrition_rate_pct,
       ROUND(AVG(monthly_salary), 0) AS avg_monthly_salary,
       ROUND(AVG(job_satisfaction), 2) AS avg_satisfaction
FROM hr_employees;

-- Q2. Headcount and attrition by department (JOIN)
SELECT d.department_name, COUNT(*) AS employees,
       SUM(CASE WHEN e.attrition = 'Yes' THEN 1 ELSE 0 END) AS employees_left,
       ROUND(AVG(CASE WHEN e.attrition = 'Yes' THEN 1 ELSE 0 END) * 100, 1) AS attrition_rate_pct,
       ROUND(AVG(e.monthly_salary), 0) AS avg_salary
FROM hr_employees e JOIN departments d ON e.department_id = d.department_id
GROUP BY d.department_name ORDER BY attrition_rate_pct DESC;

-- Q3. Attrition by overtime
SELECT overtime, COUNT(*) AS employees,
       ROUND(AVG(CASE WHEN attrition = 'Yes' THEN 1 ELSE 0 END) * 100, 1) AS attrition_rate_pct
FROM hr_employees GROUP BY overtime;

-- Q4. Attrition by job satisfaction level
SELECT job_satisfaction, COUNT(*) AS employees,
       ROUND(AVG(CASE WHEN attrition = 'Yes' THEN 1 ELSE 0 END) * 100, 1) AS attrition_rate_pct
FROM hr_employees GROUP BY job_satisfaction ORDER BY job_satisfaction;

-- Q5. Attrition by salary band (CASE segmentation)
SELECT CASE WHEN monthly_salary < 40000 THEN '< 40k'
            WHEN monthly_salary < 70000 THEN '40k-70k'
            WHEN monthly_salary < 100000 THEN '70k-1L'
            ELSE '> 1L' END AS salary_band,
       COUNT(*) AS employees,
       ROUND(AVG(CASE WHEN attrition = 'Yes' THEN 1 ELSE 0 END) * 100, 1) AS attrition_rate_pct
FROM hr_employees GROUP BY salary_band ORDER BY attrition_rate_pct DESC;

-- Q6. Attrition by tenure band
SELECT CASE WHEN years_at_company < 2 THEN '< 2 years'
            WHEN years_at_company < 5 THEN '2-4 years'
            WHEN years_at_company < 10 THEN '5-9 years'
            ELSE '10+ years' END AS tenure_band,
       COUNT(*) AS employees,
       ROUND(AVG(CASE WHEN attrition = 'Yes' THEN 1 ELSE 0 END) * 100, 1) AS attrition_rate_pct
FROM hr_employees GROUP BY tenure_band ORDER BY attrition_rate_pct DESC;

-- Q7. Gender diversity by department
SELECT d.department_name, e.gender, COUNT(*) AS employees,
       ROUND(COUNT(*) * 100.0 / SUM(COUNT(*)) OVER (PARTITION BY d.department_name), 1) AS share_pct
FROM hr_employees e JOIN departments d ON e.department_id = d.department_id
GROUP BY d.department_name, e.gender ORDER BY d.department_name, employees DESC;

-- Q8. Average salary by job role, ranked (window function)
WITH role_salary AS (
    SELECT job_role, COUNT(*) AS employees, AVG(monthly_salary) AS avg_salary,
           RANK() OVER (ORDER BY AVG(monthly_salary) DESC) AS salary_rank
    FROM hr_employees GROUP BY job_role
)
SELECT job_role, employees, ROUND(avg_salary, 0) AS avg_salary, salary_rank
FROM role_salary ORDER BY salary_rank;

-- Q9. Performance rating vs attrition and training
SELECT performance_rating, COUNT(*) AS employees,
       ROUND(AVG(training_hours_last_year), 1) AS avg_training_hours,
       ROUND(AVG(CASE WHEN attrition = 'Yes' THEN 1 ELSE 0 END) * 100, 1) AS attrition_rate_pct
FROM hr_employees GROUP BY performance_rating ORDER BY performance_rating;

-- Q10. Distance from home vs attrition
SELECT CASE WHEN distance_from_home_km <= 10 THEN '<= 10 km'
            WHEN distance_from_home_km <= 25 THEN '11-25 km'
            ELSE '25+ km' END AS distance_band,
       COUNT(*) AS employees,
       ROUND(AVG(CASE WHEN attrition = 'Yes' THEN 1 ELSE 0 END) * 100, 1) AS attrition_rate_pct
FROM hr_employees GROUP BY distance_band ORDER BY attrition_rate_pct DESC;

-- Q11. Hiring trend by year
SELECT YEAR(hire_date) AS hire_year, COUNT(*) AS hires
FROM hr_employees GROUP BY hire_year ORDER BY hire_year;

-- Q12. High-risk segment: overtime + low satisfaction, by department (CTE)
WITH high_risk AS (
    SELECT department_id, COUNT(*) AS high_risk_employees
    FROM hr_employees WHERE overtime = 'Yes' AND job_satisfaction <= 2 AND attrition = 'No'
    GROUP BY department_id
)
SELECT d.department_name, h.high_risk_employees
FROM high_risk h JOIN departments d ON h.department_id = d.department_id
ORDER BY h.high_risk_employees DESC;

-- Q13. Age-group profile
SELECT CASE WHEN age < 30 THEN '< 30' WHEN age < 40 THEN '30-39'
            WHEN age < 50 THEN '40-49' ELSE '50+' END AS age_group,
       COUNT(*) AS employees, ROUND(AVG(monthly_salary), 0) AS avg_salary,
       ROUND(AVG(CASE WHEN attrition = 'Yes' THEN 1 ELSE 0 END) * 100, 1) AS attrition_rate_pct
FROM hr_employees GROUP BY age_group ORDER BY age_group;
