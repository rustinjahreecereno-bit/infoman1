-- =========================================================
-- INFOMAN1 MIDTERM EXAM
-- TASK 2: DDL IMPLEMENTATION WITH CONSTRAINTS
-- Database: eventhub_midterm
-- =========================================================

CREATE DATABASE IF NOT EXISTS eventhub_midterm;
USE eventhub_midterm;

-- 1. ORGANIZERS
CREATE TABLE organizers (
    organizer_id INT NOT NULL,
    organizer_name VARCHAR(100) NOT NULL,
    organizer_email VARCHAR(100) NOT NULL,

    CONSTRAINT pk_organizers
        PRIMARY KEY (organizer_id),

    CONSTRAINT uq_organizers_email
        UNIQUE (organizer_email)
) ENGINE=InnoDB;


-- 2. VENUES
CREATE TABLE venues (
    venue_code VARCHAR(20) NOT NULL,
    venue_name VARCHAR(100) NOT NULL,
    venue_city VARCHAR(50) NOT NULL,
    venue_capacity INT NOT NULL,

    CONSTRAINT pk_venues
        PRIMARY KEY (venue_code),

    CONSTRAINT chk_venue_capacity
        CHECK (venue_capacity > 0)
) ENGINE=InnoDB;


-- 3. SPEAKERS
CREATE TABLE speakers (
    speaker_id INT NOT NULL AUTO_INCREMENT,
    speaker_name VARCHAR(100) NOT NULL,

    CONSTRAINT pk_speakers
        PRIMARY KEY (speaker_id),

    CONSTRAINT uq_speaker_name
        UNIQUE (speaker_name)
) ENGINE=InnoDB;


-- 4. EVENTS
CREATE TABLE events (
    booking_id INT NOT NULL,
    booking_date DATE NOT NULL,
    event_title VARCHAR(150) NOT NULL,
    organizer_id INT NOT NULL,
    venue_code VARCHAR(20) NOT NULL,

    CONSTRAINT pk_events
        PRIMARY KEY (booking_id),

    CONSTRAINT fk_events_organizer
        FOREIGN KEY (organizer_id)
        REFERENCES organizers(organizer_id),

    CONSTRAINT fk_events_venue
        FOREIGN KEY (venue_code)
        REFERENCES venues(venue_code)
) ENGINE=InnoDB;


-- 5. BOOKINGS
CREATE TABLE bookings (
    booking_id INT NOT NULL,
    session_code VARCHAR(20) NOT NULL,
    ticket_category VARCHAR(50) NOT NULL,
    ticket_price DECIMAL(8,2) NOT NULL,
    tickets_booked INT NOT NULL,
    booked_at TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP,

    CONSTRAINT pk_bookings
        PRIMARY KEY (booking_id, session_code),

    CONSTRAINT fk_bookings_event
        FOREIGN KEY (booking_id)
        REFERENCES events(booking_id),

    CONSTRAINT chk_ticket_price
        CHECK (ticket_price >= 0.00)
) ENGINE=InnoDB;


-- 6. SESSION_SPEAKERS (MANY-TO-MANY JUNCTION TABLE)
CREATE TABLE session_speakers (
    booking_id INT NOT NULL,
    session_code VARCHAR(20) NOT NULL,
    speaker_id INT NOT NULL,

    CONSTRAINT pk_session_speakers
        PRIMARY KEY (booking_id, session_code, speaker_id),

    CONSTRAINT fk_session_speakers_booking
        FOREIGN KEY (booking_id, session_code)
        REFERENCES bookings(booking_id, session_code),

    CONSTRAINT fk_session_speakers_speaker
        FOREIGN KEY (speaker_id)
        REFERENCES speakers(speaker_id)
) ENGINE=InnoDB;


-- =========================================================
-- VERIFICATION
-- =========================================================
SHOW TABLES;

DESCRIBE organizers;
DESCRIBE venues;
DESCRIBE events;
DESCRIBE bookings;
DESCRIBE speakers;
DESCRIBE session_speakers;

SHOW CREATE TABLE venues;
SHOW CREATE TABLE bookings;

-- =========================================================
-- END OF TASK 2
-- =========================================================
