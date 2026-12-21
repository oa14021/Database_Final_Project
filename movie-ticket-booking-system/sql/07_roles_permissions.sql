DO $$
BEGIN
IF NOT EXISTS (SELECT 1 FROM pg_roles WHERE rolname = 'cinema_admin') THEN CREATE ROLE cinema_admin LOGIN PASSWORD 'admin_demo_pw'; END IF;
IF NOT EXISTS (SELECT 1 FROM pg_roles WHERE rolname = 'cinema_staff') THEN CREATE ROLE cinema_staff LOGIN PASSWORD 'staff_demo_pw'; END IF;
IF NOT EXISTS (SELECT 1 FROM pg_roles WHERE rolname = 'cinema_analyst') THEN CREATE ROLE cinema_analyst LOGIN PASSWORD 'analyst_demo_pw'; END IF;
END $$;
GRANT USAGE ON SCHEMA public TO cinema_admin, cinema_staff, cinema_analyst;
GRANT ALL PRIVILEGES ON ALL TABLES IN SCHEMA public TO cinema_admin;
GRANT SELECT ON cinemas, halls, seats, seat_types, movies, genres, movie_genres, showtimes, promo_codes, customers, bookings, tickets, payments, reviews, v_booking_totals, v_ticket_sales, v_showtime_availability TO cinema_staff;
GRANT INSERT, UPDATE ON bookings, tickets, payments, customers TO cinema_staff;
GRANT INSERT ON booking_status_log TO cinema_staff;
GRANT SELECT ON cinemas, halls, seats, seat_types, movies, genres, movie_genres, showtimes, reviews, v_ticket_sales, v_showtime_availability TO cinema_analyst;
\echo
SET ROLE cinema_analyst;
SELECT current_user;
SELECT hall_name, SUM(price) AS revenue FROM v_ticket_sales GROUP BY hall_name ORDER BY revenue DESC;
SELECT email FROM customers LIMIT 1;
UPDATE movies SET duration_min = 1 WHERE movie_id = 1;
RESET ROLE;
\echo
SET ROLE cinema_staff;
SELECT current_user;
SELECT showtime_id, title, seats_available FROM v_showtime_availability WHERE start_time > CURRENT_TIMESTAMP ORDER BY start_time LIMIT 3;
UPDATE showtimes SET base_price = 0;
DELETE FROM tickets;
RESET ROLE;
