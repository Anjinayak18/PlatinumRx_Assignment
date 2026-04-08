-- B1 revenue per channel
SELECT sales_channel, SUM(amount) revenue
FROM clinic_sales
WHERE YEAR(datetime)=2021
GROUP BY sales_channel;

-- B2 top customers
SELECT uid, SUM(amount) total
FROM clinic_sales
WHERE YEAR(datetime)=2021
GROUP BY uid
ORDER BY total DESC
LIMIT 10;

-- B3 monthly profit
WITH r AS (
 SELECT DATE_FORMAT(datetime,'%Y-%m') m,SUM(amount) rev
 FROM clinic_sales WHERE YEAR(datetime)=2021 GROUP BY m
),
e AS (
 SELECT DATE_FORMAT(datetime,'%Y-%m') m,SUM(amount) exp
 FROM expenses WHERE YEAR(datetime)=2021 GROUP BY m
)
SELECT r.m, r.rev, COALESCE(e.exp,0) exp,
r.rev-COALESCE(e.exp,0) profit,
CASE WHEN r.rev-COALESCE(e.exp,0)>0 THEN 'profitable'
ELSE 'not-profitable' END status
FROM r LEFT JOIN e ON r.m=e.m;

-- B4 most profitable clinic per city
WITH p AS (
 SELECT c.city, cs.cid,
 SUM(cs.amount)-COALESCE(SUM(e.amount),0) profit
 FROM clinic_sales cs
 JOIN clinics c ON cs.cid=c.cid
 LEFT JOIN expenses e ON cs.cid=e.cid
 AND DATE_FORMAT(cs.datetime,'%Y-%m')=DATE_FORMAT(e.datetime,'%Y-%m')
 WHERE DATE_FORMAT(cs.datetime,'%Y-%m')='2021-09'
 GROUP BY c.city,cs.cid
),
r AS (
 SELECT *, RANK() OVER(PARTITION BY city ORDER BY profit DESC) rnk
 FROM p
)
SELECT * FROM r WHERE rnk=1;

-- B5 second least profitable clinic
WITH p AS (
 SELECT c.state, cs.cid,
 SUM(cs.amount)-COALESCE(SUM(e.amount),0) profit
 FROM clinic_sales cs
 JOIN clinics c ON cs.cid=c.cid
 LEFT JOIN expenses e ON cs.cid=e.cid
 AND DATE_FORMAT(cs.datetime,'%Y-%m')=DATE_FORMAT(e.datetime,'%Y-%m')
 WHERE DATE_FORMAT(cs.datetime,'%Y-%m')='2021-09'
 GROUP BY c.state,cs.cid
),
r AS (
 SELECT *, RANK() OVER(PARTITION BY state ORDER BY profit ASC) rnk
 FROM p
)
SELECT * FROM r WHERE rnk=2;
