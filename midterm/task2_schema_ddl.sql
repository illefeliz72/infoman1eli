USE eventhub_midterm;

DROP TABLE IF EXISTS session_speakers;

DROP TABLE IF EXISTS bookings;

DROP TABLE IF EXISTS events;

DROP TABLE IF EXISTS speakers;

DROP TABLE IF EXISTS venues;

DROP TABLE IF EXISTS organizers;

CREATE TABLE organizers (
    organizer_id INT NOT NULL,
    organizer_name VARCHAR(100) NOT NULL,
    organizer_email VARCHAR(100) NOT NULL,
    PRIMARY KEY (organizer_id),
    UNIQUE KEY uq_organizer_email (organizer_email)
);

CREATE TABLE venues (
    venue_code VARCHAR(20) NOT NULL,
    venue_name VARCHAR(100) NOT NULL,
    venue_city VARCHAR(50) NOT NULL,
    venue_capacity INT NOT NULL,
    PRIMARY KEY (venue_code),
    CONSTRAINT chk_venue_capacity CHECK (venue_capacity > 0)
);

CREATE TABLE events (
    booking_id INT NOT NULL,
    booking_date DATE NOT NULL,
    event_title VARCHAR(150) NOT NULL,
    organizer_id INT NOT NULL,
    venue_code VARCHAR(20) NOT NULL,
    PRIMARY KEY (booking_id),
    CONSTRAINT fk_events_organizer FOREIGN KEY (organizer_id) REFERENCES organizers (organizer_id),
    CONSTRAINT fk_events_venue FOREIGN KEY (venue_code) REFERENCES venues (venue_code)
);

CREATE TABLE bookings (
    booking_id INT NOT NULL,
    session_code VARCHAR(20) NOT NULL,
    ticket_category VARCHAR(50) NOT NULL DEFAULT 'Standard',
    ticket_price DECIMAL(8, 2) NOT NULL,
    tickets_booked INT NOT NULL DEFAULT 1,
    booking_status VARCHAR(20) NOT NULL DEFAULT 'CONFIRMED',
    PRIMARY KEY (booking_id, session_code),
    CONSTRAINT fk_bookings_event FOREIGN KEY (booking_id) REFERENCES events (booking_id) ON DELETE CASCADE,
    CONSTRAINT chk_ticket_price CHECK (ticket_price >= 0.00),
    CONSTRAINT chk_tickets_booked CHECK (tickets_booked > 0)
);

CREATE TABLE speakers (
    speaker_id INT NOT NULL AUTO_INCREMENT,
    speaker_name VARCHAR(100) NOT NULL,
    PRIMARY KEY (speaker_id),
    UNIQUE KEY uq_speaker_name (speaker_name)
);

CREATE TABLE session_speakers (
    booking_id INT NOT NULL,
    session_code VARCHAR(20) NOT NULL,
    speaker_id INT NOT NULL,
    PRIMARY KEY (
        booking_id,
        session_code,
        speaker_id
    ),
    CONSTRAINT fk_ss_booking FOREIGN KEY (booking_id, session_code) REFERENCES bookings (booking_id, session_code) ON DELETE CASCADE,
    CONSTRAINT fk_ss_speaker FOREIGN KEY (speaker_id) REFERENCES speakers (speaker_id)
);

SHOW TABLES;

DESCRIBE organizers;

DESCRIBE venues;

DESCRIBE events;

DESCRIBE bookings;

DESCRIBE speakers;

DESCRIBE session_speakers;