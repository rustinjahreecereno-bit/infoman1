
-- =========================================================
-- INFOMAN1 MIDTERM EXAM
-- TASK 5: MULTI-TABLE JOINS & OUTER JOIN DIAGNOSTICS
-- Database: eventhub_midterm
-- =========================================================

USE eventhub_midterm;


-- =========================================================
-- QUERY 1: MULTI-TABLE INNER JOIN
-- Reconstruct the complete event booking report.
-- Total Price = Tickets Booked * Ticket Price
-- =========================================================

SELECT
    e.event_title,
    o.organizer_name,
    v.venue_name,
    b.ticket_category,
    b.tickets_booked,
    ROUND(b.tickets_booked * b.ticket_price, 2) AS total_price
FROM events AS e
INNER JOIN organizers AS o
    ON e.organizer_id = o.organizer_id
INNER JOIN venues AS v
    ON e.venue_code = v.venue_code
INNER JOIN bookings AS b
    ON e.booking_id = b.booking_id
ORDER BY e.booking_id, b.session_code;


-- =========================================================
-- QUERY 2: FIND UNBOOKED VENUES
-- Preserve all venues, then filter missing event records.
-- =========================================================

SELECT
    v.venue_code,
    v.venue_name,
    e.booking_id,
    e.event_title
FROM venues AS v
LEFT JOIN events AS e
    ON v.venue_code = e.venue_code
WHERE e.booking_id IS NULL
ORDER BY v.venue_code;


-- =========================================================
-- QUERY 3A: SILENT INNER JOIN TRAP
-- FLAWED VERSION: VIP filter in WHERE.
-- This removes venues without VIP bookings.
-- =========================================================

SELECT
    v.venue_code,
    v.venue_name,
    e.booking_id,
    e.event_title,
    b.session_code,
    b.ticket_category,
    b.ticket_price
FROM venues AS v
LEFT JOIN events AS e
    ON v.venue_code = e.venue_code
LEFT JOIN bookings AS b
    ON e.booking_id = b.booking_id
WHERE b.ticket_category = 'VIP'
ORDER BY v.venue_code, e.booking_id;


-- =========================================================
-- QUERY 3B: CORRECT VERSION
-- VIP filter placed in the ON clause.
-- All venues remain in the result.
-- =========================================================

SELECT
    v.venue_code,
    v.venue_name,
    e.booking_id,
    e.event_title,
    b.session_code,
    b.ticket_category,
    b.ticket_price
FROM venues AS v
LEFT JOIN events AS e
    ON v.venue_code = e.venue_code
LEFT JOIN bookings AS b
    ON e.booking_id = b.booking_id
    AND b.ticket_category = 'VIP'
ORDER BY v.venue_code, e.booking_id;


-- =========================================================
-- END OF TASK 5
-- =========================================================
