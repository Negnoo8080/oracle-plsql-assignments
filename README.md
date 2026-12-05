# Oracle SQL and PL/SQL

Stored functions, stored procedures and advanced SQL queries written for Oracle. The PL/SQL part manages cars, invoices and trade-ins for a car dealership database. The query part uses set operations, grouping sets and analytic functions on a sales database.

Built for Database Management, Sheridan College, Spring/Summer 2026.

## Tech stack

- Oracle Database
- PL/SQL (functions, procedures, `%TYPE` and `%ROWTYPE`, exception handling)
- SQL (set operations, `GROUPING SETS`, analytic functions)
- SQL Developer

## Projects

| Folder | What it is |
|---|---|
| [01-car-dealership-plsql](01-car-dealership-plsql) | A function, two procedures and a test script for a car dealership schema |
| [02-advanced-queries](02-advanced-queries) | Five report queries on a sales schema, each with its saved output |

## Features

**01 Car dealership PL/SQL**
- `ng_nxt_car_serial`: a function that builds the next free car serial number from the make, year, colour and model
- `ng_maintain_car`: a procedure that handles four actions: `NEW`, `SALE`, `TRADEIN` and `SERVICE`
- `ng_create_sales_invoice`: a procedure that creates a sales invoice, an invoice option and an optional trade-in
- Every procedure checks its input and returns a clear status such as `SUCCESS`, `BAD CUSTOMER` or `BAD SERIAL NUMBER` in place of crashing
- `04_tests.sql` runs each function and procedure with good and bad input

**02 Advanced queries**
1. Customers whose number starts with B and the part classes they never ordered (`MINUS`)
2. Ordered units and price by province and part class, with subtotals (`GROUPING SETS`)
3. Highest and lowest order total per city, with the cities ranked (`MAX`, `MIN` and `RANK` as analytic functions)
4. The customer who placed the 15th most expensive order (`ROW_NUMBER`)
5. Running total and difference from the average for orders from one city (window frame `ROWS BETWEEN`)

## How to run

These scripts were written for the course's shared Oracle schema (`S11_150`), which is not public. To run them you need an Oracle database with tables that have the same names and columns.

1. Open SQL Developer and connect to your Oracle database
2. Run `01_function_next_car_serial.sql`, `02_procedure_maintain_car.sql` and `03_procedure_create_sales_invoice.sql`
3. Run `04_tests.sql` with `SET SERVEROUTPUT ON` to see the results
4. Each file in `02-advanced-queries` runs on its own. The expected output is saved at the bottom of each file

## Screenshots

No screenshots. The output of each query is saved as a comment at the end of its file.

## What I learned

- How to use `%TYPE` and `%ROWTYPE` so PL/SQL code follows the table definitions
- How to validate input inside a procedure and return a status message
- How analytic functions like `RANK` and `SUM() OVER` answer questions that would need many queries without them
- How `GROUPING SETS` creates subtotals in one query
