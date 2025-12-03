-- 1. Revenue by Sales Channel
SELECT sales_channel, SUM(amount) AS revenue
FROM clinic_sales
WHERE EXTRACT(YEAR FROM datetime) = 2021
GROUP BY sales_channel;


-- 2. Top 10 Most Valuable Customers
SELECT cs.uid, c.name, SUM(cs.amount) AS total_spend
FROM clinic_sales cs
LEFT JOIN customer c ON cs.uid = c.uid
WHERE EXTRACT(YEAR FROM cs.datetime) = 2021
GROUP BY cs.uid, c.name
ORDER BY total_spend DESC
LIMIT 10;


-- 3. Month-wise Revenue, Expense, Profit, Status
WITH rev AS (
    SELECT DATE_TRUNC('month', datetime) AS month, SUM(amount) AS revenue
    FROM clinic_sales
    WHERE datetime >= '2021-01-01' AND datetime < '2022-01-01'
    GROUP BY month
),
exp AS (
    SELECT DATE_TRUNC('month', datetime) AS month, SUM(amount) AS expense
    FROM expenses
    WHERE datetime >= '2021-01-01' AND datetime < '2022-01-01'
    GROUP BY month
)
SELECT COALESCE(r.month, e.month) AS month,
       COALESCE(r.revenue, 0) AS revenue,
       COALESCE(e.expense, 0) AS expense,
       COALESCE(r.revenue, 0) - COALESCE(e.expense, 0) AS profit,
       CASE WHEN COALESCE(r.revenue, 0) - COALESCE(e.expense, 0) > 0 
            THEN 'profitable' ELSE 'not-profitable' END AS status
FROM rev r
FULL OUTER JOIN exp e ON r.month = e.month
ORDER BY month;


-- 4. Most Profitable Clinic per City for a Given Month (example: September 2021)
WITH clinic_rev AS (
    SELECT cid, DATE_TRUNC('month', datetime) AS month, SUM(amount) AS revenue
    FROM clinic_sales
    GROUP BY cid, DATE_TRUNC('month', datetime)
),
clinic_exp AS (
    SELECT cid, DATE_TRUNC('month', datetime) AS month, SUM(amount) AS expense
    FROM expenses
    GROUP BY cid, DATE_TRUNC('month', datetime)
),
profit_data AS (
    SELECT c.cid, c.clinic_name, c.city, 
           COALESCE(r.revenue,0) AS revenue,
           COALESCE(e.expense,0) AS expense,
           COALESCE(r.revenue,0)-COALESCE(e.expense,0) AS profit,
           COALESCE(r.month,e.month) AS month
    FROM clinics c
    LEFT JOIN clinic_rev r ON c.cid=r.cid
    LEFT JOIN clinic_exp e ON c.cid=e.cid
)
SELECT city, month, cid, clinic_name, profit
FROM (
    SELECT *,
     ROW_NUMBER() OVER (PARTITION BY city, month ORDER BY profit DESC) AS rn
    FROM profit_data
    WHERE month='2021-09-01'
) t
WHERE rn=1;


-- 5. Second Least Profitable Clinic per State for a Given Month
WITH clinic_rev AS (
    SELECT cid, DATE_TRUNC('month', datetime) AS month, SUM(amount) AS revenue
    FROM clinic_sales
    GROUP BY cid, DATE_TRUNC('month', datetime)
),
clinic_exp AS (
    SELECT cid, DATE_TRUNC('month', datetime) AS month, SUM(amount) AS expense
    FROM expenses
    GROUP BY cid, DATE_TRUNC('month', datetime)
),
profit_data AS (
    SELECT c.cid, c.clinic_name, c.state,
           COALESCE(r.revenue,0) AS revenue,
           COALESCE(e.expense,0) AS expense,
           COALESCE(r.revenue,0)-COALESCE(e.expense,0) AS profit,
           COALESCE(r.month,e.month) AS month
    FROM clinics c
    LEFT JOIN clinic_rev r ON c.cid=r.cid
    LEFT JOIN clinic_exp e ON c.cid=e.cid
)
SELECT state, month, cid, clinic_name, profit
FROM (
    SELECT *,
     ROW_NUMBER() OVER (PARTITION BY state, month ORDER BY profit ASC) AS rn
    FROM profit_data
    WHERE month='2021-09-01'
) t
WHERE rn=2;
