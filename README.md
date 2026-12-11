Cleaning employee data with SQL (SQLite)

Greek version: README.el.md

In this project I clean the file employees_messy.csv, which has 252 records with many errors, and I turn it into a well-designed database with two tables: departments and employees.

Files
employees_messy.csv: the raw data
clean.sql: all the changes (update/delete), the table design and the final inserts
check.sql: queries that check the result
explore.sql: the queries I used to explore the messy data (they run on the table before cleaning)
rebuild.sh: rebuilds the database from scratch
How to run
bash rebuild.sh
sqlite3 employees.db < check.sql

rebuild.sh imports the CSV into a temporary table called employees_temp and then runs clean.sql, which cleans it, creates the final tables and fills them.

Method

For every column I first look at the data with select queries, then I fix only what I am sure about, and I check the number of changed rows. When a value cannot be fixed with certainty, I set it to null instead of guessing.

Checking the number of records

With select count(*) from "employees_temp"; I find 252 records.

Field "employee_id"

All values are text, they start from 1001 and the last one is 1240, not 1252. There are no empty values. Some employee_ids appear twice. I count them:

sql
select count(*) from (
  select "employee_id" from "employees_temp"
  group by "employee_id" having count(*) > 1
);

There are 12 employee_ids that appear exactly 2 times (this agrees with 1240 being the last one). This is checked at the end (see "Duplicates").

Field "full_name"

Many names have extra spaces, some are all in capitals, some have a comma, and some have the surname first.

I remove the spaces at the start and at the end, and the double spaces between first name and surname.
For the names with a comma (for example "Antoniou, Anna") I cut the text at the comma into 2 parts and join them in reverse order. I assume that these names are written as "Surname, First name".
I fix the capitalisation so that the first name and the surname start with a capital letter and the other letters are lowercase.
Field "email"
10 emails are empty. I set them to null.
Some emails had capital letters. I use lower, and trim to remove invisible spaces.
In 4 emails the symbol @ was missing (for example dimitra.markouacme-demo.example). All the other emails have the form first.last@acme-demo.example, so it was certain where the @ should go, and I added it.
In 3 emails the ending was misspelled (.exmaple). I corrected it to .example.
After these changes, every email that is not null matches the name of the employee.

After deleting the duplicates, some emails still appear in more than one record. This happens because different employees (with different employee_ids) have the same full name, and therefore the same email. So email is not unique and it cannot be a key.

Field "phone"
Some numbers start with +30 , some have a - or spaces inside the digits. I remove them, so every number has only digits.
7 numbers (before deleting the duplicates) have fewer than 10 digits. We cannot know which digits are missing, so I replaced them with null.
Field "department"

Some values are in lowercase or capitals, some have dots between the letters, 7 are empty. I remove spaces and dots, make everything uppercase, and then map each value to the final names Finance, HR, IT, Logistics, Sales. Empty values become null.

I observe that each manager belongs to exactly one department. So, for each record with a null department, I take the department of the same manager. I use a correlated subquery for this:

Manager	Department
Anna Vlachos	IT
Eleni Markou	HR
Kostas Zervas	Sales
Petros Raptis	Finance
Sofia Pappas	Logistics

After this step no department is null.

Field "manager"

I use trim to remove invisible spaces. Every record has a manager, and there are 5 different managers, one for each department.

Field "hire_date"
Dates with / are in the form DD/MM/YYYY. Some dates are written as DD Mon YYYY (15 records). I convert the month name to a number, so that all dates have the same form, and then I convert everything to the ISO form YYYY-MM-DD.
3 records have a future date (2031-06-01), repeated 3 times, which looks like a placeholder. I set them to null.
2 records have the date 2019-02-31, which does not exist. I found them with date("hire_date") is not "hire_date". We cannot know the correct date, so I set them to null.
In total, 5 dates are null.
Field "salary"
Some values have €, EUR, , as thousands separator, or .00 at the end. I remove them.
7 values are empty. I set them to null.
2 salaries are about 100 times bigger than the others. Both belong to the department Finance, where the other salaries are between 1650 and 2750. So I assume that two extra zeros were added, and I removed them.
1 record has salary 0. Inactive employees keep their last salary in the data, so 0 looks like a wrong entry. I set it to null.
Field "is_active"

The values use different patterns: 0/1, Y/N, Yes/No, TRUE/false. I convert all of them to 1 (active) and 0 (not active).

Duplicates

After cleaning all the columns, I checked if the 12 double records are identical. The number of distinct full rows is 240, the same as the number of distinct employee_ids, so the double records were exact copies. I deleted the second one of every pair and kept the first. The table now has 240 records.

Final table design

The temporary table repeats the department and the manager in every row. A department has many employees, and each employee belongs to one department (1-N relation), so I split the data into two tables:

sql
create table "departments" (
  "id" integer primary key,
  "department_name" text not null,
  "manager_first_name" text not null,
  "manager_last_name" text not null
);

create table "employees" (
  "employee_id" integer primary key,
  "employee_first_name" text not null,
  "employee_last_name" text not null,
  "email" text,
  "phone" text,
  "hire_date" text,
  "salary" integer,
  "is_active" integer check ("is_active" in (0, 1)),
  "department_id" integer not null,
  foreign key ("department_id") references "departments"("id")
);

Design decisions:

The foreign key department_id is in employees, the table on the "many" side.
Each manager belongs to exactly one department, so the manager is stored in departments, and not repeated in every employee.
employee_id is the primary key of employees (it is unique).
email is not unique (see above), so it has no unique constraint.
phone stays text, so that the first digit is not lost.
is_active is checked to be only 0 or 1.
The manager is stored by name only. Names are not unique among employees, so I cannot safely link a manager to an employee_id.

I fill the tables with insert ... select from employees_temp. For department_id I use a subquery that finds the id of the department with the same name. At the end I drop employees_temp.

Result
departments: 5 rows (Finance, HR, IT, Logistics, Sales), each with its manager.
employees: 240 rows, each with a department_id.
Null values that remain, because the correct value is unknown: 10 emails, 6 phones, 5 hire dates, 7 salaries.
Note

I wrote the SQL and made the decisions myself. I used an AI tutor (Claude) to ask questions, to check my work and to help with the English in this README.
