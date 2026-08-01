-- Part 2 Q3 detail: high-velocity giftcard wallets in September 2025.
-- Grain: one row per wallet_id with >=10 authorized giftcard txns.

with sep_giftcard as (

    select
        wallet_id,
        sum(case when status = 'authorized' then 1 else 0 end) as authorized_tx,
        round(
            sum(case when status = 'authorized' then amount_eur else 0 end),
            2
        ) as authorized_eur,
        count(distinct case when status = 'authorized' then merchant_id end) as merchants_used,
        min(case when status = 'authorized' then created_at end) as first_auth_at,
        max(case when status = 'authorized' then created_at end) as last_auth_at
    from {{ ref('fct_transactions') }}
    where activity_month = date '2025-09-01'
      and merchant_segment = 'giftcard'
    group by wallet_id
    having sum(case when status = 'authorized' then 1 else 0 end) >= 10

)

select
    g.wallet_id,
    g.authorized_tx,
    g.authorized_eur,
    g.merchants_used,
    g.first_auth_at,
    g.last_auth_at,
    w.created_at as wallet_created_at,
    w.signup_year_month,
    w.country,
    w.onboarding_method,
    w.marketing_channel,
    w.wallet_status,
    w.is_activated
from sep_giftcard g
left join {{ ref('dim_wallets') }} w
    on g.wallet_id = w.wallet_id
order by g.authorized_eur desc
