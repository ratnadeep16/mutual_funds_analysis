
-- ============================================================
-- BLUESTOCK MUTUAL FUNDS ANALYTICS
-- 10 Analytical SQL Queries
-- Database: bluestock_mf.db
-- ============================================================

-- Q1. Top 5 mutual funds by AUM
SELECT
    f.scheme_name,
    f.fund_house,
    f.category,
    p.aum_crore
FROM dim_fund f
JOIN fact_performance p
    ON f.amfi_code = p.amfi_code
ORDER BY p.aum_crore DESC
LIMIT 5;


-- Q2. Top 5 funds by 1-year returns
SELECT
    f.scheme_name,
    f.fund_house,
    f.category,
    p.return_1yr_pct
FROM dim_fund f
JOIN fact_performance p
    ON f.amfi_code = p.amfi_code
ORDER BY p.return_1yr_pct DESC
LIMIT 5;


-- Q3. Average returns by mutual fund category
SELECT
    f.category,
    ROUND(AVG(p.return_1yr_pct), 2) AS avg_1yr_return,
    ROUND(AVG(p.return_3yr_pct), 2) AS avg_3yr_return,
    ROUND(AVG(p.return_5yr_pct), 2) AS avg_5yr_return,
    COUNT(*) AS number_of_funds
FROM dim_fund f
JOIN fact_performance p
    ON f.amfi_code = p.amfi_code
GROUP BY f.category
ORDER BY avg_3yr_return DESC;


-- Q4. Compare fund 3-year returns with benchmark returns
SELECT
    f.scheme_name,
    f.category,
    p.return_3yr_pct,
    p.benchmark_3yr_pct,
    ROUND(
        p.return_3yr_pct - p.benchmark_3yr_pct, 2
    ) AS outperformance_pct
FROM dim_fund f
JOIN fact_performance p
    ON f.amfi_code = p.amfi_code
WHERE p.return_3yr_pct IS NOT NULL
  AND p.benchmark_3yr_pct IS NOT NULL
ORDER BY outperformance_pct DESC;


-- Q5. Monthly SIP inflow trends
SELECT
    d.year,
    d.month,
    d.month_name,
    ROUND(s.sip_inflow_crore, 2) AS sip_inflow_crore,
    s.active_sip_accounts_crore,
    s.new_sip_accounts_lakh,
    s.yoy_growth_pct
FROM fact_sip_inflows s
JOIN dim_date d
    ON s.date_id = d.date_key
ORDER BY d.year, d.month;


-- Q6. Category-wise total net inflows
SELECT
    c.category,
    ROUND(SUM(c.net_inflow_crore), 2) AS total_net_inflow_crore,
    COUNT(*) AS reporting_periods
FROM fact_category_inflows c
GROUP BY c.category
ORDER BY total_net_inflow_crore DESC;


-- Q7. Investor transactions by city tier
SELECT
    city_tier,
    COUNT(*) AS total_transactions,
    ROUND(SUM(amount_inr), 2) AS total_investment_inr,
    ROUND(AVG(amount_inr), 2) AS avg_transaction_inr
FROM fact_transactions
GROUP BY city_tier
ORDER BY total_investment_inr DESC;


-- Q8. Investment patterns by investor age group
SELECT
    age_group,
    COUNT(*) AS total_transactions,
    ROUND(SUM(amount_inr), 2) AS total_investment_inr,
    ROUND(AVG(amount_inr), 2) AS avg_investment_inr
FROM fact_transactions
GROUP BY age_group
ORDER BY total_investment_inr DESC;


-- Q9. Sector-wise portfolio allocation
SELECT
    sector,
    COUNT(*) AS number_of_holdings,
    ROUND(SUM(market_value_cr), 2) AS total_market_value_cr,
    ROUND(AVG(weight_pct), 2) AS avg_portfolio_weight_pct
FROM fact_portfolio_holdings
GROUP BY sector
ORDER BY total_market_value_cr DESC;


-- Q10. NAV growth analysis for each mutual fund
WITH ranked_nav AS (
    SELECT
        n.amfi_code,
        d.full_date,
        n.nav,
        ROW_NUMBER() OVER (
            PARTITION BY n.amfi_code
            ORDER BY d.full_date ASC
        ) AS first_rank,
        ROW_NUMBER() OVER (
            PARTITION BY n.amfi_code
            ORDER BY d.full_date DESC
        ) AS last_rank
    FROM fact_nav n
    JOIN dim_date d
        ON n.date_key = d.date_key
),
nav_summary AS (
    SELECT
        amfi_code,
        MAX(CASE WHEN first_rank = 1 THEN nav END) AS first_nav,
        MAX(CASE WHEN last_rank = 1 THEN nav END) AS latest_nav,
        MAX(CASE WHEN first_rank = 1 THEN full_date END) AS first_date,
        MAX(CASE WHEN last_rank = 1 THEN full_date END) AS latest_date
    FROM ranked_nav
    GROUP BY amfi_code
)
SELECT
    f.scheme_name,
    n.first_date,
    n.latest_date,
    ROUND(n.first_nav, 4) AS first_nav,
    ROUND(n.latest_nav, 4) AS latest_nav,
    ROUND(n.latest_nav - n.first_nav, 4) AS nav_change,
    ROUND(
        ((n.latest_nav - n.first_nav) / n.first_nav) * 100,
        2
    ) AS nav_growth_pct
FROM nav_summary n
JOIN dim_fund f
    ON n.amfi_code = f.amfi_code
WHERE n.first_nav > 0
ORDER BY nav_growth_pct DESC;
