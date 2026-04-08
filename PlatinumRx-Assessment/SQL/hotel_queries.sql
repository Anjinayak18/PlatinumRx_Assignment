-- A1 Last booked room
SELECT user_id, room_no
FROM (
 SELECT user_id, room_no,
 ROW_NUMBER() OVER (PARTITION BY user_id ORDER BY booking_date DESC) rn
 FROM bookings
) t WHERE rn=1;

-- A2 Nov billing
SELECT b.booking_id, SUM(i.item_rate*bc.item_quantity) total_amount
FROM bookings b
JOIN booking_commercials bc ON b.booking_id=bc.booking_id
JOIN items i ON bc.item_id=i.item_id
WHERE b.booking_date >= '2021-11-01' AND b.booking_date < '2021-12-01'
GROUP BY b.booking_id;

-- A3 Oct bills >1000
SELECT bc.bill_id, SUM(i.item_rate*bc.item_quantity) bill_amount
FROM booking_commercials bc
JOIN items i ON bc.item_id=i.item_id
WHERE bc.bill_date >= '2021-10-01' AND bc.bill_date < '2021-11-01'
GROUP BY bc.bill_id
HAVING SUM(i.item_rate*bc.item_quantity) > 1000;

-- A4 most & least items
WITH agg AS (
 SELECT DATE_FORMAT(bill_date,'%Y-%m') m,item_id,SUM(item_quantity) qty
 FROM booking_commercials
 WHERE YEAR(bill_date)=2021
 GROUP BY m,item_id
),
r AS (
 SELECT *, RANK() OVER(PARTITION BY m ORDER BY qty DESC) r1,
 RANK() OVER(PARTITION BY m ORDER BY qty ASC) r2
 FROM agg
)
SELECT * FROM r WHERE r1=1 OR r2=1;

-- A5 second highest bill
WITH b AS (
 SELECT DATE_FORMAT(bc.bill_date,'%Y-%m') m,
 b.user_id, bc.bill_id,
 SUM(i.item_rate*bc.item_quantity) amt
 FROM booking_commercials bc
 JOIN bookings b ON bc.booking_id=b.booking_id
 JOIN items i ON bc.item_id=i.item_id
 WHERE YEAR(bc.bill_date)=2021
 GROUP BY m,bc.bill_id,b.user_id
),
r AS (
 SELECT *, DENSE_RANK() OVER(PARTITION BY m ORDER BY amt DESC) rnk
 FROM b
)
SELECT * FROM r WHERE rnk=2;
