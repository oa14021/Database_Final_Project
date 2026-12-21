INSERT INTO seat_types (name, price_multiplier) VALUES
    ('standard', 1.00),
    ('premium',  1.25);

INSERT INTO cinemas (name, city, address) VALUES
    ('Cinemax', 'Bishkek', 'Chuy Avenue, Bishkek');

INSERT INTO halls (cinema_id, name, hall_type)
SELECT c.cinema_id, v.hall_name, v.hall_type
FROM (VALUES
        ('Hall 1',      'standard'),
        ('Hall 2',      'standard'),
        ('Hall 3',      'standard'),
        ('Hall 4',      'standard'),
        ('Grand Hall',  'large'),
        ('IMAX Hall',   'IMAX')
     ) AS v(hall_name, hall_type)
CROSS JOIN cinemas c
WHERE c.name = 'Cinemax';

INSERT INTO seats (hall_id, row_label, seat_number, seat_type_id)
SELECT h.hall_id,
       CHR(64 + rw.row_no),
       sn.seat_number,
       st.seat_type_id
FROM (VALUES
        ('Hall 1',      13, 3, 15, 16),
        ('Hall 2',      13, 3, 15, 16),
        ('Hall 3',      13, 3, 15, 16),
        ('Hall 4',      13, 3, 15, 16),
        ('Grand Hall',  18, 0, 21, 21),
        ('IMAX Hall',   13, 0, 26, 26)
     ) AS l(hall_name, total_rows, short_rows, short_seats, long_seats)
JOIN halls h ON h.name = l.hall_name
CROSS JOIN generate_series(1, l.total_rows) AS rw(row_no)
CROSS JOIN generate_series(1, CASE WHEN rw.row_no <= l.short_rows
                                   THEN l.short_seats ELSE l.long_seats END) AS sn(seat_number)
JOIN seat_types st
  ON st.name = CASE WHEN rw.row_no IN ((l.total_rows + 1) / 2, (l.total_rows + 1) / 2 + 1)
                    THEN 'premium' ELSE 'standard' END;

INSERT INTO genres (name) VALUES
    ('Action'), ('Adventure'), ('Animation'), ('Biography'), ('Comedy'),
    ('Crime'), ('Drama'), ('Family'), ('Fantasy'), ('Horror'),
    ('Sci-Fi'), ('Sport');

INSERT INTO movies (title, local_title, description, duration_min, release_year, premiere_date, age_rating, country) VALUES
 ('The Hunger Games: Sunrise on the Reaping', 'Голодные игры: Рассвет Жатвы',
  'Young Haymitch Abernathy from District 12 is forced to compete in the 50th Hunger Games.',
  158, 2026, '2026-11-19', '16+', 'USA'),
 ('The Further Mis-Adventures of Cliff Booth', 'Новые похождения Клиффа Бута',
  'David Fincher directs a Quentin Tarantino script: Brad Pitt returns as Cliff Booth in 1977 Hollywood.',
  140, 2026, '2026-11-25', NULL, 'USA'),
 ('Ebenezer', 'Скрудж',
  'A dark adaptation of Dickens''s A Christmas Carol with Johnny Depp as Scrooge.',
  116, 2026, '2026-11-12', '12+', 'USA / UK'),
 ('Wildwood', 'Ведьмин лес',
  'A stop-motion animated fantasy from LAIKA, based on the novel by Colin Meloy.',
  130, 2026, '2026-12-03', '6+', 'USA / UK'),
 ('Aitmatov', 'Айтматов',
  'The famous writer Chingiz Aitmatov has to choose between freedom abroad and loyalty to his homeland.',
  105, 2026, '2026-10-15', '16+', 'Kyrgyzstan'),
 ('Maserati: The Brothers', 'Мазерати',
  'A biographical drama about the brothers who founded the Maserati car brand, starring Al Pacino and Anthony Hopkins.',
  NULL, 2026, '2026-12-03', '18+', 'Italy / USA'),
 ('Focker In-Law', 'Знакомство с Факерами: Новая глава',
  'Ben Stiller and Robert De Niro return in the fourth film of the comedy series after 16 years.',
  NULL, 2026, '2026-12-03', NULL, 'USA'),
 ('The Cat in the Hat', 'Кот в шляпе',
  'A cat from the Institute of Imagination and Inspiration is sent to entertain a brother and sister with nothing to do.',
  NULL, 2026, '2026-11-05', NULL, 'USA'),
 ('Dvornyashka', 'Дворняшка', NULL, NULL, 2026, NULL, NULL, 'France / Belgium');

INSERT INTO movie_genres (movie_id, genre_id)
SELECT m.movie_id, g.genre_id
FROM (VALUES
        ('The Hunger Games: Sunrise on the Reaping', 'Sci-Fi'), ('The Hunger Games: Sunrise on the Reaping', 'Action'), ('The Hunger Games: Sunrise on the Reaping', 'Adventure'),
        ('The Further Mis-Adventures of Cliff Booth', 'Crime'), ('The Further Mis-Adventures of Cliff Booth', 'Comedy'), ('The Further Mis-Adventures of Cliff Booth', 'Drama'),
        ('Ebenezer', 'Fantasy'), ('Ebenezer', 'Drama'), ('Ebenezer', 'Horror'),
        ('Wildwood', 'Animation'), ('Wildwood', 'Fantasy'), ('Wildwood', 'Adventure'),
        ('Aitmatov', 'Biography'), ('Aitmatov', 'Drama'),
        ('Maserati: The Brothers', 'Biography'), ('Maserati: The Brothers', 'Sport'), ('Maserati: The Brothers', 'Drama'),
        ('Focker In-Law', 'Comedy'),
        ('The Cat in the Hat', 'Animation'), ('The Cat in the Hat', 'Adventure'), ('The Cat in the Hat', 'Comedy'), ('The Cat in the Hat', 'Fantasy'), ('The Cat in the Hat', 'Family'),
        ('Dvornyashka', 'Animation'), ('Dvornyashka', 'Adventure'), ('Dvornyashka', 'Comedy'), ('Dvornyashka', 'Family')
     ) AS v(title, genre)
JOIN movies m ON m.title = v.title
JOIN genres g ON g.name  = v.genre;

INSERT INTO customers (first_name, last_name, email, phone, birth_date) VALUES
 ('Aigerim',  'Sadykova',   'aigerim.sadykova@example.com',  '+996555100101', '2001-03-14'),
 ('Timur',    'Beishenov',  'timur.beishenov@example.com',   '+996555100102', '1999-11-02'),
 ('Nursultan','Isakov',     'nursultan.isakov@example.com',  '+996555100103', '2002-04-10'),
 ('Meerim',   'Bekova',     'meerim.bekova@example.com',     NULL,            '2003-06-12'),
 ('Aibek',    'Sharshenov', 'aibek.sharshenov@example.com',  '+996555100105', '2002-05-12'),
 ('Ainura',   'Toktomamatova','ainura.t@example.com',        '+996555100106', '2001-09-23'),
 ('Bakyt',    'Mamatov',    'bakyt.mamatov@example.com',     '+996555100107', '2003-01-15'),
 ('Gulzat',   'Sultanova',  'gulzat.sultanova@example.com',  NULL,            '2002-07-30'),
 ('Tilek',    'Usubaliev',  'tilek.usubaliev@example.com',   '+996555100109', '2001-11-05'),
 ('Elena',    'Petrova',    'elena.petrova@example.com',     '+996555100110', '1995-02-20'),
 ('Daniyar',  'Kasymov',    'daniyar.kasymov@example.com',   '+996555100111', '1998-08-08'),
 ('Zhyldyz',  'Abdyrova',   'zhyldyz.abdyrova@example.com',  '+996555100112', '2000-12-01');

INSERT INTO promo_codes (code, discount_percent, valid_from, valid_to) VALUES
 ('WELCOME10', 10.00, CURRENT_DATE - 365, CURRENT_DATE + 365),
 ('STUDENT20', 20.00, CURRENT_DATE - 365, CURRENT_DATE + 365),
 ('OLD2020',   50.00, DATE '2020-01-01',  DATE '2020-12-31');

WITH weights(title, w) AS (
    VALUES ('The Hunger Games: Sunrise on the Reaping', 3),
           ('The Further Mis-Adventures of Cliff Booth', 2),
           ('Ebenezer',                      2),
           ('Wildwood',                      2),
           ('Aitmatov',                      2),
           ('Maserati: The Brothers',        1),
           ('Focker In-Law',                 1),
           ('The Cat in the Hat',            1),
           ('Dvornyashka',                   1)
),
pool AS (
    SELECT m.movie_id,
           ROW_NUMBER() OVER (ORDER BY m.movie_id, g.n) - 1 AS rn
    FROM weights w
    JOIN movies m ON m.title = w.title
    CROSS JOIN generate_series(1, w.w) AS g(n)
),
slots AS (
    SELECT * FROM (VALUES
        (0, TIME '11:00', 240),
        (1, TIME '13:30', 240),
        (2, TIME '16:00', 260),
        (3, TIME '18:30', 410),
        (4, TIME '21:00', 410),
        (5, TIME '23:30', 340)
    ) AS s(slot_no, slot_time, price)
)
INSERT INTO showtimes (movie_id, hall_id, start_time, base_price)
SELECT p.movie_id,
       h.hall_id,
       (CURRENT_DATE + d.day_offset) + s.slot_time,
       s.price + CASE h.hall_type WHEN 'IMAX' THEN 100 ELSE 0 END
FROM halls h
CROSS JOIN generate_series(-5, 6) AS d(day_offset)
CROSS JOIN slots s
JOIN pool p ON p.rn = (h.hall_id + d.day_offset + s.slot_no + 100) % (SELECT COUNT(*) FROM pool);

DO $$
DECLARE
    r          RECORD;
    i          INTEGER := 0;
    n_cust     INTEGER;
    v_cust     INTEGER;
    v_seats    INTEGER[];
    v_booking  INTEGER;
    v_promo    VARCHAR;
    v_method   VARCHAR;
    k          INTEGER;
    v_offset   INTEGER;
    v_limit    INTEGER;
BEGIN
    SELECT COUNT(*) INTO n_cust FROM customers;

    FOR r IN SELECT showtime_id, hall_id, start_time FROM showtimes ORDER BY showtime_id LOOP
        i := i + 1;

        FOR k IN 1..2 LOOP
            CONTINUE WHEN k = 1 AND i % 3 <> 0;
            CONTINUE WHEN k = 2 AND i % 6 <> 0;

            IF k = 1 THEN
                v_offset := (i * 3) % 25;
            ELSE
                v_offset := 30 + (i % 20);
            END IF;
            v_limit := 1 + (i + k) % 4;

            SELECT array_agg(seat_id) INTO v_seats
            FROM (SELECT seat_id FROM seats
                  WHERE hall_id = r.hall_id
                  ORDER BY seat_id
                  OFFSET v_offset LIMIT v_limit) x;

            SELECT customer_id INTO v_cust
            FROM customers ORDER BY customer_id
            OFFSET ((i + k) % (n_cust - 2)) LIMIT 1;

            v_promo := CASE WHEN (i + k) % 5 = 0 THEN 'WELCOME10'
                            WHEN (i + k) % 11 = 0 THEN 'STUDENT20'
                            ELSE NULL END;

            v_booking := book_seats(v_cust, r.showtime_id, v_seats, v_promo);

            v_method := CASE (i + k) % 3 WHEN 0 THEN 'card'
                                         WHEN 1 THEN 'cash'
                                         ELSE 'online_wallet' END;

            IF r.start_time > CURRENT_TIMESTAMP AND (i + k) % 7 = 0 THEN
                CONTINUE;
            END IF;

            PERFORM confirm_booking(v_booking, v_method);

            IF (i + k) % 9 = 0 THEN
                PERFORM cancel_booking(v_booking);
            END IF;
        END LOOP;
    END LOOP;
END $$;

UPDATE bookings b
SET created_at = sub.first_show - INTERVAL '2 days'
FROM (SELECT t.booking_id, MIN(s.start_time) AS first_show
      FROM tickets t JOIN showtimes s ON s.showtime_id = t.showtime_id
      GROUP BY t.booking_id) sub
WHERE sub.booking_id = b.booking_id;

UPDATE payments p
SET paid_at = b.created_at + INTERVAL '10 minutes'
FROM bookings b
WHERE b.booking_id = p.booking_id;

TRUNCATE booking_status_log RESTART IDENTITY;

INSERT INTO reviews (movie_id, customer_id, rating, comment)
SELECT m.movie_id,
       c.customer_id,
       6 + ((m.movie_id * 3 + c.customer_id * 5) % 5),
       CASE WHEN (m.movie_id + c.customer_id) % 4 = 0 THEN 'Great film, would watch again!'
            WHEN (m.movie_id + c.customer_id) % 4 = 1 THEN 'Good, but a bit long.'
            ELSE NULL END
FROM movies m
JOIN customers c ON (m.movie_id + c.customer_id) % 3 = 0;

ANALYZE;
