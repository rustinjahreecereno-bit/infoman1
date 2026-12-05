
-- =========================================================
-- INFOMAN1 MIDTERM EXAM
-- TASK 4: FILTERING, FUNCTIONS & AGGREGATE ANALYTICS
-- Database: eventhub_midterm
-- =========================================================

USE eventhub_midterm;


-- =========================================================
-- QUERY 1: COMPOUND LOGICAL FILTERING WITH PRECEDENCE
-- Booking date: April 10 to April 20, 2025
-- AND either VIP category OR ticket price above 500.
-- =========================================================

SELECT
    e.booking_id,
    b.session_code,
    e.booking_date,
    e.event_title,
    b.ticket_category,
    b.ticket_price
FROM events AS e
INNER JOIN bookings AS b
    ON e.booking_id = b.booking_id
WHERE
    e.booking_date BETWEEN '2025-04-10' AND '2025-04-20'
    AND (
        b.ticket_category = 'VIP'
        OR b.ticket_price > 500.00
    )
ORDER BY e.booking_date, e.booking_id, b.session_code;


-- =========================================================
-- QUERY 2: SCALAR STRING & DATE FUNCTIONS
-- CONCAT() formats organizer contact information.
-- DATEDIFF() calculates days until May 1, 2025.
-- =========================================================

SELECT
    e.booking_id,
    b.session_code,
    e.event_title,
    o.organizer_name,
    CONCAT(
        o.organizer_name,
        ' <',
        o.organizer_email,
        '>'
    ) AS contact_card,
    e.booking_date,
    DATEDIFF('2025-05-01', e.booking_date) AS days_elapsed
FROM events AS e
INNER JOIN organizers AS o
    ON e.organizer_id = o.organizer_id
INNER JOIN bookings AS b
    ON e.booking_id = b.booking_id
ORDER BY e.booking_id, b.session_code;


-- =========================================================
-- QUERY 3: PATTERN MATCHING WITH LIKE WILDCARDS
-- City names ending in 'City' OR starting with 'M'.
-- =========================================================

SELECT
    venue_code,
    venue_name,
    venue_city,
    venue_capacity
FROM venues
WHERE
    venue_city LIKE '%City'
    OR venue_city LIKE 'M%'
ORDER BY venue_code;


-- =========================================================
-- QUERY 4: GROUP BY AND HAVING
-- Calculate ticket totals and gross revenue by category.
-- Only categories with at least 5 tickets are displayed.
-- =========================================================

SELECT
    ticket_category,
    SUM(tickets_booked) AS total_tickets_booked,
    SUM(tickets_booked * ticket_price) AS gross_revenue
FROM bookings
GROUP BY ticket_category
HAVING SUM(tickets_booked) >= 5
ORDER BY gross_revenue DESC;


-- =========================================================
-- END OF TASK 4
-- =========================================================
