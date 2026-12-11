begin transaction;

-- Removal of unnecessary spaces from the full names
update "employees_temp"
set "full_name" = trim("full_name");

-- Removal of double spaces between the words.

update "employees_temp"
set "full_name" = replace("full_name",'  ',' ')
where "full_name" like '%  %';

 -- Reversal of the full names in which the surname is written before the first name.

update "employees_temp"
set "full_name" = trim(substr("full_name",instr("full_name",',')+1)||' '||substr("full_name",1,instr("full_name",',')-1))
where "full_name" like '%,%';

-- Change in the way the full names are written.

update "employees_temp"
set "full_name" = trim(upper(substr("full_name", 1, 1)) ||
       lower(substr("full_name", 2, instr("full_name", ' ') - 1)) ||
       upper(substr("full_name", instr("full_name", ' ') + 1, 1)) ||
       lower(substr("full_name", instr("full_name", ' ') + 2)));

-- Conversion of capital letters to lowercase and removal of the spaces at the beginning and the end of the strings.

update "employees_temp"
set  "email" = lower(trim("email"));

 -- Conversion of '' to NULL

update "employees_temp"
set  "email" = null
where "email" ='';

-- Insertion of the symbol '@' in those specific emails.

update "employees_temp"
set "email" =  substr("email",1, length("email")-17)||'@'|| substr("email",length("email")-16)
where instr("email",'@')=0;

 -- Correction of that specific spelling mistake.

update "employees_temp"
set "email" = replace("email",'exmaple','example')
where instr("email", 'example')=0;

-- Removal of the spaces at the beginning and the end of each number.

update "employees_temp"
set "phone" = trim("phone");

-- Removal of the pattern '+30 ' from the phone numbers, and of any spaces at their beginning.

update "employees_temp" set "phone" = trim(replace("phone",'+30 ','')) where substr("phone",1,4)='+30 ';

-- Removal of the symbol '-' from the phone numbers.

update "employees_temp"
set "phone" = trim(replace("phone",'-',''))
where instr("phone",'-') !=0;

 -- Removal of the spaces inside the numbers.

update "employees_temp"
set "phone" = trim(replace("phone", ' ',''))
where instr("phone", ' ') !=0;

-- Replacement of the incomplete phone numbers with null.

update "employees_temp"
set "phone" = null
where length("phone")<10;

-- Removal of possible spaces

update "employees_temp"
set "manager" = trim("manager");

-- Removal of spaces

update "employees_temp"
set "department" =  trim("department") ;

-- 	Removal of dots

update "employees_temp"
set "department" =   replace("department",'.','');

-- All the departments are written in capital letters.

update "employees_temp"
set "department" =  upper("department");

-- Correct spelling of all the departments.

update "employees_temp"
set "department" = case "department"
    when 'FINANCE' then 'Finance'
    when 'HUMAN RESOURCES' then 'HR'
    when 'INFORMATION TECHNOLOGY' then 'IT'
    when 'LOGISTICS' then 'Logistics'
    when 'SALES' then 'Sales'
    else "department"
end;

-- Replacement of the empty values with null.

update "employees_temp"
set "department" = null
where "department" ='';

 -- Naming of each department with the one that the corresponding manager has.
update "employees_temp"
set "department" = ( select "department"
         from "employees_temp" as "e2"
         where "e2"."manager" = "employees_temp"."manager"
           and "e2"."department" is not null
         limit 1 )
where "department" is null;

 -- Removal of possible spaces from the dates.

update "employees_temp"
set "hire_date" = trim("hire_date");

-- Removal of spaces within the dates in the format DD Mon YYYY

update "employees_temp"
set "hire_date" = replace("hire_date",' ','')
where length("hire_date")>10;

-- Replacement of the part Mon with /MM/

update "employees_temp" set "hire_date" = substr("hire_date",1,2)||'/'||
                           case substr("hire_date",3,3)
                             when 'Jan' then '01'
                             when 'Feb' then '02'
                             when 'Mar' then '03'
                             when 'Apr' then '04'
                             when 'May' then '05'
                             when 'Jun' then '06'
                             when 'Jul' then '07'
                             when 'Aug' then '08'
                             when 'Sep' then '09'
                             when 'Oct' then '10'
                             when 'Nov' then '11'
                             when 'Dec' then '12'
                             else "hire_date"
                     end
                     ||'/' || substr("hire_date",6,4) where length("hire_date")=9;


-- Change of the format DD/MM/YYYY to YYYY-MM-DD.

update "employees_temp"
set "hire_date" = substr("hire_date",7,4)||'-'||substr("hire_date",4,2)||'-'|| substr("hire_date",1,2)
where instr("hire_date",'/') != 0;

-- Conversion of the future dates to null.

update "employees_temp"
set "hire_date" = null
where "hire_date" > date('now');

-- Conversion of the incorrect dates to null.

update "employees_temp"
set "hire_date" = null
where "hire_date" is not null and date("hire_date") is not "hire_date";

-- Removal of the symbol '€'

update "employees_temp"
set "salary" = replace("salary",'€','');

-- Removal of ','

update "employees_temp"
set "salary" = replace ("salary", ',','');

-- Removal of ' EUR'

update "employees_temp"
set "salary" = replace("salary",' EUR','');

-- 	Removal of '.00'

update "employees_temp"
set "salary" = replace("salary",'.00','');

-- Replacement of the empty values with null

update "employees_temp"
set "salary" = null
where "salary" = '';

-- Deletion of the zeros that were added by mistake at the end.

update "employees_temp"
set "salary"= substr("salary", 1,4)
where length("salary")>4 and substr("salary",5) ='00';

-- Replacement of the zero amount of the salary with null

update "employees_temp"
set "salary" = null
where "salary" = '0';

-- Removal of possible spaces and a uniform way of writing, in lowercase

update "employees_temp"
set "is_active" = lower(trim("is_active"));

-- Replacement of the pattern of letters/words with the boolean 0/1

update "employees_temp"
set "is_active" = case "is_active"
    when 'n' then '0'
    when 'y' then '1'
    when 'no' then '0'
    when 'true' then '1'
    when 'yes' then '1'
    when 'false' then '0'
    else "is_active"
end;

-- Deletion of the duplicate records

delete from "employees_temp"

where rowid not in (select min(rowid)
                    from "employees_temp"
                    group by "employee_id");


-- Tables' creation

create table "departments" (
  "id" integer primary key,
  "department_name" text not null,
  "manager_first_name" text not null,
  "manager_last_name" text not null

);

create table "employees"(
  "employee_id" integer not null primary key,
  "employee_first_name" text not null,
  "employee_last_name" text not null,
  "email" text ,
  "phone" text,
  "hire_date" text,
  "salary" integer,
  "is_active" integer check("is_active" in (0,1)),
  "department_id" integer not null,
  foreign key ("department_id") references "departments"("id")

);

-- Data insertion

insert into "departments" ("department_name", "manager_first_name","manager_last_name" )
select distinct "department", substr("manager",1,instr("manager",' ')-1), substr("manager",instr("manager",' ')+1)
from "employees_temp";

insert into "employees" ("employee_id", "employee_first_name", "employee_last_name", "email", "phone", "hire_date", "salary","is_active", "department_id"   )
select distinct  cast("employee_id" as integer), substr("full_name",1,instr("full_name",' ')-1), substr("full_name",instr("full_name",' ')+1), "email", "phone", "hire_date", cast("salary" as integer), cast("is_active" as integer), (select "id" from "departments"
 where "department_name" = "employees_temp"."department")
from "employees_temp";

-- Delete the temporary table

drop table "employees_temp";


COMMIT;
