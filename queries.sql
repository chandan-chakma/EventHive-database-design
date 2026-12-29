-- Query 1: Booking History
select b.id as booking_id, name as attendee_name, event_id,
  title as event_title, tickets_booked, total_price,status 
  from Bookings  as b
inner join Users as u on b.attendee_id=u.id
inner join Events as e on b.event_id = e.id
order by booking_id asc;


-- Query 2 : Events with no booking history
select e.id as event_id,title,category from Events as e
where not exists(
  select * from Bookings as b
  where b.event_id=e.id
) 
  order by event_id asc;


-- Query 3 : Available tech events
select e.id as event_id, title,available_seats,price from Events as e
where category = 'tech' and available_seats>=1 
  and date>= timestamptz '2027-02-01 09:00:00+06'
order by date asc,event_id asc;


-- Query 4: Tickeet sales and revenue
select e.id as event_id,e.title as title,
  count(*) as confirmed_bookings,
  sum(b.tickets_booked) as tickets_sold,
  sum(b.total_price) as revenue
  from Events as e
inner join Bookings as b  on b.event_id=e.id
where b.status='confirmed'
group by e.id,e.title
having count(*)>2
order by revenue desc, event_id asc;


