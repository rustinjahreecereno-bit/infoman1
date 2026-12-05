# INFOMAN1 — Midterm Practical Assessment: Answer Document

**Name:** _________________________________________________  
**Student ID:** ____________________________________________  
**Repository URL:** ________________________________________  
**Date Submitted:** ________________________________________

---

## Task 1: Normalization Audit & 3NF Decomposition

### Approach

I inspected the original `event_booking_flat` table using SELECT queries and SHOW CREATE TABLE to examine its records, attributes, and composite primary key. I identified the update, insertion, and deletion anomalies using actual seed data. I then examined the functional dependencies and designed a decomposition from 1NF to 3NF, including separate organizer, venue, event, booking, and speaker tables with a junction table for the many-to-many speaker relationship.

### 1. Data Anomalies in `event_booking_flat`

- **Update Anomaly:**

  Venue information is repeated across multiple booking records. For example, `V-METRO` (Metro Tech Auditorium) appears in three rows with the same city, Quezon City, and capacity, 300. If its capacity changes, all three records must be updated. Missing one record could result in inconsistent venue information.

- **Insertion Anomaly:**

  The original table cannot independently store a new venue without associated booking and session information. For example, `V-CAMPUS` (University Amphitheater, Quezon City, capacity 500) has no existing booking. A SELECT demonstration showed the proposed venue information with NULL booking details, while searching for `V-CAMPUS` in the original table returned an Empty set. The table structure requires booking and session data to accompany venue information because the booking and session fields are NOT NULL.

- **Deletion Anomaly:**

  The record for booking `103`, session `SESS-A1`, contains the event `AI & Cloud Infrastructure`. This event appears in exactly one row. Deleting that booking-session record would also remove the only stored information about this event and its association with `V-METRO`.

### 2. Functional Dependencies

The following functional dependencies were identified:

- `booking_id → booking_date, organizer_id, event_title, venue_code`
- `organizer_id → organizer_name, organizer_email`
- `venue_code → venue_name, venue_city, venue_capacity`
- `(booking_id, session_code) → ticket_category, ticket_price, tickets_booked, speaker_list`

The original composite primary key is `(booking_id, session_code)`. The `session_code` alone cannot be used as a primary key because `SESS-A1` appears under both booking IDs `101` and `103`.

The `speaker_list` column contains multiple comma-separated speaker names, which violates atomicity. In the normalized schema, each speaker receives an individual record identified by `speaker_id`.

### 3. Normalization Progression

- **First Normal Form (1NF)** (include how speakers become atomic rows):

  I removed the multi-valued `speaker_list` field by separating each speaker name into an individual atomic value. The original data contains seven distinct speakers and eleven speaker-to-session assignments. I modeled speakers as individual records in a `speakers` table and their assignments in a `session_speakers` junction table. Each assignment is identified by the combination of `booking_id`, `session_code`, and `speaker_id`.

- **Second Normal Form (2NF):**

  I removed partial dependencies by separating booking-level information from session ticket information. Attributes such as `booking_date`, `event_title`, `organizer_id`, and `venue_code` depend only on `booking_id`, which is part of the original composite key. These attributes were moved into the `events` table. Ticket category, ticket price, and tickets booked depend on the complete `(booking_id, session_code)` key and remain in the `bookings` table.

- **Third Normal Form (3NF):**

  I removed transitive dependencies by separating organizer and venue information into their own tables. Organizer details depend on `organizer_id`, while venue details depend on `venue_code`. The `events` table references these entities through foreign keys instead of repeatedly storing their descriptive information. The speakers and session-speaker junction tables are also retained to preserve the many-to-many relationship.

### 4. Final Relational Schema Notation

```text
Organizers(<u>organizer_id</u>, organizer_name, organizer_email)

Venues(<u>venue_code</u>, venue_name, venue_city, venue_capacity)

Events(<u>booking_id</u>, booking_date, event_title,
       organizer_id [FK], venue_code [FK])

Bookings(<u>booking_id</u> [PK, FK → Events.booking_id],
         <u>session_code</u>,
         ticket_category, ticket_price, tickets_booked)

Speakers(<u>speaker_id</u>, speaker_name)

Session_Speakers(<u>booking_id</u> [PK, FK],
                 <u>session_code</u> [PK, FK],
                 <u>speaker_id</u> [PK, FK])
```

**Key relationships:**

- `Bookings.booking_id` references `Events.booking_id`.
- `Session_Speakers.(booking_id, session_code)` references the composite primary key of `Bookings`.
- `Session_Speakers.speaker_id` references `Speakers.speaker_id`.
- The composite primary key of `Bookings` is `(booking_id, session_code)`.
- The composite primary key of `Session_Speakers` is `(booking_id, session_code, speaker_id)`.

### Evidence

The actual MySQL results were recorded in `midterm_output.txt`:

- **Update anomaly:** The query grouped by venue showed `V-METRO` appearing in three rows.
- **Insertion anomaly:** The hypothetical `V-CAMPUS` SELECT showed NULL booking details, and searching for `V-CAMPUS` in the original table returned `Empty set`.
- **Deletion anomaly:** The query for booking `103`, session `SESS-A1`, showed `AI & Cloud Infrastructure` appearing in exactly one row.
- **Original table structure:** `SHOW CREATE TABLE event_booking_flat` confirmed the composite primary key `(booking_id, session_code)`.
- **Speaker inspection:** The `speaker_list` query showed comma-separated speaker names and repeated speakers.
- **Functional dependency checks:** Organizer IDs, venue codes, and booking IDs each mapped consistently to their corresponding descriptive attributes.
- **Session code verification:** `SESS-A1` occurred twice, confirming that `session_code` alone is not unique.

### Reflection

The many-to-many relationship between sessions and speakers requires a junction table because one session can have several speakers, and one speaker can participate in several sessions. Adding multiple speaker columns would create a fixed limit on the number of speakers and would introduce unnecessary repeated columns. Storing several speaker names in one field would also violate First Normal Form. A junction table solves this problem by storing each speaker assignment in a separate row using foreign keys to the booking-session and speaker records. This maintains atomic values, avoids repeating speaker details, and preserves referential integrity.

## Task 2: DDL Implementation with Constraints

### Approach

I implemented the normalized 3NF design in MySQL by creating six related tables: `organizers`, `venues`, `events`, `bookings`, `speakers`, and `session_speakers`. I used INT for identifiers, VARCHAR for descriptive text, DATE for booking dates, DECIMAL(8,2) for ticket prices, and TIMESTAMP for booking timestamps. I added primary and foreign keys to maintain relationships, NOT NULL constraints for essential fields, UNIQUE constraints for organizer emails and speaker names, a DEFAULT CURRENT_TIMESTAMP value for booking timestamps, and CHECK constraints for positive venue capacity and nonnegative ticket prices.

### Code / Query Used

The complete DDL implementation is saved in `task2_schema_ddl.sql`.

The following statements represent the main table definitions and constraints:

```sql
CREATE TABLE organizers (
    organizer_id INT NOT NULL PRIMARY KEY,
    organizer_name VARCHAR(100) NOT NULL,
    organizer_email VARCHAR(100) NOT NULL UNIQUE
);

CREATE TABLE venues (
    venue_code VARCHAR(20) NOT NULL PRIMARY KEY,
    venue_name VARCHAR(100) NOT NULL,
    venue_city VARCHAR(50) NOT NULL,
    venue_capacity INT NOT NULL,
    CONSTRAINT chk_venue_capacity
        CHECK (venue_capacity > 0)
);

CREATE TABLE speakers (
    speaker_id INT NOT NULL AUTO_INCREMENT PRIMARY KEY,
    speaker_name VARCHAR(100) NOT NULL UNIQUE
);

CREATE TABLE events (
    booking_id INT NOT NULL PRIMARY KEY,
    booking_date DATE NOT NULL,
    event_title VARCHAR(150) NOT NULL,
    organizer_id INT NOT NULL,
    venue_code VARCHAR(20) NOT NULL,
    FOREIGN KEY (organizer_id)
        REFERENCES organizers(organizer_id),
    FOREIGN KEY (venue_code)
        REFERENCES venues(venue_code)
);

CREATE TABLE bookings (
    booking_id INT NOT NULL,
    session_code VARCHAR(20) NOT NULL,
    ticket_category VARCHAR(50) NOT NULL,
    ticket_price DECIMAL(8,2) NOT NULL,
    tickets_booked INT NOT NULL,
    booked_at TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP,
    PRIMARY KEY (booking_id, session_code),
    FOREIGN KEY (booking_id)
        REFERENCES events(booking_id),
    CONSTRAINT chk_ticket_price
        CHECK (ticket_price >= 0.00)
);

CREATE TABLE session_speakers (
    booking_id INT NOT NULL,
    session_code VARCHAR(20) NOT NULL,
    speaker_id INT NOT NULL,
    PRIMARY KEY (booking_id, session_code, speaker_id),
    FOREIGN KEY (booking_id, session_code)
        REFERENCES bookings(booking_id, session_code),
    FOREIGN KEY (speaker_id)
        REFERENCES speakers(speaker_id)
);
```

### Evidence: Table Verification (SHOW TABLES / DESCRIBE)

The `SHOW TABLES` command returned seven tables, including the preserved original `event_booking_flat` and six newly created normalized tables.

**Actual tables returned:**

```text
bookings
event_booking_flat
events
organizers
session_speakers
speakers
venues

7 rows in set
```

**DESCRIBE verification:**

| Table | Important verified columns and keys |
|---|---|
| organizers | `organizer_id` — PRI; `organizer_email` — UNI |
| venues | `venue_code` — PRI; `venue_capacity` — NOT NULL |
| events | `booking_id` — PRI; `organizer_id` and `venue_code` — foreign-key columns |
| bookings | `booking_id` and `session_code` — composite PRI; `booked_at` defaults to CURRENT_TIMESTAMP |
| speakers | `speaker_id` — PRI, AUTO_INCREMENT; `speaker_name` — UNI |
| session_speakers | `booking_id`, `session_code`, and `speaker_id` — composite PRI |

**Additional CHECK constraint verification using SHOW CREATE TABLE:**

```sql
SHOW CREATE TABLE venues;
SHOW CREATE TABLE bookings;
```

The actual MySQL definitions confirmed:

```sql
CONSTRAINT chk_venue_capacity
CHECK (venue_capacity > 0)

CONSTRAINT chk_ticket_price
CHECK (ticket_price >= 0.00)
```

The `bookings` table also confirmed:

```sql
booked_at TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP
```

All six CREATE TABLE statements executed successfully without SQL errors.

The actual verification results are recorded in `midterm_output.txt`.

### Reflection

The `bookings` table needs a composite primary key consisting of `(booking_id, session_code)` because one booking can contain multiple sessions. The `booking_id` alone is not unique in the bookings table, and a session code can also appear under different booking IDs. For example, `SESS-A1` appears under booking IDs `101` and `103`. Combining both columns uniquely identifies each booking-session record. The `session_speakers` junction table also uses a three-column composite primary key to prevent duplicate assignments of the same speaker to the same booking-session.

## Task 3: Data Migration & Safe DML Operations

### Approach

I migrated the original records from `event_booking_flat` into the six normalized tables using INSERT INTO ... SELECT DISTINCT statements for organizers, venues, and events, while transferring the seven booking-session records into `bookings`. I inserted seven distinct speakers and separated the comma-separated speaker names into eleven individual assignments in the `session_speakers` junction table. I also added the required `V-CAMPUS` venue. After migration, I performed the required 10% ticket price update and temporary venue deletion using the four-step Safe Change Loop. Finally, I tested the ticket-price CHECK constraint using an intentionally invalid negative price.

### Code / Query Used

The complete migration and DML script is saved in `task3_dml_operations.sql`.

The migration used the following operations:

- Migrated four distinct organizers from `event_booking_flat`.
- Migrated three original venues.
- Migrated six events.
- Migrated seven booking-session records.
- Inserted seven distinct speakers.
- Inserted eleven individual speaker assignments into `session_speakers`.
- Added the new venue `V-CAMPUS`, University Amphitheater, Quezon City, with a capacity of 500.

The new venue was inserted using:

```sql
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
```

The migration verification returned these actual totals:

| Table | Verified records |
|---|---:|
| organizers | 4 |
| venues | 4 |
| events | 6 |
| bookings | 7 |
| speakers | 7 |
| session_speakers | 11 |

### Safe Change Loop: 10% Ticket Price Increase

**Step 1 (Preview Rows):**

```sql
SELECT
    booking_id,
    session_code,
    ticket_category,
    ticket_price AS current_price,
    ROUND(ticket_price * 1.10, 2) AS proposed_price
FROM bookings
WHERE ticket_price > 400.00
ORDER BY booking_id, session_code;
```

**Actual preview:** Four records qualified for the increase.

| Booking | Session | Current price | Proposed price |
|---|---|---:|---:|
| 101 | SESS-A1 | 500.00 | 550.00 |
| 101 | SESS-A2 | 1,200.00 | 1,320.00 |
| 105 | SESS-D1 | 1,500.00 | 1,650.00 |
| 106 | SESS-D2 | 600.00 | 660.00 |

**Step 2 (Confirm Target Count):**

```sql
SELECT COUNT(*) AS affected_rows
FROM bookings
WHERE ticket_price > 400.00;
```

**Actual result:** `affected_rows = 4`.

**Step 3 (Execute UPDATE):**

```sql
UPDATE bookings
SET ticket_price = ROUND(ticket_price * 1.10, 2)
WHERE ticket_price > 400.00;
```

**Actual MySQL response:**

```text
Query OK, 4 rows affected
Rows matched: 4  Changed: 4  Warnings: 0
```

**Step 4 (Verify Changes):**

```sql
SELECT
    booking_id,
    session_code,
    ticket_category,
    ticket_price
FROM bookings
WHERE ticket_price > 400.00
ORDER BY booking_id, session_code;
```

**Actual verified prices:** 550.00, 1,320.00, 1,650.00, and 660.00.

### Safe Change Loop: DELETE of `V-TEMP`

The temporary venue was first inserted for the deletion demonstration:

```sql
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
```

**Step 1 (Preview Rows):**

```sql
SELECT *
FROM venues
WHERE venue_code = 'V-TEMP';
```

**Actual result:** One record was displayed:

`V-TEMP | Temporary Test Venue | Manila | 100`

**Step 2 (Confirm Target Count):**

```sql
SELECT COUNT(*) AS target_count
FROM venues
WHERE venue_code = 'V-TEMP';
```

**Actual result:** `target_count = 1`.

**Step 3 (Execute DELETE):**

```sql
DELETE FROM venues
WHERE venue_code = 'V-TEMP';
```

**Actual MySQL response:**

```text
Query OK, 1 row affected
```

**Step 4 (Verify Changes):**

```sql
SELECT *
FROM venues
WHERE venue_code = 'V-TEMP';
```

**Actual result:**

```text
Empty set
```

### Evidence: Constraint Protection Verification

**Invalid SQL Statement:**

```sql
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
```

**MySQL Error Message Received:**

```text
ERROR 3819 (HY000):
Check constraint 'chk_ticket_price' is violated.
```

The invalid record was not inserted. This was verified using:

```sql
SELECT *
FROM bookings
WHERE booking_id = 101
AND session_code = 'SESS-NEG';
```

**Actual result:** `Empty set`.

The MySQL output and verification results are recorded in `midterm_output.txt`.

### Reflection

The DELETE operation was targeted using the primary key `venue_code` because it uniquely identifies a venue record. A venue name is a descriptive attribute rather than the primary identifier, and names may be changed or may not be unique. Using the primary key ensures that the intended record is selected accurately and prevents accidentally deleting another venue with a similar or identical name. In this activity, using `WHERE venue_code = 'V-TEMP'` allowed exactly one temporary venue record to be deleted and verified.

## Task 4: Filtering, Functions & Aggregate Analytics

### Approach

I created four analytical queries using the normalized tables. I used BETWEEN with parentheses to control AND/OR precedence, CONCAT() to format organizer contact details, and DATEDIFF() to calculate the number of days between booking dates and May 1, 2025. I used LIKE wildcards to filter venue cities and GROUP BY with HAVING to summarize ticket quantities and gross revenue by ticket category. The queries use the updated ticket prices from Task 3.

### Query 1: Compound Logical Filtering with Precedence

**SQL Query:**

```sql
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
```

**Output:**

```text
+------------+--------------+--------------+-------------------------+-----------------+--------------+
| booking_id | session_code | booking_date | event_title             | ticket_category | ticket_price |
+------------+--------------+--------------+-------------------------+-----------------+--------------+
|        101 | SESS-A1      | 2025-04-10   | Modern Web & DB Summit  | Standard        |       550.00 |
|        101 | SESS-A2      | 2025-04-10   | Modern Web & DB Summit  | VIP             |      1320.00 |
|        105 | SESS-D1      | 2025-04-20   | Health Informatics 2025 | VIP             |      1650.00 |
+------------+--------------+--------------+-------------------------+-----------------+--------------+
3 rows in set
```

### Query 2: Scalar String & Date Functions

**SQL Query:**

```sql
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
```

**Output:**

```text
+------------+--------------+-----------------------------+-------------------------+-------------------------------------------------+--------------+--------------+
| booking_id | session_code | event_title                 | organizer_name          | contact_card                                    | booking_date | days_elapsed |
+------------+--------------+-----------------------------+-------------------------+-------------------------------------------------+--------------+--------------+
|        101 | SESS-A1      | Modern Web & DB Summit      | Tech Forward PH         | Tech Forward PH <info@techforward.ph>           | 2025-04-10   |           21 |
|        101 | SESS-A2      | Modern Web & DB Summit      | Tech Forward PH         | Tech Forward PH <info@techforward.ph>           | 2025-04-10   |           21 |
|        102 | SESS-B1      | Urban Ecology Seminar       | Green Earth Initiative  | Green Earth Initiative <contact@greenearth.org> | 2025-04-12   |           19 |
|        103 | SESS-A1      | AI & Cloud Infrastructure   | Innovate Campus Lab     | Innovate Campus Lab <lead@innovatecampus.edu>   | 2025-04-15   |           16 |
|        104 | SESS-C1      | Community Climate Action    | Green Earth Initiative  | Green Earth Initiative <contact@greenearth.org> | 2025-04-18   |           13 |
|        105 | SESS-D1      | Health Informatics 2025     | Digital Health Alliance | Digital Health Alliance <care@digitalhealth.ph> | 2025-04-20   |           11 |
|        106 | SESS-D2      | Telemedicine Implementation | Digital Health Alliance | Digital Health Alliance <care@digitalhealth.ph> | 2025-04-22   |            9 |
+------------+--------------+-----------------------------+-------------------------+-------------------------------------------------+--------------+--------------+
7 rows in set
```

### Query 3: Pattern Matching with LIKE Wildcards

**SQL Query:**

```sql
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
```

**Output:**

```text
+------------+-------------------------+-------------+----------------+
| venue_code | venue_name              | venue_city  | venue_capacity |
+------------+-------------------------+-------------+----------------+
| V-BAY      | Bayview Convention Hall | Manila      |            150 |
| V-CAMPUS   | University Amphitheater | Quezon City |            500 |
| V-METRO    | Metro Tech Auditorium   | Quezon City |            300 |
+------------+-------------------------+-------------+----------------+
3 rows in set
```

### Query 4: GROUP BY and HAVING Summary

**SQL Query:**

```sql
SELECT
    ticket_category,
    SUM(tickets_booked) AS total_tickets_booked,
    SUM(tickets_booked * ticket_price) AS gross_revenue
FROM bookings
GROUP BY ticket_category
HAVING SUM(tickets_booked) >= 5
ORDER BY gross_revenue DESC;
```

**Output:**

```text
+-----------------+----------------------+---------------+
| ticket_category | total_tickets_booked | gross_revenue |
+-----------------+----------------------+---------------+
| Standard        |                   18 |       8960.00 |
| Student         |                   10 |       2500.00 |
+-----------------+----------------------+---------------+
2 rows in set
```

The VIP category was excluded because it had only 3 total tickets booked, which did not meet the minimum requirement of 5.

### Reflection

Query 4 uses HAVING instead of WHERE because the condition evaluates an aggregate result produced by GROUP BY. The SUM(tickets_booked) calculation must first be performed for each ticket category before filtering the groups. WHERE filters individual rows before grouping, while HAVING filters the grouped results after aggregate calculations are performed.

## Task 5: Multi-Table Joins & Outer Join Diagnostics

### Approach

I used INNER JOIN to reconstruct the complete event booking information by connecting the `events`, `organizers`, `venues`, and `bookings` tables through their primary and foreign keys. I used LEFT JOIN with an IS NULL condition to identify venues without scheduled events. I also compared two LEFT JOIN queries to demonstrate the silent inner join trap: placing the VIP condition in WHERE removes unmatched records, while placing it in the ON clause preserves the venues.

### 1. Multi-Table INNER JOIN

**SQL Query:**

```sql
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
```

**Output:**

```text
+-----------------------------+-------------------------+------------------------------+-----------------+----------------+-------------+
| event_title                 | organizer_name          | venue_name                   | ticket_category | tickets_booked | total_price |
+-----------------------------+-------------------------+------------------------------+-----------------+----------------+-------------+
| Modern Web & DB Summit      | Tech Forward PH         | Metro Tech Auditorium        | Standard        |              4 |     2200.00 |
| Modern Web & DB Summit      | Tech Forward PH         | Metro Tech Auditorium        | VIP             |              2 |     2640.00 |
| Urban Ecology Seminar       | Green Earth Initiative  | Bayview Convention Hall      | Standard        |              5 |     1750.00 |
| AI & Cloud Infrastructure   | Innovate Campus Lab     | Metro Tech Auditorium        | Student         |             10 |     2500.00 |
| Community Climate Action    | Green Earth Initiative  | Bayview Convention Hall      | Standard        |              3 |     1050.00 |
| Health Informatics 2025     | Digital Health Alliance | Greenfield Innovation Center | VIP             |              1 |     1650.00 |
| Telemedicine Implementation | Digital Health Alliance | Greenfield Innovation Center | Standard        |              6 |     3960.00 |
+-----------------------------+-------------------------+------------------------------+-----------------+----------------+-------------+
7 rows in set
```

### 2. Finding Unbooked Venues (LEFT JOIN ... IS NULL)

**SQL Query:**

```sql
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
```

**Output:**

```text
+------------+-------------------------+------------+-------------+
| venue_code | venue_name              | booking_id | event_title |
+------------+-------------------------+------------+-------------+
| V-CAMPUS   | University Amphitheater |       NULL | NULL        |
+------------+-------------------------+------------+-------------+
1 row in set
```

The query correctly identifies `V-CAMPUS` (University Amphitheater) as the venue with no scheduled event.

### 3. The "Silent Inner Join" Trap Comparison

- **Version A (Flawed WHERE filter):**

```sql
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
```

  *Result / Behavior:*

  The query returned only two rows: the VIP booking for V-METRO and the VIP booking for V-PARK. V-BAY and V-CAMPUS were excluded because they did not have matching VIP booking records.

- **Version B (Correct ON condition):**

```sql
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
```

  *Result / Behavior:*

  The query returned seven rows representing all four venues and their associated events. V-BAY and V-CAMPUS were preserved even without matching VIP bookings. Non-VIP booking details appeared as NULL where no VIP session matched.

- **Technical Explanation:**

  A LEFT JOIN preserves unmatched rows from the left table and supplies NULL values for columns from the right table. In Version A, the WHERE condition `b.ticket_category = 'VIP'` removes rows where the right-side ticket category is NULL because NULL does not satisfy the comparison. This defeats the preservation of unmatched records and produces behavior similar to an INNER JOIN for that condition.

  In Version B, the VIP filter is placed in the ON clause. This limits which booking records qualify as matches without filtering out the preserved venue rows. Therefore, venues without VIP bookings remain in the result.

### Reflection

Using `= NULL` is incorrect because NULL represents an unknown or missing value, and ordinary equality comparisons with NULL do not return TRUE. SQL provides the `IS NULL` operator to test whether a value is missing. For example, `WHERE e.booking_id IS NULL` correctly identifies venues without matching event records after a LEFT JOIN.

## Task 6: Schema Evolution & Cross-Week Synthesis

### Approach

I modified the existing `venues` table using ALTER TABLE to add a `venue_status` column. I assigned a default value of `ACTIVE` to existing and future venues and added a CHECK constraint to restrict the allowed values to `ACTIVE`, `RENOVATION`, and `INACTIVE`. I updated V-PARK to RENOVATION using its primary key and tested the constraint by attempting to assign an invalid status, CLOSED. Finally, I created an integrated analytical report joining venues, events, and bookings, filtering active venues, grouping the results, calculating aggregate values, and sorting by total revenue in descending order.

### 1. ALTER TABLE Statement & Status Constraint

```sql
ALTER TABLE venues
ADD COLUMN venue_status VARCHAR(20)
    NOT NULL DEFAULT 'ACTIVE',
ADD CONSTRAINT chk_venue_status
    CHECK (
        venue_status IN ('ACTIVE', 'RENOVATION', 'INACTIVE')
    );
```

The ALTER TABLE statement executed successfully and added the new column to all four existing venues.

The actual MySQL verification using `SHOW CREATE TABLE venues` confirmed the following:

```sql
venue_status VARCHAR(20) NOT NULL DEFAULT 'ACTIVE'

CONSTRAINT chk_venue_status
CHECK (venue_status IN ('ACTIVE', 'RENOVATION', 'INACTIVE'))
```

All four venues initially received the default status `ACTIVE`.

### 2. Targeted Primary-Key UPDATE

```sql
UPDATE venues
SET venue_status = 'RENOVATION'
WHERE venue_code = 'V-PARK';
```

**Actual MySQL response:**

```text
Query OK, 1 row affected
Rows matched: 1  Changed: 1  Warnings: 0
```

The follow-up SELECT confirmed:

```text
+------------+------------------------------+--------------+
| venue_code | venue_name                   | venue_status |
+------------+------------------------------+--------------+
| V-PARK     | Greenfield Innovation Center | RENOVATION   |
+------------+------------------------------+--------------+
1 row in set
```

### 3. Constraint Test (invalid status)

**Invalid SQL Statement:**

```sql
UPDATE venues
SET venue_status = 'CLOSED'
WHERE venue_code = 'V-BAY';
```

**MySQL Error Message Received:**

```text
ERROR 3819 (HY000):
Check constraint 'chk_venue_status' is violated.
```

The invalid status was rejected by MySQL.

A verification query confirmed that V-BAY retained its original valid status:

```sql
SELECT
    venue_code,
    venue_name,
    venue_status
FROM venues
WHERE venue_code = 'V-BAY';
```

**Actual result:**

```text
+------------+-------------------------+--------------+
| venue_code | venue_name              | venue_status |
+------------+-------------------------+--------------+
| V-BAY      | Bayview Convention Hall | ACTIVE       |
+------------+-------------------------+--------------+
1 row in set
```

### 4. Integrated Synthesis Report Query

**SQL Query:**

```sql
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
```

**Output:**

```text
+-------------------------+-------------+----------------+-----------------+----------------------+---------------+
| venue_name              | venue_city  | total_bookings | total_attendees | average_ticket_price | total_revenue |
+-------------------------+-------------+----------------+-----------------+----------------------+---------------+
| Metro Tech Auditorium   | Quezon City |              2 |              16 |               706.67 |       7340.00 |
| Bayview Convention Hall | Manila      |              2 |               8 |               350.00 |       2800.00 |
+-------------------------+-------------+----------------+-----------------+----------------------+---------------+
2 rows in set
```

V-PARK was excluded because its status had been changed to `RENOVATION`. V-CAMPUS was excluded because it had no scheduled bookings. The two remaining active venues met the average ticket price requirement of greater than 300.00.

### Reflection

Adding `NOT NULL DEFAULT 'ACTIVE'` succeeds on a table that already contains rows because the DEFAULT value provides a valid value for the new column in existing records. Each existing venue receives `ACTIVE` instead of NULL, satisfying the NOT NULL constraint. This also means that future venue records automatically receive `ACTIVE` when no explicit status is provided. The CHECK constraint then ensures that every stored status belongs to the allowed list of values.

## Task 7: Self-Review & Reflection

### Self-Audit Checklist

- [x] All three anomalies (update, insert, delete) clearly explained with examples
- [x] Schema systematically normalized from flat table → 1NF → 2NF → 3NF
- [x] Speakers modeled with a junction table
- [x] All primary keys underlined and foreign keys marked in schema notation
- [x] DDL created with `NOT NULL`, `UNIQUE`, `DEFAULT`, and `CHECK` constraints
- [x] 4-step Safe Change Loop followed for the UPDATE and the DELETE
- [x] Invalid insert correctly triggered and documented MySQL constraint error
- [x] Query 1 properly uses parentheses for AND / OR operator precedence
- [x] Query 4 properly uses `HAVING` instead of `WHERE` for aggregate filter
- [x] Outer join missing-record query uses `IS NULL` check
- [x] Silent inner join trap clearly explained with both query variations
- [x] `ALTER TABLE` successfully executed and invalid status rejected
- [x] Integrated synthesis report combines joins, aggregation, grouping, and ordering

### Concluding Reflection

**1. What was the most significant challenge when decomposing the unnormalized flat table into 3NF, and how did separating entities improve data integrity?**

The most significant challenge was identifying the correct functional dependencies while preserving the relationships between bookings, sessions, and speakers. For example, `SESS-A1` appears under two different booking IDs, so I needed to retain the composite key `(booking_id, session_code)`. I also had to separate the comma-separated speaker names into individual records and connect them through a junction table. Separating organizers, venues, events, and bookings reduced repeated information and prevented update, insertion, and deletion anomalies. The foreign keys also helped maintain valid relationships between the normalized tables.

**2. What are the practical performance tradeoffs between keeping a single flat table versus querying multiple normalized tables using JOINs in a high-traffic production environment?**

A single flat table can make reading reports simpler because fewer JOIN operations are needed. However, it creates repeated information and increases the risk of inconsistent updates and data anomalies. A normalized 3NF database stores each fact in its proper table, improving consistency, reducing redundancy, and making data maintenance safer. Its disadvantage is that retrieving complete reports requires multiple JOIN operations, which can increase query complexity and processing time. In a high-traffic production environment, indexes, caching, and carefully controlled denormalization can improve read performance while preserving the integrity of the normalized source data.