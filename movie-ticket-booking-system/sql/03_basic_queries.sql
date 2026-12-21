SELECT title, duration_min FROM movies WHERE duration_min > 120 ORDER BY duration_min DESC;

SELECT s.start_time, m.title, h.name AS hall, s.base_price
FROM showtimes s
JOIN movies m ON m.movie_id = s.movie_id
JOIN halls h ON h.hall_id = s.hall_id
WHERE s.start_time > CURRENT_TIMESTAMP
ORDER BY s.start_time
LIMIT 5;

SELECT title, COUNT(*) AS tickets, SUM(price) AS revenue
FROM v_ticket_sales
GROUP BY title
ORDER BY revenue DESC;

SELECT title, local_title, duration_min, age_rating
FROM movies
WHERE duration_min IS NULL;

BEGIN;
INSERT INTO movies (title, duration_min, release_year, age_rating, country)
VALUES ('Demo Movie', 100, 2026, '12+', 'Kyrgyzstan');
SELECT movie_id, title, duration_min FROM movies WHERE title = 'Demo Movie';
UPDATE movies SET duration_min = 110 WHERE title = 'Demo Movie';
SELECT movie_id, title, duration_min FROM movies WHERE title = 'Demo Movie';
ROLLBACK;
SELECT COUNT(*) AS demo_rows_left FROM movies WHERE title = 'Demo Movie';

INSERT INTO bookings (customer_id) VALUES (9999);
DELETE FROM movies WHERE title = 'Aitmatov';
INSERT INTO reviews (movie_id, customer_id, rating) VALUES (1, 1, 11);
INSERT INTO customers (first_name, last_name, email) SELECT 'Dup', 'Licate', email FROM customers LIMIT 1;
