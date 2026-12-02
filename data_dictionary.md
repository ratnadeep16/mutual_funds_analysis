\# Bluestock Mutual Funds Analytics — Data Dictionary



\## Project Overview



This project analyzes mutual fund data using SQLite and SQL.



\- Database: `bluestock\_mf.db`

\- Database type: SQLite

\- Total database tables: 11

\- Source datasets: 10 cleaned CSV files

\- Total records across database tables: 107,414



\## 1. Dimension Tables



\### dim\_fund

Stores mutual fund scheme information.



| Column | Description |

|---|---|

| amfi\_code | Unique AMFI scheme identifier; primary key |

| fund\_house | Mutual fund company |

| scheme\_name | Name of the mutual fund scheme |

| category | Fund category |

| sub\_category | Fund subcategory |

| plan | Direct or regular plan |

| launch\_date | Scheme launch date |

| benchmark | Scheme benchmark index |

| expense\_ratio\_pct | Expense ratio percentage |

| exit\_load\_pct | Exit load percentage |

| min\_sip\_amount | Minimum SIP investment |

| min\_lumpsum\_amount | Minimum lump-sum investment |

| fund\_manager | Fund manager name |

| risk\_category | Risk classification |

| sebi\_category\_code | SEBI category code |



\### dim\_date

Stores calendar information used for time-based analysis.



| Column | Description |

|---|---|

| date\_key | Unique date identifier; primary key |

| full\_date | Complete calendar date |

| day | Day of the month |

| month | Month number |

| month\_name | Month name |

| quarter | Calendar quarter |

| year | Calendar year |



\## 2. Fact Tables



\### fact\_nav

Stores historical Net Asset Value (NAV) observations.



| Column | Description |

|---|---|

| amfi\_code | Fund identifier; foreign key to dim\_fund |

| date\_key | Date identifier; foreign key to dim\_date |

| nav | Net Asset Value |



\### fact\_transactions

Stores investor mutual fund transactions.



| Column | Description |

|---|---|

| transaction\_id | Unique transaction identifier; primary key |

| investor\_id | Investor identifier |

| date\_key | Transaction date identifier |

| amfi\_code | Fund identifier |

| transaction\_type | Type of transaction |

| amount\_inr | Transaction amount in INR |

| state | Investor's state |

| city | Investor's city |

| city\_tier | City classification |

| age\_group | Investor age group |

| gender | Investor gender |

| annual\_income\_lakh | Annual income in lakh |

| payment\_mode | Payment method |

| kyc\_status | KYC verification status |



\### fact\_performance

Stores mutual fund performance and risk metrics.



| Column | Description |

|---|---|

| amfi\_code | Fund identifier; primary key and foreign key |

| return\_1yr\_pct | One-year return percentage |

| return\_3yr\_pct | Three-year return percentage |

| return\_5yr\_pct | Five-year return percentage |

| benchmark\_3yr\_pct | Three-year benchmark return |

| alpha | Alpha performance metric |

| beta | Beta risk metric |

| sharpe\_ratio | Risk-adjusted return metric |

| sortino\_ratio | Downside risk-adjusted return metric |

| std\_dev\_ann\_pct | Annualized standard deviation |

| max\_drawdown\_pct | Maximum drawdown percentage |

| aum\_crore | Assets under management in crore |

| expense\_ratio\_pct | Expense ratio percentage |

| morningstar\_rating | Morningstar rating |

| risk\_grade | Risk grade |

| return\_1yr\_pct\_anomaly | One-year return anomaly flag |

| return\_3yr\_pct\_anomaly | Three-year return anomaly flag |

| return\_5yr\_pct\_anomaly | Five-year return anomaly flag |

| benchmark\_3yr\_pct\_anomaly | Benchmark return anomaly flag |



\### fact\_aum

Stores fund-house-level AUM information over time.



| Column | Description |

|---|---|

| aum\_id | Unique AUM record identifier |

| date\_key | Date identifier |

| fund\_house | Mutual fund company |

| aum\_lakh\_crore | AUM in lakh crore |

| aum\_crore | AUM in crore |

| num\_schemes | Number of schemes |



\### fact\_benchmark\_indices

Stores benchmark index closing values.



| Column | Description |

|---|---|

| benchmark\_id | Unique benchmark record identifier |

| date\_id | Date identifier |

| index\_name | Benchmark index name |

| close\_value | Index closing value |



\### fact\_category\_inflows

Stores monthly net inflows by mutual fund category.



| Column | Description |

|---|---|

| inflow\_id | Unique inflow record identifier |

| date\_id | Date identifier |

| category | Mutual fund category |

| net\_inflow\_crore | Net inflow in crore |



\### fact\_industry\_folios

Stores industry-wide folio statistics.



| Column | Description |

|---|---|

| folio\_id | Unique folio record identifier |

| date\_id | Date identifier |

| total\_folios\_crore | Total folios in crore |

| equity\_folios\_crore | Equity folios in crore |

| debt\_folios\_crore | Debt folios in crore |

| hybrid\_folios\_crore | Hybrid folios in crore |

| others\_folios\_crore | Other folios in crore |



\### fact\_sip\_inflows

Stores monthly SIP industry statistics.



| Column | Description |

|---|---|

| sip\_id | Unique SIP record identifier |

| date\_id | Date identifier |

| sip\_inflow\_crore | SIP inflow in crore |

| active\_sip\_accounts\_crore | Active SIP accounts in crore |

| new\_sip\_accounts\_lakh | New SIP accounts in lakh |

| sip\_aum\_lakh\_crore | SIP AUM in lakh crore |

| yoy\_growth\_pct | Year-over-year growth percentage |



\### fact\_portfolio\_holdings

Stores mutual fund portfolio stock holdings.



| Column | Description |

|---|---|

| holding\_id | Unique holding record identifier |

| amfi\_code | Fund identifier |

| stock\_symbol | Stock ticker symbol |

| stock\_name | Company name |

| sector | Industry sector |

| weight\_pct | Portfolio weight percentage |

| market\_value\_cr | Market value in crore |

| current\_price\_inr | Current stock price in INR |

| date\_id | Portfolio date identifier |



\## 3. Relationships



\- `dim\_fund.amfi\_code` → `fact\_nav.amfi\_code`

\- `dim\_fund.amfi\_code` → `fact\_transactions.amfi\_code`

\- `dim\_fund.amfi\_code` → `fact\_performance.amfi\_code`

\- `dim\_fund.amfi\_code` → `fact\_portfolio\_holdings.amfi\_code`

\- `dim\_date.date\_key` → `fact\_nav.date\_key`

\- `dim\_date.date\_key` → `fact\_transactions.date\_key`

\- `dim\_date.date\_key` → `fact\_aum.date\_key`

\- `dim\_date.date\_key` → `fact\_benchmark\_indices.date\_id`

\- `dim\_date.date\_key` → `fact\_category\_inflows.date\_id`

\- `dim\_date.date\_key` → `fact\_industry\_folios.date\_id`

\- `dim\_date.date\_key` → `fact\_sip\_inflows.date\_id`

\- `dim\_date.date\_key` → `fact\_portfolio\_holdings.date\_id`



\## 4. Data Validation



\- All 10 cleaned CSV datasets were compared with their corresponding SQLite tables.

\- All 10 row-count comparisons passed.

\- All 11 database tables were populated.

\- SQLite foreign key check returned zero violations.



\## 5. Analytical Objectives



The database supports analysis of:



1\. Mutual fund AUM rankings.

2\. Historical fund returns.

3\. Category-wise performance.

4\. Fund performance against benchmarks.

5\. Monthly SIP inflow trends.

6\. Category-wise net inflows.

7\. Investor transaction patterns by city tier.

8\. Age-group investment behavior.

9\. Sector-wise portfolio allocation.

10\. Historical NAV growth.



