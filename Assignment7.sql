CREATE DATABASE IF NOT EXISTS joinn_practice;
USE join_practice;
CREATE TABLE departmentts(
department_id INT PRIMARY KEY,
department_name VARCHAR(50),
location VARCHAR(50)
);
CREATE TABLE employeesss (
employee_id INT PRIMARY KEY,
employee_name VARCHAR(50),
department_id INT,
salary DECIMAL(10,2),
manager_id INT,
FOREIGN KEY (department_id)
REFERENCES departmentts(department_id),
FOREIGN KEY (manager_id)
REFERENCES employeesss(employee_id)
);
INSERT INTO departments (department_id, department_name, location) VALUES
(10, 'IT', 'Noida'),
(20, 'HR', 'Delhi'),
(30, 'Sales', 'Noida'),
(40, 'Finance', 'Delhi'),
(50, 'Marketing', 'Gurugram');

INSERT INTO employeesss (employee_id, employee_name, department_id, salary, manager_id) VALUES
(101, 'Amit', 10, 65000, NULL),
(102, 'Neha', 10, 50000, 101),
(103, 'Ravi', 20, 45000, NULL),
(104, 'Priya', 20, 55000, 103),
(105, 'Karan', 30, 40000, NULL),
(106, 'Simran', NULL, 35000, 101),
(107, 'Anjali', 10, 65000, 101),
(108, 'Vikram', NULL, 42000, NULL);

ALTER TABLE employeesss
DROP FOREIGN KEY employeesss_ibfk_1;


select * from employeesss;

-- 01. HR wants employees who belong to a department. Display their names and department names. --

SELECT 
    e.employee_name,
    d.department_name
FROM employeesss e
INNER JOIN departments d
ON e.department_id = d.department_id;

-- 02. HR wants every employee, including those without a department. --

SELECT 
    e.employee_name,
    d.department_name
FROM employeesss e
left JOIN departments d
ON e.department_id = d.department_id;

-- 03. Management wants every department, including empty departments, with employee names. --

SELECT
    d.department_name,
    e.employee_name
FROM employeesss e
RIGHT JOIN departments d
ON e.department_id = d.department_id;

-- 04. Find employees who have not been assigned any department. --

SELECT e.employee_name
FROM employeesss e
LEFT JOIN departments d
ON e.department_id = d.department_id
WHERE d.department_id IS NULL;

-- 05. Find departments that have no employees. --

SELECT d.department_name
FROM departments d
LEFT JOIN employeesss e
ON d.department_id = e.department_id
WHERE e.employee_id IS NULL;

-- 06. Find employees working in Noida-based departments. --

SELECT
    e.employee_name,
    d.department_name,
    d.location
FROM employeesss e
INNER JOIN departments d
ON e.department_id = d.department_id
WHERE d.location = 'Noida';

-- 07. Find IT employees earning more than 55,000. --

SELECT
    e.employee_name,
    e.salary,
    d.department_name
FROM employeesss e
INNER JOIN departments d
ON e.department_id = d.department_id
WHERE d.department_name = 'IT'
AND e.salary > 55000;

-- 08. Show employee names, department names and salaries, highest salary first. --
SELECT
    e.employee_name,
    d.department_name,
    e.salary
FROM employeesss e
INNER JOIN departments d
ON e.department_id = d.department_id
ORDER BY e.salary DESC;

-- 09. Display every possible employee-department pairing for a planning exercise. --

select 
      e.employee_name,
      d.department_name
from employeesss e
cross join departments d;

-- 10. Show all employees and departments, including unmatched records on both sides. --

select 
      e.employee_name,
	  d.department_name
from employeesss e
left join departments d
on e.department_id = d.department_id

union

select 
      e.employee_name,
      d.department_name
from employeesss e
right join departments d
on e.department_id = d.department_id;

-- 11. Count employees in each department, including empty departments. --

select 
      d.department_name,
      count(e.employee_id) as total_employees
from departments d
left join employeesss e
on e.department_id = d.department_id
group by d.department_id, d.department_name;

-- 12. Calculate each department’s total salary expense, showing zero for empty departments. -- 

SELECT
    d.department_name,
    CASE
        WHEN SUM(e.salary) IS NULL THEN 0
        ELSE SUM(e.salary)
    END AS total_salary
FROM departments d
LEFT JOIN employeesss e
ON d.department_id = e.department_id
GROUP BY d.department_id, d.department_name;

-- 13. Find departments with at least two employees. --

select
      d.department_name,
      count(e.employee_id) as total_employees
from departments d
inner join employeesss e
on d.department_id = e.department_id
group by d.department_id, d.department_name
having count(e.employee_id) >=2;

-- 14. Find the average salary for each department with employees. --

select 
      d.department_name,
      avg(e.salary) as average_salary
from departments d
inner join employeesss e
on d.department_id = e.department_id
group by d.department_id, d.department_name; 

-- 15. Find the highest-paid employee(s) in each department, including ties. --

select
      e.employee_name,
      d.department_name,
      e.salary
from employeesss e
inner join departments d
on e.department_id = d.department_id
where e.salary = (
       select max(e2.salary)
       from employeesss e2
       where e2.department_id = e.department_id
);

-- 16. Find employees earning more than their department average. --

SELECT
    e.employee_name,
    d.department_name,
    e.salary
FROM employeesss e
INNER JOIN departments d
ON e.department_id = d.department_id
WHERE e.salary > (
    SELECT AVG(e2.salary)
    FROM employeesss e2
    WHERE e2.department_id = e.department_id
);

-- 17. Display every employee with their manager name, including employees without a manager. --


SELECT employeesss.employee_name as employeesss,
		managers.employee_name as manager
from employeesss
left join employeesss as managers 
on employeesss.manager_id = managers.employee_id  

-- 18. Find pairs of employees working in the same department without duplicate or reversed pairs. --

SELECT 
	employeesss.employee_name as employee1,
    managers.employee_name as employee2,
    employeesss.department_id
from employeesss
inner join employeesss as managers
on employeesss.department_id = managers.department_id
and employeesss.employee_id < managers.employee_id;

-- 19. Show all departments and only employees earning over 50,000, retaining departments with no qualifying employee.

SELECT departments.department_name , employeesss.employee_name , employeesss.salary
from departments
left join employeesss
on departments.department_id = employeesss.department_id
and employeesss.salary > 50000;

-- 20. Find managers with at least two direct reports. --

SELECT managers.employee_name as manager_name,
	count(employeesss.employee_id) as total_employees
from employeesss 
inner join employeesss as managers
on employeesss.manager_id = managers.employee_id
group by managers.employee_name
having count(employeesss.employee_id) >= 2;