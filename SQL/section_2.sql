-- 1

SELECT
  sales_channel,
  SUM(amount) AS total_revenue
FROM clinic_sales
WHERE YEAR(datetime) = 2021
GROUP BY sales_channel;


-- 2

SELECT
  cs.uid AS customer_id,
  SUM(cs.amount) AS total_spent
FROM clinic_sales cs
WHERE YEAR(cs.datetime) = 2021
GROUP BY cs.uid
ORDER BY total_spent DESC
LIMIT 10;


-- 3

SELECT
  m.month,
  IFNULL(s.revenue, 0) AS revenue,
  IFNULL(e.expense, 0) AS expense,
  IFNULL(s.revenue, 0) - IFNULL(e.expense, 0) AS profit,
  CASE
    WHEN IFNULL(s.revenue, 0) - IFNULL(e.expense, 0) > 0 THEN 'Profitable'
    ELSE 'Not Profitable'
  END AS status
FROM (
  SELECT DATE_FORMAT(datetime, '%Y-%m') AS month
  FROM clinic_sales
  WHERE YEAR(datetime) = :year
  UNION
  SELECT DATE_FORMAT(datetime, '%Y-%m') AS month
  FROM expenses
  WHERE YEAR(datetime) = :year
) m
LEFT JOIN (
  SELECT DATE_FORMAT(datetime, '%Y-%m') AS month, SUM(amount) AS revenue
  FROM clinic_sales
  WHERE YEAR(datetime) = :year
  GROUP BY DATE_FORMAT(datetime, '%Y-%m')
) s ON m.month = s.month
LEFT JOIN (
  SELECT DATE_FORMAT(datetime, '%Y-%m') AS month, SUM(amount) AS expense
  FROM expenses
  WHERE YEAR(datetime) = :year
  GROUP BY DATE_FORMAT(datetime, '%Y-%m')
) e ON m.month = e.month
ORDER BY m.month;



--4 

WITH sales AS (
  SELECT
    cid,
    SUM(amount) AS revenue
  FROM clinic_sales
  WHERE DATE_FORMAT(datetime, '%Y-%m') = :month
  GROUP BY cid
),
expenses AS (
  SELECT
    cid,
    SUM(amount) AS expense
  FROM expenses
  WHERE DATE_FORMAT(datetime, '%Y-%m') = :month
  GROUP BY cid
),
profit_per_clinic AS (
  SELECT
    c.cid,
    c.clinic_name,
    c.city,
    IFNULL(s.revenue, 0) AS revenue,
    IFNULL(e.expense, 0) AS expense,
    IFNULL(s.revenue, 0) - IFNULL(e.expense, 0) AS profit
  FROM clinics c
  LEFT JOIN sales s    ON c.cid = s.cid
  LEFT JOIN expenses e ON c.cid = e.cid
)
SELECT
  city,
  cid,
  clinic_name,
  revenue,
  expense,
  profit
FROM (
  SELECT
    p.*,
    ROW_NUMBER() OVER (PARTITION BY city ORDER BY profit DESC) AS rn
  FROM profit_per_clinic p
) t
WHERE rn = 1
ORDER BY city;


--5 

WITH profit AS (
  SELECT
    c.cid,
    c.clinic_name,
    c.state,
    IFNULL(s.revenue, 0) AS revenue,
    IFNULL(e.expense, 0) AS expense,
    IFNULL(s.revenue, 0) - IFNULL(e.expense, 0) AS profit
  FROM clinics c
  LEFT JOIN (
    SELECT cid, SUM(amount) AS revenue
    FROM clinic_sales
    WHERE DATE_FORMAT(datetime, '%Y-%m') = :month
    GROUP BY cid
  ) s ON c.cid = s.cid
  LEFT JOIN (
    SELECT cid, SUM(amount) AS expense
    FROM expenses
    WHERE DATE_FORMAT(datetime, '%Y-%m') = :month
    GROUP BY cid
  ) e ON c.cid = e.cid
)
SELECT
  state,
  cid,
  clinic_name,
  revenue,
  expense,
  profit
FROM (
  SELECT
    p.*,
    DENSE_RANK() OVER (PARTITION BY state ORDER BY profit ASC) AS r
  FROM profit p
) x
WHERE r = 2
ORDER BY state;
