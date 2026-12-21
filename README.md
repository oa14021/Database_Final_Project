# Movie Ticket Booking System

## Final Database Project

**Author:** Adinai Osmonova  
**University:** American University of Central Asia  
**Major:** Software Engineering  
**Course:** Databases  
**DBMS:** PostgreSQL 18


## 1. Project Description

The Movie Ticket Booking System is a relational database for the cinema Cinemax in Bishkek, Kyrgyzstan. It stores the movie catalogue, cinema halls and seats, screenings (showtimes), customers, bookings, tickets, payments and reviews.

The central idea is that a seat can never be sold twice for the same showtime. This is guaranteed by the database itself, not by application code.

Halls, seat capacities and ticket prices are modelled on a real cinema in Bishkek, and the film list follows real titles shown in Bishkek in December 2026. Customers, bookings and payments are synthetic. All prices are in Kyrgyz som (KGS).

## 2. Main Features

- Catalogue of 9 movies with English and local (Russian) titles, genres, age rating and country.
- 6 halls with 1536 seats (4 standard halls of 205 seats, a large hall of 378 seats, an IMAX hall of 338 seats).
- 432 showtimes around the current date with slot-based prices (IMAX costs 100 KGS more).
- Booking, payment and cancellation as atomic database functions.
- Protection against double booking.
- Promo codes with validity dates and discounts.
- Automatic audit log of booking status changes.
- Computed booking totals and seat availability through views.
- Basic and advanced SQL queries.
- Transactions with COMMIT, ROLLBACK and rejected bookings.
- Indexing with a measured performance gain.
- Three PostgreSQL roles with different permissions.
- Verified database backup and restoration.

## 3. Technologies

- PostgreSQL 18
- SQL and PL/pgSQL
- psql (terminal)
- pgAdmin 4
- Bash scripts
- macOS
- Markdown

## 4. Database Design

The database contains 15 tables and is designed according to Third Normal Form (3NF).

| Group | Tables |
|---|---|
| Cinema | cinemas, halls, seat_types, seats |
| Catalogue | movies, genres, movie_genres |
| Customers | customers, promo_codes, reviews |
| Sales | showtimes, bookings, tickets, payments |
| Audit | booking_status_log |

Relationships:

- One-to-many: a cinema has many halls, a hall has many seats, a showtime has many tickets, a booking has many tickets and payments.
- Many-to-many: movies and genres (movie_genres), showtimes and seats (tickets), movies and customers (reviews).

<img width="907" height="796" alt="er_diagram" src="https://github.com/user-attachments/assets/3757d7cc-4fbf-491c-b1e9-2395f7d81f04" />

Design decisions:

- The seat price multiplier depends on the seat type, not on the individual seat, so it lives in seat_types.
- A booking total is never stored. It is computed in the view v_booking_totals, so it cannot become inconsistent.
- tickets.price is a snapshot of what the customer paid. It stays correct even if the showtime price changes later.
- Unknown facts about a film (duration, age rating) are NULL, never invented.

## 5. Project Structure

| File | Description |
|---|---|
| sql/01_schema.sql | Tables, constraints, triggers, views and booking functions |
| sql/02_seed.sql | Hall layout, movies, customers, showtimes, sample bookings |
| sql/03_basic_queries.sql | SELECT, JOIN, GROUP BY, NULL, INSERT and UPDATE with ROLLBACK, constraint errors |
| sql/04_advanced_queries.sql | CTE, window functions, subqueries, recursive CTE, set operations |
| sql/05_transactions.sql | Booking and payment transactions, double booking protection, audit trigger |
| sql/06_indexes.sql | Archive of about 100000 tickets and EXPLAIN ANALYZE before and after an index |
| sql/07_roles_permissions.sql | Roles, GRANT and permission tests |
| scripts/backup.sh | Compressed pg_dump with 7-day retention |
| scripts/verify_backup.sh | Restores the newest backup and compares row counts |
| docs/er_diagram.png | ER diagram from pgAdmin 4 |

## 6. Installation and Setup

1. Install PostgreSQL and start it.

```bash
brew install postgresql
brew services start postgresql
```

2. Create the database, then load the schema and the data.

```bash
createdb movie_booking
psql -d movie_booking -f sql/01_schema.sql
psql -d movie_booking -f sql/02_seed.sql
```

3. Run the demonstrations.

```bash
psql -d movie_booking -f sql/03_basic_queries.sql
psql -d movie_booking -f sql/04_advanced_queries.sql
psql -d movie_booking -f sql/05_transactions.sql
psql -d movie_booking -f sql/06_indexes.sql
psql -d movie_booking -f sql/07_roles_permissions.sql
```

4. Make and verify a backup.

```bash
chmod +x scripts/*.sh
./scripts/backup.sh && ./scripts/verify_backup.sh
```

Files 01 and 02 are meant for an empty database. File 06 loads the archive only once. PostgreSQL roles are server-level objects, so file 07 creates them only if they do not exist. Some statements in files 03, 05 and 07 fail on purpose to show the protection rules.

## 7. Sample Data

| Table | Rows |
|---|---|
| cinemas | 1 |
| halls | 6 |
| seats | 1536 |
| movies | 9 |
| genres | 12 |
| customers | 12 |
| showtimes | 432 (20160 after the archive in file 06) |

Sample bookings, tickets and payments are created through the real booking functions, so triggers and constraints are exercised while the data is loaded.

## 8. Business Rules Enforced by the Database

| Rule | Mechanism |
|---|---|
| A seat cannot be sold twice for one showtime | Partial unique index uq_active_ticket_seat on (showtime_id, seat_id) WHERE status = 'active' |
| A seat must be in the hall of the showtime | Trigger check_ticket_seat_hall |
| Every booking status change is logged | Trigger log_booking_status |
| A booking is all-or-nothing | Functions book_seats, confirm_booking, cancel_booking |
| Valid ratings, prices, statuses and e-mails | CHECK constraints |
| Movies, halls and seats with history cannot be deleted | ON DELETE RESTRICT |
| A deleted promo code does not delete bookings | ON DELETE SET NULL |

A complete sale:

```sql
SELECT book_seats(1, 22, ARRAY[1, 2], 'WELCOME10');
SELECT confirm_booking(1, 'card');
SELECT * FROM v_booking_totals WHERE booking_id = 1;
SELECT cancel_booking(1);
```

## 9. Queries

Basic queries (sql/03_basic_queries.sql) include filtering with WHERE, joining showtimes with movies and halls, revenue per movie with GROUP BY, searching unknown values with IS NULL, and INSERT and UPDATE inside a transaction that is rolled back. Four deliberate errors show that the database rejects a missing foreign key, a forbidden delete (RESTRICT), an invalid rating (CHECK) and a duplicate e-mail (UNIQUE).

Advanced queries (sql/04_advanced_queries.sql):

| Technique | Question answered |
|---|---|
| CTE and SUM() OVER () | Revenue per movie and its share of the total |
| RANK() OVER (PARTITION BY) | Top 3 movies in every hall |
| Scalar subquery | Tickets priced above the average |
| NOT EXISTS | Customers who never made a booking |
| SUM() OVER and LAG | Daily revenue, running total and change against the previous day |
| Recursive CTE | Seven-day calendar with the number of showtimes per day |
| INTERSECT | Customers who visited both the IMAX and the Grand hall |
| EXCEPT | Customers who visited IMAX but never the Grand hall |

## 10. Transaction Management

A purchase is one transaction: the booking, its tickets and the payment succeed together or not at all.

```sql
BEGIN;
SELECT book_seats(1, 22, ARRAY[1], 'WELCOME10') AS booking_id \gset
SELECT confirm_booking(:booking_id, 'card');
COMMIT;
```

Demonstrated in sql/05_transactions.sql:

- A second purchase of an already sold seat is rejected with an error.
- If one of two requested seats is taken, neither seat is booked.
- A paid booking with the promo code WELCOME10 costs 234.00 instead of 260.00.
- The trigger writes pending to confirmed and confirmed to cancelled into booking_status_log.
- Changes made inside BEGIN are removed completely by ROLLBACK (file 03).

## 11. Database Performance

File 06_indexes.sql loads a synthetic archive of 2022-2024 (about 20000 showtimes and 99000 tickets). It measures the lookup of the tickets of one booking before and after creating an index.

| Moment | Plan | Execution time |
|---|---|---|
| Before | Seq Scan on tickets | 1.861 ms |
| After idx_tickets_booking_id | Index Scan | 0.010 ms |

PostgreSQL indexes primary and unique keys automatically, but not foreign keys, so tickets.booking_id needs a manual index. Exact times differ between machines, the change of the plan is what matters.

## 12. Security

| Role | Permissions |
|---|---|
| cinema_admin | Everything |
| cinema_staff | Reads the catalogue, creates and updates bookings, tickets and payments. Cannot delete data or change prices |
| cinema_analyst | Reads reports only. Cannot read customers. Cannot write |

The permission tests use SET ROLE and show the expected permission denied errors. The passwords in file 07 are demo values and must be changed in any real use.

## 13. Backup and Restoration

scripts/backup.sh creates a compressed dump with pg_dump, checks that the archive can be read, and deletes backups older than 7 days.

scripts/verify_backup.sh restores the newest backup into a temporary database and compares the row count of every table with the live database. Result for this project: all 15 tables restored with the same number of rows.

Backups contain personal data, so the backups folder is not committed to Git.

## 14. Final Defense Scenarios

1. Show the tables and the ER diagram.
2. Run a join query and the revenue report.
3. Show an advanced query with a window function.
4. Buy a seat, then try to buy the same seat again and show the error.
5. Show that one taken seat blocks the whole booking.
6. Show the index speed-up with EXPLAIN ANALYZE.
7. Show the three roles and the permission errors.
8. Make a backup and verify its restoration.

## 15. Limitations and Future Improvements

- The project is implemented at the database level, without a user interface.
- For some films the duration or age rating is unknown and stored as NULL.
- Customers, bookings and payments are synthetic.
- Possible improvements: CSV import and export, Row-Level Security, a web interface with a REST API, scheduled backups with cron, and automated tests.

## 16. Conclusion

The Movie Ticket Booking System demonstrates relational design in Third Normal Form, integrity enforced by constraints, triggers and a partial unique index, transactions, indexing, role-based access and a verified backup, applied to a realistic cinema booking scenario.
