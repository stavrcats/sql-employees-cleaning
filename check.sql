-- check.sql: checks of the FINAL tables "departmenrs" and "employees"
-- Run with: sqlite3 employees.db < check.sql
-- The expected result is written in the comment above each query


-- 1. The database contains only the two final tables (employees_temp was dropped)
-- Expected: departments, employees

select "name" from "sqlite_master" where "type" = 'table' order by "name";

-- 2. Number of records
-- Expected 5 departments, 240 employees

select ( select count(*) from "departments" as "departments"),
       ( select count(*) from "employees" as "employees");

-- 3. Every employee_id is unique (the duplicates were deleted).
-- Expected: 240 and 240.

select count(*), count(distinct "employee_id") from "employees";

-- 4. Names: no spaces at the start or the end, no commas and no space inside the first name or the last name.
-- Expected: 0.

select count(*) from "employees"
where "employee_first_name" != trim("employee_first_name")
    or "employee_last_name" != trim ("employee_last_name")
    or "employee_first_name" like '%,%'
    or "employee_last_name" like '%,%'
    or "employee_first_name" like '% %'
    or "employee_last_name" like '% %';

-- 5. Names: first letter capital, the rest lowercase.
-- Expected: 0.

select count(*) from "employees"
where "employee_first_name" != upper(substr("employee_first_name",1,1)) || lower(substr("employee_first_name",2))
   or "employee_last_name" != upper(substr("employee_last_name",1,1)) || lower(substr("employee_last_name",2));

-- 6. Emails: number of null values.
-- Expected: 10.

select count(*) from "employees" where "email" is null;

-- 7. Emails that are not null must have the form first.last@acme-demo.example (matching the name).
-- Expected: 0.

select count(*) from "employees"
where "email" is not null and "email" != lower("employee_first_name"||'.'|| "employee_last_name" || '@acme-demo.example');

-- 8. Phones: number of null values.
-- Expected: 6

select count(*) from "employees" where  "phone" is null;

-- 9. Phones that are not null must have exactly 10 digits and nothing else.
-- Expected: 0.

select count(*) from "employees"
where "phone" is not null and (length("phone") != 10 or "phone" glob '*[^0-9]*');

-- 10. Hire dates: number of null vallues (3 in the future and 2 that do not exist).
-- Expected: 5.

select count(*) from "employees" where "hire_date" is null;

-- 11. Hire dates that are not null must be real dates in the form YYYY-MM-DD and not in the future.
-- Expected: 0.

select count(*) from "employees"
where "hire_date" is not null and (date("hire_date") is not "hire_date" or "hire_date" > date('now'));

-- 12. Salaries: number of null values (6 empty and one equal to zero).
-- Expected: 7.

select count(*) from "employees" where "salary" is null;

-- 13. Salaries: smallest and biggest value (the 2 huge salaries wre corrected).
-- Expected: 1200 and 3550.

select min("salary"), max("salary") from "employees";

-- 14. is_active has only the values 0 and 1.
-- Expected: 0 --> 65, 1 --> 175.

select "is_active", count(*) from "employees" group by "is_active";

-- 15. Number of employees per department.
-- Expected: Finance 50, HR 51, IT 52, Logistics 41, Sales 46.

select "d"."department_name", count("e"."employee_id")
from "employees" as "e"
join "departments" as "d"
on "d"."id" = "e"."department_id"
group by "d"."department_name"
order by "d"."department_name";

-- 16. Every employee has a department that exists (foreign key check).
-- Expected: empty result.

pragma foreign_key_check;

-- 17. Departments with their managers.
-- Expected: 5 rows (Finance - Petros Raptis, HR - Eleni Markou, IT - Anna Vlachos,
--                   Logistics - Sofia Pappas, Sales - Kostas Zervas).

select "department_name", "manager_first_name", "manager_last_name"
from "departments" order by "department_name";











