SELECT showtime_id AS t_show FROM v_showtime_availability WHERE start_time > CURRENT_TIMESTAMP AND seats_taken = 0 ORDER BY start_time LIMIT 1 \gset
SELECT customer_id AS t_cust FROM customers ORDER BY customer_id LIMIT 1 \gset
SELECT seat_id AS s1 FROM seats WHERE hall_id = (SELECT hall_id FROM showtimes WHERE showtime_id = :t_show) AND row_label = 'C' AND seat_number = 5 \gset
SELECT seat_id AS s2 FROM seats WHERE hall_id = (SELECT hall_id FROM showtimes WHERE showtime_id = :t_show) AND row_label = 'C' AND seat_number = 6 \gset

\echo
SELECT book_seats(:t_cust, :t_show, ARRAY[:s1]) AS booking_id \gset
SELECT booking_id, status, tickets_count, total FROM v_booking_totals WHERE booking_id = :booking_id;
SELECT book_seats(:t_cust, :t_show, ARRAY[:s1]);
SELECT cancel_booking(:booking_id);

\echo
BEGIN;
SELECT book_seats(:t_cust, :t_show, ARRAY[:s1], 'WELCOME10') AS booking_id \gset
SELECT confirm_booking(:booking_id, 'card') AS amount_paid;
COMMIT;
SELECT booking_id, status, tickets_count, subtotal, discount_percent, total FROM v_booking_totals WHERE booking_id = :booking_id;

\echo
SELECT book_seats(:t_cust, :t_show, ARRAY[:s2, :s1]);
SELECT COUNT(*) AS seat6_tickets FROM tickets WHERE showtime_id = :t_show AND seat_id = :s2 AND status = 'active';

\echo
SELECT cancel_booking(:booking_id);
SELECT old_status, new_status FROM booking_status_log WHERE booking_id = :booking_id ORDER BY log_id;
