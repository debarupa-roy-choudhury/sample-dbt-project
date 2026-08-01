-- Part 2 Q2: activation rate by signup year-month cohort.
-- Grain: one row per signup_year_month.

select
    signup_year_month,
    count(*) as wallets_signed_up,
    sum(case when is_activated then 1 else 0 end) as wallets_activated,
    round(
        100.0 * sum(case when is_activated then 1 else 0 end)
            / nullif(count(*), 0),
        1
    ) as activation_rate_pct,
    round(
        100.0 * sum(
            case
                when is_activated and has_full_activation_window then 1
                else 0
            end
        ) / nullif(
            sum(case when has_full_activation_window then 1 else 0 end),
            0
        ),
        1
    ) as activation_rate_full_window_pct
from {{ ref('dim_wallets') }}
group by signup_year_month
order by signup_year_month
