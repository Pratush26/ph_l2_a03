# EventHive — Database Design & SQL Queries

> This shows the shape of a complete submission. It uses a different topic (a library) from your assignment (EventHive), so do not copy its tables or queries. Build your own for EventHive.

## Project Overview
An EventHive organizer wants to know which events have never received a booking and how much each popular event has earned. One booking can cover several tickets, and a cancellation releases seats. Your reports need to account for both rules.

Create a fresh PostgreSQL database using the requirements below. No backend or deployment is required.

By the end of this assignment, you should be able to model relationships in an entity relationship diagram (ERD), write four SQL reports, and explain how your design affects the results.

| Title | Links |
|---|---|
| ERD | [EventHive ERD](https://drawsql.app/teams/pratush-barua/diagrams/l2-assignment-3) |
| SQL queries | queries.sql |
| Viva video | [Video Link](https://drive.google.com/drive/folders/1emqWtEtYa6ecUCnyrTR16gQYpo7yjOKn?usp=sharing) |

---

## Design Considerations
- The database has three tables: members, books and loans.
- One member can borrow the same book more than once, and one book can be borrowed by many members.
- Roles and loan statuses use CHECK constraints instead of ENUM types, so the allowed values are easy to change later.
- A loan keeps its fee as it was on the day of borrowing. A later change to a book's daily fee does not change old loans.
- The number of free copies of a book always stays between zero and the total number of copies.
- Passwords are stored as hashes, never as plain text.
- Every table has `created_at` and `updated_at` timestamps that fill in automatically.
- SQL keywords are written in UPPERCASE and every table has a short alias to keep the queries readable.

---

## Database Tables

### Users

Each account has an
- `id` (serial, primary key)
- `name` (varchar, not null)
- `email` (unique, not null)
- `password` (hashed, varchar, not null)
- `role` (`attendee` (default) or `organizer`)
- `created_at` (timestamp)
- `updated_at` (timestamp)

### Events

Each event has an
- `id` (serial, primary key)
- `title` (varchar, not null)
- `description` (text, not null)
- `category` (varchar, not null)
- `date` (timestamp, not null)
- `location` (varchar, not null)
- `total_seats` (number, greater than or equal 0)
- `available_seats` (number, greater than or equal 0)
- `price` (number, greater than or equal 0)
- `organizer_id` (serial, foreign key)
- `created_at` (timestamp)
- `updated_at` (timestamp)

---
- Each event belongs to one organizer. Different events can share a title.

- Capacity must be positive. An event starts with all seats available.
- Available seats must stay between zero and capacity, inclusive.
- The price can be zero but cannot be negative. Store monetary amounts with two decimal places.

### Bookings

Each booking has an
- `id` (serial, primary key)
- `event_id` (serial, foreign key)
- `attendee_id` (serial, foreign key)
- `tickets_booked` (number, greater than or equal 0)
- `total_price` (number, greater than or equal 0)
- `status` (`confirmed` or `cancelled`)
- `created_at` (timestamp)
- `updated_at` (timestamp)

- A booking reserves at least one ticket for one user at one event. A user can book the same event more than once.
- A booking starts as `confirmed` and can change to `cancelled`. These are the only two statuses.
- A confirmed booking reduces availability by the number of tickets booked. Reject a booking if there are too few seats.
- Cancelling a booking restores its seats and keeps the record in the booking history. Exclude cancelled bookings from ticket sales and revenue.
- The booking total equals the number of tickets multiplied by the ticket price **at the time of booking**. Later price changes leave earlier totals unchanged.

All three tables have a primary key named `id` and automatically populated `created_at` and `updated_at` timestamps. All listed fields are required. Refresh `updated_at` whenever a row changes.

---

## Table Relationships

| Relationship | Forward | Reverse | How to read it |
|---|:---:|:---:|---|
| User organizes events | 1:N | N:1 | An organizer can run zero or more events. Each event has one organizer. |
| User makes bookings | 1:N | N:1 | A user can make zero or more bookings. Each booking belongs to one user. |
| Event receives bookings | 1:N | N:1 | An event can have zero or more bookings. Each booking is for one event. |

---

## ERD
[EventHive ERD](https://drawsql.app/teams/pratush-barua/diagrams/l2-assignment-3)

---

## queries.sql Explanation

All four queries are written in the queries.sql file, in order, and each one is labelled with a comment.


### Query 1 · Booking history
---

Return the booking ID, attendee’s name, event ID, event title, ticket quantity, original booking total, and status for every booking. Include cancelled bookings and order by booking ID from lowest to highest.

**Required columns:** `booking_id`, `attendee_name`, `event_id`, `event_title`, `tickets_booked`, `total_price`, `status`

Used `INNER JOIN` across all three tables.


### Query 2 · Events with no booking history
---

Find events that have never received a booking. An event with only cancelled bookings still has booking history. Return the event ID, title, and category in ascending event ID order.

**Required columns:** `event_id`, `title`, `category`

Used `NOT EXISTS`.

### Query 3 · Available tech events
---

Find events in the `tech` category that have at least one available seat and start **on or after 1 February 2027 at 09:00 in Dhaka** (`2027-02-01 09:00:00+06`). Use this fixed cutoff even if you run the query on another day. Return the event ID, title, available seats, and price. Sort by start time, then event ID, both ascending.

**Required columns:** `event_id`, `title`, `available_seats`, `price`

Used `WHERE`, `AND`, and `ORDER BY`.

### Query 4 · Ticket sales and revenue
---

Report only events with **more than two confirmed bookings**. For each qualifying event, show its ID, title, number of confirmed bookings, total tickets sold, and revenue from confirmed bookings. Keep events with the same title separate. Show the highest revenue first. If two events have the same revenue, show the smaller event ID first.

**Required columns:** `event_id`, `title`, `confirmed_bookings`, `tickets_sold`, `revenue`

Used `WHERE`, `GROUP BY`, `HAVING`, `COUNT`, and `SUM`.



## Key Features
- Clean three-table design with proper keys and constraints
- Fee snapshot stored at borrowing time
- Use of INNER JOIN, NOT EXISTS, WHERE, GROUP BY, HAVING, COUNT and SUM
- Queries tested in PostgreSQL against a small sample dataset (5 users, 7 events, 15 bookings)


## Viva Video
[Video submission link](https://drive.google.com/drive/folders/1emqWtEtYa6ecUCnyrTR16gQYpo7yjOKn?usp=sharing) (Google Drive link)

## Conclusion
EventHive shows how a simple event management can be modelled with three related tables and queried with joins, existence checks, filters and grouped reports.
