select * from bookings

drop view total_bookings

create view total_view as
select sum(booking_amount) as tot_amount, max(nights_booked) as night_book from bookings

select * from total_view -- 6490520	14

create table total_table as
select sum(booking_amount) as tot_amount, max(nights_booked) as night_book from bookings

select * from total_table --6490520	14

update bookings
set booking_amount = 600 
where booking_id='ef0bd262-f88d-477f-aeba-9c69cc72c051'

create secure view total_secure_view as
select sum(booking_amount) as tot_amount, max(nights_booked) as night_book from bookings
