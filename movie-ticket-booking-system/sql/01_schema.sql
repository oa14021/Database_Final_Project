DROP VIEW  IF EXISTS v_showtime_availability CASCADE;
DROP VIEW  IF EXISTS v_ticket_sales          CASCADE;
DROP VIEW  IF EXISTS v_booking_totals        CASCADE;
DROP TABLE IF EXISTS booking_status_log CASCADE;
DROP TABLE IF EXISTS reviews            CASCADE;
DROP TABLE IF EXISTS payments           CASCADE;
DROP TABLE IF EXISTS tickets            CASCADE;
DROP TABLE IF EXISTS bookings           CASCADE;
DROP TABLE IF EXISTS promo_codes        CASCADE;
DROP TABLE IF EXISTS showtimes          CASCADE;
DROP TABLE IF EXISTS movie_genres       CASCADE;
DROP TABLE IF EXISTS genres             CASCADE;
DROP TABLE IF EXISTS movies             CASCADE;
DROP TABLE IF EXISTS customers          CASCADE;
DROP TABLE IF EXISTS seats              CASCADE;
DROP TABLE IF EXISTS seat_types         CASCADE;
DROP TABLE IF EXISTS halls              CASCADE;
DROP TABLE IF EXISTS cinemas            CASCADE;

CREATE TABLE cinemas (
    cinema_id  INTEGER GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
    name       VARCHAR(100) NOT NULL UNIQUE,
    city       VARCHAR(100) NOT NULL,
    address    VARCHAR(200) NOT NULL
);

CREATE TABLE halls (
    hall_id    INTEGER GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
    cinema_id  INTEGER NOT NULL
               REFERENCES cinemas (cinema_id) ON DELETE CASCADE ON UPDATE CASCADE,
    name       VARCHAR(50) NOT NULL,
    hall_type  VARCHAR(20) NOT NULL DEFAULT 'standard'
               CHECK (hall_type IN ('standard', 'large', 'IMAX')),
    CONSTRAINT uq_hall_name_per_cinema UNIQUE (cinema_id, name)
);

CREATE TABLE seat_types (
    seat_type_id     INTEGER GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
    name             VARCHAR(20)  NOT NULL UNIQUE,
    price_multiplier NUMERIC(4,2) NOT NULL CHECK (price_multiplier > 0)
);

CREATE TABLE seats (
    seat_id      INTEGER GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
    hall_id      INTEGER  NOT NULL
                 REFERENCES halls (hall_id) ON DELETE CASCADE ON UPDATE CASCADE,
    row_label    CHAR(1)  NOT NULL,
    seat_number  SMALLINT NOT NULL CHECK (seat_number > 0),
    seat_type_id INTEGER  NOT NULL
                 REFERENCES seat_types (seat_type_id) ON DELETE RESTRICT,
    CONSTRAINT uq_seat_position UNIQUE (hall_id, row_label, seat_number)
);

CREATE TABLE movies (
    movie_id        INTEGER GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
    title           VARCHAR(200) NOT NULL,
    local_title     VARCHAR(200),
    description     TEXT,
    duration_min    INTEGER CHECK (duration_min > 0),
    release_year    SMALLINT NOT NULL CHECK (release_year BETWEEN 1900 AND 2100),
    premiere_date   DATE,
    age_rating      VARCHAR(5)
                    CHECK (age_rating IN ('0+', '6+', '12+', '16+', '18+')),
    country         VARCHAR(60),
    CONSTRAINT uq_movie_title_year UNIQUE (title, release_year)
);

CREATE TABLE genres (
    genre_id  INTEGER GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
    name      VARCHAR(50) NOT NULL UNIQUE
);

CREATE TABLE movie_genres (
    movie_id  INTEGER NOT NULL REFERENCES movies (movie_id) ON DELETE CASCADE,
    genre_id  INTEGER NOT NULL REFERENCES genres (genre_id) ON DELETE CASCADE,
    PRIMARY KEY (movie_id, genre_id)
);

CREATE TABLE customers (
    customer_id    INTEGER GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
    first_name     VARCHAR(50)  NOT NULL,
    last_name      VARCHAR(50)  NOT NULL,
    email          VARCHAR(100) NOT NULL UNIQUE
                   CHECK (email ~* '^[A-Z0-9._%+-]+@[A-Z0-9.-]+\.[A-Z]{2,}$'),
    phone          VARCHAR(20),
    birth_date     DATE,
    registered_at  TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP
);

CREATE TABLE showtimes (
    showtime_id  INTEGER GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
    movie_id     INTEGER NOT NULL REFERENCES movies (movie_id) ON DELETE RESTRICT,
    hall_id      INTEGER NOT NULL REFERENCES halls (hall_id)   ON DELETE RESTRICT,
    start_time   TIMESTAMP     NOT NULL,
    base_price   NUMERIC(8,2)  NOT NULL CHECK (base_price >= 0),
    CONSTRAINT uq_hall_start UNIQUE (hall_id, start_time)
);

CREATE TABLE promo_codes (
    promo_id          INTEGER GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
    code              VARCHAR(30)  NOT NULL UNIQUE,
    discount_percent  NUMERIC(5,2) NOT NULL
                      CHECK (discount_percent > 0 AND discount_percent <= 100),
    valid_from        DATE NOT NULL,
    valid_to          DATE NOT NULL,
    CONSTRAINT ck_promo_dates CHECK (valid_to >= valid_from)
);

CREATE TABLE bookings (
    booking_id   INTEGER GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
    customer_id  INTEGER NOT NULL REFERENCES customers (customer_id) ON DELETE RESTRICT,
    promo_id     INTEGER REFERENCES promo_codes (promo_id) ON DELETE SET NULL,
    status       VARCHAR(20) NOT NULL DEFAULT 'pending'
                 CHECK (status IN ('pending', 'confirmed', 'cancelled')),
    created_at   TIMESTAMP   NOT NULL DEFAULT CURRENT_TIMESTAMP
);

CREATE TABLE tickets (
    ticket_id    INTEGER GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
    booking_id   INTEGER NOT NULL REFERENCES bookings (booking_id)   ON DELETE CASCADE,
    showtime_id  INTEGER NOT NULL REFERENCES showtimes (showtime_id) ON DELETE RESTRICT,
    seat_id      INTEGER NOT NULL REFERENCES seats (seat_id)         ON DELETE RESTRICT,
    price        NUMERIC(8,2) NOT NULL CHECK (price >= 0),
    status       VARCHAR(20)  NOT NULL DEFAULT 'active'
                 CHECK (status IN ('active', 'cancelled'))
);

CREATE UNIQUE INDEX uq_active_ticket_seat
    ON tickets (showtime_id, seat_id)
    WHERE status = 'active';

CREATE TABLE payments (
    payment_id  INTEGER GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
    booking_id  INTEGER NOT NULL REFERENCES bookings (booking_id) ON DELETE RESTRICT,
    amount      NUMERIC(10,2) NOT NULL CHECK (amount > 0),
    method      VARCHAR(20)   NOT NULL CHECK (method IN ('card', 'cash', 'online_wallet')),
    status      VARCHAR(20)   NOT NULL DEFAULT 'paid'
                CHECK (status IN ('paid', 'refunded', 'failed')),
    paid_at     TIMESTAMP     NOT NULL DEFAULT CURRENT_TIMESTAMP
);

CREATE TABLE reviews (
    movie_id     INTEGER  NOT NULL REFERENCES movies (movie_id)       ON DELETE CASCADE,
    customer_id  INTEGER  NOT NULL REFERENCES customers (customer_id) ON DELETE CASCADE,
    rating       SMALLINT NOT NULL CHECK (rating BETWEEN 1 AND 10),
    comment      TEXT,
    created_at   TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP,
    PRIMARY KEY (movie_id, customer_id)
);

CREATE TABLE booking_status_log (
    log_id      INTEGER GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
    booking_id  INTEGER     NOT NULL,
    old_status  VARCHAR(20) NOT NULL,
    new_status  VARCHAR(20) NOT NULL,
    changed_at  TIMESTAMP   NOT NULL DEFAULT CURRENT_TIMESTAMP
);

CREATE OR REPLACE FUNCTION trg_check_ticket_seat_hall()
RETURNS trigger AS $$
DECLARE
    v_show_hall INTEGER;
    v_seat_hall INTEGER;
BEGIN
    SELECT hall_id INTO v_show_hall FROM showtimes WHERE showtime_id = NEW.showtime_id;
    SELECT hall_id INTO v_seat_hall FROM seats     WHERE seat_id     = NEW.seat_id;
    IF v_show_hall IS DISTINCT FROM v_seat_hall THEN
        RAISE EXCEPTION 'Seat % does not belong to the hall of showtime %',
            NEW.seat_id, NEW.showtime_id;
    END IF;
    RETURN NEW;
END;
$$ LANGUAGE plpgsql;

CREATE TRIGGER check_ticket_seat_hall
    BEFORE INSERT OR UPDATE OF showtime_id, seat_id ON tickets
    FOR EACH ROW EXECUTE FUNCTION trg_check_ticket_seat_hall();

CREATE OR REPLACE FUNCTION trg_log_booking_status()
RETURNS trigger AS $$
BEGIN
    INSERT INTO booking_status_log (booking_id, old_status, new_status)
    VALUES (OLD.booking_id, OLD.status, NEW.status);
    RETURN NEW;
END;
$$ LANGUAGE plpgsql;

CREATE TRIGGER log_booking_status
    AFTER UPDATE OF status ON bookings
    FOR EACH ROW
    WHEN (OLD.status IS DISTINCT FROM NEW.status)
    EXECUTE FUNCTION trg_log_booking_status();

CREATE VIEW v_booking_totals AS
SELECT  b.booking_id,
        b.customer_id,
        b.status,
        b.created_at,
        COUNT(t.ticket_id) FILTER (WHERE t.status = 'active')              AS tickets_count,
        COALESCE(SUM(t.price) FILTER (WHERE t.status = 'active'), 0)       AS subtotal,
        COALESCE(p.discount_percent, 0)                                    AS discount_percent,
        ROUND(COALESCE(SUM(t.price) FILTER (WHERE t.status = 'active'), 0)
              * (1 - COALESCE(p.discount_percent, 0) / 100), 2)            AS total
FROM bookings b
LEFT JOIN tickets t     ON t.booking_id = b.booking_id
LEFT JOIN promo_codes p ON p.promo_id   = b.promo_id
GROUP BY b.booking_id, b.customer_id, b.status, b.created_at, p.discount_percent;

CREATE VIEW v_ticket_sales AS
SELECT  t.ticket_id,
        t.booking_id,
        b.customer_id,
        s.showtime_id,
        m.movie_id,
        m.title,
        c.cinema_id,
        c.name  AS cinema_name,
        c.city,
        h.hall_id,
        h.name  AS hall_name,
        h.hall_type,
        s.start_time,
        t.seat_id,
        t.price
FROM tickets   t
JOIN bookings  b ON b.booking_id  = t.booking_id
JOIN showtimes s ON s.showtime_id = t.showtime_id
JOIN movies    m ON m.movie_id    = s.movie_id
JOIN halls     h ON h.hall_id     = s.hall_id
JOIN cinemas   c ON c.cinema_id   = h.cinema_id
WHERE t.status = 'active'
  AND b.status = 'confirmed';

CREATE VIEW v_showtime_availability AS
SELECT  s.showtime_id,
        m.title,
        c.name AS cinema_name,
        h.name AS hall_name,
        s.start_time,
        cap.total_seats,
        COALESCE(sold.cnt, 0)                    AS seats_taken,
        cap.total_seats - COALESCE(sold.cnt, 0)  AS seats_available
FROM showtimes s
JOIN movies  m ON m.movie_id  = s.movie_id
JOIN halls   h ON h.hall_id   = s.hall_id
JOIN cinemas c ON c.cinema_id = h.cinema_id
JOIN (SELECT hall_id, COUNT(*) AS total_seats
      FROM seats GROUP BY hall_id) cap  ON cap.hall_id = h.hall_id
LEFT JOIN (SELECT showtime_id, COUNT(*) AS cnt
           FROM tickets WHERE status = 'active'
           GROUP BY showtime_id) sold   ON sold.showtime_id = s.showtime_id;

CREATE OR REPLACE FUNCTION book_seats(
    p_customer_id INTEGER,
    p_showtime_id INTEGER,
    p_seat_ids    INTEGER[],
    p_promo_code  VARCHAR DEFAULT NULL
) RETURNS INTEGER AS $$
DECLARE
    v_base       NUMERIC(8,2);
    v_promo_id   INTEGER;
    v_booking_id INTEGER;
    v_wanted     INTEGER;
    v_created    INTEGER;
BEGIN
    SELECT base_price INTO v_base FROM showtimes WHERE showtime_id = p_showtime_id;
    IF NOT FOUND THEN
        RAISE EXCEPTION 'Showtime % not found', p_showtime_id;
    END IF;

    IF p_seat_ids IS NULL OR cardinality(p_seat_ids) = 0 THEN
        RAISE EXCEPTION 'No seats selected';
    END IF;

    IF p_promo_code IS NOT NULL THEN
        SELECT promo_id INTO v_promo_id
        FROM promo_codes
        WHERE code = p_promo_code
          AND CURRENT_DATE BETWEEN valid_from AND valid_to;
        IF NOT FOUND THEN
            RAISE EXCEPTION 'Promo code % is invalid or expired', p_promo_code;
        END IF;
    END IF;

    INSERT INTO bookings (customer_id, promo_id, status)
    VALUES (p_customer_id, v_promo_id, 'pending')
    RETURNING booking_id INTO v_booking_id;

    INSERT INTO tickets (booking_id, showtime_id, seat_id, price)
    SELECT v_booking_id, p_showtime_id, s.seat_id, ROUND(v_base * st.price_multiplier, 2)
    FROM seats s
    JOIN seat_types st ON st.seat_type_id = s.seat_type_id
    WHERE s.seat_id = ANY (p_seat_ids);

    SELECT COUNT(DISTINCT x) INTO v_wanted FROM unnest(p_seat_ids) AS x;
    SELECT COUNT(*) INTO v_created FROM tickets WHERE booking_id = v_booking_id;
    IF v_created <> v_wanted THEN
        RAISE EXCEPTION 'Some of the requested seats do not exist (% of % found)',
            v_created, v_wanted;
    END IF;

    RETURN v_booking_id;

EXCEPTION
    WHEN unique_violation THEN
        RAISE EXCEPTION 'One or more of the seats are already booked for showtime %',
            p_showtime_id USING ERRCODE = 'unique_violation';
END;
$$ LANGUAGE plpgsql;

CREATE OR REPLACE FUNCTION confirm_booking(
    p_booking_id INTEGER,
    p_method     VARCHAR
) RETURNS NUMERIC AS $$
DECLARE
    v_status VARCHAR(20);
    v_total  NUMERIC(10,2);
BEGIN
    SELECT status INTO v_status FROM bookings WHERE booking_id = p_booking_id FOR UPDATE;
    IF NOT FOUND THEN
        RAISE EXCEPTION 'Booking % not found', p_booking_id;
    END IF;
    IF v_status <> 'pending' THEN
        RAISE EXCEPTION 'Booking % is not pending (current status: %)', p_booking_id, v_status;
    END IF;

    SELECT total INTO v_total FROM v_booking_totals WHERE booking_id = p_booking_id;

    INSERT INTO payments (booking_id, amount, method, status)
    VALUES (p_booking_id, v_total, p_method, 'paid');

    UPDATE bookings SET status = 'confirmed' WHERE booking_id = p_booking_id;

    RETURN v_total;
END;
$$ LANGUAGE plpgsql;

CREATE OR REPLACE FUNCTION cancel_booking(p_booking_id INTEGER)
RETURNS void AS $$
DECLARE
    v_status VARCHAR(20);
BEGIN
    SELECT status INTO v_status FROM bookings WHERE booking_id = p_booking_id FOR UPDATE;
    IF NOT FOUND THEN
        RAISE EXCEPTION 'Booking % not found', p_booking_id;
    END IF;
    IF v_status = 'cancelled' THEN
        RAISE EXCEPTION 'Booking % is already cancelled', p_booking_id;
    END IF;

    UPDATE tickets  SET status = 'cancelled' WHERE booking_id = p_booking_id AND status = 'active';
    UPDATE payments SET status = 'refunded'  WHERE booking_id = p_booking_id AND status = 'paid';
    UPDATE bookings SET status = 'cancelled' WHERE booking_id = p_booking_id;
END;
$$ LANGUAGE plpgsql;
