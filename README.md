# Lab 5 - Complex Queries in SQL (Problem 2: Library)

Introduction to Database Systems, Fall 2026, Alexandria National University
Dr. Yasser Fouad

## Team

| Name | ID | Group | Did what |
|------|----|-------|----------|
| Joudy Mohamed Aly | 2304050 | 2 | Worked on everything together with Raneem: DDL, seed data, queries, Flask back end, templates and CSS, testing, README |
| Raneem Ahmed Ragab | 2304016 | 2 | Worked on everything together with Joudy: DDL, seed data, queries, Flask back end, templates and CSS, testing, README |

## Technology

- Back end: Python 3 + Flask (sessions for login, `bcrypt` for password hashes)
- Database: MySQL **8.0.31 or later** (the page F2.6 uses `INTERSECT` and `EXCEPT`), accessed with `mysql-connector-python` (plain SQL, no ORM): database `library` for the pages and database `registration` (table `users`) for sign-up and login
- Front end: HTML (Jinja templates) + CSS + a little JavaScript

Check your version first: `mysql -u root -p -e "SELECT VERSION();"`

## Files

```
lab5-2304050-2304016/
  problem2_DDL.sql       seven tables (new: review), primary keys, foreign keys, ON DELETE CASCADE, CHECK, UNIQUE, and the view book_details (bonus)
  problem2_DML.sql       seed data (the Lab 4 rows + 10 reviews)
  problem2_Queries.sql   the SQL of the new pages F2.1 - F2.6
  auth_schema.sql        database registration + table users (login and register)
  website/               the Flask site
  README.md
```

## How to run it (from an empty machine)

1. Install Python 3, MySQL Server (8.0.31 or later) and Git.
2. Build the databases and insert the data (type the MySQL root password when asked):
   ```
   mysql -u root -p < problem2_DDL.sql
   mysql -u root -p < problem2_DML.sql
   mysql -u root -p < auth_schema.sql
   ```
3. Go to the website folder and install the packages:
   ```
   cd website
   python -m venv venv
   venv\Scripts\activate
   pip install -r requirements.txt
   ```
   (on Linux/macOS: `source venv/bin/activate`)
4. Copy `.env.example` to `.env`, write your MySQL password in `DB_PASSWORD` and any long random text in `SECRET_KEY`.
5. Start the server:
   ```
   python app.py
   ```
6. Open http://127.0.0.1:5000 (you are sent to the login page; click Register to create an account).

To run the queries of the new pages by hand: `mysql -u root -p library < problem2_Queries.sql`

## New pages (Lab 5)

Every page shows its tables and a "Show the SQL" button with the query that was used. The same queries are in `problem2_Queries.sql` with the labels `-- F2.1` ... `-- F2.6`.

| Page | Address | What it shows | Tools |
|------|---------|---------------|-------|
| F2.1 Above the average | /above-average | books that cost more than the average price, most expensive first, with the average price in each row | scalar subquery |
| F2.2 Never borrowed | /never-borrowed | (a) books never borrowed, (b) members who never borrowed | NOT EXISTS |
| F2.3 Best of the category | /best-of-category | (a) the most expensive book of each category, (b) books above the average price of their own category | correlated subquery |
| F2.4 Active members | /active-members | (a) average loans per member (members with 0 loans count) and the members above it, (b) authors with at least one borrowed book | derived table, EXISTS |
| F2.5 Reviews | /reviews | (a) every book with its number of reviews, average rating (0 if none) and a label, (b) books above the average of all ratings | LEFT JOIN, CASE, COALESCE, HAVING |
| F2.6 Countries and people | /countries-people | (a) all countries, (b) countries with an author and a publisher, (c) countries with an author but no publisher, (d) authors and members in one list with a `type` column | UNION, INTERSECT, EXCEPT |

The Lab 4 pages (search, catalogue, reports, loans, most borrowed, authors) are still there, under the **Lab 4 pages** menu in the header.

Login and register work as in Lab 4: every page needs a logged-in user, otherwise the visitor is sent to the login page. Passwords are stored as bcrypt hashes, all SQL that uses typed values uses parameters, and the `user_id` is kept in the server session.

## Database changes in Lab 5

- New table `review (review_id, book_id, member_id, rating, review_date)`:
  - `book_id` refers to `book` with `ON DELETE CASCADE` (deleting a book deletes its reviews), `member_id` refers to `member`
  - `CHECK (rating BETWEEN 1 AND 5)`
  - `UNIQUE (book_id, member_id)`: a member can review a book only once
- Bonus: the view `book_details` (join of `book`, `author`, `publisher` and `category`) is created in `problem2_DDL.sql` and used in F2.1 and F2.3 instead of repeating the joins.

## Seed data

The Lab 4 rows are kept: 5 authors (Paulo Coelho has no books), 3 publishers, 3 categories, 10 books, 5 members, 12 loans. New: **10 reviews** (6 books reviewed, ratings 2 to 5, average of all ratings = 3.9).

It contains everything Lab 4 asked for, and the new cases of Lab 5:

| Case | In the data |
|------|-------------|
| a book that costs more than the average price (15.32) | Children of the Alley (22.00), 1984, Palace Walk, Sugar Street |
| a book without review | Emma, Homage to Catalonia, On Pre-Islamic Poetry, The Days |
| a book with at least 2 reviews of different ratings | Palace Walk (5, 4, 5), 1984 (5, 4), Animal Farm (3, 4) |
| a book whose average rating is higher than the average of all ratings (3.9) | Palace Walk (4.67), 1984 (4.5), Children of the Alley (4.0) |
| a country with an author and no publisher | Brazil (Paulo Coelho) |
| a category with books of different prices | every category (Classics 9.99 to 18.50) |
| a member with more loans than the average member (2.4) | Sara Ali (5 loans), Ahmed Hassan (3 loans) |
| all four labels of F2.5 | Excellent (4.5 and more), Good, Fair, No review |
