# EventHive — Database Design & SQL Queries

> This shows the shape of a complete submission. It uses a different topic (a library) from your assignment (EventHive), so do not copy its tables or queries. Build your own for EventHive.

## Project Overview
An EventHive organizer wants to know which events have never received a booking and how much each popular event has earned. One booking can cover several tickets, and a cancellation releases seats. Your reports need to account for both rules.

Create a fresh PostgreSQL database using the requirements below. No backend or deployment is required.

By the end of this assignment, you should be able to model relationships in an entity relationship diagram (ERD), write four SQL reports, and explain how your design affects the results.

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

---

### Query 1: INNER JOIN
Requirement:  
Show every loan with the member's name and the book's title, oldest loan first.

Explanation:  
The loans table is joined to members through member_id and to books through book_id, both with INNER JOIN.  
Every loan has a valid member and a valid book because of the foreign keys, so no loan is lost.  
Returned and still-borrowed loans both appear, and ORDER BY loan ID gives the required order.

---

### Query 2: NOT EXISTS
Requirement:  
Find books that have never been borrowed.

Explanation:  
For each book, the inner SELECT looks for any row in loans that points to it.  
NOT EXISTS keeps the book only when that search finds nothing.  
A book whose only loan was already returned still has history, so it is not listed.

---

### Query 3: WHERE
Requirement:  
List programming books published in 2020 or later that still have a free copy.

Explanation:  
Three conditions are joined with AND: the category is programming, the published year is 2020 or later (2020 itself is included), and available_copies is above zero.  
A new book with no free copy is filtered out.  
The result is sorted by published year, then by book ID.

---

### Query 4: GROUP BY and HAVING
Requirement:  
Find books returned more than twice and show how many returned loans each has and the fees earned from them.

Explanation:  
WHERE removes loans that are still out before the grouping happens, because WHERE filters rows.  
GROUP BY book ID makes one group per book, which keeps two books with the same title separate.  
HAVING then removes groups with two or fewer returned loans, because HAVING filters groups after COUNT and SUM are calculated.  
The result is sorted by fees earned (highest first), then by book ID.

---

## Key Features
- Clean three-table design with proper keys and constraints
- Fee snapshot stored at borrowing time
- Use of INNER JOIN, NOT EXISTS, WHERE, GROUP BY, HAVING, COUNT and SUM
- Queries tested in PostgreSQL against a small sample dataset (5 members, 7 books, 15 loans)

---

## Viva Video
Your video submission link (Google Drive link or YouTube video link: unlisted or public. Make sure the link is publicly accessible, then paste it here)

---

## Conclusion
BookNest shows how a simple library can be modelled with three related tables and queried with joins, existence checks, filters and grouped reports.
