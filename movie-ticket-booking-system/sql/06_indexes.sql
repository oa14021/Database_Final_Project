SELECT NOT EXISTS (SELECT 1 FROM showtimes WHERE start_time < DATE '2025-01-01') AS need_bulk \gset
\if :need_bulk
WITH m AS (SELECT movie_id, ROW_NUMBER() OVER (ORDER BY movie_id) - 1 AS rn FROM movies),
slots AS (SELECT * FROM (VALUES (0, TIME '13:30', 240), (1, TIME '18:30', 410), (2, TIME '23:30', 340)) AS s(slot_no, slot_time, price))
INSERT INTO showtimes (movie_id, hall_id, start_time, base_price)
SELECT m.movie_id, h.hall_id, (DATE '2022-01-01' + d.n) + s.slot_time, s.price
FROM halls h CROSS JOIN generate_series(0, 1095) AS d(n) CROSS JOIN slots s
JOIN m ON m.rn = (h.hall_id + d.n + s.slot_no) % (SELECT COUNT(*) FROM movies);
CREATE TEMP TABLE _hist AS SELECT showtime_id, hall_id, base_price, ROW_NUMBER() OVER (ORDER BY showtime_id) AS rn FROM showtimes WHERE start_time < DATE '2025-01-01';
SELECT COALESCE(MAX(booking_id), 0) AS bk_base FROM bookings \gset
WITH cu AS (SELECT customer_id, ROW_NUMBER() OVER (ORDER BY customer_id) - 1 AS rn FROM customers)
INSERT INTO bookings (booking_id, customer_id, status, created_at) OVERRIDING SYSTEM VALUE
SELECT :bk_base + h.rn, cu.customer_id, 'confirmed', st.start_time - INTERVAL '1 day'
FROM _hist h JOIN showtimes st ON st.showtime_id = h.showtime_id
JOIN cu ON cu.rn = h.rn % (SELECT COUNT(*) - 2 FROM customers);
SELECT setval(pg_get_serial_sequence('bookings', 'booking_id'), (SELECT MAX(booking_id) FROM bookings));
INSERT INTO tickets (booking_id, showtime_id, seat_id, price)
SELECT :bk_base + h.rn, h.showtime_id, se.seat_id, ROUND(h.base_price * stp.price_multiplier, 2)
FROM _hist h
CROSS JOIN LATERAL (SELECT seat_id, seat_type_id FROM seats WHERE hall_id = h.hall_id ORDER BY seat_id OFFSET (h.rn % 40) LIMIT 5) se
JOIN seat_types stp ON stp.seat_type_id = se.seat_type_id;
INSERT INTO payments (booking_id, amount, method, status, paid_at)
SELECT t.booking_id, SUM(t.price), (ARRAY['card','cash','online_wallet'])[1 + t.booking_id % 3], 'paid', MIN(b.created_at) + INTERVAL '10 minutes'
FROM tickets t JOIN bookings b ON b.booking_id = t.booking_id
WHERE t.booking_id > :bk_base GROUP BY t.booking_id;
DROP TABLE _hist;
ANALYZE;
\endif
SELECT 'showtimes' AS table_name, COUNT(*) AS rows FROM showtimes
UNION ALL SELECT 'bookings', COUNT(*) FROM bookings
UNION ALL SELECT 'tickets', COUNT(*) FROM tickets
UNION ALL SELECT 'payments', COUNT(*) FROM payments;
DROP INDEX IF EXISTS idx_tickets_booking_id;
ANALYZE;
SELECT booking_id AS demo_booking FROM bookings ORDER BY booking_id OFFSET 5000 LIMIT 1 \gset
\echo
EXPLAIN ANALYZE SELECT * FROM tickets WHERE booking_id = :demo_booking;
CREATE INDEX idx_tickets_booking_id ON tickets (booking_id);
ANALYZE;
\echo
EXPLAIN ANALYZE SELECT * FROM tickets WHERE booking_id = :demo_booking;
