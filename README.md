# Payments Challenge — dbt project

Local **DuckDB + dbt-duckdb** project answering the senior data analyst take-home.

## Setup

From the repo root:

```bash
python -m venv .venv && source .venv/bin/activate
pip install dbt-duckdb
cd dbt_starter
cp profiles.yml.example profiles.yml   # if profiles.yml is missing
dbt deps
dbt seed
dbt run
dbt test
```

`profiles.yml` writes to `./dev.duckdb` in this folder.

## Project layers

| Layer | Path | Purpose |
|-------|------|---------|
| Staging | `models/staging/` | Type-cast, rename, dedupe each source |
| Marts | `models/marts/` | `fct_transactions`, `dim_wallets` |
| Analytics | `models/analytics/` | Part 2 answer tables (`rpt_*`) |

### Key business rules

- **Net revenue** = authorized − refunded − reversed (`net_revenue_eur` on the fact).
- **Activation** = ≥1 authorized txn within 30 days of wallet `created_at`.
- Orphan wallet FKs and null `member_id`s are **flagged, not dropped**.

### Part 2 models

1. `rpt_monthly_net_revenue_by_segment` — commercial trend by segment  
2. `rpt_cohort_activation` — onboarding activation by signup month  
3. `rpt_september_risk_giftcard` + `rpt_september_giftcard_wallets` — September Risk signal (giftcard concentration / high-velocity wallets)

Query examples after `dbt run`:

```sql
select * from rpt_monthly_net_revenue_by_segment order by activity_month, merchant_segment;
select * from rpt_cohort_activation order by signup_year_month;
select * from rpt_september_risk_giftcard order by activity_month;
select * from rpt_september_giftcard_wallets;
```

## Assumptions / DQ notes

- Duplicate `transaction_id` / `wallet_id` / `merchant_id` → keep latest timestamp.
- ~466 wallets have null `member_id` (`has_member_id = false`).
- ~740 transactions reference unknown wallets (`is_orphan_wallet`).
- December activation rates are incomplete for many wallets (`has_full_activation_window = false`).
- Merchant name vs segment labels are noisy in raw data; segment is used as-is for commercial reporting.

## With more time

- Intermediate `int_` models for activation logic reuse  
- Anomaly alerts as singular tests  
- Stronger merchant dimension (MCC / name consistency)  
- Automate the final reporting and dedicated dashboard for COO