-- Query - 1
-------------------
SELECT 
  b.id AS booking_id,
  u.name AS attendee_name,
  b.event_id,
  e.title AS event_title,
  b.tickets_booked,
  b.total_price,
  b.status
  FROM bookings b
  INNER JOIN users u ON b.attendee_id = u.id
  INNER JOIN events e ON b.event_id = e.id;


-- Query - 2
-------------------
SELECT
  e.id AS event_id,
  e.title,
  e.category
  FROM events e
  WHERE NOT EXISTS (
    SELECT 1
    FROM bookings AS b
    WHERE b.event_id = e.id
  )


-- Query - 3
-------------------
SELECT
  e.id AS event_id,
  e.title,
  e.available_seats,
  e.price
  FROM events e
  WHERE e.category = 'tech' and (e.location = 'Dhaka' or e.location = 'Online') and e.date >= '2027-02-01 09:00:00+06'
  ORDER BY e.date, e.id ASC


-- Query - 4
-------------------
SELECT
  e.id AS event_id,
  e.title,
  COUNT(*) FILTER (WHERE b.status = 'confirmed') AS confirmed_bookings,
  COALESCE(SUM(b.tickets_booked), 0) AS tickets_sold,
  COALESCE(
    SUM(
      CASE
        WHEN b.status = 'confirmed'
        THEN b.total_price
        ELSE 0
      END
      ),
    0)
  AS revenue
  FROM events e
  LEFT JOIN bookings b ON b.event_id = e.id
  GROUP BY e.id
  HAVING COUNT(*) FILTER (WHERE b.status = 'confirmed') > 2
  ORDER BY revenue DESC