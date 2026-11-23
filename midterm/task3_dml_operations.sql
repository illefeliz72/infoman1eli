USE eventhub_midterm;

INSERT INTO
    organizers (
        organizer_id,
        organizer_name,
        organizer_email
    )
VALUES (
        1,
        'Tech Forward PH',
        'info@techforward.ph'
    ),
    (
        2,
        'Green Earth Initiative',
        'contact@greenearth.org'
    ),
    (
        3,
        'Innovate Campus Lab',
        'lead@innovatecampus.edu'
    ),
    (
        4,
        'Digital Health Alliance',
        'care@digitalhealth.ph'
    );

INSERT INTO
    venues (
        venue_code,
        venue_name,
        venue_city,
        venue_capacity
    )
VALUES (
        'V-METRO',
        'Metro Tech Auditorium',
        'Quezon City',
        300
    ),
    (
        'V-BAY',
        'Bayview Convention Hall',
        'Manila',
        150
    ),
    (
        'V-PARK',
        'Greenfield Innovation Center',
        'Pasig',
        80
    );

INSERT INTO
    events (
        booking_id,
        booking_date,
        event_title,
        organizer_id,
        venue_code
    )
VALUES (
        101,
        '2025-04-10',
        'Modern Web & DB Summit',
        1,
        'V-METRO'
    ),
    (
        102,
        '2025-04-12',
        'Urban Ecology Seminar',
        2,
        'V-BAY'
    ),
    (
        103,
        '2025-04-15',
        'AI & Cloud Infrastructure',
        3,
        'V-METRO'
    ),
    (
        104,
        '2025-04-18',
        'Community Climate Action',
        2,
        'V-BAY'
    ),
    (
        105,
        '2025-04-20',
        'Health Informatics 2025',
        4,
        'V-PARK'
    ),
    (
        106,
        '2025-04-22',
        'Telemedicine Implementation',
        4,
        'V-PARK'
    );

INSERT INTO
    bookings (
        booking_id,
        session_code,
        ticket_category,
        ticket_price,
        tickets_booked
    )
VALUES (
        101,
        'SESS-A1',
        'Standard',
        500.00,
        4
    ),
    (
        101,
        'SESS-A2',
        'VIP',
        1200.00,
        2
    ),
    (
        102,
        'SESS-B1',
        'Standard',
        350.00,
        5
    ),
    (
        103,
        'SESS-A1',
        'Student',
        250.00,
        10
    ),
    (
        104,
        'SESS-C1',
        'Standard',
        350.00,
        3
    ),
    (
        105,
        'SESS-D1',
        'VIP',
        1500.00,
        1
    ),
    (
        106,
        'SESS-D2',
        'Standard',
        600.00,
        6
    );

INSERT INTO
    speakers (speaker_id, speaker_name)
VALUES (1, 'Dr. Perez'),
    (2, 'Engr. Cruz'),
    (3, 'Prof. Santos'),
    (4, 'Ms. Lim'),
    (5, 'Dr. Reyes'),
    (6, 'Dr. Aquino'),
    (7, 'Engr. Tan');

INSERT INTO
    session_speakers (
        booking_id,
        session_code,
        speaker_id
    )
VALUES (101, 'SESS-A1', 1),
    (101, 'SESS-A1', 2),
    (101, 'SESS-A2', 2),
    (102, 'SESS-B1', 3),
    (103, 'SESS-A1', 1),
    (103, 'SESS-A1', 4),
    (104, 'SESS-C1', 3),
    (104, 'SESS-C1', 5),
    (105, 'SESS-D1', 6),
    (106, 'SESS-D2', 6),
    (106, 'SESS-D2', 7);

INSERT INTO
    venues (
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

SELECT
    booking_id,
    session_code,
    ticket_category,
    ticket_price
FROM bookings
WHERE
    ticket_price > 400.00;

SELECT COUNT(*) AS target_row_count
FROM bookings
WHERE
    ticket_price > 400.00;

UPDATE bookings
SET
    ticket_price = ROUND(ticket_price * 1.10, 2)
WHERE
    ticket_price > 400.00;

SELECT
    booking_id,
    session_code,
    ticket_category,
    ticket_price
FROM bookings
WHERE
    booking_id IN (101, 105, 106);

INSERT INTO
    venues (
        venue_code,
        venue_name,
        venue_city,
        venue_capacity
    )
VALUES (
        'V-TEMP',
        'Temporary Pop-Up Hall',
        'Taguig',
        50
    );

SELECT * FROM venues WHERE venue_code = 'V-TEMP';

SELECT COUNT(*) AS target_delete_count
FROM venues
WHERE
    venue_code = 'V-TEMP';

DELETE FROM venues WHERE venue_code = 'V-TEMP';

SELECT * FROM venues WHERE venue_code = 'V-TEMP';

INSERT INTO
    bookings (
        booking_id,
        session_code,
        ticket_category,
        ticket_price,
        tickets_booked
    )
VALUES (
        101,
        'SESS-ERR',
        'Standard',
        -100.00,
        1
    );