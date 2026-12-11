rm -f employees.db
sqlite3 employees.db ".import --csv employees_messy.csv employees_temp"
sqlite3 -bail employees.db < clean.sql



