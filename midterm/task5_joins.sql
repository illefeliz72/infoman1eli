USE eventhub_midterm;

SELECT
    e.event_title AS `Event Title`,
    o.organizer_name AS `Organizer Name`,
    v.venue_name AS `Venue Name`,
    b.ticket_category AS `Ticket Category`,
    b.tickets_booked AS `Tickets Booked`,
    (
        b.tickets_booked * b.ticket_price
    ) AS `Total Price`
FROM
    bookings b
    INNER JOIN events e ON b.booking_id = e.booking_id
    INNER JOIN venues v ON e.venue_code = v.venue_code
    INNER JOIN organizers o ON e.organizer_id = o.organizer_id
ORDER BY e.booking_id ASC, b.session_code ASC;

SELECT v.venue_code, v.venue_name, v.venue_city, v.venue_capacity
FROM venues v
    LEFT JOIN events e ON v.venue_code = e.venue_code
WHERE
    e.booking_id IS NULL;

SELECT v.venue_code, v.venue_name, e.event_title, b.session_code, b.ticket_category, b.tickets_booked
FROM
    venues v
    LEFT JOIN events e ON v.venue_code = e.venue_code
    LEFT JOIN bookings b ON e.booking_id = b.booking_id
WHERE
    b.ticket_category = 'VIP';

SELECT v.venue_code, v.venue_name, e.event_title, b.session_code, b.ticket_category, b.tickets_booked
FROM
    venues v
    LEFT JOIN events e ON v.venue_code = e.venue_code
    LEFT JOIN bookings b ON e.booking_id = b.booking_id
    AND b.ticket_category = 'VIP';