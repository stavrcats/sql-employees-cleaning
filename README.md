Greek version: [README.el.md](README.el.md).


# Checking the number of records of the table "employees_temp"

Using the command `select count(*) from "employees_temp";` I find that the table has 252 records.

## Checking the contents of the field "employee_id"

I observe, with the command:

```sql
select "employee_id", typeof("employee_id"), count(*)
from "employees_temp"
group by "employee_id"
order by "employee_id";
```

that the employee_ids are of type text, and that although they start from the number 1001, the last number is 1240 and not 1252, since I have 252 records. There are no empty values in this column. I found that some employee_ids have been entered more than once, and this is a matter to be investigated.

I count how many employee_ids appear more than once:

```sql
select count(*) from (select count(distinct "employee_id")
from "employees_temp"
group by "employee_id"
having count(*) > 1
order by "employee_id");
```

and I find that there are 12 in total.

Then I check how many of them have their employee_id appearing 2 times:

```sql
select count(*) from (select count(distinct "employee_id")
from "employees_temp"
group by "employee_id"
having count(*) = 2
order by "employee_id");
```

and the result is again 12, so this agrees with the finding that 1240 is the last employee_id and not 1252. Conclusion: 12 employee_ids have been entered 2 times, and it remains to be seen whether the double records belong to the same person, something that will be done towards the end.

## Checking the contents of the field "full_name"

I observe that in many full names there are extra spaces, some have all the letters in capitals, some have a ',' after the surname, and others are written in such a way that the surname comes before the first name.

First I remove the spaces at the beginning and at the end of the names.
Then I remove the ',' between the first name and the surname.
I fix the spelling so that the first names and the surnames start with a capital letter and the rest of the letters are lowercase, removing along the way the double spaces where they exist between the first name and the surname.
Then, since there are many full names that have the surname in front instead of the first name, I first find how many of these correspond to each name, and then I reverse them, cutting them into 2 parts which I join "backwards".
After that I remove the extra spaces between the first name and the surname.

## Checking the contents of the field "email"

First I look at the records in the field. Some of them are written with capital letters, so I make them lowercase.
Also, 10 records have an empty email. I decided to make these null.
For some other emails there is more than one record. Sometimes some of these records belong to the same employee_id, and sometimes all the employee_ids are different. This is left as a pending matter for the final clearing of the duplicates.

## Checking the contents of the field "phone"

Some of the phone numbers have a '-' inside the digits. Some numbers appear more than once; to be precise, 12 numbers appear 2 times. This could be connected with the 12 duplicates that were found at the beginning, but it will be decided after an investigation at the end. Also, there are 7 phone numbers with fewer than 10 digits. These seem to belong to 7 different employees. We do not know, for the numbers that have 9 or 8 digits, whether the last digits are missing or some digits in the middle. I find the numbers that start with '+' and I recognise that they follow the pattern '+30 '. Because of this pattern, we delete the substring '+30 ' from these numbers. I observe that the symbol '-' is in the 5th position in most of the numbers, and in one number it is in the 1st position. I remove this symbol and I check. In the same way I remove the spaces that exist inside some of the numbers. Also, 7 numbers have fewer than 10 digits. For sure the missing digits are not at the beginning, since they start with 69... or +30 69, but since the numbers are incomplete, they were replaced with null.

## Checking the contents of the field "department"

Some names are in capital letters, some in lowercase, some have dots between the letters, and 7 are empty. I start by removing the spaces from the values of the field.
Then I remove the dots between the letters. After that I convert all the letters to capitals, and I replace all the words, except for those that have only initial letters, with the way that I want them to be written, and I choose the departments "Human Resources" and "Information Technology" to appear as "HR" and "IT" respectively. Finally, the value that is empty, which corresponds to 7 records, is converted to null.
I observe a one-to-one correspondence between manager and department, so I match the managers with their departments, in order to find out which manager corresponds to which department and to fill in the empty values in the field department. In this way I find that Anna Vlachos has the department IT, Eleni Markou has HR, Kostas Zervas has Sales, Petros Raptis has Finance and Sofia Pappas has Logistics. So, in each record that has a null department, the department that corresponds to the respective manager will be placed.

## Checking the contents of the field "manager"

I observe that each value in this field has a specific employee_id. To be on the safe side, I use trim so that possible spaces in the full names, which are not visible at first sight, are removed. The sum of all the managers is equal to 252, which is the number of the records of the table.

## Checking the contents of the field "hire_date"

I observe that all the dates that have '/' are written in the order DD/MM/YYYY. Also, the dates that have a space in the 3rd position have the format DD Mon YYYY, and their length is greater than the others. I start with the latter, finding them all and recording their number. I find that there are 15 different dates of this format. I remove the spaces inside the string and I replace the part Mon with /MM/, so that these dates become uniform with those of the format DD/MM/YYYY. Finally, I remove the spaces in front of and behind the dates, and in the final check I observe that there are 3 records with a future date, specifically 2031-06-01, which I convert to null.

## Checking the contents of the field "salary"

I observe that there are records that have the symbol € in front of or behind the numbers, others have the letters EUR, others have ',' to separate the thousands from the hundreds, others have '.' with 2 zeros at the end, and others have huge amounts, which I estimate are due to extra zeros at the end of the number, as well as 1 record with the value 0. Also, there are 7 records that are empty.
The first move is to remove the symbol €, then the ',', then the ' EUR', then the '.00'. After that I convert the empty values to null.
After research, I came to the conclusion that the 2 huge salaries belong to the department Finance, where the other salaries range from 1650 to 2750 €, so it seems logical that 2 extra zero digits were added at the end of the number. I chose to remove them.
Finally, I investigate the case of the zero salary as follows: I check the salary of the inactive employees and I find that the last salary they received is recorded. This, together with the other findings, strengthens the view that the value 0 in the field salary is a wrong entry, and for this reason I decide to convert it to null.

## Checking the contents of the field "is_active"

I observe that in some records the pattern 0 and 1 is used for true and false, in others the pattern N/Y, in others the pattern Yes/No, and in others the pattern TRUE/false. Also, the total of all the records is 252, a number that agrees with the original records of the table. I will assume (arbitrarily) that all the patterns are of the type 1/0, in the sense that it is more convenient than the others as a boolean, and of course that there is no error in the data.

## How to run

```
bash rebuild.sh
bash rebuild.sh > out.txt

```

- `explore.sql`: the queries I used to explore the messy data (they run on the table before cleaning)
