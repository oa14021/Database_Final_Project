\echo
WITH movie_rev AS (
SELECT movie_id, title, COUNT(*) AS tickets, SUM(price) AS revenue
FROM v_ticket_sales
GROUP BY movie_id, title
)
SELECT title, tickets, revenue, ROUND(100.0 * revenue / SUM(revenue) OVER (), 2) AS pct_of_total
FROM movie_rev
ORDER BY revenue DESC;

\echo
WITH hall_movie AS (
SELECT hall_name, title, SUM(price) AS revenue
FROM v_ticket_sales
GROUP BY hall_name, title
)
SELECT hall_name, title, revenue, rnk
FROM (SELECT hall_name, title, revenue, RANK() OVER (PARTITION BY hall_name ORDER BY revenue DESC) AS rnk FROM hall_movie) ranked
WHERE rnk <= 3
ORDER BY hall_name, rnk;

\echo
SELECT title, hall_name, seat_id, price
FROM v_ticket_sales
WHERE price > (SELECT AVG(price) FROM v_ticket_sales)
ORDER BY price DESC, title
LIMIT 10;

\echo
SELECT c.customer_id, c.first_name, c.last_name
FROM customers c
WHERE NOT EXISTS (SELECT 1 FROM bookings b WHERE b.customer_id = c.customer_id);

\echo
WITH daily AS (
SELECT start_time::date AS sale_date, SUM(price) AS revenue
FROM v_ticket_sales
GROUP BY start_time::date
)
SELECT sale_date, revenue, SUM(revenue) OVER (ORDER BY sale_date) AS running_total, revenue - LAG(revenue) OVER (ORDER BY sale_date) AS change_vs_prev_day
FROM daily
ORDER BY sale_date;

\echo
WITH RECURSIVE calendar AS (
SELECT CURRENT_DATE AS cal_date
UNION ALL
SELECT cal_date + 1 FROM calendar WHERE cal_date < CURRENT_DATE + 6
)
SELECT cal.cal_date, TO_CHAR(cal.cal_date, 'Dy') AS weekday, COUNT(s.showtime_id) AS showtimes
FROM calendar cal
LEFT JOIN showtimes s ON s.start_time::date = cal.cal_date
GROUP BY cal.cal_date
ORDER BY cal.cal_date;

\echo
SELECT customer_id FROM v_ticket_sales WHERE hall_name = 'IMAX Hall'
INTERSECT
SELECT customer_id FROM v_ticket_sales WHERE hall_name = 'Grand Hall'
ORDER BY customer_id;

\echo
SELECT customer_id FROM v_ticket_sales WHERE hall_name = 'IMAX Hall'
EXCEPT
SELECT customer_id FROM v_ticket_sales WHERE hall_name = 'Grand Hall'
ORDER BY customer_id;
