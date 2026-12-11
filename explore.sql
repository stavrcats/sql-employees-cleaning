-- explore.sql: the queries I used to investigate the messy data, field by field.
-- They read the temporary table "employees_temp", which is dropped at the end of clean.sql.
-- To run them, import the CSV only (the first line of rebuild.sh), without clean.sql.
-- The "confirmation" queries show the data as it was BEFORE the cleaning.


-- 	Check of the number of records

select count(*) from "employees_temp";

-- Check of the content of the field "employee_id"

select "employee_id", typeof("employee_id"), count(*)
from "employees_temp"
group by "employee_id"
order by "employee_id";

-- I count how many have been written more than once with the same "employee_id"

select count(*) from(select  count(distinct "employee_id")
from "employees_temp"
group by "employee_id"
having count(*) >1
order by "employee_id");

-- I count how many have been written twice with the same "employee_id"

select count(*) from(select  count(distinct "employee_id")
from "employees_temp"
group by "employee_id"
having count(*) = 2
order by "employee_id");

 -- Check of the field "full_name"

select "full_name", count(*)
from "employees_temp"
group by "full_name"
order by "full_name";

-- Preview of the change in the way the full names are written.

select trim(upper(substr("full_name", 1, 1)) ||
       lower(substr("full_name", 2, instr("full_name", ' ') - 1)) ||
       upper(substr("full_name", instr("full_name", ' ') + 1, 1)) ||
       lower(substr("full_name", instr("full_name", ' ') + 2))), count(*)
from "employees_temp"
group by trim(upper(substr("full_name", 1, 1)) ||
       lower(substr("full_name", 2, instr("full_name", ' ') - 1)) ||
       upper(substr("full_name", instr("full_name", ' ') + 1, 1)) ||
       lower(substr("full_name", instr("full_name", ' ') + 2)))
order by 1;

-- Confirmation that the changes were made successfully.

select "full_name", count(*)
from "employees_temp"
group by "full_name"
order by "full_name";

--Check of the field "email"

select "email", count(*)
from "employees_temp"
group by "email"
order by "email";

 -- Check of the number of "email" values that appear as empty.

 select "full_name", "email", count(*)
from "employees_temp"
where "email" = ''
group by "email"
order by "email";

-- Check for the existence of emails without the '@'.

select "email"
from "employees_temp"
where instr("email",'@')=0;

-- Check of the repair of the emails in which the "@" is missing.

select substr("email",1, length("email")-17)||'@'|| substr("email",length("email")-16) as "new"
from "employees_temp"
where instr("email",'@')=0;

-- Check that the symbol '@' was successfully inserted in the emails in question.

select "email"
from "employees_temp"
where instr("email",'@') =0;

 -- Check for incorrect spelling in some emails.

 select "email"
from "employees_temp"
where instr("email", 'example')=0;


-- Confirmation of successful replacement.

select "email"
from "employees_temp"
where instr("email", 'example')=0;

-- Check for possible spaces inside the string of the email.

select "email"
from "employees_temp"
where instr("email",' ') !=0;

-- Check that everything was recorded as it should be.

select "email", count(*)
from "employees_temp"
group by "email"
order by "email";

-- Check of the field "phone"

select "phone", count(*)
from "employees_temp"
group by "phone"
order by "phone";

-- Overview of the numbers that start with '+' and finding their common pattern.

select "phone"
from "employees_temp"
where substr("phone",1,4)='+30 ';

-- Check that the pattern '+30 ' was successfully removed.

select "phone", count(*)
from "employees_temp"
where substr("phone",1,4) = '+30 ';

-- Check of the position of the symbol '-' in the phone numbers.

select "phone"
from "employees_temp"
where instr("phone",'-') !=0;

-- Check of the removal of the symbol '-'.

select "phone", trim(replace("phone",'-','')) as new
from "employees_temp"
where instr("phone",'-') !=0;

-- Confirmation of the removal of the symbol '-' from all the phone numbers in question.

select "phone", count(*)
from "employees_temp"
group by "phone"
order by "phone";

-- Overview of the removal of the spaces inside the numbers.

select "phone", trim(replace("phone", ' ','')) as new
from "employees_temp"
where instr("phone", ' ') !=0;

 -- Confirmation of the removal of the space.

select "phone", count(*)
from "employees_temp"
where instr("phone", ' ') !=0
group by "phone"
order by "phone";

-- Finding the phone numbers with fewer than 10 digits.

select "phone", count(*)
from "employees_temp"
where length("phone")<10
group by "phone"
order by "phone";

-- Confirmation of successful replacement.

select "phone", count(*)
from "employees_temp"
where length("phone")<10
group by "phone"
order by "phone";

-- Check of the field "manager"

select "manager", "employee_id",  count(*)
from "employees_temp"
group by "manager"
order by "manager";

-- Number of all the records

select sum(πλήθος) as "ολικό πλήθος"
from (select   count(*) as "πλήθος"
from "employees_temp"
group by "manager"
order by "manager");

-- Check of the field "department"

select "department", count(*)
from "employees_temp"
group by "department"
order by "department";

 -- I observe a one-to-one correspondence between manager and department.

select "manager", count(distinct "department")
from "employees_temp"
where "department" is not null
group by "manager";


 -- Preview of the changes

select "employee_id", "manager",
       ( select "department"
         from "employees_temp" as "e2"
         where "e2"."manager" = "employees_temp"."manager"
           and "e2"."department" is not null
         limit 1 ) as "found"
from "employees_temp"
where "department" is null;

 -- Check of the changes.

select changes();

 -- Confirmation of the changes.

select count(*)
from "employees_temp"
where "department" is null;

 -- Check of the field "hire_date"

select "hire_date", count(*)
from "employees_temp"
group by "hire_date"
order by "hire_date";

-- Number of dates in the date format DD Mon YYYY

select count(date)
from (select count(*) as date
      from "employees_temp"
      where length("hire_date")>10
      group by "hire_date"
      order by "hire_date");

-- Preview of the change of the format DD/MM/YYYY to YYYY-MM-DD.

select substr("hire_date",7,4)||'-'||substr("hire_date",4,2)||'-'|| substr("hire_date",1,2)
 from "employees_temp"
 where instr("hire_date",'/') != 0;

-- Check for empty dates and confirmation of the 3 null values.

select "hire_date", count(*)
from "employees_temp"
where "hire_date" is null
group by "hire_date";

-- Check of the field "salary"

select "salary", count(*)
from "employees_temp"
group by "salary"
order by "salary";

 -- Check for empty values

 select "salary", count(*)
from "employees_temp"
where "salary" =''
group by "salary"
order by "salary";

 -- Check that the replacement was successful

select "salary" , count(*)
from "employees_temp"
where "salary" is null;

-- Investigation of which employee_id (or ids) the zero salary corresponds to

select "employee_id"
from "employees_temp"
where "salary" = '0';

-- Investigation of how many records this employee_id corresponds to.

select * from "employees_temp"
where "employee_id" = '1206';

 -- Check that the last salary is recorded for inactive employees.

select "employee_id", "salary"
from "employees_temp"
where "is_active" = '0';

 -- Check that the null entry was successful.

 select "salary", count(*)
from "employees_temp"
where "salary" = '0' or "salary" is null
group by "salary"
order by "salary";

-- Overview of the field "salary"

select "salary", count(*)
from "employees_temp"
group by "salary"
order by "salary";

-- Check of the field "is_active"

select "is_active", count(*)
from "employees_temp"
group by "is_active"
order by "is_active";

-- Count to confirm that all the records agree with the total number of records of the table

select sum(act) from (select  count(*) as act
from "employees_temp"
group by "is_active"
order by "is_active") ;

-- Overview of the field "is_active".

select "is_active", count(*)
from "employees_temp"
group by "is_active"
order by "is_active";

-- Check that the duplicates were successfully deleted.

select count(*) from (select count(distinct "employee_id")
                      from "employees_temp"
                      group by "employee_id"
                      having count(*) =2
                      order by "employee_id"
                     );


