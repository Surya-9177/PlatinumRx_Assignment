-- 1. User + Last Booked Room
SELECT u.user_id, b.room_no
FROM users u
LEFT JOIN (
    SELECT user_id, room_no,
           ROW_NUMBER() OVER (PARTITION BY user_id ORDER BY booking_date DESC) AS rn
    FROM bookings
) b ON u.user_id = b.user_id AND b.rn = 1;


-- 2. Total Billing Amount for Bookings in Nov 2021
SELECT bc.booking_id,
       SUM(bc.item_quantity * i.item_rate) AS total_amount
FROM bookings b
JOIN booking_commercials bc ON b.booking_id = bc.booking_id
JOIN items i ON bc.item_id = i.item_id
WHERE b.booking_date >= '2021-11-01'
  AND b.booking_date < '2021-12-01'
GROUP BY bc.booking_id;


-- 3. Bills > 1000 in Oct 2021
SELECT bc.bill_id,
       SUM(bc.item_quantity * i.item_rate) AS bill_amount
FROM booking_commercials bc
JOIN items i ON bc.item_id = i.item_id
WHERE bc.bill_date >= '2021-10-01'
  AND bc.bill_date < '2021-11-01'
GROUP BY bc.bill_id
HAVING SUM(bc.item_quantity * i.item_rate) > 1000;


-- 4. Most & Least Ordered Item Each Month of 2021
WITH monthly_qty AS (
    SELECT DATE_TRUNC('month', bc.bill_date) AS month,
           bc.item_id,
           i.item_name,
           SUM(bc.item_quantity) AS total_qty
    FROM booking_commercials bc
    JOIN items i ON bc.item_id = i.item_id
    WHERE bc.bill_date >= '2021-01-01'
      AND bc.bill_date < '2022-01-01'
    GROUP BY DATE_TRUNC('month', bc.bill_date), bc.item_id, i.item_name
),
ranked AS (
    SELECT *,
     RANK() OVER (PARTITION BY month ORDER BY total_qty DESC) AS r_desc,
     RANK() OVER (PARTITION BY month ORDER BY total_qty ASC) AS r_asc
    FROM monthly_qty
)
SELECT month, item_id, item_name, total_qty, 'most_ordered'
FROM ranked
WHERE r_desc = 1

UNION ALL

SELECT month, item_id, item_name, total_qty, 'least_ordered'
FROM ranked
WHERE r_asc = 1;


-- 5. Customers with 2nd Highest Bill of Each Month 2021
WITH bill_amounts AS (
    SELECT b.user_id,
           bc.bill_id,
           DATE_TRUNC('month', bc.bill_date) AS month,
           SUM(bc.item_quantity * i.item_rate) AS bill_amount
    FROM booking_commercials bc
    JOIN items i ON bc.item_id = i.item_id
    JOIN bookings b ON bc.booking_id = b.booking_id
    WHERE bc.bill_date >= '2021-01-01'
      AND bc.bill_date < '2022-01-01'
    GROUP BY b.user_id, bc.bill_id, DATE_TRUNC('month', bc.bill_date)
),
ranked AS (
    SELECT *,
     DENSE_RANK() OVER (PARTITION BY month ORDER BY bill_amount DESC) AS dr
    FROM bill_amounts
)
SELECT month, bill_id, user_id, bill_amount
FROM ranked
WHERE dr = 2;