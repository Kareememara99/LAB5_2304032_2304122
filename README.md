# KE Library — Lab 5 Part II

**Student Name:** Kareem Emara  
**Student ID:** 2304032

**Student Name:** Mazen Ibrahim  
**Student ID:** 2304122

## 1. Project Overview

KE Library is a Flask-based Library Management System connected to Microsoft SQL Server. This submission extends the existing Lab 4 project with the **Lab 5 Part II** SQL tasks.

The project keeps the Lab 4 database and website structure. It adds the `REVIEW` table, review sample data, the Lab 5 SQL queries, and the Lab 5 Part II website pages. The existing Lab 4 tables and pages are retained.

> **Database platform:** This implementation uses Microsoft SQL Server, SSMS, and `pyodbc` to continue the same setup as Lab 4. It does not use MySQL.

## 2. Technologies Used

- Python 3
- Flask
- Microsoft SQL Server
- SQL Server Management Studio (SSMS)
- Microsoft ODBC Driver 17 for SQL Server
- `pyodbc`
- `python-dotenv`
- `bcrypt`
- HTML, CSS, and Jinja2

## 3. Project Structure

```text
LAB5_Part2_2304032/
├── README.md
├── DB-LAB5.pdf
├── problem2_DDL.sql
├── problem2_DML.sql
├── problem2_Queries.sql
└── website/
    ├── app.py
    ├── db.py
    ├── .gitignore
    ├── static/
    │   ├── style.css
    │   └── lab4.css
    └── templates/
        ├── login.html
        ├── register.html
        ├── library.html
        ├── lab4_*.html
        └── lab5_*.html
```

## 4. Database Configuration

The application uses these SQL Server databases:

| Database | Purpose |
|---|---|
| `registration` | Stores website accounts used for login and registration |
| `library` | Original library database used by the earlier project |
| `library_lab4` | Library database used by the Lab 4 and Lab 5 Part II pages |

The connection settings are defined in `website/db.py`. The default configuration uses:

- Server: `localhost`
- Authentication: Windows Trusted Connection
- Driver: `ODBC Driver 17 for SQL Server`

If your SQL Server instance has a different name, update the `SERVER` value in all relevant connection strings in `website/db.py`. For example, a SQL Server Express instance may use `.\SQLEXPRESS`.

Make sure the Windows account running Flask has permission to access the databases.

## 5. Lab 5 Part II — Database Setup

**Important:** Complete the Lab 4 database setup first. The Lab 5 scripts depend on the existing `BOOK`, `MEMBER`, `AUTHOR`, `PUBLISHER`, `CATEGORY`, and `LOAN` tables and their data in `library_lab4`.

### Step 1 — Open the existing database

1. Open SQL Server Management Studio.
2. Connect to the same SQL Server instance configured in `website/db.py`.
3. Confirm that the `library_lab4` database exists and contains the Lab 4 tables and sample data.

### Step 2 — Run the DDL script

Open `problem2_DDL.sql` in SSMS and execute it.

This script:

- Uses the `library_lab4` database.
- Creates the `REVIEW` table if it does not already exist.
- Adds the review primary key, foreign keys, rating check constraint, and unique constraint on each book/member pair.
- Creates or updates the `book_details` view.

The script does **not** drop or recreate the existing Lab 4 tables.

### Step 3 — Run the DML script

Open `problem2_DML.sql` and execute it.

It inserts eight sample reviews. It matches books using their titles and members using their email addresses, rather than assuming specific identity IDs. The insert is protected against duplicate book/member reviews, so it can be run again without inserting the same review pairs twice.

The sample member emails must exist in the `MEMBER` table, and the sample book titles must exist in the `BOOK` table. If your Lab 4 data is different, update the matching values in the seed script before running it.

### Step 4 — Run the Lab 5 queries

Open `problem2_Queries.sql` and execute it to test the required query groups:

- Above-average book prices
- Books and members that have never borrowed
- Category price comparisons
- Member loan averages and authors with borrowed books
- Review counts, average ratings, and rating labels
- Country set operations and combined author/member names

### Step 5 — Verify the REVIEW table

You can verify that the table exists and that its review rows were inserted by running:

```sql
USE library_lab4;
GO

SELECT TABLE_SCHEMA, TABLE_NAME
FROM INFORMATION_SCHEMA.TABLES
WHERE TABLE_NAME = 'REVIEW';

SELECT
    r.review_id,
    b.title AS book_title,
    m.name AS member_name,
    r.rating,
    r.review_date
FROM dbo.REVIEW AS r
INNER JOIN dbo.BOOK AS b ON b.book_id = r.book_id
INNER JOIN dbo.MEMBER AS m ON m.member_id = r.member_id
ORDER BY r.review_id;
```

The sample data script is designed to insert eight reviews when all referenced books and members are present.

## 6. Lab 5 Part II — Website Pages

After logging in, the website opens the Lab 5 Part II section.

| Page | What it displays |
|---|---|
| Above Average | Books priced above the overall average book price |
| Never Borrowed | Books never borrowed and members who never borrowed |
| Category | The most expensive book in each category and books priced above their category average |
| Active Members | Members whose loan count is above the average and authors with borrowed books |
| Reviews | Review counts, average ratings, rating labels, and review details |
| Countries | Country lists using `UNION`, `INTERSECT`, and `EXCEPT`, plus author/member names using `UNION ALL` |

The navigation displays page names without the F2.x numbering. The existing Lab 4 pages remain in the project.

## 7. Installation and Running the Website

### Requirements

Install or configure:

- Python 3
- Microsoft SQL Server
- SQL Server Management Studio (SSMS)
- Microsoft ODBC Driver 17 for SQL Server

### Step 1 — Open the website folder

Open PowerShell or Command Prompt and navigate to the `website` directory:

```powershell
cd path\to\LAB5_Part2_2304032\website
```

Replace the example path with the actual location of the extracted project.

### Step 2 — Create and activate a virtual environment (recommended)

```powershell
python -m venv .venv
.\.venv\Scripts\Activate.ps1
```

If PowerShell prevents script activation, use Command Prompt:

```bat
.venv\Scripts\activate.bat
```

### Step 3 — Install Python dependencies

```bash
python -m pip install flask pyodbc python-dotenv bcrypt
```

### Step 4 — Configure the Flask secret key

Create a file named `.env` inside the `website` folder:

```env
SECRET_KEY=replace-this-with-a-long-random-secret
```

Use your own random secret value. Do not publish the `.env` file.

### Step 5 — Check database connections

Open `website/db.py` and confirm that:

- `SERVER` points to your SQL Server instance.
- The `registration` database exists and contains the `users` table.
- The `library_lab4` database exists and contains the Lab 4 tables and the Lab 5 `REVIEW` table.
- Your Windows account can connect to these databases.

### Step 6 — Run Flask

From inside the `website` directory, run:

```bash
python app.py
```

Open the local address shown in the terminal. Usually:

```text
http://127.0.0.1:5000
```

Log in using an existing account, or register a new account if the `registration` database is configured.

## 8. Troubleshooting

### `Invalid object name 'REVIEW'`

This means SQL Server cannot find the `REVIEW` table in the database used by the query.

1. Confirm that the website is connected to `library_lab4`.
2. Execute `problem2_DDL.sql` in SSMS.
3. Confirm that `REVIEW` appears in the table list.
4. Execute `problem2_DML.sql` to insert the sample reviews.
5. Restart Flask and open the Reviews page again.

### Login or registration database errors

Check that the `registration` database and its `users` table exist, and that the SQL Server connection in `website/db.py` is correct.

### SQL Server connection errors

Check that SQL Server is running, the ODBC Driver 17 is installed, the server/instance name is correct, and Windows Trusted Connection has permission to access the databases.

### Missing or empty review data

Check that the book titles and member emails in `problem2_DML.sql` match rows in the existing `BOOK` and `MEMBER` tables. Then run the verification query in Section 5.

## 9. Notes Before Submission

- Run the Lab 4 database setup before the Lab 5 Part II scripts.
- Do not run the original Lab 4 DDL script again unless you intentionally want to reset the Lab 4 database; it may drop and recreate Lab 4 tables and remove their data.
- Run the Lab 5 DDL script before the Lab 5 DML script.
- The Lab 5 DML script can be re-run without duplicating the same book/member review pairs.
- Keep `.env` and `.venv` out of version control.
- Test the Lab 5 pages, especially Reviews, before submitting.

## 10. Conclusion

Lab 5 Part II extends the KE Library project by applying SQL subqueries, correlated subqueries, common table expressions, aggregate functions, set operators, and review-related constraints. It continues the existing Lab 4 SQL Server and Flask setup while retaining the earlier project functionality.
