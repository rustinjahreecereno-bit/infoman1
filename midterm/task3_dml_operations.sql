
-- =========================================================
-- INFOMAN1 MIDTERM EXAM
-- TASK 3: DATA MIGRATION & SAFE DML OPERATIONS
-- Database: eventhub_midterm
-- =========================================================

USE eventhub_midterm;


-- =========================================================
-- PART 1: DATA MIGRATION
-- =========================================================

-- 1. MIGRATE ORGANIZERS

INSERT INTO organizers (
    organizer_id,
    organizer_name,
    organizer_email
)
SELECT DISTINCT
    organizer_id,
    organizer_name,
    organizer_email
FROM event_booking_flat;


-- 2. MIGRATE EXISTING VENUES

INSERT INTO venues (
    venue_code,
    venue_name,
    venue_city,
    venue_capacity
)
SELECT DISTINCT
    venue_code,
    venue_name,
    venue_city,
    venue_capacity
FROM event_booking_flat;


-- 3. MIGRATE EVENTS

INSERT INTO events (
    booking_id,
    booking_date,
    event_title,
    organizer_id,
    venue_code
)
SELECT DISTINCT
    booking_id,
    booking_date,
    event_title,
    organizer_id,
    venue_code
FROM event_booking_flat;


-- 4. MIGRATE BOOKINGS

INSERT INTO bookings (
    booking_id,
    session_code,
    ticket_category,
    ticket_price,
    tickets_booked
)
SELECT
    booking_id,
    session_code,
    ticket_category,
    ticket_price,
    tickets_booked
FROM event_booking_flat;


-- 5. INSERT DISTINCT SPEAKERS

INSERT INTO speakers (speaker_name)
VALUES
    ('Dr. Perez'),
    ('Engr. Cruz'),
    ('Prof. Santos'),
    ('Ms. Lim'),
    ('Dr. Reyes'),
    ('Dr. Aquino'),
    ('Engr. Tan');


-- 6. MIGRATE SPEAKER ASSIGNMENTS
-- Each speaker is stored as an individual assignment.

INSERT INTO session_speakers (
    booking_id,
    session_code,
    speaker_id
)
SELECT
    speaker_assignments.booking_id,
    speaker_assignments.session_code,
    speakers.speaker_id
FROM (
    SELECT 101 AS booking_id, 'SESS-A1' AS session_code,
           'Dr. Perez' AS speaker_name

    UNION ALL
    SELECT 101, 'SESS-A1', 'Engr. Cruz'

    UNION ALL
    SELECT 101, 'SESS-A2', 'Engr. Cruz'

    UNION ALL
    SELECT 102, 'SESS-B1', 'Prof. Santos'

    UNION ALL
    SELECT 103, 'SESS-A1', 'Dr. Perez'

    UNION ALL
    SELECT 103, 'SESS-A1', 'Ms. Lim'

    UNION ALL
    SELECT 104, 'SESS-C1', 'Prof. Santos'

    UNION ALL
    SELECT 104, 'SESS-C1', 'Dr. Reyes'

    UNION ALL
    SELECT 105, 'SESS-D1', 'Dr. Aquino'

    UNION ALL
    SELECT 106, 'SESS-D2', 'Dr. Aquino'

    UNION ALL
    SELECT 106, 'SESS-D2', 'Engr. Tan'
) AS speaker_assignments
INNER JOIN speakers
    ON speaker_assignments.speaker_name =
       speakers.speaker_name;


-- 7. ADD THE NEW CAMPUS VENUE

INSERT INTO venues (
    venue_code,
    venue_name,
    venue_city,
    venue_capacity
)
VALUES (
    'V-CAMPUS',
    'University Amphitheater',
    'Quezon City',
    500
);


-- =========================================================
-- PART 2: MIGRATION VERIFICATION
-- =========================================================

SELECT * FROM organizers
ORDER BY organizer_id;

SELECT * FROM venues
ORDER BY venue_code;

SELECT * FROM events
ORDER BY booking_id;

SELECT * FROM bookings
ORDER BY booking_id, session_code;

SELECT * FROM speakers
ORDER BY speaker_id;


-- Verify speaker assignments with actual speaker names.

SELECT
    ss.booking_id,
    ss.session_code,
    s.speaker_name
FROM session_speakers AS ss
INNER JOIN speakers AS s
    ON ss.speaker_id = s.speaker_id
ORDER BY
    ss.booking_id,
    ss.session_code,
    s.speaker_name;


-- =========================================================
-- PART 3: SAFE UPDATE - 10% TICKET PRICE INCREASE
-- =========================================================

-- STEP 1: PREVIEW TARGET ROWS
-- Only tickets originally priced above 400.00.

SELECT
    booking_id,
    session_code,
    ticket_category,
    ticket_price AS current_price,
    ROUND(ticket_price * 1.10, 2) AS proposed_price
FROM bookings
WHERE ticket_price > 400.00
ORDER BY booking_id, session_code;


-- STEP 2: CONFIRM TARGET COUNT

SELECT COUNT(*) AS affected_rows
FROM bookings
WHERE ticket_price > 400.00;


-- STEP 3: EXECUTE TARGETED UPDATE

UPDATE bookings
SET ticket_price = ROUND(ticket_price * 1.10, 2)
WHERE ticket_price > 400.00;


-- STEP 4: VERIFY UPDATED PRICES

SELECT
    booking_id,
    session_code,
    ticket_category,
    ticket_price
FROM bookings
WHERE ticket_price > 400.00
ORDER BY booking_id, session_code;


-- =========================================================
-- PART 4: SAFE DELETE - TEMPORARY VENUE V-TEMP
-- =========================================================

-- Insert temporary venue for the deletion demonstration.

INSERT INTO venues (
    venue_code,
    venue_name,
    venue_city,
    venue_capacity
)
VALUES (
    'V-TEMP',
    'Temporary Test Venue',
    'Manila',
    100
);


-- STEP 1: PREVIEW THE TARGET ROW

SELECT *
FROM venues
WHERE venue_code = 'V-TEMP';


-- STEP 2: CONFIRM TARGET COUNT

SELECT COUNT(*) AS target_count
FROM venues
WHERE venue_code = 'V-TEMP';


-- STEP 3: EXECUTE DELETE USING PRIMARY KEY

DELETE FROM venues
WHERE venue_code = 'V-TEMP';


-- STEP 4: VERIFY DELETION

SELECT *
FROM venues
WHERE venue_code = 'V-TEMP';


-- =========================================================
-- PART 5: CHECK CONSTRAINT PROTECTION
-- =========================================================

-- This INSERT is intentionally invalid.
-- Expected result: CHECK constraint violation.
-- Constraint: chk_ticket_price (ticket_price >= 0.00).

INSERT INTO bookings (
    booking_id,
    session_code,
    ticket_category,
    ticket_price,
    tickets_booked
)
VALUES (
    101,
    'SESS-NEG',
    'Test',
    -100.00,
    1
);


-- Verify that the invalid record was not inserted.

SELECT *
FROM bookings
WHERE booking_id = 101
AND session_code = 'SESS-NEG';


-- =========================================================
-- END OF TASK 3
-- =========================================================
