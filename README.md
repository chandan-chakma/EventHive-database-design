# B8A3 - EventHive Database Design and SQL Queries

This repository contains my submission work for **B8A3: EventHive - Database Design & SQL Queries** using PostgreSQL.

The assignment models users, events, and bookings. It also tests:

- Entity relationship diagram (ERD) design
- PostgreSQL table constraints
- Four SQL reports
- Booking history
- Cancelled booking handling
- Available seats
- Ticket sales and revenue

No backend or deployment is required.

## Submission links

- [EventHive ERD diagram](https://drive.google.com/file/d/1nDRbHq6EaOdpF7Jv2GEDYX5ADOl7YImG/view?usp=sharing)
- [Four PostgreSQL queries](./queries.sql)
- [Assignment requirements](./assignment_requirment.md)
- [Sample data and expected results](./Sample_data_and_expected_query_results)
- Viva video: **Add your recorded viva video link here**

## Database

The PostgreSQL database is named:

```text
eventhive
```

The database contains three tables:

```text
users
events
bookings
```

## Table relationships

## Table drawings

### USERS table

| Field | PostgreSQL type | Key | Constraints |
|---|---|---|---|
| id | SERIAL | PK | PRIMARY KEY; automatically generated |
| name | VARCHAR(50) | - | NOT NULL |
| email | VARCHAR(50) | - | UNIQUE; NOT NULL |
| password_hashed | TEXT | - | NOT NULL |
| role | VARCHAR(20) | - | NOT NULL; DEFAULT 'attendee'; CHECK role IN ('attendee', 'organizer') |
| created_at | TIMESTAMPTZ | - | NOT NULL; DEFAULT now() |
| updated_at | TIMESTAMPTZ | - | NOT NULL; DEFAULT now(); refresh on UPDATE |

### EVENTS table

| Field | PostgreSQL type | Key | Constraints |
|---|---|---|---|
| id | SERIAL | PK | PRIMARY KEY; automatically generated |
| title | VARCHAR(100) | - | NOT NULL |
| description | TEXT | - | NOT NULL |
| category | VARCHAR(80) | - | NOT NULL |
| "date" | TIMESTAMPTZ | - | NOT NULL; stores date and time |
| location | VARCHAR(40) | - | NOT NULL |
| total_seats | INTEGER | - | NOT NULL; CHECK total_seats > 0 |
| available_seats | INTEGER | - | NOT NULL; CHECK available_seats >= 0 AND available_seats <= total_seats |
| price | NUMERIC(10,2) | - | NOT NULL; CHECK price >= 0; two decimal places |
| organizer_id | INTEGER | FK | NOT NULL; REFERENCES users(id) |
| created_at | TIMESTAMPTZ | - | NOT NULL; DEFAULT now() |
| updated_at | TIMESTAMPTZ | - | NOT NULL; DEFAULT now(); refresh on UPDATE |

### BOOKINGS table

| Field | PostgreSQL type | Key | Constraints |
|---|---|---|---|
| id | SERIAL | PK | PRIMARY KEY; automatically generated |
| event_id | INTEGER | FK | NOT NULL; REFERENCES events(id) |
| attendee_id | INTEGER | FK | NOT NULL; REFERENCES users(id) |
| tickets_booked | INTEGER | - | NOT NULL; CHECK tickets_booked >= 1 |
| total_price | NUMERIC(10,2) | - | NOT NULL; CHECK total_price >= 0; two decimal places |
| status | VARCHAR(20) | - | NOT NULL; DEFAULT 'confirmed'; CHECK status IN ('confirmed', 'cancelled') |
| created_at | TIMESTAMPTZ | - | NOT NULL; DEFAULT now() |
| updated_at | TIMESTAMPTZ | - | NOT NULL; DEFAULT now(); refresh on UPDATE |

### ERD diagram

![EventHive ERD](./ERD.drawio.png)

### ERD relationship explanation

#### USERS to EVENTS: organizer relationship

```text
USERS 1:N EVENTS
```

- One organizer user can organize zero or more events.
- Each event has exactly one organizer.
- The relationship is implemented by:
  ```text
  events.organizer_id -> users.id
  ```
- The reverse relationship is:
  ```text
  EVENTS N:1 USERS
  ```
- This relationship is only for organizing events.

#### USERS to BOOKINGS: user makes bookings

```text
USERS 1:N BOOKINGS
```

- One user can make zero or more bookings.
- Each booking belongs to exactly one user.
- The relationship is implemented by:
  ```text
  bookings.attendee_id -> users.id
  ```
- The reverse relationship is:
  ```text
  BOOKINGS N:1 USERS
  ```
- Both attendee-role users and organizer-role users can make bookings.

#### EVENTS to BOOKINGS: event receives bookings

```text
EVENTS 1:N BOOKINGS
```

- One event can receive zero or more bookings.
- Each booking is for exactly one event.
- The relationship is implemented by:
  ```text
  bookings.event_id -> events.id
  ```
- The reverse relationship is:
  ```text
  BOOKINGS N:1 EVENTS
  ```

#### Attendance is M:N

The attendance relationship is:

```text
USERS M:N EVENTS
```

A user can attend many events, and an event can have many attendees. The ERD does not draw a direct USERS-to-EVENTS attendance line. Instead, attendance is represented through BOOKINGS:

```text
USERS 1:N BOOKINGS
EVENTS 1:N BOOKINGS
```

The organizer relationship is separate:

```text
USERS 1:N EVENTS
```

## Database setup

1. Create a fresh PostgreSQL database named `eventhive`.
2. Connect to the `eventhive` database.
3. Create the `users`, `events`, and `bookings` tables in that order.
4. Insert the sample users, events, and bookings.
5. Run [queries.sql](./queries.sql) to test the four reports.

When the sample event IDs are used, the event IDs must be:

```text
101, 102, 103, 104, 105, 106, 107
```

The sample bookings refer to those event IDs.

## SQL reports

### Query 1 - Booking history

Returns every booking, including cancelled bookings:

- Booking ID
- Attendee name
- Event ID
- Event title
- Tickets booked
- Original booking total
- Booking status

It uses `INNER JOIN` across USERS, EVENTS, and BOOKINGS and orders by booking ID ascending.

#### Query 1 result

| booking_id | attendee_name | event_id | event_title | tickets_booked | total_price | status |
|---:|---|---:|---|---:|---:|---|
| 1 | Nadia Islam | 1 | SQL Bootcamp | 2 | 1000.00 | confirmed |
| 2 | Arif Rahman | 2 | Acoustic Night | 4 | 3200.00 | confirmed |
| 3 | Sami Khan | 1 | SQL Bootcamp | 1 | 500.00 | confirmed |
| 4 | Nadia Islam | 4 | SQL Bootcamp | 1 | 300.00 | confirmed |
| 5 | Nadia Islam | 2 | Acoustic Night | 1 | 800.00 | cancelled |
| 6 | Jui Roy | 1 | SQL Bootcamp | 3 | 1500.00 | confirmed |
| 7 | Arif Rahman | 4 | SQL Bootcamp | 2 | 600.00 | confirmed |
| 8 | Farah Ahmed | 2 | Acoustic Night | 1 | 800.00 | confirmed |
| 9 | Jui Roy | 4 | SQL Bootcamp | 1 | 350.00 | confirmed |
| 10 | Arif Rahman | 6 | Cloud Basics | 2 | 500.00 | cancelled |
| 11 | Nadia Islam | 4 | SQL Bootcamp | 2 | 700.00 | confirmed |
| 12 | Arif Rahman | 1 | SQL Bootcamp | 2 | 1000.00 | cancelled |
| 13 | Nadia Islam | 7 | Photo Walk | 2 | 1200.00 | confirmed |
| 14 | Jui Roy | 7 | Photo Walk | 2 | 1200.00 | confirmed |
| 15 | Farah Ahmed | 7 | Photo Walk | 1 | 600.00 | confirmed |

#### Query 1 explanation

The query starts from `bookings`, because every output row represents one booking.

It joins `users` using:

```text
bookings.attendee_id = users.id
```

This retrieves the name of the user who made the booking.

It joins `events` using:

```text
bookings.event_id = events.id
```

This retrieves the event ID and event title.

The query does not filter by status, so cancelled bookings are also returned. Booking 5, booking 10, and booking 12 are cancelled, but they still appear in the history.

The result is ordered by `booking_id ASC`, so the booking IDs appear from 1 to 15.

### Query 2 - Events with no booking history

Returns events that have never received any booking:

- Event ID
- Event title
- Category

It uses `NOT EXISTS`. An event with only cancelled bookings still has booking history.

#### Query 2 result

| event_id | title | category |
|---:|---|---|
| 3 | Git Workshop | tech |
| 5 | Design Lab | workshop |

#### Query 2 explanation

The outer query reads each event from `events`.

The subquery checks:

```text
Does any booking row exist for this event?
```

The condition:

```sql
b.event_id = e.id
```

matches booking rows to the current event.

If a booking exists, `EXISTS` is true and `NOT EXISTS` is false, so the event is excluded.

If no booking exists, `NOT EXISTS` is true and the event is included.

The current result contains:

```text
Event 3: Git Workshop
Event 5: Design Lab
```

Therefore, both events have no booking history.

The result does not include Event 1, 2, 4, 6, or 7 because those events have at least one booking row.

An event with only cancelled bookings would still have booking history. `NOT EXISTS` checks whether any booking row exists; it does not check whether the booking status is confirmed.

The sample expected result uses event IDs 103 and 105. With the current event IDs 1–7, the corresponding no-booking events are 3 and 5.

### Query 3 - Available tech events

Returns tech events that:

- Have at least one available seat
- Start on or after `2027-02-01 09:00:00+06`

It uses `WHERE`, `AND`, and `ORDER BY`.

#### Query 3 result

| event_id | title | available_seats | price |
|---:|---|---:|---:|
| 3 | Git Workshop | 20 | 0.00 |
| 1 | SQL Bootcamp | 6 | 500.00 |

#### Query 3 explanation

The query filters the events using three conditions:

```text
category = 'tech'
available_seats >= 1
"date" >= 2027-02-01 09:00:00+06
```

The category condition keeps only tech events.

The available-seat condition keeps only events with at least one seat:

```text
available_seats >= 1
```

The cutoff condition keeps events that start at or after:

```text
2027-02-01 09:00:00+06
```

Event 3, Git Workshop, starts exactly at the cutoff time:

```text
2027-02-01 09:00:00+06
```

It is included because the condition uses:

```text
>=
```

Event 1, SQL Bootcamp, starts later and has 6 available seats, so it is also included.

The output is sorted by:

```text
date ascending
event_id ascending
```

Git Workshop appears first because it starts exactly at the cutoff. SQL Bootcamp appears second because it starts later.

The sample expected result uses event IDs 103 and 101. With the current event IDs 1–7, the corresponding events are 3 and 1.

### Query 4 - Ticket sales and revenue

Returns only events with more than two confirmed bookings:

- Event ID
- Event title
- Number of confirmed bookings
- Tickets sold
- Revenue

It uses `WHERE`, `GROUP BY`, `HAVING`, `COUNT`, and `SUM`.

The output is sorted by revenue descending. If revenue is equal, the smaller event ID comes first.

#### Query 4 result

| event_id | title | confirmed_bookings | tickets_sold | revenue |
|---:|---|---:|---:|---:|
| 1 | SQL Bootcamp | 3 | 6 | 3000.00 |
| 7 | Photo Walk | 3 | 5 | 3000.00 |
| 4 | SQL Bootcamp | 4 | 6 | 1950.00 |

#### Query 4 explanation

The query joins `events` to `bookings` using:

```text
bookings.event_id = events.id
```

The WHERE clause keeps only confirmed booking rows:

```sql
WHERE b.status = 'confirmed'
```

Cancelled bookings are excluded from the count, ticket sales, and revenue.

The query groups rows by event:

```sql
GROUP BY e.id, e.title
```

This keeps events with the same title separate. Event 1 and Event 4 both have the title SQL Bootcamp, but they are separate event groups.

The aggregate values are:

```sql
COUNT(*) AS confirmed_bookings
SUM(b.tickets_booked) AS tickets_sold
SUM(b.total_price) AS revenue
```

`COUNT(*)` counts confirmed booking rows for each event.

`SUM(b.tickets_booked)` adds the ticket quantities for confirmed bookings.

`SUM(b.total_price)` adds the original booking totals for confirmed bookings.

The HAVING clause keeps only event groups with more than two confirmed bookings:

```sql
HAVING COUNT(*) > 2
```

The output is sorted by:

```text
revenue descending
event_id ascending
```

Event 1 and Event 7 both earn 3000.00. The smaller event ID appears first, so Event 1 appears before Event 7.

Event 4 earns 1950.00 and appears after the two 3000.00 events.

The sample expected result uses event IDs 101, 107, and 104. With the current event IDs 1–7, the corresponding events are 1, 7, and 4.

## Business rules

- Email addresses are unique.
- A user role is either `attendee` or `organizer`.
- `attendee` is the default role.
- Both roles can make bookings.
- An organizer cannot book an event that they organize.
- An event starts with all seats available.
- Available seats must stay between zero and total capacity, inclusive.
- A confirmed booking reduces available seats.
- A cancellation restores available seats.
- A cancelled booking remains in booking history.
- Cancelled bookings are excluded from ticket sales and revenue.
- A booking total snapshots the event price at booking time.
- Later event price changes do not change earlier booking totals.
- `updated_at` should refresh whenever a row changes.

## Viva video

The viva video should answer all four questions:

1. Primary keys
2. Foreign keys
3. WHERE vs HAVING
4. INNER JOIN vs LEFT JOIN

Each answer should last 2-4 minutes and keep the face visible throughout.

Viva video link: **Add your recorded video link here**

## Files

- `README.md` - Project overview and submission links
- `queries.sql` - Four PostgreSQL report queries
- `assignment_requirment.md` - Assignment requirements
- `Sample_data_and_expected_query_results` - Sample data and expected outputs
- `eventhive_erd.drawio` - Local ERD source file

## Notes

- The Google Drive ERD link is the shared diagram used for submission.
- The local `eventhive_erd.drawio` file is the editable diagram source.
- The query file contains only the four required report queries.
- The database setup and sample data are tested separately from `queries.sql`.
