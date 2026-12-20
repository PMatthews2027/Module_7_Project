# CSC6302 Programming Project 7 — Phase One

## Project Overview

This project implements the database and Python layers for a Santa gift-delivery application. The database stores continents, cities, brands, gift categories, gifts, people, wish lists, wish-list items, and gift-delivery assignments.

The project uses a three-layer design:

- Presentation layer: accepts user input and displays results. A presentation/console application file was not included with the files provided for this README.
- Business logic layer: `gift_service.py` validates application input and coordinates gift searches, wish-list creation, eligibility changes, and packing-list requests.
- Data access layer: `database.py` connects to MySQL and calls the stored procedures. It returns Python data structures rather than returning cursor objects to the business layer.
- Database: the SQL scripts create and populate the database and define the stored procedures.

## Project Files

- `sql_01_database_schema.sql` — creates the `santa_gift_delivery` database and its tables.
- `sql_02_database_schema.sql` — inserts benchmark/sample data, wish lists, wish-list items, and delivery assignments. It includes verification queries for table row counts.
- `sql_03_stored_procedures.sql` — creates the four stored procedures used by the Python application.
- `database.py` — Data Access Layer (DAL). Connects to MySQL and executes stored procedures.
- `gift_service.py` — Business Logic Layer. Validates input and calls the DAL.

## Requirements

- MySQL Server with support for JSON stored-procedure parameters. MySQL 8.0 is recommended.
- Python 3.9 or later.
- MySQL Connector/Python.
- `python-dotenv` (optional; used to load database settings from a `.env` file).

Install the Python packages:

```bash
python -m pip install mysql-connector-python python-dotenv
```

## Database Setup

Run the SQL files in this order using MySQL Workbench or the MySQL command-line client:

1. `sql_01_database_schema.sql`
2. `sql_02_database_schema.sql`
3. `sql_03_stored_procedures.sql`

The first script creates the database and tables. The second script populates the tables with sample and benchmark data. The third script creates the stored procedures.

The sample-data script inserts a large synthetic dataset for testing and performance work. Run it against a fresh database or review its insert statements before running it again, because running it repeatedly can add duplicate data.

After setup, select the database:

```sql
USE santa_gift_delivery;
```

You can check the stored procedures with:

```sql
SHOW PROCEDURE STATUS
WHERE Db = 'santa_gift_delivery';
```

## Python Package Layout

Place the Python files in this structure so the import in `gift_service.py` works:

```text
program7_phase1/
    src/
        __init__.py
        business/
            __init__.py
            gift_service.py
        data_access/
            __init__.py
            database.py
```

Rename the uploaded Python files to `gift_service.py` and `database.py` when placing them in their folders. The `__init__.py` files can be empty; they identify the directories as Python packages.

## Database Configuration

Create a `.env` file in the project root. Set the values to match your local MySQL installation:

```env
DB_HOST=localhost
DB_PORT=3306
DB_USER=your_mysql_username
DB_PASSWORD=your_mysql_password
DB_NAME=santa_gift_delivery
```

Do not submit a `.env` file containing a real password. A `.env.example` file with placeholder values can be included instead.

## Stored Procedures

The Data Access Layer calls these procedures:

- `sp_get_gifts_by_category_age(category_name, age)` — retrieves gifts in the requested category whose recommended age is less than or equal to the recipient's age.
- `sp_create_wishlist(person_id, gifts_json)` — creates a wish list from a JSON array of gift objects. The procedure can create missing brand, category, and gift records, then updates pending delivery assignments according to the person's eligibility.
- `sp_get_gifts_by_continent(continent_name)` — retrieves delivery information for a continent, ordered by city and gift.
- `sp_set_eligibility(person_id, is_eligible)` — changes a person's eligibility and refreshes pending delivery assignments.

## Application Workflows

### 1. Find age-appropriate gifts

The business layer validates the category and recipient age, then asks the DAL to call `sp_get_gifts_by_category_age`. The procedure returns gifts in the selected category that meet the age condition.

### 2. Create a wish list

The business layer validates the person ID and each gift object. Each gift must include:

- `gift_name`
- `brand_name`
- `recommended_age`
- `category_name`

The DAL serializes the gift list as JSON and calls `sp_create_wishlist`. The stored procedure creates the wish list and its items. It then assigns up to three requested gifts that are age-appropriate to an eligible person. An ineligible person is assigned coal.

### 3. Change eligibility

The business layer accepts a Boolean value or common yes/no text values. The DAL calls `sp_set_eligibility`. The stored procedure updates the person's eligibility and refreshes pending delivery assignments. Completed deliveries are preserved.

### 4. Generate a packing list

The business layer validates the continent name. The DAL calls `sp_get_gifts_by_continent`, which returns delivery details ordered by city and gift.

## Running and Testing

The provided Python files implement the business and data-access layers. They do not include a presentation/console application, so there is not yet a complete interactive program to launch.

After the database is created, the sample data is loaded, and the stored procedures are installed, the DAL can be tested by importing `Database` from the package structure above and calling `test_connection()`. The business layer can be instantiated with `GiftService()` once the database configuration is correct.

Test the stored procedures and Python methods against your own MySQL database. The files have not been verified against your local MySQL server.

## Notes and Limitations

- All application database operations in the DAL are routed through the required stored procedures.
- The DAL closes its cursor and connection after each operation and converts result rows to dictionaries.
- The business layer performs input validation before calling the DAL.
- The SQL schema intentionally does not define a unique constraint on `Gift.gift_name` in this initial version. The Phase Two requirement to add and evaluate that constraint should be completed separately.
- The sample-data script creates synthetic benchmark records in addition to familiar example records. Review the generated row counts after importing it.

# Programming Project 7 – Phase Two

This folder contains the SQL and report template for the performance experiment required by CSC6302 Programming Project 7.

## Important order
1. Confirm Phase One schema, procedures, and sample data are installed.
2. Run `sql_04_phase2_initial_tests.sql` BEFORE adding the unique constraint. Execute each `EXPLAIN ANALYZE` statement separately. Save all outputs and Workbench visual execution plans.
3. Run `sql_05_add_unique_constraint.sql`. The duplicate-name check must return zero rows before the ALTER TABLE statement is run. The supplied seed data uses distinct gift names.
4. Run `sql_06_phase2_after_unique_tests.sql`. Use the same test statements and parameter values. Save the outputs and plans separately.

## Capturing a visual execution plan in MySQL Workbench
- Open the relevant SELECT query in a SQL editor tab.
- Use Workbench's Explain button (the visual explain plan) for that SELECT.
- Save/export or take a screenshot of the visual plan as a PNG.
- Then execute the matching `EXPLAIN ANALYZE` statement and save its text output.
- Repeat for each of the twelve SELECT test cases, both before and after the unique constraint.

`EXPLAIN ANALYZE` executes the SELECT and reports actual iterator timing and row information. Do not run it against DML statements. The scripts isolate SELECT statements used by the stored procedures, including gift-name lookups directly affected by the unique constraint.

## Important limitations
- Actual plans and timing results depend on the user's MySQL version, data, server configuration, and hardware. They cannot be generated truthfully without running against the user's MySQL instance.

## Program Check
### 1. How much RAM do you have?
   16.0 GB DDR4
### 2. What CPU are you running?
   Intel(R) Core(TM) i7-10750HCPU @ 2.60GHz
### 3. What version OS are you running
   10.0.26300 N/A Build 26300
### 4. What version of MySQL are you running
   8.0.46
### 5. What version of Python/Java are you running?
   Python 3.15.2
### 6. What version connector are you running?
   Version: 26.10.0


   
- The test set focuses on the principal SELECT operations in the four required procedures. The procedures also contain INSERT, UPDATE, DELETE, and control-flow statements; those are not independently measured with `EXPLAIN ANALYZE` because it is a SELECT execution-analysis command.
- Run the initial tests before adding the constraint. If the unique constraint has already been added, restore the original Phase One schema/data or rebuild the database before collecting a valid baseline.
