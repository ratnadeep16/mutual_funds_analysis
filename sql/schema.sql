-- =====================================================
-- BLUESTOCK MUTUAL FUND DATA WAREHOUSE
-- Day 2: SQLite Star Schema
-- =====================================================

PRAGMA foreign_keys = ON;

-- =====================================================
-- 1. DIMENSION: FUND
-- =====================================================

CREATE TABLE IF NOT EXISTS dim_fund (
    amfi_code INTEGER PRIMARY KEY,
    fund_house TEXT NOT NULL,
    scheme_name TEXT NOT NULL,
    category TEXT,
    sub_category TEXT,
    plan TEXT,
    launch_date TEXT,
    benchmark TEXT,
    expense_ratio_pct REAL,
    exit_load_pct REAL,
    min_sip_amount INTEGER,
    min_lumpsum_amount INTEGER,
    fund_manager TEXT,
    risk_category TEXT,
    sebi_category_code TEXT
);

-- =====================================================
-- 2. DIMENSION: DATE
-- =====================================================

CREATE TABLE IF NOT EXISTS dim_date (
    date_id INTEGER PRIMARY KEY,
    full_date TEXT NOT NULL UNIQUE,
    day INTEGER NOT NULL,
    month INTEGER NOT NULL,
    month_name TEXT NOT NULL,
    quarter INTEGER NOT NULL,
    year INTEGER NOT NULL
);

-- =====================================================
-- 3. FACT: NAV HISTORY
-- =====================================================

CREATE TABLE IF NOT EXISTS fact_nav (
    nav_id INTEGER PRIMARY KEY AUTOINCREMENT,
    amfi_code INTEGER NOT NULL,
    date_id INTEGER NOT NULL,
    nav REAL NOT NULL,

    FOREIGN KEY (amfi_code)
        REFERENCES dim_fund(amfi_code),

    FOREIGN KEY (date_id)
        REFERENCES dim_date(date_id),

    UNIQUE (amfi_code, date_id)
);

-- =====================================================
-- 4. FACT: INVESTOR TRANSACTIONS
-- =====================================================

CREATE TABLE IF NOT EXISTS fact_transactions (
    transaction_id INTEGER PRIMARY KEY AUTOINCREMENT,
    investor_id TEXT NOT NULL,
    amfi_code INTEGER NOT NULL,
    date_id INTEGER NOT NULL,
    transaction_type TEXT,
    amount_inr INTEGER,
    state TEXT,
    city TEXT,
    city_tier TEXT,
    age_group TEXT,
    gender TEXT,
    annual_income_lakh REAL,
    payment_mode TEXT,
    kyc_status TEXT,

    FOREIGN KEY (amfi_code)
        REFERENCES dim_fund(amfi_code),

    FOREIGN KEY (date_id)
        REFERENCES dim_date(date_id)
);

-- =====================================================
-- 5. FACT: SCHEME PERFORMANCE
-- =====================================================

CREATE TABLE IF NOT EXISTS fact_performance (
    performance_id INTEGER PRIMARY KEY AUTOINCREMENT,
    amfi_code INTEGER NOT NULL,
    return_1yr_pct REAL,
    return_3yr_pct REAL,
    return_5yr_pct REAL,
    benchmark_3yr_pct REAL,
    alpha REAL,
    beta REAL,
    sharpe_ratio REAL,
    sortino_ratio REAL,
    std_dev_ann_pct REAL,
    max_drawdown_pct REAL,
    aum_crore INTEGER,
    expense_ratio_pct REAL,
    morningstar_rating INTEGER,
    risk_grade TEXT,
    return_1yr_pct_anomaly INTEGER,
    return_3yr_pct_anomaly INTEGER,
    return_5yr_pct_anomaly INTEGER,
    benchmark_3yr_pct_anomaly INTEGER,

    FOREIGN KEY (amfi_code)
        REFERENCES dim_fund(amfi_code),

    UNIQUE (amfi_code)
);

-- =====================================================
-- 6. FACT: FUND HOUSE AUM
-- =====================================================

CREATE TABLE IF NOT EXISTS fact_aum (
    aum_id INTEGER PRIMARY KEY AUTOINCREMENT,
    date_id INTEGER NOT NULL,
    fund_house TEXT NOT NULL,
    aum_lakh_crore REAL,
    aum_crore INTEGER,
    num_schemes INTEGER,

    FOREIGN KEY (date_id)
        REFERENCES dim_date(date_id),

    UNIQUE (date_id, fund_house)
);

-- =====================================================
-- 7. FACT: BENCHMARK INDICES
-- =====================================================

CREATE TABLE IF NOT EXISTS fact_benchmark_indices (
    benchmark_id INTEGER PRIMARY KEY AUTOINCREMENT,
    date_id INTEGER NOT NULL,
    index_name TEXT NOT NULL,
    close_value REAL NOT NULL,

    FOREIGN KEY (date_id)
        REFERENCES dim_date(date_id),

    UNIQUE (date_id, index_name)
);

-- =====================================================
-- 8. FACT: CATEGORY INFLOWS
-- =====================================================

CREATE TABLE IF NOT EXISTS fact_category_inflows (
    inflow_id INTEGER PRIMARY KEY AUTOINCREMENT,
    date_id INTEGER NOT NULL,
    category TEXT NOT NULL,
    net_inflow_crore REAL,

    FOREIGN KEY (date_id)
        REFERENCES dim_date(date_id),

    UNIQUE (date_id, category)
);

-- =====================================================
-- 9. FACT: INDUSTRY FOLIO COUNT
-- =====================================================

CREATE TABLE IF NOT EXISTS fact_industry_folios (
    folio_id INTEGER PRIMARY KEY AUTOINCREMENT,
    date_id INTEGER NOT NULL,
    total_folios_crore REAL,
    equity_folios_crore REAL,
    debt_folios_crore REAL,
    hybrid_folios_crore REAL,
    others_folios_crore REAL,

    FOREIGN KEY (date_id)
        REFERENCES dim_date(date_id),

    UNIQUE (date_id)
);

-- =====================================================
-- 10. FACT: MONTHLY SIP INFLOWS
-- =====================================================

CREATE TABLE IF NOT EXISTS fact_sip_inflows (
    sip_id INTEGER PRIMARY KEY AUTOINCREMENT,
    date_id INTEGER NOT NULL UNIQUE,
    sip_inflow_crore INTEGER,
    active_sip_accounts_crore REAL,
    new_sip_accounts_lakh REAL,
    sip_aum_lakh_crore REAL,
    yoy_growth_pct REAL,

    FOREIGN KEY (date_id)
        REFERENCES dim_date(date_id)
);

-- =====================================================
-- 11. FACT: PORTFOLIO HOLDINGS
-- =====================================================

CREATE TABLE IF NOT EXISTS fact_portfolio_holdings (
    holding_id INTEGER PRIMARY KEY AUTOINCREMENT,
    amfi_code INTEGER NOT NULL,
    stock_symbol TEXT NOT NULL,
    stock_name TEXT,
    sector TEXT,
    weight_pct REAL,
    market_value_cr REAL,
    current_price_inr REAL,
    date_id INTEGER NOT NULL,

    FOREIGN KEY (amfi_code)
        REFERENCES dim_fund(amfi_code),

    FOREIGN KEY (date_id)
        REFERENCES dim_date(date_id),

    UNIQUE (amfi_code, stock_symbol, date_id)
);

-- =====================================================
-- INDEXES FOR QUERY PERFORMANCE
-- =====================================================

CREATE INDEX IF NOT EXISTS idx_nav_fund
ON fact_nav(amfi_code);

CREATE INDEX IF NOT EXISTS idx_nav_date
ON fact_nav(date_id);

CREATE INDEX IF NOT EXISTS idx_transactions_fund
ON fact_transactions(amfi_code);

CREATE INDEX IF NOT EXISTS idx_transactions_date
ON fact_transactions(date_id);

CREATE INDEX IF NOT EXISTS idx_transactions_state
ON fact_transactions(state);

CREATE INDEX IF NOT EXISTS idx_holdings_fund
ON fact_portfolio_holdings(amfi_code);

CREATE INDEX IF NOT EXISTS idx_performance_fund
ON fact_performance(amfi_code);

-- =====================================================
-- END OF SCHEMA
-- =====================================================