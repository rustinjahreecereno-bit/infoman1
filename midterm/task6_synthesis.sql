
-- =========================================================
-- INFOMAN1 MIDTERM EXAM
-- TASK 6: SCHEMA EVOLUTION & CROSS-WEEK SYNTHESIS
-- Database: eventhub_midterm
-- =========================================================

USE eventhub_midterm;


-- =========================================================
-- PART 1: SCHEMA EVOLUTION
-- Add venue operational status and CHECK constraint.
-- Existing venues receive the default status ACTIVE.
-- =========================================================

ALTER TABLE venues
ADD COLUMN venue_status VARCHAR(20)
    NOT NULL DEFAULT 'ACTIVE',
ADD CONSTRAINT chk_venue_status
    CHECK (
        venue_status IN ('ACTIVE', 'RENOVATION', 'INACTIVE')
    );


-- Verify the updated table structure.

SHOW CREATE TABLE venues;

SELECT
    venue_code,
    venue_name,
    venue_status
FROM venues
ORDER BY venue_code;


-- =========================================================
-- PART 2: SAFE UPDATE
-- Change V-PARK to RENOVATION using its primary key.
-- =========================================================

-- Preview the target venue.

SELECT *
FROM venues
WHERE venue_code = 'V-PARK';


-- Execute the targeted UPDATE.

UPDATE venues
SET venue_status = 'RENOVATION'
WHERE venue_code = 'V-PARK';


-- Verify the status modification.

SELECT
    venue_code,
    venue_name,
    venue_status
FROM venues
WHERE venue_code = 'V-PARK';


-- =========================================================
-- PART 3: CONSTRAINT TEST
-- Intentionally invalid status: CLOSED.
-- Expected result: CHECK constraint violation.
-- =========================================================

UPDATE venues
SET venue_status = 'CLOSED'
WHERE venue_code = 'V-BAY';


-- Verify that V-BAY retains a valid status.

SELECT
    venue_code,
    venue_name,
    venue_status
FROM venues
WHERE venue_code = 'V-BAY';


-- =========================================================
-- PART 4: INTEGRATED ANALYTICAL REPORT
--
-- Joins: Venues, Events, Bookings
-- Filter: ACTIVE venues only
-- Group: Venue name and city
-- Aggregates:
--   Distinct event bookings
--   Total attendees
--   Average ticket price
--   Total revenue
-- HAVING: Average ticket price > 300.00
-- ORDER BY: Total revenue descending
-- =========================================================

SELECT
    v.venue_name,
    v.venue_city,
    COUNT(DISTINCT e.booking_id) AS total_bookings,
    SUM(b.tickets_booked) AS total_attendees,
    ROUND(AVG(b.ticket_price), 2) AS average_ticket_price,
    ROUND(
        SUM(b.tickets_booked * b.ticket_price),
        2
    ) AS total_revenue
FROM venues AS v
INNER JOIN events AS e
    ON v.venue_code = e.venue_code
INNER JOIN bookings AS b
    ON e.booking_id = b.booking_id
WHERE v.venue_status = 'ACTIVE'
GROUP BY
    v.venue_code,
    v.venue_name,
    v.venue_city
HAVING AVG(b.ticket_price) > 300.00
ORDER BY total_revenue DESC;


-- =========================================================
-- END OF TASK 6
-- =========================================================
