-- Mobile customer churn: key questions in SQL (SQLite)
-- Table: customers (one row per customer, churned = 1 if the customer left)

-- Q1. Churn rate by tenure band: the one-year cliff
SELECT
    CASE
        WHEN MonthsInService <= 10 THEN '01. 0-10 months'
        WHEN MonthsInService <= 12 THEN '02. 11-12 months'
        WHEN MonthsInService <= 24 THEN '03. 13-24 months'
        ELSE '04. 25+ months'
    END                                  AS tenure_band,
    COUNT(*)                             AS customers,
    ROUND(100.0 * AVG(churned), 1)       AS churn_rate_pct
FROM customers
GROUP BY tenure_band
ORDER BY tenure_band;

-- Q2. Churn by phone age, with the change from the previous band (LAG)
WITH phone AS (
    SELECT
        CASE
            WHEN phone_age_months < 6  THEN '01. < 6 months'
            WHEN phone_age_months < 12 THEN '02. 6-12 months'
            WHEN phone_age_months < 18 THEN '03. 12-18 months'
            WHEN phone_age_months < 24 THEN '04. 18-24 months'
            ELSE '05. 24+ months'
        END                              AS phone_age_band,
        churned
    FROM customers
    WHERE phone_age_months IS NOT NULL
)
SELECT
    phone_age_band,
    COUNT(*)                                                   AS customers,
    ROUND(100.0 * AVG(churned), 1)                             AS churn_rate_pct,
    ROUND(100.0 * AVG(churned)
          - LAG(100.0 * AVG(churned)) OVER (ORDER BY phone_age_band), 1) AS change_vs_previous_pp
FROM phone
GROUP BY phone_age_band
ORDER BY phone_age_band;

-- Q3. Service areas with the highest churn (at least 300 customers)
WITH areas AS (
    SELECT ServiceArea,
           COUNT(*)                       AS customers,
           ROUND(100.0 * AVG(churned), 1) AS churn_rate_pct
    FROM customers
    WHERE ServiceArea IS NOT NULL
    GROUP BY ServiceArea
    HAVING COUNT(*) >= 300
)
SELECT *,
       RANK() OVER (ORDER BY churn_rate_pct DESC) AS risk_rank
FROM areas
ORDER BY risk_rank
LIMIT 5;

-- Q4. Customers who called the retention team: churn and revenue at risk
WITH groups AS (
    SELECT
        CASE WHEN MadeCallToRetentionTeam = 1 THEN 'Called retention team' ELSE 'Did not call' END AS grp,
        churned,
        MonthlyRevenue
    FROM customers
)
SELECT grp,
       COUNT(*)                                                   AS customers,
       ROUND(100.0 * AVG(churned), 1)                             AS churn_rate_pct,
       ROUND(AVG(MonthlyRevenue), 2)                              AS avg_monthly_revenue,
       ROUND(SUM(CASE WHEN churned = 1 THEN MonthlyRevenue END), 0) AS monthly_revenue_lost
FROM groups
GROUP BY grp;
